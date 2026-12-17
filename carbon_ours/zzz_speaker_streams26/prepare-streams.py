#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Generator and integrity validator for zzz_speaker_streams26 (Ronan, adapted for dm1q)."""

from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path
import re
import sys

MOD_DIR = Path(__file__).resolve().parent
CHANGES_PATH = MOD_DIR / "changes.json"
STOCK_DIR = MOD_DIR / "stock"
PAYLOAD_DIR = MOD_DIR / "payload"
PROFILE_CHANGES_PATH = MOD_DIR.parent / "zz_speaker_profile26" / "changes.json"
LEGACY_CHANGES_PATH = MOD_DIR.parent / "zzz_legacy_compression" / "changes.json"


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


def apply_text_rules(raw_bytes: bytes, rules: list[dict]) -> bytes:
    """Apply deterministic line/block/kv rules to stage_policy.conf."""
    newline = "\r\n" if b"\r\n" in raw_bytes else "\n"
    text = raw_bytes.decode("utf-8", errors="surrogateescape")

    for idx, rule in enumerate(rules):
        op = rule.get("op")
        if op == "replace_line":
            pattern = rule["match"]
            repl = rule["replace"]
            expected_count = rule.get("count")
            lines = text.splitlines(keepends=True)
            matches = 0
            new_lines = []
            for line in lines:
                body = line.rstrip("\r\n")
                end = line[len(body):]
                if re.fullmatch(pattern, body):
                    matches += 1
                    new_lines.append(repl + end)
                else:
                    new_lines.append(line)
            if expected_count is not None and matches != expected_count:
                raise ValueError(
                    f"Rule #{idx} (replace_line) expected {expected_count} match(es) for {pattern!r}, got {matches}"
                )
            if matches == 0:
                raise ValueError(f"Rule #{idx} (replace_line) matched 0 lines for {pattern!r}")
            text = "".join(new_lines)
        elif op == "replace_block":
            old = rule["old"]
            new = rule["new"]
            expected_count = rule.get("count", 1)
            actual_count = text.count(old)
            if actual_count != expected_count:
                raise ValueError(
                    f"Rule #{idx} (replace_block) expected {expected_count} occurrence(s), got {actual_count}"
                )
            text = text.replace(old, new)
        elif op == "set_kv":
            section = rule.get("section")
            key = rule["key"]
            value = rule["value"]
            sep = rule.get("sep", "=")
            lines = text.splitlines(keepends=True)
            in_section = section is None
            updated = 0
            new_lines = []
            sec_re = re.compile(rf"^\s*\[?\s*{re.escape(section)}\s*\]?\s*$") if section else None
            kv_re = re.compile(rf"^(\s*{re.escape(key)}\s*{re.escape(sep)}\s*)(.*?)(\s*)$")
            for line in lines:
                body = line.rstrip("\r\n")
                end = line[len(body):]
                if sec_re and body.strip().startswith("["):
                    in_section = bool(sec_re.match(body))
                elif in_section:
                    m = kv_re.match(body)
                    if m:
                        new_lines.append(f"{m.group(1)}{value}{m.group(3)}{end}")
                        updated += 1
                        continue
                new_lines.append(line)
            if updated == 0:
                raise ValueError(f"Rule #{idx} (set_kv) key {key!r} not found in section {section!r}")
            text = "".join(new_lines)
        else:
            raise ValueError(f"Unsupported text rule op: {op!r}")

    if not text.endswith(("\n", "\r\n")) and raw_bytes.endswith((b"\n", b"\r\n")):
        text += newline
    return text.encode("utf-8", errors="surrogateescape")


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
    """Ensure zz_speaker_profile26 and zzz_legacy_compression were calibrated first."""
    for label, path in (
        ("zz_speaker_profile26", PROFILE_CHANGES_PATH),
        ("zzz_legacy_compression", LEGACY_CHANGES_PATH),
    ):
        if not path.is_file():
            raise FileNotFoundError(f"Missing upstream manifest {path}")
        upstream = json.loads(path.read_text(encoding="utf-8"))
        if not upstream.get("calibrated"):
            raise RuntimeError(
                f"Upstream {label} is not calibrated yet. Run calibrate_dm1q_gzk4.py first."
            )
        if expected_codename and upstream.get("target_codename") != expected_codename:
            raise RuntimeError(
                f"Upstream {label} codename mismatch: {upstream.get('target_codename')!r} != {expected_codename!r}"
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
            "ERROR: zzz_speaker_streams26 is not calibrated yet. "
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
        print("ERROR: No files defined in zzz_speaker_streams26/changes.json.", file=sys.stderr)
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
            "ERROR: zzz_speaker_streams26 is not calibrated for GZK4 yet.\n"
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
        mode = entry.get("mode", "text_rules")
        if mode == "binary_patches":
            patches = entry.get("patches", [])
            if not patches and not entry.get("allow_passthrough", False):
                raise ValueError(
                    f"No verified mode1 selector binary patches configured for {name}; refusing unverified pass-through."
                )
            out_bytes = apply_binary_patches(raw, patches, name)
        else:
            rules = entry.get("rules", [])
            out_bytes = apply_text_rules(raw, rules) if rules else raw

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
        print(f"[zzz_speaker_streams26] Generated {payload_file.relative_to(MOD_DIR)} (sha256={payload_sha[:16]}...)")

    if update_hashes:
        CHANGES_PATH.write_text(json.dumps(data, indent=2) + "\n", encoding="utf-8")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description="Prepare zzz_speaker_streams26 payload from calibrated stock.")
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
