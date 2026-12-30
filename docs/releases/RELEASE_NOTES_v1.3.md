# 👑 UN1CA Carbon IX (v1.3) — Official Production Release Notes

<div align="center">
  <img alt="UN1CA Carbon Banner" src="https://github.com/alrigroup/un1ca-carbon/releases/download/v1.1/banner.jpeg" width="100%">
</div>

<br>

**Target Device:** Samsung Galaxy S23 Base Universal (`SM-S911B` & `SM-S9110` / `dm1q`)  
**OS Version:** One UI 9.0 Stable (Android 17 • SDK 37)  
**Base Firmware:** `S911BXXSAGZL3` (Official Production Base)  
**Firmware Bootloader Bit:** **FIRMWARE BIT A** (Binary A / SW REV A)  
**Kernel:** GoRhanHee Linux 5.15.220 + KernelSU-Next (build 33452) + SuSFS v2.3.0 + NoMount v2.2.0  
**Recovery:** [Carbon TWRP Modded (`alrigroup/carbon-twrp`)](https://github.com/alrigroup/carbon-twrp) (`dm1q`, OTA DE-layer ready — Archer, TWRP Team & ALRI Development)  
**Official Website:** [https://un1ca-carbon.alri.dev/](https://un1ca-carbon.alri.dev/)  
**Release Tag:** `IX-v1.3`  
**Branch:** `carbon-ix-v1.3`  
**Signature Profile:** `OFFICIAL_CARBON_KEYS` (RSA 4096-bit ALRI GROUP • `user/release-keys`)  
**Security Patch Level:** 2026-12-05  
**Build Timestamp:** `1798325650`  
**Lead Architect:** Alexsander "AlexsAR" ALRI (`alexsanderalri@alrigroup.com`)  

---

## 🛡️ Kernel & Root Management
* **Integrated Kernel:** GoRhanHee Linux 5.15.220 + SuSFS v2.3.0 + NoMount v2.2.0
* **KernelSU-Next CI Channel:** 📲 [https://t.me/ksunext_ci](https://t.me/ksunext_ci)
* **Recommended Manager APK:** 📥 [KernelSU-Next CI Build #15234](https://t.me/ksunext_ci/15234)

---

## 📸 Screenshots & Verification Evidence

| Play Integrity (STRONG) | Duck Detector (Clean) | Native Detector (Clean) |
| :---: | :---: | :---: |
| <img src="https://github.com/alrigroup/un1ca-carbon/releases/download/IX-v1.2/PIF.jpg" width="250"/> | <img src="https://github.com/alrigroup/un1ca-carbon/releases/download/IX-v1.2/duck.jpg" width="250"/> | <img src="https://github.com/alrigroup/un1ca-carbon/releases/download/IX-v1.2/native.jpg" width="250"/> |
| **Passes MEETS_STRONG_INTEGRITY** | **100% Anti-Detection Stealth** | **Native Root & Environment Clean** |

| UN1CA Carbon Settings | Software Information (One UI 9.0) |
| :---: | :---: |
| <img src="https://github.com/alrigroup/un1ca-carbon/releases/download/IX-v1.2/carbonsettings.jpg" width="250"/> | <img src="https://github.com/alrigroup/un1ca-carbon/releases/download/IX-v1.2/info.jpg" width="250"/> |
| **Custom Controls & Performance Tuning** | **Android 17 • One UI 9.0 Stable (GZL3)** |

---

## 🚀 Complete Changelog: What's New in v1.3 (from v1.2.1)

### 1. 🏗️ Base Firmware, SELinux & Official Signing
* **Firmware Base Promotion:** Upgraded target base from `S911BXXUAGZIF` to **`S911BXXSAGZL3`** (One UI 9.0 Stable • Android 17 • SDK 37 • Security Patch **`2026-12-05`**).
* **End-to-End Official Signing:** Clean production build signed with **`OFFICIAL_CARBON_KEYS`** (RSA 4096-bit, `user/release-keys`, zero `test-keys`, zero `.dirty` markers) across APKs, `services.jar`, and the flashable package.
* **SELinux Policy Fix (`prophide`):** Replaced malformed `sed` substitutions in `plat_sepolicy.cil` with additive CIL `(typeattributeset ...)` declarations, verified `Enforcing` with `secilc` (`RC=0`).

### 2. 📷 Camera & HDR10+ Definitive Fix (Issue #17)
* **HDR10+ Playback Fixed:** Disabled conflicting `SEC_FLOATING_FEATURE_MMFW_SUPPORT_PHOTOHDR=FALSE` on `dm1q`, restoring authentic HDR playback on YouTube and streaming apps (`ColorMode::DISPLAY_P3 (9)`, `numHdrLayers(1)`, `highestHdrSdrRatio: 2.4`).
* **HDR10+ 60FPS Recording Fixed:** Removed conflicting `SUPPORT_HLG` flag while preserving **Log Video V1.0** and **Preview LUT**, and restored `hdr10="true"` on the 7 stock `GZL3` `60FPS` camcorder entries (verified `HEVC Main 10 / bt2020nc / smpte2084`).
* **Camera Extras:** Added **Camera Smooth Zoom** (`0011-Add-opt-in-eased-lens-zoom-transition.patch`) and **Audio Eraser** module support.

### 3. 🔄 Native UN1CA Carbon OTA System
* **Real Java + C++ OTA Client:** Built full OTA client in `SecSettings.apk` paired with native staging daemon `unica-ota-stage` (`u:object_r:unica_ota_exec:s0`), wired into both **Settings → Software update** and **Carbon Settings → OTA Update**.
* **One UI × Carbon Redesign:** Clean monochrome UI with 120Hz `CarbonRingView` animation, overflow menu for local `.zip` install / cleanup, and optional post-update prompt to delete the downloaded package.
* **Periodic Checks:** Added `OtaCheckJobService` + `OtaBootReceiver` scheduling check-only notifications every **12 hours**.
* **Google Drive & Multi-Mirror Fallback:** Normalized Google Drive share/open/uc URLs with cookie preservation, large-file virus-scan confirmation form parsing (`uuid`), clear quota/private error messages, and automatic fallback across multiple mirror URLs.
* **Signed Full & Delta Metadata:** Added `base_timestamp="0"` wildcard for Full OTA compatibility and automatic RSA-4096 `unica/ota/update.json` + `update.properties` embedding verified against `trust.der`.
* **Legacy Updater Disabled:** Disabled `choidujour` to prevent conflicts with `carbon_ota`.

### 4. 🔊 Audio & Multimedia
* **Ronan S25 Ultra Audio (`ronan_s25u_audio`):** Integrated tuned audio profile with per-file SELinux contexts (`audioserver_exec`, `system_lib_file`, `system_file`), replacing conflicting legacy 26% speaker modules.
* **ViPER4Android-RE v2.1.1:** Integrated module with dedicated **Carbon Settings** controller (`0016`).
* **Power Sound Toggle:** `services.jar` now honors the power sound toggle on shutdown.

### 5. 🎛️ UI, Settings & Rezoss Ports
* **Dynamic Island:** Ported Rezoss Dynamic Island and settings controller (`0007`) with multilingual strings.
* **Dressroom-Advanced (`GZL3`):** Ported lockscreen/AOD blur & native clock runtime for `GZL3`.
* **Maximum Power Saving:** Ported essential app suspension switches (`SmartManagerCN` + `services.jar` `0004`).
* **M3 Expressive UI Kit & Troubleshooting:** Added M3 UI kit (`0020`) and **Troubleshooting** menu (`0014` + `unica-troubleshooting` compatibility catalog & SELinux policy).
* **Samsung Bootanimation:** Re-rendered with **Samsung Sharp Sans** and smoother **24 fps** pulse.
* **Galaxy AI & Galaxy Store:** Added `SemanticSearchCore` (`com.samsung.android.ssco`) privapp permissions and bumped AI APK versions (`999999999`) to prevent stuck Galaxy Store updates.
* **Accessibility:** Verified `TalkBack.apk` and `TalkbackSE.apk` included.

### 6. 🛠️ Custom Recovery & Build Infrastructure
* **Embedded Carbon TWRP Modded ([alrigroup/carbon-twrp](https://github.com/alrigroup/carbon-twrp)):** Integrated our own modded `dm1q` recovery image with custom modifications (`SHA-256: fc9e8fbc872210caec22d439bbfbc650c382f2fb911a2cc310d028e5608454da`).
* **Carbon Engine C++20:** Declarative `Carbonfile` pipeline, ephemeral `out/.carbon_security/` signing view, forensic build manifests, and direct-to-storage ZIP output.

---

## ⚠️ Known Issues (Minor)
* **Stock `GZL3` `CompactionStatsManager` Race Condition:** A rare upstream `GZL3` `NullPointerException` can occur in `CachedAppOptimizer.compactApp()` during early boot if `FreezeHandler` runs before `mCompactStatsManager` finishes initializing. The system recovers automatically and normal runtime is unaffected. Tracked for a surgical fix in `v1.3.1`.
* **OTA Recovery `vendor_teardown`:** In the embedded `Carbon TWRP`, `vendor_teardown` can leave `decrypt-servicemanager` / `/decrypt` mounts active during scripted dynamic partition updates. Manual flash or unmounting `/decrypt` works cleanly; fix queued for the next recovery update.

---

## 🙏 Credits & Acknowledgements
* **HDR Libraries Patching:** **@Io2349io**
* **Audio Modifications & Enhancements:** **Ronan** (`ronan_s25u_audio`)
* **Custom Recovery (Carbon TWRP):** **Archer, TWRP Team & ALRI Development** — [alrigroup/carbon-twrp](https://github.com/alrigroup/carbon-twrp)
* **Kernel:** **GoRhanHee** (Linux 5.15.220 + KernelSU-Next + SuSFS + NoMount)
* **Framework & Feature Ports:** **Rezoss**
* **UN1CA Base:** **salvo_giangri**

---

## 📲 Installation Instructions

* **Coming from v1.1 / v1.2 / v1.2.1:** Flash `UN1CA_Carbon_IX_1.3_dm1q_GZL3.zip` via TWRP or `adb sideload` (Wipe Cache/Dalvik recommended; dirty flash supported).
* **Clean Installation (Scenario A / Bit A Base):** Boot into TWRP > Wipe > Format Data (`yes`) > Flash ZIP > Reboot System.
* **For detailed Odin Bit A upgrade instructions, refer to:** **[docs/INSTALLATION.md](INSTALLATION.md)**.

---

## 📥 Official Download Links & Cryptographic Checksums

| Artifact / File | Description | Official Download Link |
| :--- | :--- | :--- |
| **`UN1CA_Carbon_IX_1.3_dm1q_GZL3.zip`** | Full Signed Flashable Package (8.3 GB) | 🔗 **[Direct Google Drive ZIP](https://drive.google.com/file/d/1zMP0v5usSVnNqSCt1xUQe8hZcx3jhZ8a/view?usp=drive_link)** |
| **`UN1CA_Carbon_IX_1.3_dm1q_GZL3.zip.sha256`** | Official Cryptographic Checksum Record | 🔐 **[Download Checksum](https://drive.google.com/file/d/1E-GeLHHSVepsMTbrbwNiSxVwbtuw8nSK/view?usp=drive_link)** |
| **`build_manifest.json`** | Enterprise v2 Cryptographic Manifest (SLSA/SBOM) | 📄 **[Download Manifest](https://drive.google.com/file/d/1LpxYHUQ7SMAQxA3FWiiPTpl-4A33yVqK/view?usp=drive_link)** |
| **`build_forensic_audit.log`** | Human-Readable Forensic Audit Report | 📋 **[Download Audit Log](https://drive.google.com/file/d/1pZxGtbsmou8uYBzA8SMuXOPhwi2eja9z/view?usp=drive_link)** |
| **`build_engine.log`** | Carbon Engine C++20 Full Execution Log | 📜 **[Download Build Log](https://drive.google.com/file/d/10VVALtqjtBtj-MgFs4IZz5FS4qBFCINB/view?usp=drive_link)** |
| **Complete Google Drive Folder** | All artifacts, logs, and checksums in one directory | 📂 **[Access Google Drive Folder](https://drive.google.com/drive/folders/1JfrnLCyikeH_eIIPW_vBN_mlB9qgh7MI?usp=drive_link)** |

* **Package Checksum SHA-256:** `0fcb4b425d513871b611273ff916d8685107f3013617c06e766c314c73fdca8d`
* **Composite Build Fingerprint:** `07853efc4f8140c2ebb31a98e2ab41fa0934c7dd7385a05aa59a9e724c16dca7`
* **Official Google Drive Release Directory:**  
  👉 **[https://drive.google.com/drive/folders/1JfrnLCyikeH_eIIPW_vBN_mlB9qgh7MI?usp=drive_link](https://drive.google.com/drive/folders/1JfrnLCyikeH_eIIPW_vBN_mlB9qgh7MI?usp=drive_link)**
