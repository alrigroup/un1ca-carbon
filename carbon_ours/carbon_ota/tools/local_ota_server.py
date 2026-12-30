#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Local HTTP OTA test server for UN1CA Carbon IX (dm1q).

Serves a dynamic dm1q.json manifest (hybrid / delta / full) and either a real
OTA ZIP (--zip) or an auto-generated dummy ZIP with real SHA-256 so you can
test manifest fetch, UI rendering, download progress, SHA-256 verification, and
trust.der signature enforcement without touching production:
  https://un1ca-carbon.alri.dev/ota/dm1q.json
"""
import argparse
import hashlib
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import io
import json
from pathlib import Path
import threading
import time
import urllib.request
import zipfile


def make_dummy_zip_bytes(version: str, device: str) -> bytes:
    buf = io.BytesIO()
    with zipfile.ZipFile(buf, "w", compression=zipfile.ZIP_STORED) as zf:
        zf.writestr(
            "build_info.txt",
            f"device={device}\nversion={version}\ntimestamp={int(time.time()) + 3600}\n",
        )
        # Pad ~512 KiB so download progress bar is visible even over adb reverse.
        zf.writestr("META-INF/TEST_PAYLOAD.bin", b"UN1CA-CARBON-OTA-TEST-" * 24000)
    return buf.getvalue()


def compute_file_sha256(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def build_manifest(cfg: argparse.Namespace, host_header: str, filename: str, sha256: str, size: int) -> dict:
    base_url = f"http://{host_header}"
    dl_url = f"{base_url}/{filename}"
    ts = int(time.time()) + 86400  # Always newer than installed build for testing.
    responses = []

    if cfg.mode in ("hybrid", "delta"):
        responses.append({
            "datetime": ts,
            "device": cfg.device,
            "filename": filename,
            "id": hashlib.sha256(f"delta:{sha256}:{ts}".encode()).hexdigest(),
            "incremental": True,
            "source_version": cfg.source_version,
            "patch": cfg.patch,
            "sha256": sha256,
            "size": size,
            "urls": [dl_url],
            "version": cfg.version,
            "changelog": cfg.changelog,
        })

    if cfg.mode in ("hybrid", "full"):
        responses.append({
            "datetime": ts,
            "device": cfg.device,
            "filename": filename,
            "id": hashlib.sha256(f"full:{sha256}:{ts}".encode()).hexdigest(),
            "incremental": False,
            "patch": cfg.patch,
            "sha256": sha256,
            "size": size,
            "urls": [dl_url],
            "version": cfg.version,
            "changelog": cfg.changelog,
        })

    return {
        "device": cfg.device,
        "key_profile": "LOCAL_TEST_SERVER",
        "manifest_url": f"{base_url}/{cfg.device}.json",
        "response": responses,
    }


def make_handler(cfg: argparse.Namespace, zip_path: Path | None, dummy_bytes: bytes | None,
                 filename: str, sha256: str, size: int):
    manifest_route = f"/{cfg.device}.json"
    zip_route = f"/{filename}"

    class OtaHandler(BaseHTTPRequestHandler):
        def log_message(self, fmt, *args):
            print(f"[OTA-SERVER] {self.address_string()} - {fmt % args}", flush=True)

        def do_GET(self):
            path = self.path.split("?", 1)[0]
            if path in (manifest_route, "/dm1q.json", "/ota/dm1q.json"):
                host = self.headers.get("Host") or f"127.0.0.1:{self.server.server_address[1]}"
                doc = build_manifest(cfg, host, filename, sha256, size)
                body = (json.dumps(doc, indent=2) + "\n").encode("utf-8")
                self.send_response(200)
                self.send_header("Content-Type", "application/json; charset=utf-8")
                self.send_header("Content-Length", str(len(body)))
                self.send_header("Cache-Control", "no-store")
                self.end_headers()
                self.wfile.write(body)
                return

            if path == zip_route:
                self.send_response(200)
                self.send_header("Content-Type", "application/zip")
                self.send_header("Content-Length", str(size))
                self.end_headers()
                if zip_path is not None:
                    with zip_path.open("rb") as f:
                        for chunk in iter(lambda: f.read(1024 * 1024), b""):
                            self.wfile.write(chunk)
                else:
                    self.wfile.write(dummy_bytes or b"")
                return

            self.send_response(404)
            self.end_headers()

    return OtaHandler


def main():
    p = argparse.ArgumentParser(description="Local PC OTA test server for UN1CA Carbon IX")
    p.add_argument("--host", default="0.0.0.0")
    p.add_argument("--port", type=int, default=8765)
    p.add_argument("--device", default="dm1q")
    p.add_argument("--version", default="UN1CA Carbon IX 1.4.1 (TEST)")
    p.add_argument("--source-version", default="UN1CA Carbon IX 1.4")
    p.add_argument("--mode", choices=("hybrid", "delta", "full"), default="hybrid")
    p.add_argument("--zip", dest="zip_file", default="")
    p.add_argument("--changelog", default="Teste local via PC server (UN1CA Carbon OTA híbrido).")
    p.add_argument("--patch", default="2026-12-05")
    p.add_argument("--self-test", action="store_true")
    cfg = p.parse_args()

    zip_path: Path | None = None
    dummy_bytes: bytes | None = None
    if cfg.zip_file:
        zip_path = Path(cfg.zip_file).resolve()
        if not zip_path.is_file():
            raise SystemExit(f"ERROR: ZIP not found: {zip_path}")
        filename = zip_path.name
        size = zip_path.stat().st_size
        sha256 = compute_file_sha256(zip_path)
    else:
        dummy_bytes = make_dummy_zip_bytes(cfg.version, cfg.device)
        filename = f"UN1CA_Carbon_IX_test_{cfg.device}.zip"
        size = len(dummy_bytes)
        sha256 = hashlib.sha256(dummy_bytes).hexdigest()

    bind_port = 0 if cfg.self_test else cfg.port
    handler = make_handler(cfg, zip_path, dummy_bytes, filename, sha256, size)
    server = ThreadingHTTPServer((cfg.host, bind_port), handler)
    actual_port = server.server_address[1]

    if cfg.self_test:
        t = threading.Thread(target=server.serve_forever, daemon=True)
        t.start()
        try:
            with urllib.request.urlopen(f"http://127.0.0.1:{actual_port}/{cfg.device}.json", timeout=5) as r:
                assert r.status == 200
                data = json.loads(r.read().decode("utf-8"))
            assert data["device"] == cfg.device
            assert len(data["response"]) == (2 if cfg.mode == "hybrid" else 1)
            dl_url = data["response"][0]["urls"][0]
            with urllib.request.urlopen(dl_url, timeout=5) as r:
                assert r.status == 200
                got = r.read()
            got_sha = hashlib.sha256(got).hexdigest()
            assert got_sha == sha256, f"SHA mismatch: {got_sha} != {sha256}"
            print(f"SELF_TEST_OK: manifest={len(data['response'])} entries, zip_size={len(got)}, sha256={got_sha[:16]}...")
        finally:
            server.shutdown()
            server.server_close()
        return

    print("=" * 64)
    print(f" UN1CA Carbon OTA — Local PC Test Server ({cfg.mode})")
    print("=" * 64)
    print(f" Listening : http://{cfg.host}:{actual_port}")
    print(f" Manifest  : http://127.0.0.1:{actual_port}/{cfg.device}.json")
    print(f" Package   : {filename} ({size} bytes, sha256={sha256[:16]}...)")
    print("-" * 64)
    print(" Configure phone via USB (adb reverse — no LAN IP needed):")
    print(f"   adb reverse tcp:{actual_port} tcp:{actual_port}")
    print(f"   adb shell setprop persist.sys.unica.ota_url http://127.0.0.1:{actual_port}/{cfg.device}.json")
    print(" Reset to production later:")
    print('   adb shell setprop persist.sys.unica.ota_url ""')
    print("=" * 64, flush=True)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print("\nStopped.")
    finally:
        server.server_close()


if __name__ == "__main__":
    main()
