#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Generator and integrity validator for zzz_legacy_compression (Ronan, adapted for dm1q)."""

from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path
import sys

MOD_DIR = Path(__file__).resolve().parent
CHANGES_PATH = MOD_DIR / "changes.json"
STOCK_DIR = MOD_DIR / "stock"
PAYLOAD_DIR = MOD_DIR / "payload"
PROFILE_CHANGES_PATH = MOD_DIR.parent / "zz_speaker_profile26" / "changes.json"


def sha256_file(path: Path) -> str:
    """Return lowercase SHA-256 hex digest of a file."""
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


def resolve_payload_relpath(entry: dict) -> Path:
    """Resolve payload-relative path for partition + relpath."""
    partition = entry["partition"]
    relpath = entry["relpath"].lstrip("/")
    if partition == "system" and not relpath.startswith("system/"):
        return Path("system") / "system" / relpath
    return Path(partition) / relpath


def apply_binary_patches(raw_bytes: bytes, patches: list[dict], label: str) -> bytes:
    """Apply verified offset+original_hex->patched_hex patches safely."""
    buf = bytearray(raw_bytes)
    for idx, patch in enumerate(patches):
        offset_raw = patch["file_offset"]
        offset = int(offset_raw, 16) if isinstance(offset_raw, str) else int(offset_raw)
        orig = bytes.fromhex(patch["original_hex"].replace(" ", ""))
        repl = bytes.fromhex(patch["patched_hex"].replace(" ", ""))
        if len(orig) != len(repl):
            raise ValueError(f"{label} patch #{idx}: length mismatch ({len(orig)} != {len(repl)})")
        if offset < 0 or offset + len(orig) > len(buf):
            raise ValueError(f"{label} patch #{idx}: offset 0x{offset:x} out of range (size={len(buf)})")
        actual = bytes(buf[offset : offset + len(orig)])
        if actual != orig:
            raise ValueError(
                f"{label} patch #{idx} ({patch.get('name', 'unnamed')}): "
                f"at 0x{offset:x} expected {orig.hex()}, found {actual.hex()}. Refusing blind patch."
            )
        buf[offset : offset + len(orig)] = repl
    return bytes(buf)


def verify_upstream(expected_codename: str | None = None) -> None:
    """Ensure zz_speaker_profile26 was calibrated first in the cascade."""
    if not PROFILE_CHANGES_PATH.is_file():
        raise FileNotFoundError(f"Missing upstream manifest {PROFILE_CHANGES_PATH}")
    upstream = json.loads(PROFILE_CHANGES_PATH.read_text(encoding="utf-8"))
    if not upstream.get("calibrated"):
        raise RuntimeError(
            "Upstream zz_speaker_profile26 is not calibrated yet. "
            "Run prepare-profile.py / calibrate_dm1q_gzk4.py first."
        )
    if expected_codename and upstream.get("target_codename") != expected_codename:
        raise RuntimeError(
            f"Upstream codename mismatch: {upstream.get('target_codename')!r} != {expected_codename!r}"
        )


def load_changes() -> dict:
    if not CHANGES_PATH.is_file():
        raise FileNotFoundError(
            f"Missing {CHANGES_PATH}. Run: python3 unica/mods/zz_speaker_profile26/calibrate_dm1q_gzk4.py --work-dir <FW_EXTRACTED>"
        )
    return json.loads(CHANGES_PATH.read_text(encoding="utf-8"))


def check_payload(expected_codename: str | None = None) -> int:
    data = load_changes()
    if not data.get("calibrated"):
        print(
            "ERROR: zzz_legacy_compression is not calibrated yet. "
            "Run: python3 unica/mods/zz_speaker_profile26/calibrate_dm1q_gzk4.py --work-dir <FW_EXTRACTED>",
            file=sys.stderr,
        )
        return 1
    if expected_codename and data.get("target_codename") != expected_codename:
        print(
            f"ERROR: Target codename mismatch in changes.json: expected {expected_codename!r}, "
            f"got {data.get('target_codename')!r}. Refusing to apply wrong device hashes.",
            file=sys.stderr,
        )
        return 1

    verify_upstream(expected_codename or data.get("target_codename"))

    files = data.get("files", {})
    if not files:
        print("ERROR: No files defined in zzz_legacy_compression/changes.json.", file=sys.stderr)
        return 1

    for name, entry in files.items():
        if entry.get("optional") and not entry.get("stock_sha256"):
            continue
        payload_file = PAYLOAD_DIR / resolve_payload_relpath(entry)
        if not payload_file.is_file():
            print(f"ERROR: Missing payload file {payload_file}", file=sys.stderr)
            return 1
        actual_sha = sha256_file(payload_file)
        expected_sha = entry.get("payload_sha256", "")
        if not expected_sha or actual_sha != expected_sha:
            print(
                f"ERROR: SHA-256 mismatch for {name}: got {actual_sha}, expected {expected_sha}",
                file=sys.stderr,
            )
            return 1
    return 0


def generate_payload(update_hashes: bool = False) -> int:
    data = load_changes()
    if not data.get("calibrated"):
        print(
            "ERROR: zzz_legacy_compression is not calibrated for GZK4 yet.\n"
            "Run on the build PC after extracting S911BXXSAGZK4:\n"
            "  python3 unica/mods/zz_speaker_profile26/calibrate_dm1q_gzk4.py --work-dir <FW_EXTRACTED>",
            file=sys.stderr,
        )
        return 1

    verify_upstream(data.get("target_codename"))

    files = data.get("files", {})
    if not files:
        print("ERROR: No file entries in changes.json.", file=sys.stderr)
        return 1

    for name, entry in files.items():
        stock_rel = entry.get("stock_relpath") or str(resolve_payload_relpath(entry))
        stock_file = STOCK_DIR / stock_rel
        if not stock_file.is_file():
            if entry.get("optional"):
                continue
            print(
                f"ERROR: Missing stock file {stock_file}. "
                "Run calibrate_dm1q_gzk4.py --work-dir <FW_EXTRACTED> first.",
                file=sys.stderr,
            )
            return 1

        stock_sha = sha256_file(stock_file)
        expected_stock_sha = entry.get("stock_sha256", "")
        if expected_stock_sha and stock_sha != expected_stock_sha:
            raise ValueError(
                f"Stock SHA-256 mismatch for {name}: got {stock_sha}, expected {expected_stock_sha}"
            )

        raw = stock_file.read_bytes()
        patches = entry.get("patches", [])
        if not patches and not entry.get("allow_passthrough", False):
            raise ValueError(
                f"No verified SetPar binary patches configured for {name}; refusing unverified pass-through."
            )
        out_bytes = apply_binary_patches(raw, patches, name)

        payload_file = PAYLOAD_DIR / resolve_payload_relpath(entry)
        payload_file.parent.mkdir(parents=True, exist_ok=True)
        payload_file.write_bytes(out_bytes)

        payload_sha = hashlib.sha256(out_bytes).hexdigest()
        if update_hashes or not entry.get("payload_sha256"):
            entry["stock_sha256"] = stock_sha
            entry["payload_sha256"] = payload_sha
        elif payload_sha != entry["payload_sha256"]:
            raise ValueError(
                f"Generated payload SHA-256 mismatch for {name}: got {payload_sha}, expected {entry['payload_sha256']}"
            )
        print(
            f"[zzz_legacy_compression] Generated {payload_file.relative_to(MOD_DIR)} "
            f"({len(patches)} patch(es), sha256={payload_sha[:16]}...)"
        )

    if update_hashes:
        CHANGES_PATH.write_text(json.dumps(data, indent=2) + "\n", encoding="utf-8")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description="Prepare zzz_legacy_compression payload from calibrated stock.")
    parser.add_argument("--check", action="store_true", help="Verify calibrated payload and SHA-256 hashes.")
    parser.add_argument("--codename", default=None, help="Verify target_codename matches (e.g. dm1q).")
    parser.add_argument("--update-hashes", action="store_true", help="Update changes.json hashes from output.")
    args = parser.parse_args()

    try:
        if args.check:
            return check_payload(args.codename)
        return generate_payload(update_hashes=args.update_hashes)
    except Exception as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main())
