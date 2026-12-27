#!/usr/bin/env bash
#
# Copyright (c) 2026 ALRIGROUP and its affiliates.
# Engineered and maintained by ALRI Development.
#
# Applied by scripts/internal/apply_modules.sh during make_rom.
SKIPUNZIP=1

if [ "$TARGET_CODENAME" != "dm1q" ]; then
    LOG "- Skipping UN1CA Carbon OTA (target is not dm1q: ${TARGET_CODENAME:-unknown})"
    return 0 2>/dev/null || exit 0
fi

LOG_STEP_IN "- Installing UN1CA Carbon OTA staging & SELinux policy for dm1q"

# 1. Install native OTA staging daemon & init service
ADD_TO_WORK_DIR "$MODPATH" "system" "system/bin/unica-ota-stage" 0 0 755 "u:object_r:unica_ota_exec:s0"
ADD_TO_WORK_DIR "$MODPATH" "system" "system/etc/init/unica_ota.rc" 0 0 644 "u:object_r:system_file:s0"

# 2. Install SELinux policy rules for unica_ota domain & /data/misc/unica_ota
python3 "$MODPATH/ota/install-policy.py" "$WORK_DIR" || {
    ABORT "Failed to install Carbon OTA SELinux policy" || return 1
}

# 3. Signed OTA UI & trust key provisioning (requires ota/trust.der generated on build PC)
TRUST_DER="$MODPATH/ota/trust.der"
if [ -f "$TRUST_DER" ]; then
    TRUST_B64="$(base64 -w0 "$TRUST_DER")"
    [ -n "$TRUST_B64" ] || {
        ABORT "Empty Carbon OTA trust key at $TRUST_DER" || return 1
    }

    DECODE_APK "system" "system/priv-app/SecSettings/SecSettings.apk" || return 1
    SEC_DECODE="$APKTOOL_DIR/system/priv-app/SecSettings/SecSettings.apk"

    cp -f "$MODPATH/SecSettings.apk/res/values/unica_ota.xml" "$SEC_DECODE/res/values/unica_ota.xml"

    APPLY_PATCH "system" "system/priv-app/SecSettings/SecSettings.apk" \
        "$MODPATH/ota_smali/system/priv-app/SecSettings/SecSettings.apk/0004-Add-OTA-Updater.patch"

    # Replace stub browser-only OtaActivity with the real Java Carbon OTA client
    OTA_SMALI_DIR="$MODPATH/smali_out/io/mesalabs/unica/ota"
    if [ ! -f "$OTA_SMALI_DIR/OtaActivity.smali" ] && [ -x "$MODPATH/build_ota_java.sh" ]; then
        "$MODPATH/build_ota_java.sh" || {
            ABORT "Failed to compile Carbon OTA Java client" || return 1
        }
    fi
    if [ -f "$OTA_SMALI_DIR/OtaActivity.smali" ]; then
        rm -f "$SEC_DECODE/smali_classes4/io/mesalabs/unica/ota/OtaActivity"*.smali
        cp -f "$OTA_SMALI_DIR/"*.smali "$SEC_DECODE/smali_classes4/io/mesalabs/unica/ota/"
    fi

    for smali_file in \
        "$SEC_DECODE/smali_classes4/io/mesalabs/unica/ota/OtaTrust.smali" \
        "$SEC_DECODE/smali_classes4/io/mesalabs/unica/ota/OtaPackage.smali"; do
        if [ -f "$smali_file" ] && grep -q "CONFIG_CARBON_OTA_TRUST_KEY_BASE64" "$smali_file"; then
            sed -i "s|CONFIG_CARBON_OTA_TRUST_KEY_BASE64|$TRUST_B64|g" "$smali_file"
        fi
    done

    if [ -f "$SEC_DECODE/AndroidManifest.xml" ] && ! grep -q "io.mesalabs.unica.ota.OtaCheckJobService" "$SEC_DECODE/AndroidManifest.xml"; then
        python3 - "$SEC_DECODE/AndroidManifest.xml" "$MODPATH/SecSettings.apk/AndroidManifest.ota.xml" <<'PY' || return 1
from pathlib import Path
import re
import sys

manifest = Path(sys.argv[1])
entry = Path(sys.argv[2]).read_text().rstrip()
text = manifest.read_text()
# Remove legacy single-line OtaActivity entry if present before inserting full OTA block
text = re.sub(r'^[ \t]*<activity[^>]*io\.mesalabs\.unica\.ota\.OtaActivity[^>]*/>\r?\n?', '', text, flags=re.MULTILINE)
anchor = "    </application>"
if anchor not in text:
    raise SystemExit("Unexpected SecSettings AndroidManifest.xml structure")
manifest.write_text(text.replace(anchor, entry + "\n" + anchor, 1))
PY
    fi

    # Redirect native Samsung Settings -> "Software update" directly to UN1CA Carbon OTA
    if [ -f "$SEC_DECODE/res/xml/sec_top_level_settings.xml" ]; then
        python3 - "$SEC_DECODE/res/xml/sec_top_level_settings.xml" <<'PY' || return 1
from pathlib import Path
import sys

p = Path(sys.argv[1])
text = p.read_text()
old = 'android:targetPackage="com.wssyncmldm" android:targetClass="com.idm.fotaagent.enabler.ui.userinit.UserInitEntryActivity"'
new = 'android:targetPackage="com.android.settings" android:targetClass="io.mesalabs.unica.ota.OtaActivity"'
if old in text:
    p.write_text(text.replace(old, new, 1))
elif new not in text:
    raise SystemExit("Unexpected sec_top_level_settings.xml Software Update intent")
PY
    fi
    LOG "  ✔ Provisioned Carbon OTA trust key and SecSettings OTA updater (https://un1ca-carbon.alri.dev/ota/dm1q.json)"
else
    LOGW "Carbon OTA trust.der not found at $TRUST_DER; skipping SecSettings OtaTrust injection."
    LOGW "Generate ota/trust.der on the build PC using OFFICIAL_CARBON_KEYS (see carbon_ours/carbon_ota/README.md)."
fi

LOG_STEP_OUT
