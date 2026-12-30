# Carbon Engine — Declarative Architecture (Make / Kbuild Style)

No "v2": a single **`carbon_engine`** that works like C's **`make`** to build, patch, sign, generate OTA metadata, and publish Android ROMs.

## 1. Core Idea (Root → Subdirectories → Automatic Ledger & Logs)

1. `carbon-engine` reads **a single root file** (`Carbonfile` at the repository root).
2. The root `Carbonfile` declares:
   - ROM metadata (`name`, `version`, `target`, `base_pda`, `sdk`),
   - global policies (`keys`, `kernel`, `ota`, `release`),
   - **`ORDER` / `ROOT_FOLDERS`**: which root directories exist and **the exact order** each layer runs.
3. Inside **each subdirectory**, its own `Carbonfile` declares **what it does** (copy, remove, prop, floating_feature, smali_patch, binary_patch, legacy script, dependencies, and outputs).
4. `carbon-engine` scans the tree, builds the **DAG** (detects cycles), computes each node's **SHA-256 fingerprint**, queries the **SQLite WAL Ledger**, runs only changed nodes (in parallel with OOM Guard), and **automatically records**:
   - structured logs (`out/logs/build_engine.log` + per-node logs),
   - composite fingerprints and timing/cache metrics in `ledger.db`,
   - `out/build_manifest.json` (SLSA/SBOM),
   - `out/build_forensic_audit.log`,
   - `out/dm1q.json` (OTA) and `.sha256` (release).

## 2. Root `Carbonfile` Example (order control)

```ini
# /Carbonfile — Root orchestrator (read by carbon-engine)

[rom]
name      = UN1CA Carbon
edition   = IX
version   = 1.4
target    = dm1q
base_pda  = S911BXXSAGZL3
sdk       = 37

[paths]
fw_dir    = out/fw/SM-S911B_OXM
work_dir  = out/work_dm1q
out_dir   = out/releases
keys_dir  = carbon_ours/security_keys

[signing]
profile   = OFFICIAL_CARBON_KEYS
ota_trust = carbon_ours/carbon_ota/ota/trust.der

[ota]
channel      = stable
manifest_url = https://un1ca-carbon.alri.dev/ota/dm1q.json
hosting      = gdrive

# Root folders and exact execution order (like SUBDIRS in a Makefile)
[order]
10_core    = core_unica
20_target  = carbon_ours/target_dm1q
30_vendors = vendors_rezoss, vendors_npl
40_carbon  = carbon_ours
```

## 3. Parent Folder `Carbonfile` Example (`carbon_ours/Carbonfile`)

```ini
# /carbon_ours/Carbonfile — lists modules in this root folder in order

[subdirs]
01 = telemetry_debloat
02 = branding_settings
03 = camera_hdr_audio_eraser
04 = bootanimation
05 = kernel_engine
06 = carbon_ota
07 = zz_speaker_profile26
08 = zzz_legacy_compression
09 = zzz_speaker_streams26
# ronan_s25u_audio replaces legacy 26% speaker modules on dm1q GZL3
```

## 4. Module `Carbonfile` Example (`carbon_ours/camera_hdr_audio_eraser/Carbonfile`)

```ini
[module]
id      = camera_hdr_audio_eraser
author  = ALRI Development
targets = dm1q
depends = 20_target

# Native edits (no loose bash) — each op becomes a DAG node with its own fingerprint
[floating_feature]
SEC_FLOATING_FEATURE_MMFW_SUPPORT_HDR10_PLUS     = TRUE
SEC_FLOATING_FEATURE_LCD_SUPPORT_HDR10_PLUS      = TRUE
SEC_FLOATING_FEATURE_CAMERA_SUPPORT_HDR10_PLUS   = TRUE
SEC_FLOATING_FEATURE_MMFW_SUPPORT_PHOTOHDR       = FALSE
SEC_FLOATING_FEATURE_CAMERA_CONFIG_LOG_VIDEO     = V1.0
SEC_FLOATING_FEATURE_GALLERY_SUPPORT_LOG_CORRECT_COLOR = TRUE

[copy]
payload/system -> system/system   uid=0 gid=0 mode=0644 selabel=u:object_r:system_file:s0
```

## 5. Automatic `carbon-engine` Flow

```mermaid
flowchart TD
    A["carbon-engine build"] --> B["Read /Carbonfile (order + global config)"]
    B --> C["Discover */Carbonfile in each ROOT_FOLDER"]
    C --> D["Build DAG (order + depends) & detect cycles"]
    D --> E["Compute SHA-256 fingerprint for each node\n(inputs + patches + env + toolchain)"]
    E --> F{"Cache HIT in ledger.db?"}
    F -- "Yes" --> G["SKIP (0s) + log time saved"]
    F -- "No" --> H["Execute node (ProcessSupervisor + OOM Guard + atomic staging)"]
    H --> I["Commit to ledger.db + structured log + Forensic Audit"]
    G --> J["Pack images (EROFS/Brotli) & sign ZIP"]
    I --> J
    J --> K["Generate build_manifest.json + .sha256 + dm1q.json (OTA)"]
```

## 6. Implemented Status (2026-12-26)

### Active `carbon-engine` subcommands
- `plan` — reads `/Carbonfile` and the full `[order]` / `[subdirs]` tree, displaying `[CARBONFILE]`, `[UN1CA-SH]` (`customize.sh`), `[DISABLED]`, and `[CONTAINER]` modules.
- `plan --dump-recipe` — exports the linearized `RecipeManifest` as clean JSON (no banner) for parity/audit checks.
- `doctor` — checks CLI tools, free disk space, `fw_dir`, `trust.der`, and active key profile (never prints private keys).
- `recipe` — runs the hierarchical `/Carbonfile` by default (supports `--json` for legacy `carbon_engine/Carbonfile.json`).
- `ota-manifest` — generates the OTA JSON manifest (`dm1q.json`).

### Supported native section syntax
- `[module]`: `id`, `name`, `category`, `author`, `targets`, `compat`, `if`.
- `[subdirs]`: child subdirectory ordering (recursive).
- `[copy]`: `id | src -> dst [uid=N gid=N mode=0MMM selabel=...] [| cat=...] [| if=...]` *(also accepts `src -> dst` without `id |`)*.
- `[delete]`: `id | path [| cat=...] [| if=...]`.
- `[prop]`: `id | key = value [| file=...] [| cat=...] [| if=...]`.
- `[floating_feature]`: `id | KEY = VALUE [| file=...] [| cat=...] [| if=...]` *(also accepts `KEY = VALUE` without `id |`)*.
- `[apk_patch]`: `id | apk | patch [| cat=...] [| if=...]`.
- `[script]`: `id | executable [| arg1 | arg2 ...] [| cat=...] [| if=...]`.

### Current coverage
- **181/181 parity verified** against `carbon_engine/Carbonfile.json` (0 duplicates, 0 missing, 0 mismatches).
- **9 native modules (`187` declarative steps)** + **9 `customize.sh` modules (UN1CA-compat)**.
- **Unit tests:** `./carbon_engine/build/test_engine` — 7/7 PASSED.
