#!/usr/bin/env bash
#
# Copyright (c) 2026 ALRIGROUP and its affiliates.
# Engineered and maintained by ALRI Development.
#
# This code is licensed under the ARGLP - ALRI GROUP LICENSE PERMISSIVE
# found in the LICENSE file in the root directory of this source tree
# and at: https://github.com/alrigroup/licenses
#
# =============================================================================
# UN1CA Carbon — Native Super Steady Horizontal Lock 360 (zero Xposed)
# Organization: ALRI Development (ALRIGROUP)
# Target:       Samsung Galaxy S23 Series (dm1q / dm2q / dm3q)
# Credits:      Horizontal Lock 360 concept & EGL renderer by Ufuk Kilidi
# =============================================================================

SKIPUNZIP=1

case "${TARGET_CODENAME:-}" in
    dm1q|dm2q|dm3q)
        ;;
    *)
        LOG "- Skipping camera_horizontal_lock (unsupported target: ${TARGET_CODENAME:-unknown})"
        return 0 2>/dev/null || exit 0
        ;;
esac

LOG_STEP_IN "- Integrating Native Super Steady Horizontal Lock 360 (${TARGET_CODENAME})"

# 1. Selective merge of SUPPORT_SUPER_STEADY_HORIZONTAL_LOCK into camera-feature.xml
CAMERA_FEATURE_XML="$WORK_DIR/system/system/cameradata/camera-feature.xml"
if [ -f "$CAMERA_FEATURE_XML" ]; then
    if grep -q 'name="SUPPORT_SUPER_STEADY_HORIZONTAL_LOCK"' "$CAMERA_FEATURE_XML"; then
        if grep -q 'name="SUPPORT_SUPER_STEADY_HORIZONTAL_LOCK"[[:space:]]\+value="true"' "$CAMERA_FEATURE_XML"; then
            LOG "- SUPPORT_SUPER_STEADY_HORIZONTAL_LOCK already set to true in camera-feature.xml"
        else
            LOG "- Updating SUPPORT_SUPER_STEADY_HORIZONTAL_LOCK to true in camera-feature.xml"
            sed -i -E 's/(<local[[:space:]]+name="SUPPORT_SUPER_STEADY_HORIZONTAL_LOCK"[[:space:]]+value=")[^"]*(")/\1true\2/' "$CAMERA_FEATURE_XML"
        fi
    else
        LOG "- Merging SUPPORT_SUPER_STEADY_HORIZONTAL_LOCK=true into camera-feature.xml"
        sed -i 's|</resources>|    <local name="SUPPORT_SUPER_STEADY_HORIZONTAL_LOCK" value="true"/>\n</resources>|' "$CAMERA_FEATURE_XML"
    fi
else
    LOGW "camera-feature.xml not found at $CAMERA_FEATURE_XML; skipping SUPPORT_SUPER_STEADY_HORIZONTAL_LOCK merge"
fi
unset CAMERA_FEATURE_XML

# 2. Install native EGL/AHardwareBuffer helper library (libufuk360.so)
PAYLOAD_LIB="$MODPATH/payload/system/lib64/libufuk360.so"
if [ -f "$PAYLOAD_LIB" ]; then
    ADD_TO_WORK_DIR "$MODPATH/payload" "system" "system/lib64/libufuk360.so" 0 0 644 "u:object_r:system_lib_file:s0" \
        || ABORT "Failed to add system/lib64/libufuk360.so to work_dir"
    SET_METADATA "system" "system/lib64/libufuk360.so" 0 0 644 "u:object_r:system_lib_file:s0" \
        || ABORT "Failed to set metadata for system/lib64/libufuk360.so"
else
    ABORT "Missing native library: $PAYLOAD_LIB"
fi
unset PAYLOAD_LIB

# 3. Apply native framework.jar patch (zero LSPosed/Vector/Xposed dependency)
PATCH_FILE="$MODPATH/smali/system/framework/framework.jar/0001-Add-Native-Horizontal-Lock-360.patch"
[ -f "$PATCH_FILE" ] || ABORT "Missing framework.jar patch: $PATCH_FILE"
APPLY_PATCH "system" "system/framework/framework.jar" "$PATCH_FILE"
unset PATCH_FILE

LOG_STEP_OUT
