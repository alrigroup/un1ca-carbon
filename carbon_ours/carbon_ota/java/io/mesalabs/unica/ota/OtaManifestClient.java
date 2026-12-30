package io.mesalabs.unica.ota;

import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.net.HttpURLConnection;
import java.net.URI;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import org.json.JSONArray;
import org.json.JSONObject;

/**
 * Fetches and evaluates the UN1CA Carbon OTA manifest (dm1q.json).
 * Supports hybrid selection: prefers a compatible incremental/delta OTA
 * for the installed version/timestamp, otherwise falls back to the newest
 * full OTA package.
 */
final class OtaManifestClient {
    static final String DEFAULT_URL = "https://un1ca-carbon.alri.dev/ota/dm1q.json";
    static final String OVERRIDE_PROP = "persist.sys.unica.ota_url";
    private static final int MAX_MANIFEST_BYTES = 2 * 1024 * 1024;
    private static final int MAX_REDIRECTS = 5;
    private static final int CONNECT_TIMEOUT_MS = 15000;
    private static final int READ_TIMEOUT_MS = 20000;

    private OtaManifestClient() {}

    static final class Release {
        final String version;
        final long datetime;
        final String device;
        final String filename;
        final String id;
        final boolean incremental;
        final String sourceVersion;
        final long sourceDatetime;
        final String patch;
        final String sha256;
        final long size;
        final String url;
        final List<String> urls;
        final String changelog;

        Release(String version, long datetime, String device, String filename, String id,
                boolean incremental, String sourceVersion, long sourceDatetime, String patch,
                String sha256, long size, List<String> urls, String changelog) {
            this.version = version;
            this.datetime = datetime;
            this.device = device;
            this.filename = filename;
            this.id = id;
            this.incremental = incremental;
            this.sourceVersion = sourceVersion;
            this.sourceDatetime = sourceDatetime;
            this.patch = patch;
            this.sha256 = sha256;
            this.size = size;
            this.urls = Collections.unmodifiableList(new ArrayList<>(urls));
            this.url = this.urls.isEmpty() ? "" : this.urls.get(0);
            this.changelog = changelog;
        }
    }

    static String resolveManifestUrl() {
        String override = safeProp(OVERRIDE_PROP);
        if (!override.isEmpty()) {
            return override;
        }
        return DEFAULT_URL;
    }

    static boolean isOverrideActive() {
        return !safeProp(OVERRIDE_PROP).isEmpty();
    }

    private static String safeProp(String key) {
        try {
            String value = OtaPackage.prop(key);
            return value == null ? "" : value.trim();
        } catch (Throwable ignored) {
            return "";
        }
    }

    static JSONObject fetchManifest(String urlStr) throws Exception {
        if (urlStr == null || urlStr.trim().isEmpty()) {
            throw new IOException("URL do manifesto OTA vazia");
        }
        String trimmed = urlStr.trim();
        if (trimmed.startsWith("file://")) {
            File localFile = new File(new URI(trimmed));
            if (!localFile.exists() || !localFile.isFile()) {
                throw new IOException("Arquivo de manifesto local não encontrado: " + localFile.getAbsolutePath());
            }
            try (InputStream in = new FileInputStream(localFile)) {
                byte[] data = readBounded(in, MAX_MANIFEST_BYTES);
                return new JSONObject(new String(data, StandardCharsets.UTF_8));
            }
        }

        String currentUrl = trimmed;
        for (int redirects = 0; redirects <= MAX_REDIRECTS; redirects++) {
            HttpURLConnection conn = (HttpURLConnection) new URL(currentUrl).openConnection();
            conn.setInstanceFollowRedirects(false);
            conn.setConnectTimeout(CONNECT_TIMEOUT_MS);
            conn.setReadTimeout(READ_TIMEOUT_MS);
            conn.setRequestMethod("GET");
            conn.setRequestProperty("Accept", "application/json");
            conn.setRequestProperty("Cache-Control", "no-cache");
            conn.setRequestProperty("User-Agent", "UN1CA-Carbon-OTA/1.4");
            try {
                int code = conn.getResponseCode();
                if (code == HttpURLConnection.HTTP_MOVED_PERM
                        || code == HttpURLConnection.HTTP_MOVED_TEMP
                        || code == HttpURLConnection.HTTP_SEE_OTHER
                        || code == 307 || code == 308) {
                    String location = conn.getHeaderField("Location");
                    if (location == null || location.isEmpty()) {
                        throw new IOException("Redirecionamento HTTP " + code + " sem Location");
                    }
                    currentUrl = new URL(new URL(currentUrl), location).toString();
                    continue;
                }
                if (code != HttpURLConnection.HTTP_OK) {
                    throw new IOException("Servidor OTA retornou HTTP " + code);
                }
                try (InputStream in = conn.getInputStream()) {
                    byte[] data = readBounded(in, MAX_MANIFEST_BYTES);
                    return new JSONObject(new String(data, StandardCharsets.UTF_8));
                }
            } finally {
                conn.disconnect();
            }
        }
        throw new IOException("Muitos redirecionamentos ao buscar manifesto OTA");
    }

    static Release selectBestUpdate(JSONObject manifest, String currentDevice,
                                    String currentVersion, long currentTimestamp) {
        if (manifest == null) {
            return null;
        }
        JSONArray response = manifest.optJSONArray("response");
        if (response == null || response.length() == 0) {
            return null;
        }

        String normDevice = currentDevice == null ? "" : currentDevice.trim();
        String normVersion = currentVersion == null ? "" : currentVersion.trim();

        Release bestDelta = null;
        Release bestFull = null;

        for (int i = 0; i < response.length(); i++) {
            JSONObject obj = response.optJSONObject(i);
            if (obj == null) {
                continue;
            }
            String device = obj.optString("device", "").trim();
            if (!device.isEmpty() && !normDevice.isEmpty() && !device.equals(normDevice)) {
                continue;
            }
            long datetime = obj.optLong("datetime", 0L);
            if (datetime <= currentTimestamp) {
                continue;
            }

            List<String> urls = allUrls(obj);
            if (urls.isEmpty()) {
                continue;
            }

            boolean incremental = obj.optBoolean("incremental", false);
            String sourceVersion = obj.optString("source_version", "").trim();
            long sourceDatetime = obj.optLong("source_datetime", 0L);

            Release candidate = new Release(
                    obj.optString("version", "").trim(),
                    datetime,
                    device,
                    obj.optString("filename", "").trim(),
                    obj.optString("id", "").trim(),
                    incremental,
                    sourceVersion,
                    sourceDatetime,
                    obj.optString("patch", "").trim(),
                    obj.optString("sha256", "").trim().toLowerCase(),
                    obj.optLong("size", -1L),
                    urls,
                    obj.optString("changelog", "").trim()
            );

            if (incremental) {
                boolean tsMatch = sourceDatetime > 0L && sourceDatetime == currentTimestamp;
                boolean verMatch = !sourceVersion.isEmpty() && !normVersion.isEmpty()
                        && sourceVersion.equals(normVersion);
                if (tsMatch || verMatch) {
                    if (bestDelta == null || candidate.datetime > bestDelta.datetime) {
                        bestDelta = candidate;
                    }
                }
            } else {
                if (bestFull == null || candidate.datetime > bestFull.datetime) {
                    bestFull = candidate;
                }
            }
        }

        if (bestDelta != null) {
            return bestDelta;
        }
        return bestFull;
    }

    private static List<String> allUrls(JSONObject obj) {
        List<String> result = new ArrayList<>();
        JSONArray urls = obj.optJSONArray("urls");
        if (urls != null) {
            for (int i = 0; i < urls.length(); i++) {
                String u = urls.optString(i, "").trim();
                if (!u.isEmpty() && !result.contains(u)) {
                    result.add(u);
                }
            }
        }
        String single = obj.optString("url", "").trim();
        if (!single.isEmpty() && !result.contains(single)) {
            result.add(single);
        }
        return result;
    }

    private static byte[] readBounded(InputStream in, int maxBytes) throws IOException {
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        byte[] buf = new byte[8192];
        int total = 0;
        int n;
        while ((n = in.read(buf)) != -1) {
            total += n;
            if (total > maxBytes) {
                throw new IOException("Manifesto OTA excedeu o tamanho máximo de " + maxBytes + " bytes");
            }
            out.write(buf, 0, n);
        }
        return out.toByteArray();
    }
}
