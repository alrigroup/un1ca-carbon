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
# UN1CA Carbon — Camera HDR10+ (Issue #17), Log Video & Audio Eraser
# Organization: ALRI Development (ALRIGROUP)
# Credits:      HDR libraries patched by @Io2349io
# Target:       Samsung Galaxy S23 Series (dm1q / dm2q / dm3q)
#
# Notes on source package coverage (tpm/File):
#   The following 4 paths listed in modified.txt were NOT present in
#   tpm/File/files/ and therefore are intentionally omitted from this module:
#     1. /optics/configs/carriers/single/EUX/conf/system/cscfeature.xml (cscfeature.xml)
#     2. /vendor/lib64/hw/camera.qcom.so (camera.qcom.so)
#     3. /vendor/lib64/hw/com.qti.chi.override.so (com.qti.chi.override.so)
#     4. /data/vendor/LogVideofilters (LogVideofilters)
#   Whole floating_feature.xml and camera-feature.xml files from the source
#   package are also excluded; only the required flags are merged selectively
#   to preserve dm1q camera lens IDs and existing target configuration.
# =============================================================================

SKIPUNZIP=1

case "${TARGET_CODENAME:-}" in
    dm1q|dm2q|dm3q)
        ;;
    *)
        LOG "- Skipping camera_hdr_audio_eraser (unsupported target: ${TARGET_CODENAME:-unknown})"
        return 0 2>/dev/null || exit 0
        ;;
esac

LOG_STEP_IN "- Integrating Camera HDR10+, Log Video & Audio Eraser (${TARGET_CODENAME})"

# 1. Floating feature flags (Issue #17 HDR10+, Log Video, Audio Eraser)
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_MMFW_SUPPORT_HDR10_PLUS" "TRUE"
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_LCD_SUPPORT_HDR10_PLUS" "TRUE"
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_CAMERA_SUPPORT_HDR10_PLUS" "TRUE"
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_MMFW_SUPPORT_PHOTOHDR" "FALSE"
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_CAMERA_CONFIG_LOG_VIDEO" "V1.0"
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_GALLERY_SUPPORT_LOG_CORRECT_COLOR" "TRUE"
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_AUDIO_CONFIG_MULTISOURCE_SEPARATOR" "{FastScanning_6, SourceSeparator_4, Version_1.3.0}"

# 2. Selective merge of SUPPORT_LOG_VIDEO into target camera-feature.xml
#    (preserves all dm1q/dm2q/dm3q lens IDs and existing camera entries)
CAMERA_FEATURE_XML="$WORK_DIR/system/system/cameradata/camera-feature.xml"
if [ -f "$CAMERA_FEATURE_XML" ]; then
    if grep -q 'name="SUPPORT_LOG_VIDEO"' "$CAMERA_FEATURE_XML"; then
        if grep -q 'name="SUPPORT_LOG_VIDEO"[[:space:]]\+value="true"' "$CAMERA_FEATURE_XML"; then
            LOG "- SUPPORT_LOG_VIDEO already set to true in /system/system/cameradata/camera-feature.xml"
        else
            LOG "- Updating SUPPORT_LOG_VIDEO to true in /system/system/cameradata/camera-feature.xml"
            sed -i -E 's/(<local[[:space:]]+name="SUPPORT_LOG_VIDEO"[[:space:]]+value=")[^"]*(")/\1true\2/' "$CAMERA_FEATURE_XML"
        fi
    else
        LOG "- Merging SUPPORT_LOG_VIDEO=true into /system/system/cameradata/camera-feature.xml"
        sed -i 's|</resources>|    <local name="SUPPORT_LOG_VIDEO" value="true"/>\n</resources>|' "$CAMERA_FEATURE_XML"
    fi
else
    LOGW "camera-feature.xml not found at $CAMERA_FEATURE_XML; skipping SUPPORT_LOG_VIDEO merge"
fi
unset CAMERA_FEATURE_XML

# 3. Install payload/system files with UID 0, GID 0, mode 644
#    (corrects UID 501 from manifest.tsv on SecSettingsIntelligence.apk)
PAYLOAD_DIR="$MODPATH/payload"
[ -d "$PAYLOAD_DIR/system" ] || ABORT "Payload directory not found: $PAYLOAD_DIR/system"

_install_camera_hdr_file() {
    local rel_path="$1"
    local selabel="$2"

    ADD_TO_WORK_DIR "$PAYLOAD_DIR" "system" "$rel_path" 0 0 644 "$selabel" \
        || ABORT "Failed to add $rel_path to work_dir"
    SET_METADATA "system" "$rel_path" 0 0 644 "$selabel" \
        || ABORT "Failed to set metadata for $rel_path"
}

while IFS= read -r src_file; do
    [ -n "$src_file" ] || continue
    rel_path="system/${src_file#"$PAYLOAD_DIR/system/"}"
    case "$rel_path" in
        system/lib64/*.so)
            selabel="u:object_r:system_lib_file:s0"
            ;;
        *)
            selabel="u:object_r:system_file:s0"
            ;;
    esac
    _install_camera_hdr_file "$rel_path" "$selabel"
done < <(find "$PAYLOAD_DIR/system" -type f | LC_ALL=C sort)

unset -f _install_camera_hdr_file
unset PAYLOAD_DIR src_file rel_path selabel

LOG_STEP_OUT
