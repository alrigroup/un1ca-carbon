# UN1CA Carbon IX v1.3 — Build & Handoff Guide (Build PC with Keys)

This guide summarizes everything applied on branch `dev-carbon-ix-v1.3` and the exact steps to **extract the `S911BXXSAGZL3` base, calibrate Ronan's audio module, generate OTA keys, build, sign, and validate on `dm1q`**.

---

## 1. Build PC Prerequisites
- Standard UN1CA tools (`apktool`, `aapt2`, `adb`, `erofs`/`mkfs.erofs`, `lpmake`, `avbtool`, `samloader`/FUS, `python3`, `cmake`, `gcc`/`g++`, `llvm-objdump` or `objdump`).
- Official signing keys in `carbon_ours/security_keys/` (`OFFICIAL_CARBON_KEYS`, `aosp_platform.x509.pem`, etc.).
- *(Optional for Dressroom-Advanced Depth Engine)*: Android NDK `28.2.13676358`, SDK `37`, QAIRT `2.52.0.261104`, and model `da2s_518_a16w8_sm8550.dlc`. If absent, `mods_dressroom/integrate.sh` logs a warning and continues the build normally.
- **Quick pre-build check:**
  ```bash
  ./carbon_engine/build/carbon-engine doctor   # tools, disk space, firmware, trust.der and key profile
  ./carbon_engine/build/carbon-engine plan     # /Carbonfile tree (native modules + customize.sh compat)
  ```

---

## 2. Base Firmware & Keys Preparation before Building

### 2.1. Extract the `S911BXXSAGZL3` base (`SM-S911B/OXM`)
```bash
source core_unica/buildenv.sh dm1q
./scripts/download_fw.sh
./scripts/extract_fw.sh
```
*(Confirm that the extracted firmware matches `S911BXXSAGZL3` / SW REV A.)*

### 2.2. Generate OTA `trust.der` from `OFFICIAL_CARBON_KEYS`
```bash
python3 carbon_ours/carbon_ota/ota/ota_metadata.py key
```
This generates `carbon_ours/carbon_ota/ota/trust.der` using ALRI GROUP's official key. Without this file, `carbon_ota/customize.sh` skips `0004-Add-OTA-Updater.patch` to avoid embedding a placeholder key.

### 2.3. Calibrate **Ronan**'s audio modules (`dm1q` / `S911BXXSAGZL3`)
> **Release credits:** Ronan (`zz_speaker_profile26`, `zzz_legacy_compression`, `zzz_speaker_streams26`).

These 3 modules are intentionally gated until calibrated against **stock `dm1q` (`S911BXXSAGZL3`)** files:
```bash
# Link unica/mods/ (or run ./make_carbon.sh once the files are ready)
python3 carbon_ours/zz_speaker_profile26/calibrate_dm1q_gzk4.py \
  --fw-dir "$FW_DIR/SM-S911B_OXM"
```
- The calibrator extracts stock `SoundBoosterParam.txt`, `lib_SoundBooster_ver1100.so` (32/64-bit), `libcorefx.so`, and `stage_policy.conf` from `GZL3`, locates `SoundBooster_Legacy::SetPar` and the `mode1` selector in `libcorefx.so` inside `calibration_report.json`, and generates the final `payload/` + `changes.json`.
- *(To skip Ronan's legacy mod during a quick test, create a `disable` file inside `zz_speaker_profile26`, `zzz_legacy_compression`, and `zzz_speaker_streams26`.)*
- **New `carbon_ours/ronan_s25u_audio/` kit (2026-12-25, credits: @Ronan):** extracted with `payload/` (40 files), `lhdc/payload/` (`com.android.bt.apex`), `lhdc/source/` (`lhdc.patch` + Python scripts), `tools/`, and `reference/` (verified checksums). Linked in `make_carbon.sh` and active for `dm1q` (`GZL3`); the prebuilt LHDC `com.android.bt.apex` remains skipped until re-signed with `OFFICIAL_CARBON_KEYS` (the prebuilt uses AOSP test-keys).

---

## 3. Kernel & PIF/TEE Selection (Optional Env Var)
- **Default kernel:** `CARBON_KERNEL_PROVIDER=gorhanhee` (`5.15.220` in `carbon_ours/kernel_gorhanhee/`).
- **Optional `s23-ksu-next` kernel (`5.15.226`, WoWLAN/MHI PCIe/F2FS fixes):**
  ```bash
  CARBON_KERNEL_PROVIDER=s23-ksu-next CARBON_KERNEL_OFFLINE=true ./make_carbon.sh
  ```
  *(Note: `5.15.227` is also available in `Rezoss-Reza/s23-ksu-next` release `experimental_build-47501624119` from 2026-12-05 if you want to update the archive in `carbon_ours/kernel_engine/ksu-next/` with `CARBON_KERNEL_OFFLINE=false`.)*
- **TEE Simulator (`95100e3`):** ported in `core_unica/mods/tee-simulator/` with `disable` enabled by default to avoid colliding with `core_unica/mods/keybox/`. To enable it, add `core_unica/mods/keybox/disable` and remove `core_unica/mods/tee-simulator/disable`.

---

## 4. Building the ROM & OTA Manifest
```bash
# Default build (UN1CA Carbon orchestrator)
./make_carbon_engine.sh build dm1q

# Generate OTA JSON manifest after producing the signed ZIP
# (.zip hosted on Google Drive; dm1q.json + .sha256 + manifest on GitHub and un1ca-carbon.alri.dev)
./carbon_engine/build/carbon-engine ota-manifest \
  -t dm1q \
  -z out/UN1CA_Carbon_IX_1.3_dm1q_GZL3.zip \
  -o out/dm1q.json \
  --url "<GOOGLE_DRIVE_ZIP_URL>" \
  --manifest-url "https://un1ca-carbon.alri.dev/ota/dm1q.json" \
  --rom-version "IX-v1.3"
```

### Notes on Rezoss Ports (`SecSettings`, `bootsound`, Maximum Power Saving & Troubleshooting)
- **Ported in `carbon_ours/branding_settings/` and `vendors_rezoss/mods_rezoss/`:**
  - **Dynamic Island (`0007`)** and **ViPER4Android (`0016`)** controllers in UI Settings (`unica_ui_settings.xml`, conditional on `mods/island` and `mods/viper`).
  - **Troubleshooting Menu (`0014`) + M3 Expressive UI kit (`0020`)** integrated in **Carbon Settings** (`unica_top_settings.xml`), with worker `/system/bin/unica-troubleshooting`, `unica_troubleshooting.rc`, SELinux policy (`install-policy.py`), `compile-catalog.py` (61 entries / 115 root rules), and `registry.py` (63 HMA/PIF targets) adapted to the UN1CA Carbon tree. *(Note: `PrivateLM` is optional; Troubleshooting works normally and simply notifies the user if they tap "Ask Ai" without `com.orailnoor.privatelm` installed.)*
  - **Maximum Power Saving (`SmartManagerCN.apk.00/.01` + `0001-Add-optional-Maximum-essential-app-switches.patch` + `services.jar/0004-Allow-selected-Maximum-essential-app-suspension.patch`):** optional essential-app suspension switches in Device Care / Smart Manager CN.
  - Shutdown power-sound toggle (`bootsound/services.jar/0001-Honor-power-sound-toggle-on-shutdown.patch`).
- **Intentionally not ported due to factual incompatibility or overlap:** `0003-Add-Battery-Saving-controls` (overlaps with `carbon_power_engine`), `scheduled-power-on` (locked to `dm3q` / `sec_pon_alarm.ko` and dependent on external M3 + SDK/NDK), and `native-now-nudge 0015/0016` (references `OdiGatewayClient`/`detectOverOdi` absent from the local `SamsungSmartSuggestions.apk`; `0024` and `0027` are kept).

---

## 5. Mandatory Pre-Release Test Checklist on `dm1q`
- [ ] **Boot & Flash:** clean install + *dirty flash* over `v1.2.1` with no bootloop / Rescue Party.
- [ ] **Samsung Boot Animation:** confirm `Samsung Sharp Sans` font and smoother pulse (`24 fps`, `1.75s` cycle).
- [ ] **Galaxy Store & AI Search:** confirm *Personal Data Intelligence* and *Samsung Intelligence Service* no longer get stuck updating, `com.samsung.android.ssco` (`SemanticSearchCore`) is loaded in `pm list packages` with `INTERACT_ACROSS_USERS*` permissions granted, and Finder/Settings search works.
- [ ] **HDR10+ & Wide Color Gamut (Issue `#17`):** `Wide Color Gamut: true`, dynamic `hdrSdrRatio` during HDR10/HDR10+ playback, and HDR10+ recording without washed-out colors.
- [ ] **Camera, Log Video & Audio Eraser:** Wide/UW/Tele/Selfie/Pro Video/Log Video (`V1.0`) and Audio Eraser / Log Color Correct in Gallery with no crash or SELinux denial.
- [ ] **Lockscreen & UI:** Dressroom-Advanced + Dynamic Island / Now Bar with no `SystemUI`/`AODService` crash.
- [ ] **Audio:** ViPER4Android + Ronan's modules on speaker (including 90%–100% without distortion), calls, and Bluetooth.
- [ ] **Battery / Debloat / Kernel / PIF:** confirm absence of `com.facebook.appmanager` / Meta services, Wi-Fi/5G stability, and `MEETS_STRONG_INTEGRITY`.

---

## 6. Security & Transparency Policy for Publishing Releases
1. **Separated & offline keys:** sign OTA packages with offline keys (`OFFICIAL_CARBON_KEYS`, separate from Git tag GPG keys); the `10.7.7.0` server (`un1ca-carbon.alri.dev`) **never** stores private keys and only serves `dm1q.json` and signed archives. Enforce anti-rollback by `timestamp`.
2. **Release auditability:** publish from a signed tag (`IX-v1.3`), attaching `build_manifest.json` + diff of modified/added files across versions (APKs, `.so`, `init.rc`, `privapp-permissions`, SELinux) and prebuilt `SHA-256` checksums.
3. **Anti-targeted-attack verification:** publish the official `SHA-256` simultaneously on `un1ca-carbon.alri.dev/ota/dm1q.json`, `/releases`, GitHub Releases, and **Sigstore / Rekor** (immutable public log).
4. **Zero silent updates:** the updater only notifies and requires explicit user confirmation while displaying the changelog and `SHA-256`.
