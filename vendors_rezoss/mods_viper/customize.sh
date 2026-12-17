# Copyright (c) 2026 UN1CA contributors
# SPDX-License-Identifier: GPL-3.0-or-later
SKIPUNZIP=1

# Runs after paradigm/PortROM. No root-manager mounts or audio-service restarts.
if [[ "$TARGET_CODENAME" =~ ^(dm1q|dm2q|dm3q)$ && "$TARGET_PLATFORM_SDK_VERSION" == "37" ]]; then
    VIPER_STAGE=$(mktemp -d /tmp/unica-viper-stage.XXXXXX) || return 1
    if declare -F REGISTER_TMP_CLEANUP > /dev/null; then
        REGISTER_TMP_CLEANUP "$VIPER_STAGE"
    fi
    VIPER_RC=0
    if python3 "$MODPATH/prepare.py" "$WORK_DIR" "$VIPER_STAGE"; then
        while IFS=$'\t' read -r VIPER_FILE VIPER_LABEL; do
            VIPER_PARTITION=${VIPER_FILE%%/*}
            VIPER_PATH=${VIPER_FILE#*/}
            VIPER_PARENT=$(dirname "$VIPER_PATH")
            while [[ "$VIPER_PARENT" != "." && ! -d "$WORK_DIR/$VIPER_PARTITION/$VIPER_PARENT" ]]; do
                SET_METADATA "$VIPER_PARTITION" "$VIPER_PARENT" 0 0 755 \
                    "u:object_r:$VIPER_LABEL:s0" || { VIPER_RC=1; break 2; }
                VIPER_PARENT=$(dirname "$VIPER_PARENT")
            done
            ADD_TO_WORK_DIR "$VIPER_STAGE" "$VIPER_PARTITION" "$VIPER_PATH" \
                0 0 644 "u:object_r:$VIPER_LABEL:s0" || { VIPER_RC=1; break; }
        done < "$VIPER_STAGE/install.tsv"
    else
        LOGE "ViPER audio preparation failed"
        VIPER_RC=1
    fi
    if declare -F REGISTER_TMP_CLEANUP > /dev/null; then
        LOG "- ViPER staging at $VIPER_STAGE (removed after mods; UNICA_KEEP_TMP=true keeps it)"
    elif [[ "${UNICA_KEEP_TMP:-false}" == "true" ]]; then
        LOG "- Keeping ViPER staging at $VIPER_STAGE (UNICA_KEEP_TMP=true)"
    else
        rm -rf -- "$VIPER_STAGE"
    fi
    unset VIPER_STAGE VIPER_FILE VIPER_LABEL VIPER_PARTITION VIPER_PATH VIPER_PARENT
    if [[ "$VIPER_RC" != "0" ]]; then
        unset VIPER_RC
        return 1
    fi
    unset VIPER_RC
fi
