#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Inject signed UN1CA Carbon OTA metadata (unica/ota/update.json) into a ROM ZIP.

Reuses carbon_ours/carbon_ota/ota/ota_metadata.py so the signature envelope
matches OtaPackage.verify() and carbon_ota/ota/trust.der byte-for-byte.

Run locally on the build PC (where OFFICIAL_CARBON_KEYS / platform.pk8 live).
"""
import argparse
import base64
import hashlib
import json
import pathlib
import shutil
import subprocess
import sys
import zipfile

TOOLS_DIR = pathlib.Path(__file__).resolve().parent
OTA_DIR = TOOLS_DIR.parent / "ota"
sys.path.insert(0, str(OTA_DIR))
import ota_metadata  # noqa: E402


def verify_envelope(envelope_bytes: bytes, trust_der: pathlib.Path) -> None:
    env = json.loads(envelope_bytes.decode("utf-8"))
    payload = base64.b64decode(env["payload"])
    sig = base64.b64decode(env["signature"])
    sig_tmp = pathlib.Path("/tmp/unica_ota_verify_sig.bin")
    try:
        sig_tmp.write_bytes(sig)
        res = subprocess.run(
            [
                "openssl",
                "dgst",
                "-sha256",
                "-verify",
                str(trust_der),
                "-keyform",
                "DER",
                "-signature",
                str(sig_tmp),
            ],
            input=payload,
            capture_output=True,
            check=True,
        )
        print(res.stdout.decode("utf-8", errors="ignore").strip())
    finally:
        sig_tmp.unlink(missing_ok=True)


def main() -> None:
    p = argparse.ArgumentParser(description="Sign a UN1CA Carbon ROM ZIP as a verifiable Full OTA package")
    p.add_argument("--zip", dest="zip_file", required=True, help="Input ROM ZIP path")
    p.add_argument("--out", dest="out_file", default="", help="Output OTA ZIP path (default: <stem>_OTA.zip)")
    p.add_argument("--in-place", action="store_true", help="Append unica/ota/* directly to input ZIP (no 8 GB copy)")
    p.add_argument("--device", default="", help="Override device codename (default: from build_info.txt or dm1q)")
    p.add_argument("--base-timestamp", default="0", help="Base timestamp allowed to install (default: 0 = any)")
    p.add_argument("--base-version", default="ANY", help="Base version allowed to install (default: ANY)")
    args = p.parse_args()

    src = pathlib.Path(args.zip_file).resolve()
    if not src.is_file():
        raise SystemExit(f"ERROR: ZIP not found: {src}")

    if args.in_place:
        target = src
    elif args.out_file:
        target = pathlib.Path(args.out_file).resolve()
    else:
        target = src.with_name(f"{src.stem}_OTA{src.suffix}")

    if target != src:
        print(f"- Copying {src.name} -> {target.name} ...")
        shutil.copy2(src, target)

    print(f"- Hashing entries in {target.name} ...")
    entries: dict[str, str] = {}
    with zipfile.ZipFile(target, "r") as arc:
        names = set(arc.namelist())
        if "unica/ota/update.json" in names or "unica/ota/update.properties" in names:
            raise SystemExit("ERROR: Target ZIP already contains unica/ota/update.*; use a fresh copy.")
        bi = ota_metadata.props(arc) if "build_info.txt" in names else {}
        device = args.device or bi.get("device", "dm1q")
        target_ts = bi.get("timestamp", "0")
        target_ver = bi.get("version", target.stem)
        for info in sorted(arc.infolist(), key=lambda i: i.filename):
            if info.is_dir():
                continue
            name = info.filename
            if name in ("unica/ota/update.json", "unica/ota/update.properties"):
                continue
            with arc.open(info, "r") as stream:
                entries[name] = ota_metadata.hash_stream(stream)

    props_text = (
        f"device={device}\n"
        f"base_timestamp={args.base_timestamp}\n"
        f"target_timestamp={target_ts}\n"
    )
    entries["unica/ota/update.properties"] = hashlib.sha256(props_text.encode("utf-8")).hexdigest()

    metadata = {
        "schema": 1,
        "device": device,
        "base_timestamp": str(args.base_timestamp),
        "target_timestamp": str(target_ts),
        "base_version": args.base_version,
        "target_version": target_ver,
        "entries": entries,
    }

    print(f"- Signing {len(entries)} entries with OFFICIAL_CARBON_KEYS ...")
    env_bytes = ota_metadata.envelope(metadata)
    verify_envelope(env_bytes, ota_metadata.TRUST)

    print(f"- Appending unica/ota/update.properties & update.json to {target.name} ...")
    with zipfile.ZipFile(target, "a", compression=zipfile.ZIP_STORED) as arc:
        arc.writestr("unica/ota/update.properties", props_text)
        arc.writestr("unica/ota/update.json", env_bytes)

    size = target.stat().st_size
    print(f"- Computing final ZIP SHA-256 ({size} bytes) ...")
    with target.open("rb") as f:
        final_sha = ota_metadata.hash_stream(f)
    print(f"OK: {target}")
    print(f"SHA256: {final_sha}")


if __name__ == "__main__":
    main()
