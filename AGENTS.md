# AGENTS.md — UN1CA Carbon AI Agent Contract

Concise operational contract for AI coding agents working in this repository.

## 1. Communication & Language
- **Match the user's language** in every reply (PT-BR, EN, ES, etc.). Switch automatically if the user switches.
- Keep code identifiers, file paths, CLI flags, Android package names, and UN1CA/Carbon terms exact (do not translate them).
- Report only **verified facts and command output**. Never guess root causes without logs, diffs, or file evidence.

## 2. Device Scope & Portability
- **Primary target:** Samsung Galaxy S23 Base — `dm1q` (`SM-S911B` / `SM-S9110`), One UI 9.0, Android 17 (SDK 37), Binary A (`S911BXXSAGZL3` on `IX v1.4` dev).
- **Multi-device / other-ROM adaptations:** Although all default calibrations, stock hashes, and partition sizes target `dm1q`, `carbon_engine` and the hierarchical `/Carbonfile` model are designed to adapt to other targets (`dm2q`, `dm3q`, or other Samsung/UN1CA ROMs). Before enabling a module or building for a different target:
  1. Update `[rom]` (`target`, `base_pda`, `sdk`) and `[paths]` in `/Carbonfile`.
  2. Supply the target's own partition sizes, `floating_feature.xml` / `camera-feature.xml`, and stock audio/calibration hashes.
  3. Never assume a `dm3q` binary, offset, or hash is safe on `dm1q` (or vice versa).

## 3. Non-Negotiable Rules
1. **Security & keys:** NEVER read, print, modify, commit, or upload private keys in `carbon_ours/security_keys/`. Never store private OTA keys on public servers. Never ship AOSP public test-keys in official releases.
2. **Explicit confirmation:** Do NOT run `git commit`, `git push`, firmware downloads, full ROM builds, TWRP flashes, or destructive deletions without aligning with the user first.
3. **Filesystem safety:** Never run Android `work_dir`/`out/fw` extraction or builds on NTFS (`fuseblk`). Storing cold `.tar.md5` archives or finished `.zip` releases on NTFS via symlink is fine.
4. **Selective XML edits:** Never overwrite stock `floating_feature.xml` or `camera-feature.xml` wholesale; merge only required keys.
5. **Honor upstream credits:** Preserve attribution (`@Rezoss-Reza`, `@salvogiangri`, `@GoRhanHee`, `@cosinemyan`, `@Ronan`, `@Io2349io`, `@AhmdHaris`, etc.).

## 4. Repository Map
| Path | Purpose |
| :--- | :--- |
| `/Carbonfile` | Root Make/Kbuild-style build declaration (`[rom]`, `[paths]`, `[signing]`, `[kernel]`, `[ota]`, `[order]`). |
| `carbon_engine/` | C++20 orchestrator (`doctor`, `plan`, `verify`, `recipe`, `ota-manifest`, `keys`, `inspect`, `clean`, `build`). Legacy `Carbonfile.json` kept as fallback (`recipe --json`). |
| `carbon_ours/` | ALRI-owned modules, `target_dm1q/`, `carbon_ota/`, `kernel_engine/`, `security_keys/` (**hands off**), Ronan audio mods (`zz_speaker_profile26`, `zzz_legacy_compression`, `zzz_speaker_streams26`, `ronan_s25u_audio`). |
| `core_unica/` | Upstream UN1CA core scripts, patches, and mods (`GPL-3.0`). |
| `vendors_rezoss/` | Rezoss One UI 9 integrations (`mods_rezoss`, `mods_dressroom`, `mods_island`, `mods_viper`, `mods_hma`, `patches_signature`). |
| `vendors_npl/` | Cosine / NPL ROM integrations (`mods_cosine`). |
| `make_carbon.sh` | Legacy bash orchestrator (links `unica/mods/*`, `target/dm1q`, `security` and invokes `scripts/make_rom.sh`). |
| `docs/` | Organized into `releases/`, `v1.3/`, `reports/`, `calibration/` (gitignored), `dev_guides/`, `assets/`. |

## 5. Skill Routing (Read Before Acting)
| Task | Read Skill |
| :--- | :--- |
| Running/editing `carbon_engine` CLI or `/Carbonfile` syntax | `.agents/skills/carbon-engine/SKILL.md` |
| Converting a standard UN1CA `customize.sh` mod to Carbon | `.agents/skills/port-unica-mod/SKILL.md` |
| Creating a brand-new module in `carbon_ours/` | `.agents/skills/create-carbon-mod/SKILL.md` |
| Firmware extraction, disk checks, kernel, keys, build, OTA | `.agents/skills/build-and-firmware/SKILL.md` |
| Live device verification & logs via ADB with the user | `.agents/skills/adb-testing/SKILL.md` |
| Evaluating real implementation risks without sugarcoating | `.agents/skills/risk-advisory/SKILL.md` |
