# 👑 UN1CA Carbon IX (v1.3) — Active Development Release Notes

<div align="center">
  <img alt="UN1CA Carbon Banner" src="https://github.com/alrigroup/un1ca-carbon/releases/download/v1.1/banner.jpeg" width="100%">
</div>

<br>

**Target Device:** Samsung Galaxy S23 Base Universal (`SM-S911B` & `SM-S9110` / `dm1q`)  
**OS Version:** One UI 9.0 Stable (Android 17 • SDK 37)  
**Base Firmware:** `S911BXXSAGZK4` (Official Production Base)  
**Firmware Bootloader Bit:** **FIRMWARE BIT A** (Binary A / SW REV A)  
**Kernel:** GoRhanHee Linux 5.15.220 + KernelSU-Next (build 33452) + SuSFS v2.3.0 + NoMount v2.2.0  
**Recovery:** Official TWRP 3.7.1_12-0 (`dm1q`) integrated  
**Release Tag:** `IX-v1.3` (In Development)  
**Branch:** `dev-carbon-ix-v1.3`  
**Signature Profile:** `OFFICIAL_CARBON_KEYS` (RSA 4096-bit ALRI GROUP)  
**Security Patch Level:** 2026-10-05  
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
| **Custom Controls & Performance Tuning** | **Android 17 • One UI 9.0 Stable (GZK4)** |

---

## 🚀 Complete Changelog: What's New in v1.3 (Active Development)

### 1. 🎛️ System, Features & Optimizations
* **Firmware Base Update:** Upgraded target base from `S911BXXUAGZIF` to **`S911BXXSAGZK4`** (One UI 9.0 Stable • Binary A).
* *(Work in progress — Tracking enhancements and community feedback for milestone v1.3)*

---

## 📲 Installation Instructions

* **Coming from v1.1 / v1.2:** Flash `UN1CA_Carbon_IX_1.3_dm1q_GZK4.zip` via TWRP or `adb sideload` (Wipe Cache/Dalvik recommended; dirty flash supported).
* **Clean Installation (Scenario A / Bit A Base):** Boot into TWRP > Wipe > Format Data (`yes`) > Flash ZIP > Reboot System.
* **For detailed Odin Bit A upgrade instructions, refer to:** **[docs/INSTALLATION.md](INSTALLATION.md)**.

---

## 📥 Official Download Links & Cryptographic Checksums

| Artifact / File | Description | Official Download Link |
| :--- | :--- | :--- |
| **`UN1CA_Carbon_IX_1.3_dm1q_GZK4.zip`** | Full Signed Flashable Package | ⏳ *In Development / Cooking...* |
| **`UN1CA_Carbon_IX_1.3_dm1q_GZK4.zip.sha256`** | Official Cryptographic Checksum Record | ⏳ *Pending Build* |
| **`build_manifest.json`** | Enterprise v2 Cryptographic Manifest (SLSA/SBOM) | ⏳ *Pending Build* |
| **`build_forensic_audit.log`** | Human-Readable Forensic Audit Report | ⏳ *Pending Build* |
| **`build_engine.log`** | Carbon Engine C++20 Full Execution Log | ⏳ *Pending Build* |
| **Official Release Folder** | Google Drive release directory | 📂 **[Access Google Drive Folder](https://drive.google.com/drive/folders/1tIanbf9x7SMK8xiY1DWQx99YI6BtCpRW?usp=sharing)** |
