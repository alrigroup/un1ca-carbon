# `ronan_s25u_audio` — S25 Ultra Audio & LHDC V5 Kit

**Credits / Author:** **@Ronan**  
**Source archive:** `Rezoss_S25U_Audio.zip` (build input only — do not flash directly)  
**Original target / donor:** Galaxy S23 Ultra (`dm3q`, `SM-S918B S918BXXSAGZK4`) ← donor `SM-S938B S938BXXSEDZL1`

## Layout

- `payload/` — 40 audio files (`system/system/...` and `vendor/...`) extracted directly from the kit.
- `lhdc/payload/` — prebuilt `system/system/apex/com.android.bt.apex` with LHDC V5 (renamed from `LHDC/` to lowercase `lhdc/`).
- `lhdc/source/` — LHDC V5 source patch (`lhdc.patch`) and Python patch scripts (`unica/patches/bluetooth/*.py`).
- `reference/`, `source/`, `tools/`, `manifest.json`, `SHA256SUMS`, `Readme.txt`, `COPYING` — upstream kit verification & rebuild tooling.

## Safety Notes (Before Enabling for `dm1q`)

> This module ships with a `disable` file so it does not break `dm1q` builds automatically.

1. **Device mismatch (`dm3q` vs `dm1q`):** The binaries and configs in `payload/` were built for `SM-S918B` (`dm3q`), not `SM-S911B` (`dm1q`). Use `tools/` and `reference/` to inspect/rebuild against `dm1q` (`S911BXXSAGZK4`) stock firmware before enabling.
2. **Signing keys (LHDC APEX):** `lhdc/payload/system/system/apex/com.android.bt.apex` is signed with **AOSP public test-keys**, not `OFFICIAL_CARBON_KEYS`. For production builds, prefer applying `lhdc/source/unica/patches/bluetooth/*.py` and `lhdc/source/lhdc.patch` inside the Bluetooth build pipeline so the APEX is re-signed with ALRI GROUP's private keys.
3. **Note on `SHA256SUMS`:** Because `LHDC/` was renamed to `lhdc/` to match the module layout, root `SHA256SUMS` paths referencing `LHDC/...` map to `lhdc/...`. `lhdc/SHA256SUMS` validates directly from inside `lhdc/`.
