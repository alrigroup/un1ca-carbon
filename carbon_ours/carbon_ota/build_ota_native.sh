#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Compiles UN1CA Carbon native OTA staging daemon (unica-ota-stage) for aarch64 Android 35+.
set -euo pipefail

MOD_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$MOD_DIR/native/unica-ota-stage.cpp"
OUT="$MOD_DIR/system/bin/unica-ota-stage"

NDK_ROOT="${ANDROID_NDK_ROOT:-$HOME/Android/Sdk/ndk/android-ndk-r27c}"
TOOLCHAIN="$NDK_ROOT/toolchains/llvm/prebuilt/linux-x86_64/bin"
CXX="$TOOLCHAIN/aarch64-linux-android35-clang++"
STRIP="$TOOLCHAIN/llvm-strip"

if [[ ! -x "$CXX" ]]; then
    CXX="$(ls -1 "$TOOLCHAIN"/aarch64-linux-android*-clang++ 2>/dev/null | sort -V | tail -n 1 || true)"
fi
[[ -x "$CXX" ]] || { echo "ERROR: NDK aarch64 clang++ not found under $TOOLCHAIN" >&2; exit 1; }

mkdir -p "$(dirname "$OUT")"
echo "Using CXX=$CXX"
"$CXX" -std=c++20 -O2 -Wall -Wextra -fPIE -pie -static-libstdc++ "$SRC" -o "$OUT"
if [[ -x "$STRIP" ]]; then
    "$STRIP" --strip-unneeded "$OUT"
fi
chmod 0755 "$OUT"

echo "OK: Built $OUT"
file "$OUT"
strings "$OUT" | grep -E "^(set carbon_ota_mode 1|cmd /system/bin/carbon_ota_prep)"
