#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Module: zzz_speaker_streams26 (Author: Ronan, adapted for dm1q by ALRI Development)

SKIPUNZIP=1

if [[ ! "${TARGET_CODENAME:-}" =~ ^(dm1q|dm3q)$ ]]; then
    LOG "- Skipping zzz_speaker_streams26 (unsupported target: ${TARGET_CODENAME:-unknown})"
    return 0 2>/dev/null || exit 0
fi

_CAL_CMD="python3 unica/mods/zz_speaker_profile26/calibrate_dm1q_gzk4.py --work-dir <FW_EXTRACTED>"

if [ ! -f "$MODPATH/changes.json" ] || [ ! -d "$MODPATH/payload" ]; then
    ABORT "zzz_speaker_streams26 is not calibrated/generated yet! Run '$_CAL_CMD' on the build PC after extracting S911BXXSAGZK4 (never apply dm3q hashes to dm1q)." || return 1
fi

if [ -z "$(find "$MODPATH/payload" -type f -name "stage_policy.conf" 2>/dev/null)" ] || \
   [ -z "$(find "$MODPATH/payload" -type f -name "libcorefx.so" 2>/dev/null)" ]; then
    ABORT "zzz_speaker_streams26 payload is incomplete (missing stage_policy.conf or libcorefx.so)! Run '$_CAL_CMD' on the build PC after extracting S911BXXSAGZK4." || return 1
fi

if ! python3 "$MODPATH/prepare-streams.py" --check --codename "$TARGET_CODENAME"; then
    ABORT "zzz_speaker_streams26 calibration/hash check failed for $TARGET_CODENAME! Run '$_CAL_CMD' on the build PC after extracting S911BXXSAGZK4." || return 1
fi

while IFS=$'\t' read -r part relpath stock_sha payload_sha stock_source; do
    [ -n "$part" ] || continue

    if [ "$part" = "system" ]; then
        work_file="$WORK_DIR/system/${relpath#system/}"
        [ -d "$WORK_DIR/system/system" ] && work_file="$WORK_DIR/system/system/${relpath#system/}"
        add_rel="system/${relpath#system/}"
        uid=0; gid=0; mode=644
        if [[ "$relpath" == *.so ]]; then
            ctx="u:object_r:system_lib_file:s0"
        else
            ctx="u:object_r:system_file:s0"
        fi
    else
        work_file="$WORK_DIR/$part/$relpath"
        add_rel="$relpath"
        uid=0; gid=2000; mode=644
        if [[ "$relpath" == *.so ]]; then
            ctx="u:object_r:vendor_file:s0"
        else
            ctx="u:object_r:vendor_configs_file:s0"
        fi
    fi

    if [ -f "$work_file" ] && [ -n "$stock_sha" ] && [ "$stock_source" = "target_firmware" ]; then
        cur_sha="$(sha256sum "$work_file" | awk '{print $1}')"
        if [ "$cur_sha" != "$stock_sha" ] && [ "$cur_sha" != "$payload_sha" ]; then
            ABORT "zzz_speaker_streams26: work dir $part/$relpath SHA ($cur_sha) does not match calibrated $TARGET_CODENAME stock SHA ($stock_sha)! Re-run '$_CAL_CMD'." || return 1
        fi
    fi

    ADD_TO_WORK_DIR "$MODPATH/payload" "$part" "$add_rel" "$uid" "$gid" "$mode" "$ctx" || return 1
done < <(python3 -c '
import json, sys
d = json.load(open(sys.argv[1], encoding="utf-8"))
for e in d.get("files", {}).values():
    if e.get("optional") and not e.get("stock_sha256"):
        continue
    print(f"{e[\"partition\"]}\t{e[\"relpath\"]}\t{e.get(\"stock_sha256\",\"\")}\t{e.get(\"payload_sha256\",\"\")}\t{e.get(\"stock_source\",\"target_firmware\")}")
' "$MODPATH/changes.json")

unset _CAL_CMD
