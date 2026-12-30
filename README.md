# 👑 UN1CA Carbon

<div align="center">

<img alt="UN1CA Carbon Banner" src="https://github.com/alrigroup/un1ca-carbon/releases/download/v1.1/banner.jpeg" width="100%"><br><br>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/logo_white.png">
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/logo_dark.png">
  <img alt="UN1CA Carbon" src="docs/assets/logo_white.png" width="480">
</picture>

<br><br>

**Next-Generation One UI 9 Custom ROM for Samsung Galaxy S23 Series**  
*Development Branch: **IX v1.4 (In Development)** (`dev-carbon-ix-v1.4`) • Latest Stable: **IX v1.3***
*Engineered, Ported & Stabilized for Galaxy S23 Base (`SM-S911B` / `SM-S9110` / `dm1q`)*  
*Official Base Firmware: `S911BXXSAGZL3` (SW REV: A • Binary A)*  
*Cryptographic Signature: `OFFICIAL_CARBON_KEYS` (RSA 4096-bit ALRI GROUP)*

<br>

[![Android](https://img.shields.io/badge/Android-17-green.svg)](https://developer.android.com)
[![OneUI](https://img.shields.io/badge/OneUI-9.0--Stable-blue.svg)](https://www.samsung.com)
[![Device](https://img.shields.io/badge/Target-Galaxy%20S23%20(dm1q)-orange.svg)](https://github.com/alrigroup/un1ca-carbon)
[![Kernel](https://img.shields.io/badge/Kernel-GoRhanHee%205.15.220-red.svg)](https://github.com/alrigroup/un1ca-carbon)
[![Root](https://img.shields.io/badge/Root-KernelSU--Next-blueviolet.svg)](https://github.com/alrigroup/un1ca-carbon)
[![Website](https://img.shields.io/badge/Website-un1ca--carbon.alri.dev-black.svg)](https://un1ca-carbon.alri.dev/)
[![Docs](https://img.shields.io/badge/Docs-OpenDocs-09090B.svg)](https://opendocs.alrigroup.com/#/docs/alri-development/un1ca-carbon)
[![Recovery](https://img.shields.io/badge/Recovery-Carbon%20TWRP-orange.svg)](https://github.com/alrigroup/carbon-twrp)
[![License](https://img.shields.io/badge/License-ARGLP-brightgreen.svg)](LICENSE)

</div>

---

> **Company:** ALRI Group | **Division:** ALRI Development | **Team:** Core Infrastructure | **Lead:** @alexsanderalri | **License:** ARGLP

## 📖 Overview

**UN1CA Carbon** is a customized and stabilized distribution of **Samsung One UI 9.0 Stable (Android 17 / SDK 37)** designed specifically to bring Samsung's latest software generation to the **Galaxy S23 Base (`SM-S911B` / `SM-S9110` / `dm1q`)**.

Built from official Samsung firmware, UN1CA Carbon combines enterprise security (private RSA-4096 keys), kernel-level stealth (KernelSU-Next + SUSFS), native offline contextual intelligence (Now Nudge in 10 global languages), and deep hardware optimizations into a single seamless daily-driver package.

---

## 🌟 Key Highlights (v1.3 Release)

* 📱 **Native S23 Flat Display Calibration:** 120Hz adaptive refresh rate with zero flickering and fine-tuned 0.85x animation physics.
* 🎬 **HDR10+ Playback & 60FPS Recording Fixed (Issue #17):** True `DISPLAY_P3` / `HBM_HDR` playback (`hdrSdrRatio 2.4`) and real `HEVC Main 10 / BT.2020 / SMPTE2084` 60fps HDR10+ video while keeping **Log Video V1.0**.
* 🔄 **Native UN1CA Carbon OTA Updater:** Redesigned One UI × Carbon updater wired to Settings, with 12h periodic notifications, Google Drive large-file support, multi-mirror fallback, and RSA-4096 signed packages.
* 🔊 **S25 Ultra Audio by Ronan & ViPER4Android-RE v2.1.1:** Dedicated audio profile with per-file SELinux contexts and Carbon Settings controller.
* 🏝️ **Dynamic Island, Dressroom-Advanced (`GZL3`), Maximum Power Saving & Troubleshooting:** Full Rezoss & Carbon extras suite integrated into Carbon Settings with M3 Expressive UI Kit.
* 🔒 **Authentic FBE v2 Encryption:** Genuine Samsung Hardware File-Based Encryption preserved on UFS 4.0 storage without unstable DFE hacks.
* ⚡ **GoRhanHee Kernel (Linux 5.15.220) + Custom Carbon TWRP Modded:** Integrated kernel (KernelSU-Next build 33452, SuSFS v2.3.0, NoMount v2.2.0) and our own modded `dm1q` recovery ([alrigroup/carbon-twrp](https://github.com/alrigroup/carbon-twrp) — **Archer, TWRP Team & ALRI Development**).
* 🛡️ **Play Integrity Strong:** Passes `MEETS_BASIC_INTEGRITY`, `MEETS_DEVICE_INTEGRITY`, and `MEETS_STRONG_INTEGRITY` (0 detections on Native Detector & Duck Detector).
* 🔐 **Enterprise Private Signing:** Fully signed with ALRI GROUP's dedicated RSA 4096-bit keyset (`OFFICIAL_CARBON_KEYS`, `user/release-keys`).
* 🎨 **Authentic Samsung Sharp Sans Boot Animation:** Re-rendered smoother 24fps pulse alongside UN1CA Carbon and AOSP styles.

---

## 📥 Downloads & Release Package

### Current Stable Release: UN1CA Carbon IX v1.3 (`dm1q` Universal)

| Parameter | Specification |
| :--- | :--- |
| **Target Device** | Samsung Galaxy S23 Base (`SM-S911B` & `SM-S9110` / `dm1q`) |
| **OS Version** | One UI 9.0 Stable (Android 17 • SDK 37) |
| **Security Patch** | `2026-12-05` |
| **Required Firmware** | **FIRMWARE BIT A** (`SW REV: A` / Binary A) |
| **Base Firmware** | `S911BXXSAGZL3` (Official Samsung Production Base) |
| **Package Filename** | `UN1CA_Carbon_IX_1.3_dm1q_GZL3.zip` (8.3 GB) |
| **Package SHA-256** | `0fcb4b425d513871b611273ff916d8685107f3013617c06e766c314c73fdca8d` |
| **Direct ZIP Link** | 🔗 **[Download v1.3 ZIP (Google Drive)](https://drive.google.com/file/d/1zMP0v5usSVnNqSCt1xUQe8hZcx3jhZ8a/view?usp=drive_link)** |
| **Release Branch / Tag** | `carbon-ix-v1.3` / `IX-v1.3` |
| **Official Release Folder**| 📂 **[Browse Official Google Drive Folder](https://drive.google.com/drive/folders/1JfrnLCyikeH_eIIPW_vBN_mlB9qgh7MI?usp=drive_link)** |
| **Official Website** | 🌐 **[https://un1ca-carbon.alri.dev/](https://un1ca-carbon.alri.dev/)** |
| **Official Documentation** | 📚 **[OpenDocs — UN1CA Carbon](https://opendocs.alrigroup.com/#/docs/alri-development/un1ca-carbon)** |
| **Custom Recovery** | 🛠️ **[Carbon TWRP Modded (`alrigroup/carbon-twrp`)](https://github.com/alrigroup/carbon-twrp)** |
| **Development Notes (Draft)** | 📋 **[UN1CA Carbon IX v1.4 Notes (In Development)](docs/releases/RELEASE_NOTES_v1.4.md)** |
| **Current Release Notes** | 📋 **[UN1CA Carbon IX v1.3 Official Notes](docs/releases/RELEASE_NOTES_v1.3.md)** |
| **Previous Stable Release** | 📋 **[UN1CA Carbon IX v1.2.1 Hotfix Notes](docs/releases/RELEASE_NOTES_v1.2.1.md)** |
| **Older Release** | 📋 **[UN1CA Carbon IX v1.2 Notes](docs/releases/RELEASE_NOTES_v1.2.md)** |

---

## 📸 Verification & Screenshots

| Play Integrity (STRONG) | Duck Detector (Clean) | Native Detector (Clean) |
| :---: | :---: | :---: |
| <img src="https://github.com/alrigroup/un1ca-carbon/releases/download/v1.1/PIF.jpg" width="230"/> | <img src="https://github.com/alrigroup/un1ca-carbon/releases/download/v1.1/duck.jpg" width="230"/> | <img src="https://github.com/alrigroup/un1ca-carbon/releases/download/v1.1/native.jpg" width="230"/> |

| UN1CA Carbon Settings | Software Information (One UI 9.0) |
| :---: | :---: |
| <img src="https://github.com/alrigroup/un1ca-carbon/releases/download/v1.1/carbonsettings.jpg" width="230"/> | <img src="https://github.com/alrigroup/un1ca-carbon/releases/download/v1.1/info.jpg" width="230"/> |

---

## 📚 Documentation Index

To keep this main page clean, detailed technical specifications and guides have been organized into dedicated documents:

| Topic | Document | Description |
| :--- | :--- | :--- |
| ⚙️ **Features** | **[docs/FEATURES.md](docs/FEATURES.md)** | Complete catalog of all Settings toggles, UI features, audio, and AI capabilities. |
| 📲 **Installation** | **[docs/INSTALLATION.md](docs/INSTALLATION.md)** | Step-by-step flashing guides for Scenario A (Bit A) and Scenario B (older bits), TWRP, and Odin. |
| 📜 **Changelog** | **[docs/CHANGELOG.md](docs/CHANGELOG.md)** | Complete version history and changelogs from v1.0 to v1.1. |
| 🔐 **Security & Keys** | **[docs/SECURITY_AND_KEYS.md](docs/SECURITY_AND_KEYS.md)** | Details on our private RSA-4096 keyset, Knox mitigation, and stealth stack. |
| 🔬 **Developer Guides**| **[docs/dev_guides/](docs/dev_guides/)** | Deep dive into Carbon Engine C++20, DAG caching, and graphics architecture. |

---

## 🐛 Bug Reporting & Feedback

Encountered a bug, battery drain, or want to suggest an improvement? We track everything publicly on GitHub:

👉 **[Report an Issue on GitHub](https://github.com/alrigroup/un1ca-carbon/issues)**

*(If you don't have a GitHub account, you can also share your reports and logcats in our [official XDA thread](https://xdaforums.com/t/rom-17-0-oneui-9-0-dm1q-s911b-un1ca-carbon-ix-v1-1-bit-a.4805565/) — our team actively monitors it).*

---

## 🤝 Contributing & Community Help

**UN1CA Carbon is 100% community-driven and non-profit.**

If you are a developer, modder, or Android enthusiast and you like the project, **feel completely free to help out in whatever way you'd like!** 

Whether it's opening a Pull Request with a bug fix, sharing a smali patch, tuning kernel parameters, helping with translations, or testing builds — **any help is always very welcome**. Every contributor will have their name and work **permanently credited** in the project's official README, Release Notes, and XDA thread.

### 💬 Community & Direct Contact
Want to chat, discuss ideas, or reach out directly?
* 🎮 **Discord:** Join the official ALRI GROUP server at **[dsc.gg/alrigroup](https://dsc.gg/alrigroup)**
* ✈️ **Telegram:** Message Alexsander ALRI directly at **[@alexsanderalri](http://t.me/alexsanderalri)**

Feel free to open a PR, join discussions in Issues, or connect with us!

---

## 👥 Credits & Acknowledgements

* **Organization & Official Maintainer:** **ALRI Development** ([ALRIGROUP](https://github.com/alrigroup))
* **Lead Maintainer & Lead Developer:** **Alexsander "AlexsAR" ALRI** ([@alexsanderalri](https://github.com/alexsanderalri))
* **Port, Systems & Display Engineering:** **ALRI Development**
* **Custom Kernel (Linux 5.15.220):** **GoRhanHee** ([@GoRhanHee](https://github.com/GoRhanHee)) — High-performance Snapdragon 8 Gen 2 kernel with SUSFS v2.3.0, NoMount v2.2.0, and KernelSU-Next (build 33452) integration
* **Root Solution (KernelSU-Next):** **rifsxd** ([@rifsxd](https://github.com/rifsxd)) & [KernelSU-Next Contributors](https://github.com/rifsxd/KernelSU-Next), based on KernelSU by **tiann** ([@tiann](https://github.com/tiann))
* **Custom Recovery (TWRP):** [Team Win Recovery Project](https://github.com/TeamWin) ([twrp.me](https://twrp.me)) & Galaxy S23 maintainers ([@archer9634](https://github.com/archer9634))
* **HDR Libraries Patching (HDR10+ / Log Video):** **@Io2349io**
* **Audio Modifications & Enhancements:** **Ronan** (`ronan_s25u_audio`)
* **Horizontal Lock 360° Engine:** **Ufuk Kilidi**
* **One UI 9 Framework Engine:** [@Rezoss-Reza](https://github.com/Rezoss-Reza)
* **UN1CA Core Architecture:** Salvo Giangri ([@salvogiangri](https://github.com/salvogiangri))
* **Visuals & Wallpapers:** [@cosinemyan](https://github.com/cosinemyan) (NPL ROM Team)
* **Official Repository:** [https://github.com/alrigroup/un1ca-carbon](https://github.com/alrigroup/un1ca-carbon)

---

## 📄 Open Source Licensing

* **ALRI Engineering, Calibrations & Carbon Modules (`carbon_ours/`):**  
  Licensed under the **ARGLP — ALRI GROUP LICENSE PERMISSIVE** (see `LICENSE`).
* **UN1CA Core Engine (`core_unica/`):**  
  GNU General Public License v3.0 (GPL-3.0) by Salvo Giangri.
* **Upstream Contributions (`vendors_rezoss/` and `vendors_npl/`):**  
  Retain their respective upstream licenses attributed to @Rezoss-Reza and @cosinemyan.
