// Copyright (c) 2026 Rezoss
// SPDX-License-Identifier: GPL-3.0-or-later
package io.mesalabs.dressroom.depth;

import android.content.ContentProvider;
import android.content.ContentValues;
import android.database.Cursor;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.net.Uri;
import android.os.Binder;
import android.os.Bundle;
import android.os.Process;
import android.os.SystemClock;
import android.util.Log;
import java.io.ByteArrayOutputStream;

/**
 * call("estimate", null, {image: JPEG/PNG bytes}) -> {depth: 518x518 grayscale PNG, near = white}
 * or {error: message}. Only the system uid (DressRoom) and this package may call it.
 * The image may be any size; it is stretched to 518x518 like the calibration data.
 */
public final class DepthProvider extends ContentProvider {
    private static final int MAX_INPUT = 900 * 1024;

    @Override public boolean onCreate() { return true; }

    @Override public Bundle call(String method, String arg, Bundle extras) {
        int uid = Binder.getCallingUid();
        boolean debugShell = uid == Process.SHELL_UID
                && (getContext().getApplicationInfo().flags & android.content.pm.ApplicationInfo.FLAG_DEBUGGABLE) != 0;
        if (uid != Process.SYSTEM_UID && uid != Process.myUid() && !debugShell)
            throw new SecurityException("Depth engine is private to DressRoom");
        Bundle out = new Bundle();
        if ("info".equals(method)) {
            out.putBoolean("model", DepthEngine.model(getContext()) != null);
            return out;
        }
        boolean selftest = "selftest".equals(method) && (uid == Process.myUid() || debugShell);
        if (!"estimate".equals(method) && !selftest) { out.putString("error", "Unknown method"); return out; }
        long token = Binder.clearCallingIdentity();
        try {
            byte[] image = extras == null ? null : extras.getByteArray("image");
            // Diagnostics (own uid only, e.g. run-as): arg names an image inside this app's files dir.
            if (selftest) image = java.nio.file.Files.readAllBytes(
                    new java.io.File(getContext().getFilesDir(), new java.io.File(arg).getName()).toPath());
            if (image == null || image.length == 0 || image.length > MAX_INPUT)
                throw new IllegalArgumentException("Invalid input image");
            long t0 = SystemClock.elapsedRealtime();
            Bitmap decoded = BitmapFactory.decodeByteArray(image, 0, image.length);
            if (decoded == null) throw new IllegalArgumentException("Input image could not be decoded");
            int n = DepthEngine.SIZE;
            Bitmap scaled = Bitmap.createScaledBitmap(decoded, n, n, true);
            int[] px = new int[n * n];
            scaled.getPixels(px, 0, n, 0, 0, n, n);
            if (scaled != decoded) scaled.recycle();
            decoded.recycle();
            float[] rgb = new float[n * n * 3];
            for (int i = 0, j = 0; i < px.length; i++) {
                int c = px[i];
                rgb[j++] = ((c >> 16) & 0xff) / 255f;
                rgb[j++] = ((c >> 8) & 0xff) / 255f;
                rgb[j++] = (c & 0xff) / 255f;
            }
            DepthEngine engine = DepthEngine.get(getContext());
            long t1 = SystemClock.elapsedRealtime();
            float[] depth = DepthMap.prepare(engine.infer(rgb), n, n);
            long t2 = SystemClock.elapsedRealtime();
            for (int i = 0; i < px.length; i++) {
                int g = Math.round(Math.max(0f, Math.min(1f, depth[i])) * 255f);
                px[i] = 0xff000000 | g << 16 | g << 8 | g;
            }
            Bitmap map = Bitmap.createBitmap(px, n, n, Bitmap.Config.ARGB_8888);
            ByteArrayOutputStream png = new ByteArrayOutputStream(160 * 1024);
            map.compress(Bitmap.CompressFormat.PNG, 100, png);
            map.recycle();
            out.putByteArray("depth", png.toByteArray());
            if (selftest) {
                java.nio.file.Files.write(new java.io.File(getContext().getFilesDir(), "selftest-depth.png").toPath(), png.toByteArray());
                out.remove("depth");
            }
            out.putString("info", engine.info + " total=" + (SystemClock.elapsedRealtime() - t0)
                    + "ms infer+post=" + (t2 - t1) + "ms");
            Log.i(DepthEngine.TAG, out.getString("info"));
        } catch (Throwable t) {
            Log.w(DepthEngine.TAG, "estimate failed", t);
            out.putString("error", String.valueOf(t.getMessage() == null ? t : t.getMessage()));
        } finally {
            Binder.restoreCallingIdentity(token);
        }
        return out;
    }

    @Override public Cursor query(Uri u, String[] p, String s, String[] a, String o) { return null; }
    @Override public String getType(Uri u) { return null; }
    @Override public Uri insert(Uri u, ContentValues v) { return null; }
    @Override public int delete(Uri u, String s, String[] a) { return 0; }
    @Override public int update(Uri u, ContentValues v, String s, String[] a) { return 0; }
}
