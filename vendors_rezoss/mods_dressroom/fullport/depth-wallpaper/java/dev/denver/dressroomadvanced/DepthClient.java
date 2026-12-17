// Copyright (c) 2026 Rezoss
// SPDX-License-Identifier: GPL-3.0-or-later
package dev.denver.dressroomadvanced;

import android.content.Context;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.net.Uri;
import android.os.Bundle;
import java.io.ByteArrayOutputStream;

/**
 * Client for the Dressroom-Advanced depth engine system app (io.mesalabs.dressroom.depth):
 * on-device Depth Anything V2 Small on the SM8550 HTP. Replaces the Samsung Photo Editor
 * Object Eraser clean plate as the Live effect source. Runs on a worker thread.
 */
final class DepthClient {
    private static final Uri ENGINE = Uri.parse("content://io.mesalabs.dressroom.depth");
    private static final int SIZE = 518; // model input; the engine stretches the same way

    private DepthClient() {}

    /** Returns a grayscale PNG depth map (near = white) in the source image's normalized space. */
    static byte[] estimate(Context context, Bitmap source) throws Exception {
        if (source == null || source.isRecycled()) throw new IllegalArgumentException("No wallpaper image");
        Bitmap scaled = Bitmap.createScaledBitmap(source, SIZE, SIZE, true);
        ByteArrayOutputStream jpeg = new ByteArrayOutputStream(128 * 1024);
        try {
            if (!scaled.compress(Bitmap.CompressFormat.JPEG, 92, jpeg))
                throw new IllegalStateException("Could not encode the wallpaper for depth");
        } finally {
            if (scaled != source) scaled.recycle();
        }
        Bundle input = new Bundle();
        input.putByteArray("image", jpeg.toByteArray());
        Bundle result;
        try {
            result = context.getContentResolver().call(ENGINE, "estimate", null, input);
        } catch (IllegalArgumentException missing) {
            throw new IllegalStateException("Depth engine is not installed in this ROM build", missing);
        }
        if (result == null) throw new IllegalStateException("Depth engine did not respond");
        String error = result.getString("error");
        if (error != null) throw new IllegalStateException("Depth engine: " + error);
        byte[] depth = result.getByteArray("depth");
        BitmapFactory.Options bounds = new BitmapFactory.Options();
        bounds.inJustDecodeBounds = true;
        if (depth != null) BitmapFactory.decodeByteArray(depth, 0, depth.length, bounds);
        if (depth == null || bounds.outWidth != SIZE || bounds.outHeight != SIZE)
            throw new IllegalStateException("Depth engine returned an invalid depth map");
        android.util.Log.i("Dressroom-Advanced", "Live depth: " + result.getString("info", ""));
        return depth;
    }
}
