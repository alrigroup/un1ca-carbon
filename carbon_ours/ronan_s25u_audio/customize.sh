#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Module: ronan_s25u_audio
# Author / Credits: @Ronan

SKIPUNZIP=1

if [ -f "$MODPATH/disable" ]; then
    LOG "- Skipping ronan_s25u_audio (disable flag present)"
    return 0 2>/dev/null || exit 0
fi

# Enabled for dm1q (SM-S911B) test build by user request.
# Note: lhdc/payload/system/system/apex/com.android.bt.apex uses AOSP test-keys
# and is NOT copied automatically — apply lhdc/source/ during Bluetooth build
# to sign with OFFICIAL_CARBON_KEYS.
if [[ ! "${TARGET_CODENAME:-}" =~ ^(dm1q|dm3q)$ ]]; then
    ABORT "ronan_s25u_audio only supports dm1q/dm3q, not ${TARGET_CODENAME:-unknown}." || return 1
fi

LOG "- Staging ronan_s25u_audio payload directly (credits: @Ronan)..."

if [ -d "$MODPATH/payload/system/system" ]; then
    while IFS= read -r -d '' _rf; do
        _rel="${_rf#"$MODPATH/payload/system/"}"
        if [[ "$_rel" == "system/bin/audioserver" ]]; then
            ADD_TO_WORK_DIR "$MODPATH/payload" "system" "$_rel" 0 2000 755 "u:object_r:audioserver_exec:s0" || return 1
        elif [[ "$_rel" == system/lib64/* || "$_rel" == system/lib/* ]]; then
            ADD_TO_WORK_DIR "$MODPATH/payload" "system" "$_rel" 0 0 644 "u:object_r:system_lib_file:s0" || return 1
        else
            ADD_TO_WORK_DIR "$MODPATH/payload" "system" "$_rel" 0 0 644 "u:object_r:system_file:s0" || return 1
        fi
    done < <(find "$MODPATH/payload/system/system" -type f -print0 | sort -z)
    unset _rf _rel
fi

if [ -d "$MODPATH/payload/vendor" ]; then
    while IFS= read -r -d '' _rf; do
        _rel="${_rf#"$MODPATH/payload/vendor/"}"
        if [[ "$_rel" == etc/* ]]; then
            ADD_TO_WORK_DIR "$MODPATH/payload" "vendor" "$_rel" 0 2000 644 "u:object_r:vendor_configs_file:s0" || return 1
        else
            ADD_TO_WORK_DIR "$MODPATH/payload" "vendor" "$_rel" 0 2000 644 "u:object_r:vendor_file:s0" || return 1
        fi
    done < <(find "$MODPATH/payload/vendor" -type f -print0 | sort -z)
    unset _rf _rel
fi

if [ -f "$MODPATH/lhdc/payload/system/system/apex/com.android.bt.apex" ]; then
    LOG "! WARNING: lhdc/payload/system/system/apex/com.android.bt.apex is signed with AOSP test-keys and was skipped."
    LOG "! Prefer applying lhdc/source/unica/patches/bluetooth/*.py during the Bluetooth build so it is signed with OFFICIAL_CARBON_KEYS."
fi
