#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Fast KernelSU-Next dev overlay updater for SecSettings.apk (no full ROM ZIP rebuild!).
set -euo pipefail

MOD_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ROOT_DIR="$(cd "$MOD_DIR/../.." && pwd)"
OUT_DIR="$ROOT_DIR/out"
TARGET_CODENAME="${TARGET_CODENAME:-dm1q}"
WORK_DIR="$OUT_DIR/target/$TARGET_CODENAME/work_dir"
APKTOOL_DIR="$OUT_DIR/target/$TARGET_CODENAME/apktool"
SEC_DECODE="$APKTOOL_DIR/system/priv-app/SecSettings/SecSettings.apk"
SEC_APK="$WORK_DIR/system/system/priv-app/SecSettings/SecSettings.apk"
OTA_BIN="$MOD_DIR/system/bin/unica-ota-stage"
KSU_MOD_ID="carbon_secsettings_dev"
KSU_MOD_DIR="/data/adb/modules/$KSU_MOD_ID"

DO_BUILD=true
DO_REBOOT=true
DO_REMOVE=false
SERIAL=""

while [[ $# -gt 0 ]]; do
    case "$1" in
        --no-build) DO_BUILD=false; shift ;;
        --no-reboot) DO_REBOOT=false; shift ;;
        --remove) DO_REMOVE=true; shift ;;
        -s) SERIAL="$2"; shift 2 ;;
        -h|--help)
            cat <<'USAGE'
Usage: push_secsettings_ksu.sh [options]
  (default)     Rebuild Java OTA -> smali -> SecSettings.apk, push KSU overlay & reboot
  --no-build    Skip build; push already-built work_dir SecSettings.apk (~5s)
  --no-reboot   Install KSU overlay without rebooting
  --remove      Remove KSU dev overlay module and clear SecSettings package cache
  -s <serial>   Target ADB device serial
USAGE
            exit 0
            ;;
        *) echo "Unknown option: $1" >&2; exit 2 ;;
    esac
done

ADB=(adb)
if [[ -n "$SERIAL" ]]; then
    ADB=(adb -s "$SERIAL")
fi

STATE="$("${ADB[@]}" get-state 2>/dev/null || echo unknown)"
if [[ "$STATE" != "device" ]]; then
    echo "ERROR: ADB device not ready (state=$STATE). Enable USB debugging." >&2
    exit 1
fi

if $DO_REMOVE; then
    echo "- Removing $KSU_MOD_DIR and clearing SecSettings package cache..."
    "${ADB[@]}" shell "su -c 'rm -rf \"$KSU_MOD_DIR\" /data/system/package_cache/*/*SecSettings*'"
    echo "✔ Removed. Reboot to restore the ROM's built-in SecSettings.apk."
    if $DO_REBOOT; then
        "${ADB[@]}" reboot
    fi
    exit 0
fi

if $DO_BUILD; then
    echo "- Compiling Carbon OTA Java -> smali..."
    "$MOD_DIR/build_ota_java.sh"

    echo "- Syncing smali_out into decoded SecSettings.apk..."
    rm -f "$SEC_DECODE/smali_classes4/io/mesalabs/unica/ota/OtaActivity"*.smali
    cp -f "$MOD_DIR/smali_out/io/mesalabs/unica/ota/"*.smali "$SEC_DECODE/smali_classes4/io/mesalabs/unica/ota/"

    echo "- Rebuilding & signing SecSettings.apk..."
    export SRC_DIR="$ROOT_DIR"
    export OUT_DIR="$OUT_DIR"
    export PATH="$OUT_DIR/tools/bin:$HOME/.local/bin:$PATH"
    export _JAVA_OPTIONS="${_JAVA_OPTIONS:--Xmx2560m}"
    set -a
    # shellcheck disable=SC1091
    source "$OUT_DIR/config.sh"
    set +a
    export WORK_DIR="$WORK_DIR"
    export APKTOOL_DIR="$APKTOOL_DIR"
    export FW_DIR="$OUT_DIR/fw"
    export TOOLS_DIR="$OUT_DIR/tools"
    export TMP_DIR="$OUT_DIR/target/$TARGET_CODENAME/tmp"
    "$SRC_DIR/scripts/apktool.sh" b system system/priv-app/SecSettings/SecSettings.apk
fi

if [[ ! -f "$SEC_APK" ]]; then
    echo "ERROR: SecSettings.apk not found at $SEC_APK" >&2
    exit 1
fi

echo "- Pushing SecSettings.apk ($(du -h "$SEC_APK" | awk '{print $1}')) to /data/local/tmp/..."
"${ADB[@]}" push "$SEC_APK" /data/local/tmp/SecSettings.apk

HAS_OTA_BIN=0
if [[ -f "$OTA_BIN" ]]; then
    echo "- Pushing unica-ota-stage ($(du -h "$OTA_BIN" | awk '{print $1}')) to /data/local/tmp/..."
    "${ADB[@]}" push "$OTA_BIN" /data/local/tmp/unica-ota-stage
    HAS_OTA_BIN=1
fi

echo "- Installing KernelSU-Next overlay at $KSU_MOD_DIR..."
"${ADB[@]}" shell "su -c '
set -e
mkdir -p \"$KSU_MOD_DIR/system/priv-app/SecSettings\"
cat > \"$KSU_MOD_DIR/module.prop\" <<\"EOF\"
id=$KSU_MOD_ID
name=UN1CA Carbon SecSettings Dev Overlay
version=dev
versionCode=1
author=ALRI Development
description=Fast dev overlay for SecSettings.apk + unica-ota-stage (Carbon OTA / Settings)
EOF
mv -f /data/local/tmp/SecSettings.apk \"$KSU_MOD_DIR/system/priv-app/SecSettings/SecSettings.apk\"
if [ \"$HAS_OTA_BIN\" = \"1\" ] && [ -f /data/local/tmp/unica-ota-stage ]; then
    mkdir -p \"$KSU_MOD_DIR/system/bin\"
    mv -f /data/local/tmp/unica-ota-stage \"$KSU_MOD_DIR/system/bin/unica-ota-stage\"
    chmod 0755 \"$KSU_MOD_DIR/system/bin\" \"$KSU_MOD_DIR/system/bin/unica-ota-stage\"
    chown 0:0 \"$KSU_MOD_DIR/system/bin\" \"$KSU_MOD_DIR/system/bin/unica-ota-stage\"
    chcon u:object_r:unica_ota_exec:s0 \"$KSU_MOD_DIR/system/bin/unica-ota-stage\"
fi
chown -R 0:0 \"$KSU_MOD_DIR\"
chmod 0755 \"$KSU_MOD_DIR\" \"$KSU_MOD_DIR/system\" \"$KSU_MOD_DIR/system/priv-app\" \"$KSU_MOD_DIR/system/priv-app/SecSettings\"
chmod 0644 \"$KSU_MOD_DIR/module.prop\" \"$KSU_MOD_DIR/system/priv-app/SecSettings/SecSettings.apk\"
chcon -R u:object_r:system_file:s0 \"$KSU_MOD_DIR/system/priv-app\"
rm -rf /data/system/package_cache/*/*SecSettings*
sync
'"

echo "✔ Installed $KSU_MOD_ID successfully!"
if $DO_REBOOT; then
    echo "- Rebooting device to activate updated SecSettings.apk..."
    "${ADB[@]}" reboot
fi
