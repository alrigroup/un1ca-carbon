# UN1CA Carbon IX (v1.4) — Development Release Notes (Draft)

> **Status:** In active development on branch **`dev-carbon-ix-v1.4`**.  
> For the latest official stable release, see [**UN1CA Carbon IX v1.3 (`IX-v1.3`)**](RELEASE_NOTES_v1.3.md).

- **Target Device:** Samsung Galaxy S23 Base (`SM-S911B` / `SM-S9110` / `dm1q`)
- **OS Version:** One UI 9.0 (Android 17 • SDK 37)
- **Current Base Firmware:** `S911BXXSAGZL3` (Binary A / `SW REV: A`)
- **Active Development Branch:** `dev-carbon-ix-v1.4`
- **Target Release Tag:** `IX-v1.4`

## Planned & In-Progress Changes (from v1.3)

### Camera & Video
- **Native Super Steady Horizontal Lock 360°** (`carbon_ours/camera_horizontal_lock`): Embedded directly into the ROM (`camera-feature.xml` + `/system/lib64/libufuk360.so` + zero-Xposed `CarbonBridge` hook in `framework.jar`) without requiring LSPosed, Vector, or Zygisk. Always enabled by default. Credits: **Ufuk Kilidi**.

### OTA Updater
- Background downloads with live notification, download speed, and ETA *(planned)*.

### Version Promotion
- Bumped active development version references (`Carbonfile`, `version.sh`, `carbon_engine`, `branding_settings`, `carbon_ota`, and build scripts) from `1.3` to `1.4`.

---

## Credits & Acknowledgements
- **HDR Libraries Patching:** **@Io2349io**
- **Audio Modifications & Enhancements:** **Ronan** (`ronan_s25u_audio`)
- **Horizontal Lock 360° Engine:** **Ufuk Kilidi**

---

## Previous Stable Release
- [**UN1CA Carbon IX v1.3 Official Release Notes**](RELEASE_NOTES_v1.3.md)
