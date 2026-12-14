# UN1CA Carbon — Documentation Index

Entry point for the UN1CA Carbon technical documentation. The README is the release-facing
overview; this file maps the deeper material in `docs/` and records the repository layout.

- **Target device:** Samsung Galaxy S23 base (`SM-S911B` / `SM-S9110` / `dm1q`)
- **Base:** One UI 9.0 Stable, Android 17 (SDK 37)
- **Release:** IX v1.2.1 (hotfix)
- **License:** ARGLP for ALRI engineering; upstream components keep their own licenses

## Documentation map

| Topic | Document |
| :--- | :--- |
| Feature catalogue | [docs/FEATURES.md](docs/FEATURES.md) |
| Installation and flashing | [docs/INSTALLATION.md](docs/INSTALLATION.md) |
| Changelog | [docs/CHANGELOG.md](docs/CHANGELOG.md) |
| Release notes v1.2.1 | [docs/RELEASE_NOTES_v1.2.1.md](docs/RELEASE_NOTES_v1.2.1.md) |
| Release notes v1.2 | [docs/RELEASE_NOTES_v1.2.md](docs/RELEASE_NOTES_v1.2.md) |
| Security and signing keys | [docs/SECURITY_AND_KEYS.md](docs/SECURITY_AND_KEYS.md) |
| Debloat inventory | [docs/debloat_inventory.md](docs/debloat_inventory.md) |
| Telemetry debloat | [docs/telemetry_debloat.md](docs/telemetry_debloat.md) |
| Engineering report | [docs/engineering_report.md](docs/engineering_report.md) |
| Upstream NPL notes | [docs/npl_upstream.md](docs/npl_upstream.md) |
| Developer guides | [docs/dev_guides/README.md](docs/dev_guides/README.md) |
| Carbon Engine architecture | [docs/dev_guides/01_CARBON_ENGINE_ARCHITECTURE.md](docs/dev_guides/01_CARBON_ENGINE_ARCHITECTURE.md) |
| Porting scripts to the engine | [docs/dev_guides/02_PORTING_UN1CA_SCRIPTS_TO_ENGINE.md](docs/dev_guides/02_PORTING_UN1CA_SCRIPTS_TO_ENGINE.md) |
| DAG caching and ledger | [docs/dev_guides/03_DAG_CACHING_AND_LEDGER.md](docs/dev_guides/03_DAG_CACHING_AND_LEDGER.md) |
| Boot animation and graphics | [docs/dev_guides/04_BOOTANIMATION_AND_GRAPHICS_SUBSYSTEM.md](docs/dev_guides/04_BOOTANIMATION_AND_GRAPHICS_SUBSYSTEM.md) |

## Repository layout

| Path | Purpose |
| :--- | :--- |
| `carbon_ours/` | ALRI-owned Carbon modules, calibrations and UI changes (ARGLP). |
| `core_unica/` | UN1CA core engine, maintained upstream by Salvo Giangri (GPL-3.0). |
| `carbon_engine/` | C++20 engine that applies the Carbon patch pipeline. |
| `vendors_rezoss/`, `vendors_npl/` | Vendor integrations that keep their upstream licenses. |
| `docs/` | Technical guides, release notes, inventories and engineering reports. |
| `external/` | Third-party sources and prebuilt dependencies. |

## Build and release model

The release image is assembled from the official Samsung base firmware and the Carbon patch
pipeline. The build is reproducible from the repository plus the documented external dependencies;
the signed release archive is published from the GitHub releases page.

Before flashing, verify the published SHA-256 and the firmware bit required by the installed
One UI build. Installation scenarios and recovery steps are in `docs/INSTALLATION.md`.

## Security and signing

ALRI engineering builds are signed with the group's private RSA-4096 keyset. The public
verification details, Knox mitigation notes and the stealth stack are documented in
`docs/SECURITY_AND_KEYS.md`. Never flash an archive that does not match the published checksum.

## License

- ALRI-owned code in `carbon_ours/` and the Carbon integration: **ARGLP** (see `LICENSE`).
- `core_unica/`: **GPL-3.0**, copyright Salvo Giangri.
- `vendors_rezoss/` and `vendors_npl/`: upstream licenses and attribution.
