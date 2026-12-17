#!/usr/bin/env bash
# Native port of BlueOutside / Dressroom-Advanced.
# Integration copyright (c) 2026 Rezoss
# SPDX-License-Identifier: GPL-3.0-or-later

DRESSROOM_ADVANCED_APPLY_STAGE()
{
    local STAGE="${1:-}"
    local PORT_DIR
    PORT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
    local PARTITION="system" APK_FILE DECODED PREPARED PATCH_FILE
    local RC=0
    [[ ! -f "$PORT_DIR/disable" ]] || return 0
    [[ "$TARGET_CODENAME" =~ ^(dm1q|dm2q|dm3q)$ && "$TARGET_PLATFORM_SDK_VERSION" == "37" ]] || return 0
    case "$STAGE" in
        dressroom) APK_FILE="system/priv-app/DressRoom/DressRoom.apk" ;;
        aod) APK_FILE="system/priv-app/AODService_v80/AODService_v80.apk" ;;
        systemui) PARTITION="system_ext"; APK_FILE="priv-app/SystemUI/SystemUI.apk" ;;
        wallpaper) APK_FILE="system/priv-app/SpriteWallpaper/SpriteWallpaper.apk" ;;
        *) ABORT "Unknown Dressroom-Advanced stage: $STAGE"; return 1 ;;
    esac
    DECODE_APK "$PARTITION" "$APK_FILE" || return 1
    DECODED="$APKTOOL_DIR/$PARTITION/${APK_FILE//system\//}"
    PREPARED=$(mktemp -d /tmp/dressroom-native-full.XXXXXX) || return 1
    if declare -F REGISTER_TMP_CLEANUP > /dev/null; then
        REGISTER_TMP_CLEANUP "$PREPARED"
    fi
    LOG "- Dressroom-Advanced by @BlueOutside: full native $STAGE integration"
    if python3 "$PORT_DIR/fullport/prepare.py" "$STAGE" "$DECODED" "$PREPARED/patches" --implementation; then
        for PATCH_FILE in "$PREPARED/patches/"*.patch; do
            APPLY_PATCH "$PARTITION" "$APK_FILE" "$PATCH_FILE" || { RC=1; break; }
        done
    else
        RC=1
    fi
    if ! declare -F REGISTER_TMP_CLEANUP > /dev/null && [[ "${UNICA_KEEP_TMP:-false}" != "true" ]]; then
        rm -rf -- "$PREPARED"
    fi
    [[ "$RC" == 0 ]] || return 1
    [[ "$STAGE" != "dressroom" ]] || DRESSROOM_ADVANCED_ADD_DEPTH_ENGINE || return 1
}

# Live effect depth engine: on-device Depth Anything V2 Small (Apache-2.0) on the SM8550 HTP.
# Built from local, non-redistributable inputs (QAIRT runtime, DLC); skipped with a warning
# when they are missing, in which case DressRoom reports the engine as not installed.
DRESSROOM_ADVANCED_ADD_DEPTH_ENGINE()
{
    local ENGINE_DIR
    ENGINE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/depth-engine"
    local STAGING RESULT=0 FILE
    local APP="system/app/DressroomDepth"
    local ALLOWLIST="$WORK_DIR/system/system/etc/sysconfig/allowed-system-preload-apps.xml"
    STAGING=$(mktemp -d "${TMP_DIR:-/tmp}/dressroom-depth.XXXXXX") || return 1
    rmdir "$STAGING"
    bash "$ENGINE_DIR/build.sh" rom "$STAGING" || RESULT=$?
    if [[ "$RESULT" == 3 ]]; then
        LOGW "Dressroom-Advanced depth engine inputs missing; Live effect will be unavailable"
        return 0
    fi
    [[ "$RESULT" == 0 ]] || { LOGE "Dressroom-Advanced depth engine build failed"; return 1; }
    LOG "- Dressroom-Advanced: add Live effect depth engine (Depth Anything V2 Small, HTP V73)"
    for FILE in "$APP/DressroomDepth.apk" "$APP/lib/arm64/libdressroomdepth_jni.so" \
            "$APP/lib/arm64/libSNPE.so" "$APP/lib/arm64/libSnpeHtpV73Stub.so" \
            "$APP/lib/arm64/libSnpeHtpV73Skel.so" \
            "system/etc/dressroom-depth/da2s_518_a16w8_sm8550.dlc"; do
        ADD_TO_WORK_DIR "$STAGING" "system" "$FILE" 0 0 644 "u:object_r:system_file:s0" || return 1
    done
    for FILE in "$APP" "$APP/lib" "$APP/lib/arm64" "system/etc/dressroom-depth"; do
        SET_METADATA "system" "$FILE" 0 0 755 "u:object_r:system_file:s0"
    done
    if [[ -f "$ALLOWLIST" ]] && ! grep -q -F 'package="io.mesalabs.dressroom.depth"' "$ALLOWLIST"; then
        EVAL "sed -i 's#^</config>#    <allowed-system-preload package=\"io.mesalabs.dressroom.depth\"/>\n</config>#' \"$ALLOWLIST\"" \
            || { LOGE "Failed to allow the Dressroom depth engine preload"; return 1; }
    fi
    rm -rf "$STAGING"
}
DRESSROOM_ADVANCED_APPLY_STAGE "${1:-}" || return 1
