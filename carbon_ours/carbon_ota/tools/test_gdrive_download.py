#!/usr/bin/env python3
"""Automated local mock Google Drive test for OtaDownloader.java."""
import hashlib
import http.server
import pathlib
import subprocess
import tempfile
import threading
import urllib.parse

REPO_ROOT = pathlib.Path(__file__).resolve().parents[3]
DOWNLOADER_JAVA = REPO_ROOT / "carbon_ours/carbon_ota/java/io/mesalabs/unica/ota/OtaDownloader.java"
ANDROID_JAR = pathlib.Path.home() / "Android/Sdk/platforms/android-36/android.jar"

PAYLOAD = b"UN1CA_CARBON_IX_MOCK_OTA_ZIP_" * 4096
PAYLOAD_SHA256 = hashlib.sha256(PAYLOAD).hexdigest()


class MockDriveHandler(http.server.BaseHTTPRequestHandler):
    def log_message(self, format, *args):
        pass

    def do_GET(self):
        parsed = urllib.parse.urlparse(self.path)
        qs = urllib.parse.parse_qs(parsed.query)

        if parsed.path == "/drive-interstitial":
            html = (
                "<!DOCTYPE html><html><body>"
                "<p>Google Drive can't scan this file for viruses.</p>"
                '<form id="download-form" action="/download" method="get">'
                '<input type="hidden" name="id" value="1AbCdEfGhIjKlMnOpQrStUv">'
                '<input type="hidden" name="export" value="download">'
                '<input type="hidden" name="confirm" value="t">'
                '<input type="hidden" name="uuid" value="mock-uuid-999">'
                '<input type="submit" value="Download anyway">'
                "</form></body></html>"
            ).encode()
            self.send_response(200)
            self.send_header("Content-Type", "text/html; charset=utf-8")
            self.send_header("Set-Cookie", "NID=test123; Path=/; HttpOnly")
            self.send_header("Content-Length", str(len(html)))
            self.end_headers()
            self.wfile.write(html)
            return

        if parsed.path == "/download":
            cookie = self.headers.get("Cookie", "")
            if (
                qs.get("uuid") == ["mock-uuid-999"]
                and qs.get("confirm") == ["t"]
                and "NID=test123" in cookie
            ):
                self.send_response(303)
                self.send_header("Location", "/binary")
                self.end_headers()
                return
            self.send_response(403)
            self.end_headers()
            self.wfile.write(b"Missing uuid/confirm/cookie")
            return

        if parsed.path == "/binary":
            self.send_response(200)
            self.send_header("Content-Type", "application/octet-stream")
            self.send_header("Content-Length", str(len(PAYLOAD)))
            self.end_headers()
            self.wfile.write(PAYLOAD)
            return

        if parsed.path == "/quota":
            html = (
                b"<html><head><title>Google Drive - Quota exceeded</title></head>"
                b"<body>Sorry, you can't view or download this file at this time. "
                b"Too many users have viewed or downloaded this file recently.</body></html>"
            )
            self.send_response(200)
            self.send_header("Content-Type", "text/html; charset=utf-8")
            self.send_header("Content-Length", str(len(html)))
            self.end_headers()
            self.wfile.write(html)
            return

        if parsed.path == "/private":
            html = (
                b"<html><head><title>Google Drive: Sign-in</title></head>"
                b"<body><a href='https://accounts.google.com/ServiceLogin'>Sign in</a> "
                b"You need access to this file.</body></html>"
            )
            self.send_response(200)
            self.send_header("Content-Type", "text/html; charset=utf-8")
            self.send_header("Content-Length", str(len(html)))
            self.end_headers()
            self.wfile.write(html)
            return

        self.send_response(404)
        self.end_headers()


DRIVER_JAVA = r"""
package io.mesalabs.unica.ota;

import java.io.File;
import java.io.IOException;
import java.util.Arrays;
import java.util.concurrent.atomic.AtomicBoolean;

public class TestDriver {
    private static void assertEq(String label, String want, String got) {
        if (!want.equals(got)) {
            throw new AssertionError(label + ": want=" + want + " got=" + got);
        }
    }

    private static void assertTrue(String label, boolean cond) {
        if (!cond) {
            throw new AssertionError("FAILED: " + label);
        }
    }

    public static void main(String[] args) throws Exception {
        String baseUrl = args[0];
        String wantSha = args[1];
        File tmpDir = new File(args[2]);

        // 1. URL normalization
        String id = "1AbCdEfGhIjKlMnOpQrStUvWxYz";
        String expected = "https://drive.usercontent.google.com/download?id=" + id + "&export=download&confirm=t";
        assertEq("share link", expected,
                OtaDownloader.normalizeGoogleDriveUrl("https://drive.google.com/file/d/" + id + "/view?usp=sharing"));
        assertEq("open?id link", expected,
                OtaDownloader.normalizeGoogleDriveUrl("https://drive.google.com/open?id=" + id));
        assertEq("uc link", expected,
                OtaDownloader.normalizeGoogleDriveUrl("https://drive.google.com/uc?id=" + id + "&export=download"));
        String withUuid = "https://drive.usercontent.google.com/download?id=" + id + "&export=download&confirm=t&uuid=abc123";
        assertEq("preserve uuid", withUuid,
                OtaDownloader.normalizeGoogleDriveUrl(withUuid));
        System.out.println("PASS [1/5] Google Drive URL normalization");

        // 2. Interstitial form + cookie + 303 redirect + SHA-256 verification
        File out1 = new File(tmpDir, "ok.zip");
        OtaDownloader.downloadAndVerify(baseUrl + "/drive-interstitial", out1, wantSha, new AtomicBoolean(false), null);
        assertTrue("ok.zip exists", out1.exists() && out1.length() > 0);
        System.out.println("PASS [2/5] Interstitial form + cookie + 303 redirect + SHA-256");

        // 3. Quota exceeded HTML error
        boolean quotaCaught = false;
        try {
            OtaDownloader.downloadAndVerify(baseUrl + "/quota", new File(tmpDir, "q.zip"), wantSha, new AtomicBoolean(false), null);
        } catch (IOException e) {
            quotaCaught = e.getMessage() != null && e.getMessage().contains("limite de downloads excedido");
            if (!quotaCaught) throw e;
        }
        assertTrue("quota message", quotaCaught);
        System.out.println("PASS [3/5] Quota exceeded error classification");

        // 4. Private/auth HTML error
        boolean privateCaught = false;
        try {
            OtaDownloader.downloadAndVerify(baseUrl + "/private", new File(tmpDir, "p.zip"), wantSha, new AtomicBoolean(false), null);
        } catch (IOException e) {
            privateCaught = e.getMessage() != null && e.getMessage().contains("arquivo privado");
            if (!privateCaught) throw e;
        }
        assertTrue("private message", privateCaught);
        System.out.println("PASS [4/5] Private/access denied error classification");

        // 5. Fallback from quota-exceeded mirror 1 to working Drive mirror 2
        File out2 = new File(tmpDir, "fallback.zip");
        OtaDownloader.downloadWithFallback(
                Arrays.asList(baseUrl + "/quota", baseUrl + "/drive-interstitial"),
                out2,
                wantSha,
                new AtomicBoolean(false),
                null
        );
        assertTrue("fallback.zip exists", out2.exists() && out2.length() > 0);
        System.out.println("PASS [5/5] Multi-mirror fallback (quota -> working Drive)");
    }
}
"""


def main():
    server = http.server.ThreadingHTTPServer(("127.0.0.1", 0), MockDriveHandler)
    port = server.server_address[1]
    thread = threading.Thread(target=server.serve_forever, daemon=True)
    thread.start()
    try:
        with tempfile.TemporaryDirectory(prefix="ota_gdrive_test_") as tmp:
            tmp_path = pathlib.Path(tmp)
            pkg_dir = tmp_path / "src/io/mesalabs/unica/ota"
            pkg_dir.mkdir(parents=True)
            driver_path = pkg_dir / "TestDriver.java"
            driver_path.write_text(DRIVER_JAVA)
            classes_dir = tmp_path / "classes"
            classes_dir.mkdir()

            subprocess.run(
                [
                    "javac",
                    "-cp",
                    str(ANDROID_JAR),
                    "-d",
                    str(classes_dir),
                    str(DOWNLOADER_JAVA),
                    str(driver_path),
                ],
                check=True,
            )
            subprocess.run(
                [
                    "java",
                    "-cp",
                    f"{classes_dir}:{ANDROID_JAR}",
                    "io.mesalabs.unica.ota.TestDriver",
                    f"http://127.0.0.1:{port}",
                    PAYLOAD_SHA256,
                    str(tmp_path),
                ],
                check=True,
            )
    finally:
        server.shutdown()


if __name__ == "__main__":
    main()
