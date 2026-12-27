package io.mesalabs.unica.ota;

import android.system.Os;
import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.net.HttpURLConnection;
import java.net.URI;
import java.net.URL;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.concurrent.atomic.AtomicBoolean;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * Downloads an OTA package (http/https/file, including Google Drive large-file
 * links with virus-scan interstitial confirmation & cookies) into a .part temp
 * file while computing SHA-256 incrementally and reporting throttled progress.
 */
final class OtaDownloader {
    private static final int BUFFER_SIZE = 64 * 1024;
    private static final int MAX_REDIRECTS = 12;
    private static final int MAX_HTML_CONFIRM_HOPS = 2;
    private static final int MAX_HTML_BYTES = 256 * 1024;
    private static final int CONNECT_TIMEOUT_MS = 20000;
    private static final int READ_TIMEOUT_MS = 45000;
    private static final long PROGRESS_INTERVAL_MS = 250L;
    private static final String USER_AGENT =
            "Mozilla/5.0 (Linux; Android 17; SM-S911B) UN1CA-Carbon-OTA/1.3";

    private static final Pattern GDRIVE_FILE_D =
            Pattern.compile("/(?:file/)?d/([a-zA-Z0-9_-]{10,})");
    private static final Pattern GDRIVE_QUERY_ID =
            Pattern.compile("[?&]id=([a-zA-Z0-9_-]{10,})");
    private static final Pattern FORM_PATTERN =
            Pattern.compile("<form\\b([^>]*)>([\\s\\S]*?)</form>", Pattern.CASE_INSENSITIVE);
    private static final Pattern ACTION_ATTR =
            Pattern.compile("\\baction\\s*=\\s*[\"']([^\"']+)[\"']", Pattern.CASE_INSENSITIVE);
    private static final Pattern INPUT_TAG =
            Pattern.compile("<input\\b[^>]*>", Pattern.CASE_INSENSITIVE);
    private static final Pattern NAME_ATTR =
            Pattern.compile("\\bname\\s*=\\s*[\"']([^\"']+)[\"']", Pattern.CASE_INSENSITIVE);
    private static final Pattern VALUE_ATTR =
            Pattern.compile("\\bvalue\\s*=\\s*[\"']([^\"']*)[\"']", Pattern.CASE_INSENSITIVE);
    private static final Pattern LEGACY_CONFIRM_LINK =
            Pattern.compile("href\\s*=\\s*[\"']([^\"']*(?:/uc\\?|confirm=)[^\"']+)[\"']", Pattern.CASE_INSENSITIVE);

    interface ProgressListener {
        void onProgress(long downloaded, long total, int percent);
    }

    private OtaDownloader() {}

    static File downloadWithFallback(List<String> urls, File destFile, String expectedSha256,
                                     AtomicBoolean cancelled, ProgressListener listener) throws Exception {
        if (urls == null || urls.isEmpty()) {
            throw new IOException("URL de download vazia");
        }
        Exception lastError = null;
        for (int i = 0; i < urls.size(); i++) {
            if (cancelled != null && cancelled.get()) {
                throw new IOException("Download cancelado");
            }
            String u = urls.get(i);
            if (u == null || u.trim().isEmpty()) {
                continue;
            }
            try {
                return downloadAndVerify(u, destFile, expectedSha256, cancelled, listener);
            } catch (Exception e) {
                if (cancelled != null && cancelled.get()) {
                    throw e;
                }
                lastError = e;
            }
        }
        if (lastError != null) {
            throw lastError;
        }
        throw new IOException("Nenhuma URL de download válida encontrada");
    }

    static File downloadAndVerify(String urlStr, File destFile, String expectedSha256,
                                  AtomicBoolean cancelled, ProgressListener listener) throws Exception {
        if (urlStr == null || urlStr.trim().isEmpty()) {
            throw new IOException("URL de download vazia");
        }
        File parent = destFile.getParentFile();
        if (parent != null && !parent.exists() && !parent.mkdirs()) {
            throw new IOException("Não foi possível criar diretório: " + parent.getAbsolutePath());
        }

        File partFile = new File(parent, destFile.getName() + ".part");
        if (partFile.exists()) {
            //noinspection ResultOfMethodCallIgnored
            partFile.delete();
        }

        String trimmed = urlStr.trim();
        HttpURLConnection conn = null;
        InputStream in = null;
        long totalBytes = -1L;

        try {
            if (trimmed.startsWith("file://")) {
                File srcFile = new File(new URI(trimmed));
                if (!srcFile.exists() || !srcFile.isFile()) {
                    throw new IOException("Pacote local não encontrado: " + srcFile.getAbsolutePath());
                }
                totalBytes = srcFile.length();
                in = new FileInputStream(srcFile);
            } else {
                String currentUrl = normalizeGoogleDriveUrl(trimmed);
                Map<String, String> cookies = new LinkedHashMap<>();
                int htmlConfirmHops = 0;

                for (int step = 0; step <= MAX_REDIRECTS; step++) {
                    if (cancelled != null && cancelled.get()) {
                        throw new IOException("Download cancelado");
                    }
                    conn = (HttpURLConnection) new URL(currentUrl).openConnection();
                    conn.setInstanceFollowRedirects(false);
                    conn.setConnectTimeout(CONNECT_TIMEOUT_MS);
                    conn.setReadTimeout(READ_TIMEOUT_MS);
                    conn.setRequestMethod("GET");
                    conn.setRequestProperty("User-Agent", USER_AGENT);
                    conn.setRequestProperty("Accept", "*/*");
                    if (!cookies.isEmpty()) {
                        conn.setRequestProperty("Cookie", buildCookieHeader(cookies));
                    }

                    int code = conn.getResponseCode();
                    collectCookies(conn, cookies);

                    if (code == HttpURLConnection.HTTP_MOVED_PERM
                            || code == HttpURLConnection.HTTP_MOVED_TEMP
                            || code == HttpURLConnection.HTTP_SEE_OTHER
                            || code == 307 || code == 308) {
                        String location = conn.getHeaderField("Location");
                        conn.disconnect();
                        conn = null;
                        if (location == null || location.isEmpty()) {
                            throw new IOException("Redirecionamento HTTP " + code + " sem Location");
                        }
                        currentUrl = new URL(new URL(currentUrl), location).toString();
                        continue;
                    }
                    if (code != HttpURLConnection.HTTP_OK) {
                        throw new IOException("Erro ao baixar OTA: HTTP " + code);
                    }

                    String contentType = conn.getContentType();
                    if (isHtmlContentType(contentType)) {
                        String html;
                        try (InputStream htmlIn = conn.getInputStream()) {
                            html = new String(readBounded(htmlIn, MAX_HTML_BYTES), StandardCharsets.UTF_8);
                        } finally {
                            conn.disconnect();
                            conn = null;
                        }

                        if (htmlConfirmHops < MAX_HTML_CONFIRM_HOPS) {
                            String confirmUrl = extractGoogleDriveConfirmUrl(currentUrl, html);
                            if (confirmUrl != null && !confirmUrl.isEmpty()) {
                                htmlConfirmHops++;
                                currentUrl = confirmUrl;
                                continue;
                            }
                        }
                        throw classifyHtmlError(currentUrl, html);
                    }

                    totalBytes = conn.getContentLengthLong();
                    in = conn.getInputStream();
                    break;
                }
                if (in == null) {
                    throw new IOException("Muitos redirecionamentos ao baixar pacote OTA");
                }
            }

            MessageDigest digest = MessageDigest.getInstance("SHA-256");
            byte[] buffer = new byte[BUFFER_SIZE];
            long downloaded = 0L;
            long lastNotifyTime = 0L;
            int lastPercent = -1;

            try (FileOutputStream out = new FileOutputStream(partFile)) {
                int read;
                while ((read = in.read(buffer)) != -1) {
                    if (cancelled != null && cancelled.get()) {
                        throw new IOException("Download cancelado");
                    }
                    out.write(buffer, 0, read);
                    digest.update(buffer, 0, read);
                    downloaded += read;

                    long now = System.currentTimeMillis();
                    int percent = totalBytes > 0L ? (int) Math.min(100L, (downloaded * 100L) / totalBytes) : -1;
                    if (listener != null && (now - lastNotifyTime >= PROGRESS_INTERVAL_MS || percent != lastPercent)) {
                        lastNotifyTime = now;
                        lastPercent = percent;
                        listener.onProgress(downloaded, totalBytes, percent);
                    }
                }
                out.flush();
                try {
                    Os.fchmod(out.getFD(), 0640);
                } catch (Throwable ignored) {
                    // Host JVM tests use stubbed android.jar
                }
                out.getFD().sync();
            }

            if (listener != null) {
                listener.onProgress(downloaded, totalBytes > 0L ? totalBytes : downloaded, 100);
            }

            String actualSha = toHex(digest.digest());
            String wantSha = expectedSha256 == null ? "" : expectedSha256.trim().toLowerCase(Locale.US);
            if (!wantSha.isEmpty() && !actualSha.equals(wantSha)) {
                throw new IOException("SHA-256 inválido! Esperado: " + wantSha.substring(0, Math.min(12, wantSha.length()))
                        + "… / Recebido: " + actualSha.substring(0, Math.min(12, actualSha.length())) + "…");
            }

            if (destFile.exists() && !destFile.delete()) {
                throw new IOException("Falha ao substituir ZIP anterior em " + destFile.getAbsolutePath());
            }
            if (!partFile.renameTo(destFile)) {
                throw new IOException("Falha ao mover pacote para " + destFile.getAbsolutePath());
            }
            return destFile;
        } catch (Exception e) {
            if (partFile.exists()) {
                //noinspection ResultOfMethodCallIgnored
                partFile.delete();
            }
            throw e;
        } finally {
            if (in != null) {
                try { in.close(); } catch (IOException ignored) {}
            }
            if (conn != null) {
                conn.disconnect();
            }
        }
    }

    /**
     * Converts any Google Drive share/view/open/uc URL into the direct
     * drive.usercontent.google.com download endpoint with confirm=t.
     */
    static String normalizeGoogleDriveUrl(String urlStr) {
        try {
            URL u = new URL(urlStr);
            String host = u.getHost() == null ? "" : u.getHost().toLowerCase(Locale.US);
            if (!host.equals("drive.google.com")
                    && !host.equals("docs.google.com")
                    && !host.equals("drive.usercontent.google.com")) {
                return urlStr;
            }
            String query = u.getQuery();
            if (query != null && query.contains("uuid=")) {
                return urlStr;
            }
            String fileId = extractGoogleDriveFileId(urlStr);
            if (fileId == null || fileId.isEmpty()) {
                return urlStr;
            }
            return "https://drive.usercontent.google.com/download?id="
                    + URLEncoder.encode(fileId, "UTF-8")
                    + "&export=download&confirm=t";
        } catch (Exception ignored) {
            return urlStr;
        }
    }

    static String extractGoogleDriveFileId(String urlStr) {
        if (urlStr == null) return null;
        Matcher m = GDRIVE_FILE_D.matcher(urlStr);
        if (m.find()) {
            return m.group(1);
        }
        m = GDRIVE_QUERY_ID.matcher(urlStr);
        if (m.find()) {
            return m.group(1);
        }
        return null;
    }

    /**
     * Parses Google Drive's virus-scan interstitial HTML page (download-form
     * with hidden inputs such as id, export, confirm, uuid, at) or legacy
     * /uc?confirm= links.
     */
    static String extractGoogleDriveConfirmUrl(String baseUrl, String html) {
        if (html == null || html.isEmpty()) {
            return null;
        }
        Matcher formMatcher = FORM_PATTERN.matcher(html);
        while (formMatcher.find()) {
            String formAttrs = formMatcher.group(1);
            String formBody = formMatcher.group(2);
            Matcher actionMatcher = ACTION_ATTR.matcher(formAttrs);
            if (!actionMatcher.find()) {
                continue;
            }
            String action = unescapeHtmlAttr(actionMatcher.group(1));
            String lowerAttrs = formAttrs.toLowerCase(Locale.US);
            String lowerAction = action.toLowerCase(Locale.US);
            if (!lowerAttrs.contains("download-form")
                    && !lowerAction.contains("/download")
                    && !lowerAction.contains("/uc")) {
                continue;
            }
            Map<String, String> params = new LinkedHashMap<>();
            Matcher inputMatcher = INPUT_TAG.matcher(formBody);
            while (inputMatcher.find()) {
                String tag = inputMatcher.group();
                Matcher nameM = NAME_ATTR.matcher(tag);
                if (!nameM.find()) continue;
                String name = unescapeHtmlAttr(nameM.group(1));
                Matcher valM = VALUE_ATTR.matcher(tag);
                String val = valM.find() ? unescapeHtmlAttr(valM.group(1)) : "";
                params.put(name, val);
            }
            try {
                String resolved = new URL(new URL(baseUrl), action).toString();
                if (params.isEmpty()) {
                    return resolved;
                }
                StringBuilder sb = new StringBuilder(resolved);
                sb.append(resolved.contains("?") ? '&' : '?');
                boolean first = true;
                for (Map.Entry<String, String> entry : params.entrySet()) {
                    if (!first) sb.append('&');
                    first = false;
                    sb.append(URLEncoder.encode(entry.getKey(), "UTF-8"));
                    sb.append('=');
                    sb.append(URLEncoder.encode(entry.getValue(), "UTF-8"));
                }
                return sb.toString();
            } catch (Exception ignored) {
                // try next form
            }
        }

        Matcher linkMatcher = LEGACY_CONFIRM_LINK.matcher(html);
        if (linkMatcher.find()) {
            String href = unescapeHtmlAttr(linkMatcher.group(1));
            try {
                return new URL(new URL(baseUrl), href).toString();
            } catch (Exception ignored) {
                return null;
            }
        }
        return null;
    }

    private static IOException classifyHtmlError(String urlStr, String html) {
        String lower = html == null ? "" : html.toLowerCase(Locale.US);
        boolean isDrive = urlStr.toLowerCase(Locale.US).contains("google.com")
                || lower.contains("google drive");
        if (lower.contains("too many users")
                || lower.contains("download quota")
                || lower.contains("cota de download")
                || (isDrive && lower.contains("quota"))) {
            return new IOException(
                    "Google Drive: limite de downloads excedido. Tente novamente mais tarde ou use outro espelho.");
        }
        if (lower.contains("servicelogin")
                || lower.contains("accounts.google.com")
                || lower.contains("access denied")
                || lower.contains("you need access")
                || lower.contains("você precisa de acesso")) {
            return new IOException(
                    "Google Drive: arquivo privado ou sem permissão pública de download.");
        }
        return new IOException("Servidor retornou página HTML em vez do pacote OTA (verifique o link).");
    }

    private static boolean isHtmlContentType(String contentType) {
        if (contentType == null) return false;
        String lower = contentType.toLowerCase(Locale.US);
        return lower.startsWith("text/html") || lower.contains("application/xhtml");
    }

    private static void collectCookies(HttpURLConnection conn, Map<String, String> cookies) {
        Map<String, List<String>> headers = conn.getHeaderFields();
        if (headers == null) return;
        for (Map.Entry<String, List<String>> entry : headers.entrySet()) {
            String key = entry.getKey();
            if (key == null || !key.equalsIgnoreCase("Set-Cookie")) continue;
            List<String> values = entry.getValue();
            if (values == null) continue;
            for (String raw : values) {
                if (raw == null) continue;
                int semi = raw.indexOf(';');
                String pair = semi >= 0 ? raw.substring(0, semi).trim() : raw.trim();
                int eq = pair.indexOf('=');
                if (eq > 0) {
                    cookies.put(pair.substring(0, eq).trim(), pair.substring(eq + 1).trim());
                }
            }
        }
    }

    private static String buildCookieHeader(Map<String, String> cookies) {
        StringBuilder sb = new StringBuilder();
        for (Map.Entry<String, String> entry : cookies.entrySet()) {
            if (sb.length() > 0) sb.append("; ");
            sb.append(entry.getKey()).append('=').append(entry.getValue());
        }
        return sb.toString();
    }

    private static String unescapeHtmlAttr(String s) {
        if (s == null) return "";
        return s.replace("&amp;", "&")
                .replace("&#38;", "&")
                .replace("&quot;", "\"")
                .replace("&#39;", "'");
    }

    private static byte[] readBounded(InputStream in, int maxBytes) throws IOException {
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        byte[] buf = new byte[8192];
        int total = 0;
        int n;
        while ((n = in.read(buf)) != -1) {
            int remaining = maxBytes - total;
            if (remaining <= 0) {
                break;
            }
            int toWrite = Math.min(n, remaining);
            out.write(buf, 0, toWrite);
            total += toWrite;
        }
        return out.toByteArray();
    }

    private static String toHex(byte[] bytes) {
        StringBuilder sb = new StringBuilder(bytes.length * 2);
        for (byte b : bytes) {
            int v = b & 0xFF;
            if (v < 0x10) sb.append('0');
            sb.append(Integer.toHexString(v));
        }
        return sb.toString();
    }
}
