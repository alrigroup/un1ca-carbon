# UN1CA Carbon OTA (`dm1q`)

Native signed OTA staging, SELinux policy, and recovery hook module for Samsung Galaxy S23 (`dm1q`), adapted from upstream `unica/mods/settings` (`unica-ota-stage`, `unica_ota.rc`, `ota.cil`) and `target/dm3q/installer` (`hooks.sh`, `cancel`, `update-binary-wrapper.sh`).

## Endpoint & Device Configuration

- **Manifest URL**: `https://un1ca-carbon.alri.dev/ota/dm1q.json`
- **Target codename**: `dm1q`
- **Verified cache partition size** (`carbon_ours/target_dm1q/config.sh`):
  - `TARGET_CACHE_PARTITION_SIZE=838860800` (800 MiB, verified via `adb shell blockdev --getsize64 /dev/block/by-name/cache` -> `/dev/block/sda33`).

## Provisioning `ota/trust.der` with `OFFICIAL_CARBON_KEYS`

`ota/trust.der` is **not** committed with upstream Rezoss keys. Before building an official OTA-enabled ROM on the build PC:

1. Ensure your `OFFICIAL_CARBON_KEYS` private signing key is present (for example at `carbon_ours/security_keys/keys/unica_ota.pem` or `carbon_ours/security_keys/keys/platform.pk8`, or specify `UNICA_OTA_SIGNING_KEY=/path/to/key.pem`).
2. Generate `ota/trust.der` (X.509 SubjectPublicKeyInfo DER):
   ```bash
   python3 carbon_ours/carbon_ota/ota/ota_metadata.py key
   ```
   Or directly with OpenSSL from `OFFICIAL_CARBON_KEYS`:
   ```bash
   openssl pkey -in carbon_ours/security_keys/keys/platform.pk8 -inform DER \
       -pubout -outform DER -out carbon_ours/carbon_ota/ota/trust.der
   ```
3. When `ota/trust.der` exists, `customize.sh` automatically injects its Base64 DER public key into `OtaTrust.smali` and `OtaPackage.smali` (replacing `CONFIG_CARBON_OTA_TRUST_KEY_BASE64`).
4. To generate a release OTA manifest JSON locally via Carbon Engine:
   ```bash
   ./carbon_engine/build/carbon-engine ota-manifest --zip out/UN1CA_Carbon_*.zip -t dm1q \
       --url https://un1ca-carbon.alri.dev/ota/<filename>.zip -o out/dm1q.json
   ```

## Recovery Integration

`installer/` contains the `dm1q`-adapted `update-binary-wrapper.sh` and `root/unica/ota/{hooks.sh,cancel}` for recovery preflight (`base_timestamp` / `target_timestamp` verification and Volume-Down cancel prompt).
