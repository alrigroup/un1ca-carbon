#!/usr/bin/env bash
# Copyright (c) 2026 Rezoss
# SPDX-License-Identifier: GPL-3.0-or-later
#
# Build the Dressroom-Advanced depth engine (Depth Anything V2 Small on SM8550 HTP V73).
#   build.sh rom  NEW_STAGING_DIR   -> NEW_STAGING_DIR/system/app/DressroomDepth/{apk,lib/arm64}
#                                      NEW_STAGING_DIR/system/etc/dressroom-depth/<model>.dlc
#   build.sh test NEW_APK           -> standalone APK with libs inside (model pushed separately)
# Exit 3 when the local, non-redistributable inputs (QAIRT runtime, DLC) are missing.
set -euo pipefail
: "${SRC_DIR:?Source buildenv.sh (dm1q/dm2q/dm3q) before building}"
MODE=${1:?Usage: build.sh rom|test OUTPUT}
OUTPUT=${2:?Usage: build.sh rom|test OUTPUT}
[[ "$MODE" == rom || "$MODE" == test ]] || { echo "Mode must be rom or test" >&2; exit 2; }
[[ ! -e "$OUTPUT" ]] || { echo "Output exists; choose a new path" >&2; exit 2; }
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
SDK=${ANDROID_HOME:-$HOME/Android/Sdk}
TOOLS=$SDK/build-tools/37.0.0
PLATFORM=$SDK/platforms/android-37.0/android.jar
NDK=${ANDROID_NDK:-$SDK/ndk/28.2.13676358}
QAIRT=${QAIRT_SDK_ROOT:-$HOME/.local/share/Qualcomm/AIStack/qairt/2.52.0.261104}
DLC=${DRESSROOM_DEPTH_DLC:-$SRC_DIR/out/archived/depthanything-v2s-sm8550-20261126/da2s_518_a16w8_sm8550.dlc}
RUNTIME=("$QAIRT/lib/aarch64-android/libSNPE.so" "$QAIRT/lib/aarch64-android/libSnpeHtpV73Stub.so"
         "$QAIRT/lib/hexagon-v73/unsigned/libSnpeHtpV73Skel.so")
for f in "$DLC" "${RUNTIME[@]}" "$NDK/toolchains/llvm/prebuilt/linux-x86_64/bin/aarch64-linux-android35-clang"; do
    [[ -f "$f" ]] || { echo "Depth engine input missing: $f" >&2; exit 3; }
done

WORK=$(mktemp -d /tmp/dressroom-depth-build.XXXXXX)
trap 'rm -rf "$WORK"' EXIT
mkdir -p "$WORK/classes" "$WORK/dex" "$WORK/lib"
"$NDK/toolchains/llvm/prebuilt/linux-x86_64/bin/aarch64-linux-android35-clang" -O2 -Wall -Werror -fPIC -shared \
    -Wl,-z,max-page-size=16384 -o "$WORK/lib/libdressroomdepth_jni.so" "$ROOT/jni/depth_engine_jni.c" -ldl -llog
cp "${RUNTIME[@]}" "$WORK/lib/"
javac --release 17 -encoding UTF-8 -Xlint:-options -classpath "$PLATFORM" -d "$WORK/classes" \
    "$ROOT"/src/io/mesalabs/dressroom/depth/*.java
jar cf "$WORK/classes.jar" -C "$WORK/classes" .
"$TOOLS/d8" --min-api 36 --lib "$PLATFORM" --output "$WORK/dex" "$WORK/classes.jar"
"$TOOLS/aapt2" compile --dir "$ROOT/res" -o "$WORK/res.zip"
DEBUG_FLAG=(); [[ "$MODE" == test ]] && DEBUG_FLAG=(--debug-mode)
"$TOOLS/aapt2" link --auto-add-overlay "${DEBUG_FLAG[@]}" --manifest "$ROOT/AndroidManifest.xml" -I "$PLATFORM" -R "$WORK/res.zip" -o "$WORK/base.apk"
python3 - "$WORK" "$MODE" <<'PY'
import sys, zipfile
from pathlib import Path
work, mode = Path(sys.argv[1]), sys.argv[2]
with zipfile.ZipFile(work/'base.apk', 'a') as z:
    z.write(work/'dex/classes.dex', 'classes.dex', zipfile.ZIP_DEFLATED)
    if mode == 'test':  # system builds pre-extract libs beside the APK instead
        for p in sorted((work/'lib').glob('*.so')):
            z.write(p, 'lib/arm64-v8a/' + p.name, zipfile.ZIP_DEFLATED)
PY
"$TOOLS/zipalign" -P 16 -f 4 "$WORK/base.apk" "$WORK/aligned.apk"
"$TOOLS/apksigner" sign --key "$SRC_DIR/security/aosp_testkey.pk8" \
    --cert "$SRC_DIR/security/aosp_testkey.x509.pem" --out "$WORK/signed.apk" "$WORK/aligned.apk"
"$TOOLS/apksigner" verify "$WORK/signed.apk"
if [[ "$MODE" == test ]]; then
    mkdir -p "$(dirname -- "$OUTPUT")"
    cp "$WORK/signed.apk" "$OUTPUT"
else
    APP="$OUTPUT/system/app/DressroomDepth"
    mkdir -p "$APP/lib/arm64" "$OUTPUT/system/etc/dressroom-depth"
    cp "$WORK/signed.apk" "$APP/DressroomDepth.apk"
    cp "$WORK/lib/"*.so "$APP/lib/arm64/"
    cp "$DLC" "$OUTPUT/system/etc/dressroom-depth/da2s_518_a16w8_sm8550.dlc"
fi
echo "Depth engine ($MODE) -> $OUTPUT"
