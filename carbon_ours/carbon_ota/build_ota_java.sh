#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Compiles UN1CA Carbon OTA Java sources -> classes.dex -> smali_out/
set -euo pipefail

MOD_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
JAVA_DIR="$MOD_DIR/java"
STUB_DIR="$MOD_DIR/java_stubs"
OUT_SMALI="$MOD_DIR/smali_out"
WORK="$(mktemp -d /tmp/carbon-ota-build.XXXXXX)"
trap 'rm -rf "$WORK"' EXIT

# Locate android.jar
ANDROID_JAR=""
for candidate in \
    "$HOME/Android/Sdk/platforms/android-36/android.jar" \
    "$HOME/Android/Sdk/platforms/android-37.0/android.jar" \
    "$HOME/Android/Sdk/platforms/android-35/android.jar" \
    "/opt/android-studio/plugins/android/lib/android.jar"; do
    if [ -f "$candidate" ]; then
        ANDROID_JAR="$candidate"
        break
    fi
done
[ -n "$ANDROID_JAR" ] || { echo "ERROR: android.jar not found" >&2; exit 1; }

# Locate d8
D8=""
for candidate in $(ls -1 "$HOME/Android/Sdk/build-tools/"*/d8 2>/dev/null | sort -Vr); do
    if [ -x "$candidate" ]; then
        D8="$candidate"
        break
    fi
done
[ -n "$D8" ] || { echo "ERROR: d8 not found" >&2; exit 1; }

# Locate apktool.jar (contains baksmali)
APKTOOL_JAR=""
for candidate in "$HOME/.local/bin/apktool.jar" "/usr/share/java/apktool/apktool.jar"; do
    if [ -f "$candidate" ]; then
        APKTOOL_JAR="$candidate"
        break
    fi
done
[ -n "$APKTOOL_JAR" ] || { echo "ERROR: apktool.jar not found" >&2; exit 1; }

echo "Using ANDROID_JAR=$ANDROID_JAR"
echo "Using D8=$D8"
echo "Using APKTOOL_JAR=$APKTOOL_JAR"

mkdir -p "$WORK/classes" "$WORK/dex" "$WORK/disasm" "$WORK/smali_tmp"

mapfile -t SRC_FILES < <(find "$JAVA_DIR" "$STUB_DIR" -name "*.java" | sort)
javac --release 11 -cp "$ANDROID_JAR" -d "$WORK/classes" "${SRC_FILES[@]}"

# Remove compile-only stub so existing OtaPackage.smali remains untouched
rm -f "$WORK/classes/io/mesalabs/unica/ota/OtaPackage.class"

mapfile -t CLASS_FILES < <(find "$WORK/classes" -name "*.class" | sort)
"$D8" --min-api 33 --lib "$ANDROID_JAR" --output "$WORK/dex" "${CLASS_FILES[@]}"

# Disassemble classes.dex -> smali using apktool (version-independent)
(cd "$WORK/dex" && zip -q "$WORK/mini.apk" classes.dex)
apktool d -r -f -o "$WORK/apk_dec" "$WORK/mini.apk" > /dev/null
cp -a "$WORK/apk_dec/smali/." "$WORK/smali_tmp/"

rm -rf "$OUT_SMALI"
mkdir -p "$OUT_SMALI"
cp -a "$WORK/smali_tmp/." "$OUT_SMALI/"

# Verify expected outputs
for req in OtaActivity.smali OtaManifestClient.smali OtaDownloader.smali; do
    test -f "$OUT_SMALI/io/mesalabs/unica/ota/$req" || { echo "ERROR: Missing $req" >&2; exit 1; }
done
if [ -f "$OUT_SMALI/io/mesalabs/unica/ota/OtaPackage.smali" ]; then
    echo "ERROR: Stub OtaPackage.smali leaked into smali_out!" >&2
    exit 1
fi

echo "OK: Generated smali in $OUT_SMALI/io/mesalabs/unica/ota/"
ls -la "$OUT_SMALI/io/mesalabs/unica/ota/"
