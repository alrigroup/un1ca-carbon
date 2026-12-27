# UN1CA Carbon IX (`v1.2` → `v1.3`) — Changelog & Test Checklist

> **Current base:** `S911BXXSAGZL3` (`SM-S911B/OXM`, One UI 9.0 • Android 17 • SDK 37 • Binary A)  
> **Branch:** `carbon-ix-v1.3` (`dev-carbon-ix-v1.3`)  
> **Scope:** consolidated list from git history (`IX-v1.2` → `72c8df27`) + verified `GZL3` build milestones.

---

## 1. Changelog (Release Summary for `IX-v1.3`)

### Base & Stability (includes `v1.2.1` hotfix)
- **Firmware Base:** upgraded from `S911BXXUAGZIF` (`v1.2`/`v1.2.1`) to **`S911BXXSAGZL3`** *(via `GZK4` during development)*.
- **WindowManagerService (`v1.2.1`):** null-pointer guard for Privacy Display (`ce221f4c`).
- **Camera / AudioTask (`v1.2.1`):** concurrent audio capture guard (`ce221f4c`).
- **Adaptive Colour Tone / EAD (NPL `6208867f`):** `0002-Resolve-framework-EAD-arrays-by-name.patch` in `EnvironmentAdaptiveDisplay.apk` (dynamic lookup via `getIdentifier` instead of fixed One UI 8.5 numeric IDs).
- **`security_patch=` grep fix (NPL `615facfd` / `7db354a5`):** fixed across `build_direct_flashable_zip.sh`, `build_full_ota_zip.sh`, `build_incremental_ota_zip.sh`, and `install_utils.sh` so it does not match `security_patch_version`.
- **Cache Partition:** `TARGET_CACHE_PARTITION_SIZE=838860800` (800 MiB) configured in `target_dm1q/config.sh` to support TWRP OTA.

### Kernel, Root & Play Integrity
- **Optional kernel provider:** `s23-ksu-next` (**Linux 5.15.226**) in `carbon_ours/kernel_engine/ksu-next/` (selectable via `CARBON_KERNEL_PROVIDER=s23-ksu-next`). *Default remains `gorhanhee 5.15.220`.*
- **TEE Simulator (`95100e3`):** ported in `core_unica/mods/tee-simulator/` *(disabled by default to avoid colliding with `keybox`)*.

### Galaxy Store & Galaxy AI Search
- **Galaxy Store:** `_BUMP_DECODED_APK_VERSION` (`999999999`) applied to `AODService_v80`, `SamsungSmartSuggestions`, `SamsungIntelliVoiceServices`, and `SamsungAiCore` to prevent update loops caused by signature mismatches.
- **SemanticSearchCore (`com.samsung.android.ssco`):** added `privapp-permissions-com.samsung.android.ssco.xml` so the service loads properly at boot.

### Camera, Video & Gallery
- **HDR10+ & Wide Color Gamut (Issue `#17`):** restored the 3 flags in `floating_feature.xml` (`MMFW`, `LCD`, and `CAMERA_SUPPORT_HDR10_PLUS`).
- **Log Video (`V1.0`):** `SEC_FLOATING_FEATURE_CAMERA_CONFIG_LOG_VIDEO=V1.0`, `SUPPORT_LOG_VIDEO=true`, and `SEC_FLOATING_FEATURE_GALLERY_SUPPORT_LOG_CORRECT_COLOR=TRUE`.
- **Audio Eraser:** new `carbon_ours/camera_hdr_audio_eraser/` module with selective merge and `0 0` ownership.
- **Smooth Lens Zoom (enabled):** `0011-Add-opt-in-eased-lens-zoom-transition.patch` (Rezoss `687cfab5`, credits: AhmdHaris) in `SamsungCamera.apk/` (off by default in camera settings).

### UI, Lockscreen & Settings
- **Samsung Boot Animation:** re-rendered with official **Samsung Sharp Sans** font and smoother pulse cycle (`24 fps`, `1.75s`).
- **Dressroom-Advanced:** ported in `vendors_rezoss/mods_dressroom/` for `GZL3`.
- **Dynamic Island:** ported in `vendors_rezoss/mods_island/` + Carbon Settings controller (`0007`).
- **Troubleshooting Menu + M3 Expressive UI Kit:** ported in Carbon Settings (`0014` + `0020`), with worker `/system/bin/unica-troubleshooting`, `.rc`, and SELinux policy.
- **Shutdown power sound:** `bootsound/services.jar/0001-Honor-power-sound-toggle-on-shutdown.patch` honors the `persist.sys.unica.bootsound` toggle.

### Power & Debloat
- **Maximum Power Saving (SmartManagerCN):** optional essential-app suspension switches (`SmartManagerCN.apk.00/.01` + `services.jar 0004`).
- **Meta Debloat:** strengthened removal of `FBAppManager*`, `FBInstaller*`, and `FBServices*` in `carbon_ours/telemetry_debloat/`.

### Audio (Credits: **@Ronan**)
- **ViPER4Android:** ported in `vendors_rezoss/mods_viper/` + Carbon Settings controller (`0016`).
- **Speaker Profile 26% (`zz_speaker_profile26`, `zzz_legacy_compression`, `zzz_speaker_streams26`):** disabled in favor of `ronan_s25u_audio`.
- **`carbon_ours/ronan_s25u_audio/` (S25U Audio):** enabled for `dm1q` (`GZL3`) with per-file SELinux contexts; `com.android.bt.apex` LHDC remains skipped until re-signed with `OFFICIAL_CARBON_KEYS`.

### Native OTA & Build Engine
- **OTA Client (`carbon_ours/carbon_ota/`):** native Java client + C++ `unica-ota-stage`, `.rc`, SELinux `ota.cil`, and TWRP hooks (`trust.der` generated with `OFFICIAL_CARBON_KEYS`).
- **Carbon Engine C++20:** compiled with `ota-manifest` subcommand (generates `dm1q.json` for `un1ca-carbon.alri.dev/ota/dm1q.json`) and updated `S911BXXSAGZL3` references.
- **Hierarchical `/Carbonfile` model (Make/Kbuild-style):** 9 native modules (`187` declarative steps — **181/181 parity verified** against legacy `Carbonfile.json`) + auto-detection of UN1CA `customize.sh` modules.
- **New `carbon-engine` subcommands:** `plan` (`--dump-recipe`), `doctor`, and fixed `EvaluateCondition` (quoted/unquoted values + `TARGET_CODENAME`).
- **Repository cleanup:** organized `docs/` into `releases/`, `v1.3/`, `reports/`, and `calibration/`; moved `.sha256` checksums to `docs/releases/checksums/`; removed duplicate `carbon_ours/bootanimation_carbon.zip` and unused `vendors_rezoss/mods_qwen/`.

### Intentionally Not Ported
- `0003-Add-Battery-Saving-controls` (overlaps with `carbon_power_engine`).
- `scheduled-power-on` (locked to `dm3q` / `sec_pon_alarm.ko`).
- `native-now-nudge 0015/0016` (APIs absent from local `SamsungSmartSuggestions.apk`).

---

## 2. Test Checklist on `dm1q`

### Boot, Installation & System
- [ ] Clean flash of `UN1CA_Carbon_IX_1.3_dm1q_GZL3.zip` with no bootloop / Rescue Party.
- [x] Dirty flash over previous build preserving data (verified live on `RQCX5043Q1J`).
- [ ] Samsung boot animation with Sharp Sans font and smooth pulse (`24 fps`).
- [ ] Boot/shutdown sound toggle working on **shutdown**.
- [ ] No `WindowManagerService` / Privacy Display crashes.

### Galaxy Store & AI
- [ ] *Personal Data Intelligence* and *Samsung Intelligence Service* not stuck in the Galaxy Store queue.
- [x] `pm list packages | grep ssco` returns `com.samsung.android.ssco`.
- [ ] Finder and Settings search working with AI features.

### Camera, HDR10+ & Gallery
- [x] `Wide Color Gamut: true` / `DISPLAY_P3` and dynamic `hdrSdrRatio` (`2.4`) on YouTube 4K HDR playback (Issue `#17`).
- [x] HDR10+ recording without washed-out image (`HEVC Main 10 / bt2020nc / smpte2084`).
- [ ] `0.6x` / `1x` / `3x` / Selfie lenses with no crash.
- [ ] Pro Video + **Log Video (`V1.0`)** + stable concurrent audio capture.
- [ ] Gallery: **Log Color Correct** and **Audio Eraser** with no crash or SELinux denial.

### UI, Power & Debloat
- [ ] Dressroom-Advanced and Dynamic Island / Now Bar with no `SystemUI`/`AODService` crash.
- [ ] **Troubleshooting** menu opens cleanly inside Carbon Settings.
- [ ] Optional essential-app switches in **Maximum Power Saving** (Device Care).
- [ ] `com.facebook.appmanager` / `com.facebook.system` / `com.facebook.services` absent.

### Audio
- [ ] ViPER4Android opens and applies effects via Carbon Settings.
- [ ] **@Ronan** modules on speaker (90%–100% without distortion), calls, and Bluetooth.
- [ ] *(If LHDC V5 is enabled later)* `LHDCV5` codec negotiation, playback/pause/reconnect, and `com.android.bt.apex` re-signed with `OFFICIAL_CARBON_KEYS`.

### Kernel, Play Integrity & OTA
- [x] Kernel `GoRhanHee 5.15.220` running with SELinux `Enforcing` and `user/release-keys`.
- [ ] Play Integrity: `MEETS_BASIC_INTEGRITY`, `MEETS_DEVICE_INTEGRITY`, and `MEETS_STRONG_INTEGRITY`.
- [x] OTA: `trust.der` verified, `OtaActivity` launches cleanly, `OtaCheckJobService` scheduled (`12h`), manual confirmation only (zero silent updates).

---

## 3. Initial Test Build Record (`GZL3` — 2026-12-25)

- **File:** `/mnt/apps/ALRIGROUP/Releases/UN1CA_Carbon_IX_1.3+_dm1q_GZL3.zip` (symlink in `out/`)
- **Size:** `8.6G`
- **SHA-256:** `3bb7963d0f15785c317af66b1d520df66ec651e2efb3aaecd25304a3169373dd`
- **Mode:** Test (`DEBUG=true`, `ROM_IS_OFFICIAL=false`)
- **Kernel:** `gorhanhee` (`5.15.220`)
- **OTA `trust.der`:** generated at `carbon_ours/carbon_ota/ota/trust.der` (`550 bytes`, `OFFICIAL_CARBON_KEYS`)

### Build fixes and workarounds applied
- **Build tools adjusted:** `aapt2` and `zipalign` (SDK 36.0.0) in `~/.local/bin/`, `apktool` **v3.0.3** (Android 17 `dexVersion` support), `signapk.jar` in `out/tools/bin/`, `mkfs.erofs` **v1.8.4-250126** in `out/tools/bin/` (`--fs-config-file` / `--block-list-file` support), `img2sdat` in `out/tools/bin/`, and symlink `prebuilts/bootable` → `core_unica/prebuilts/bootable`.
- **`GZL3` extraction:** run via `scripts/extract_fw.sh --force` into `out/fw/SM-S911B_OXM` (preserving `fs_config-*`, `file_context-*`, `kernel/`, and `avb/vbmeta_patched.img`).
- **`carbon_ours/ronan_s25u_audio/`:** adapted to accept `dm1q|dm3q` and copy `payload/` via `ADD_TO_WORK_DIR` (skipping LHDC `com.android.bt.apex` due to AOSP test-keys). Legacy `zz_speaker_profile26`, `zzz_legacy_compression`, and `zzz_speaker_streams26` kept disabled.
- **Disk space:** completed ZIPs written to `/mnt/apps/ALRIGROUP/Releases/` (`1.6T` free) to keep `/` clean.
- **Adaptive `ResourceProfile` in `carbon-engine`:** added (`7 jobs`, `-Xmx2560m` on `28` threads / `31 GiB` RAM) to prevent OOM during parallel builds.

### `init` / SELinux bootloop fix (`prophide` vs `carbon_ota`)
- **Symptom:** after the first sideload, the device rebooted back into TWRP on the second Samsung splash screen. `/proc/last_kmsg` reported `Kernel panic - not syncing: Attempted to kill init!` after `/system/bin/secilc` returned `status 254` at `/system/etc/selinux/plat_sepolicy.cil:85989`.
- **Root cause:** in `core_unica/mods/prophide/customize.sh`, 4 `sed` replacements (`s/))/prophide_exec ))/` / `s/))/prophide ))/`) lacked a leading space and concatenated `prophide`/`prophide_exec` onto existing `unica_ota` declarations in `plat_sepolicy.cil`.
- **Fix:** replaced the 4 fragile `sed` substitutions with additive CIL declarations (`(typeattributeset domain (prophide))`, `(typeattributeset exec_type (prophide_exec))`, `(typeattributeset file_type (prophide_exec))`, `(typeattributeset system_file_type (prophide_exec))`).
- **Pre-flash validation:** combined policy compiled directly on-device via `linker64` + `secilc` → **`SECILC_RC=0`** (`0` malformed tokens).

### Full build with all 4 modules enabled (`GZL3` — 2026-12-25)
- **`vendors_rezoss/mods_dressroom` (ENABLED):** ported to `GZL3` by renaming `aod.rl2` → `aod.ql2` and `aod.l49` → `aod.k49` in `generate.py`, `NativeClockRuntime.java`, `OneUi9AodBlur.java`, and `0001-Native-runtime.patch`.
- **`vendors_rezoss/mods_viper` (ENABLED):** `ViPER4Android-RE-v2.1.1.zip` (non-AIDL, SHA-256 `c8f769f9d9f470e47f8278d69615c899d54af3916d10291d853fbd299ee847a2`), `ViPER4Android.apk` (`3.7M`), and `libv4a_re.so` (`639K`).
- **Camera Smooth Zoom `0011` (ENABLED):** renamed `0011-Add-opt-in-eased-lens-zoom-transition.patch.disabled` → `.patch`.
- **`carbon_ours/ronan_s25u_audio` (ENABLED & FIXED):** per-file SELinux contexts (`/system/bin/audioserver` → `0 2000 755 u:object_r:audioserver_exec:s0`, `lib64/*` → `0 0 644 u:object_r:system_lib_file:s0`, `etc/*` → `0 0 644 u:object_r:system_file:s0`).

### Native Java OTA Client (`carbon_ours/carbon_ota/`)
- **Implementation (`carbon_ours/carbon_ota/java/io/mesalabs/unica/ota/`):**
  - `OtaManifestClient.java`: fetches and parses `dm1q.json` (`http://`, `https://`, `file://`), supports test override via **`persist.sys.unica.ota_url`**, hybrid selection (**Delta** when `source_datetime`/`source_version` matches, otherwise newest **Full OTA**), and retains the full `urls[]` mirror list.
  - `OtaDownloader.java`: streams into `.part` with live progress, cancellation, incremental **SHA-256**, `fchmod 0640`, `fsync`, **Google Drive large-file support** (URL normalization, cookies, virus-scan confirmation form parsing, quota/private error detection), and **multi-mirror fallback**.
  - `OtaActivity.java`: redesigned **One UI × Carbon** monochrome UI (`CarbonRingView` 120Hz, overflow menu for local `.zip` / cleanup, optional post-update prompt to remove downloaded ZIP), wired to both **Settings → Software update** and **Carbon Settings → OTA Update**.
  - `OtaCheckJobService.java` + `OtaBootReceiver.java`: periodic check-only notifications every **12 hours**.
- **Native staging daemon:** `carbon_ours/carbon_ota/native/unica-ota-stage.cpp` (NDK r27c, `aarch64`) stages packages on the DE layer (`/data/misc/unica_ota/staged/update.zip`) and writes `/cache/recovery/openrecoveryscript` for modded **Carbon TWRP** ([alrigroup/carbon-twrp](https://github.com/alrigroup/carbon-twrp)).
- **Build & test helpers:** `build_ota_java.sh`, `local_ota_server.py`, `push_secsettings_ksu.sh`, and `test_gdrive_download.py` (5/5 passed).

### Definitive Issue `#17` Fix (HDR10/HDR10+ Playback & Recording — 2026-12-26)
- **HDR10/HDR10+ playback (YouTube 4K 60fps HDR):**
  - *Root cause (`services.jar` → `HdrBrightnessModifier`):* `SEC_FLOATING_FEATURE_MMFW_SUPPORT_PHOTOHDR=TRUE` with `mSDRDimming=0` on `dm1q` required ≥ 90% screen area, keeping 16:9 videos (82.05%) stuck in `NO_HDR` / `hdrSdrRatio 1.0`.
  - *Fix:* set `SEC_FLOATING_FEATURE_MMFW_SUPPORT_PHOTOHDR=FALSE` for `dm1q|dm2q|dm3q` in `vendors_rezoss/mods_rezoss/customize.sh`, `carbon_ours/camera_hdr_audio_eraser/customize.sh`, and `carbon_ours/camera_hdr_audio_eraser/Carbonfile`.
  - *Live verification:* `mSupportPhotoHdr=false`, `mMode=HBM_HDR`, `hdrSdrRatio 2.3999999` (max `2.4`), `Current color mode: DISPLAY_P3 (9)`.
- **Camera HDR10+ recording (preserving Log Video `V1.0`):**
  - *Root cause (`SamsungCamera.apk`):* `SUPPORT_HLG=true` and `hdr10="false"` on the 7 `60FPS` entries in `carbon_ours/target_dm1q/camera/camera-feature.xml` forced the HLG path (`semSetRecordingMode(0)` SDR), producing washed-out `bt709`-tagged 10-bit video.
  - *Fix:* removed `SUPPORT_HLG=true` (keeping `SUPPORT_LOG_VIDEO=true` and `SUPPORT_PREVIEW_LUT=true`) and restored `hdr10="true"` on the 7 `60FPS` entries (matching stock `GZL3`).
  - *Live verification (`ffprobe` on `/sdcard/DCIM/Camera/20261226_150628.mp4`):* `hevc` (`Main 10`, `yuv420p10le`, `60fps`), `color_space=bt2020nc`, `color_transfer=smpte2084`, `color_primaries=bt2020`.
