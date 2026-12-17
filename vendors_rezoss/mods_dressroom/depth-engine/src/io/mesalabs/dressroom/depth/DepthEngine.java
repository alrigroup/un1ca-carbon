// Copyright (c) 2026 Rezoss
// SPDX-License-Identifier: GPL-3.0-or-later
package io.mesalabs.dressroom.depth;

import android.content.Context;
import android.util.Log;
import java.io.File;
import java.io.IOException;

/** Depth Anything V2 Small (518x518, A16W8, SM8550 HTP cache) through the bundled QAIRT SNPE. */
final class DepthEngine {
    static final int SIZE = 518;
    static final String TAG = "DressroomDepth";
    /** Installed read-only by the ROM build; SNPE reads it in place. */
    static final File DLC = new File("/system/etc/dressroom-depth/da2s_518_a16w8_sm8550.dlc");
    private static DepthEngine instance;

    private final long handle;
    final String info;

    private DepthEngine(long handle, String info) { this.handle = handle; this.info = info; }

    static synchronized DepthEngine get(Context context) throws IOException {
        if (instance != null) return instance;
        String libDir = context.getApplicationInfo().nativeLibraryDir;
        System.load(new File(libDir, "libdressroomdepth_jni.so").getAbsolutePath());
        File dlc = model(context);
        if (dlc == null) throw new IOException("Depth model missing: " + DLC);
        long h = nativeCreate(libDir, dlc.getAbsolutePath(), true);
        String info = nativeInfo();
        Log.i(TAG, "engine: " + info);
        if (h == 0) throw new IOException("SNPE init failed: " + info);
        instance = new DepthEngine(h, info);
        return instance;
    }

    /** ROM location first; a private copy allows testing the engine as an updated/user app. */
    static File model(Context context) {
        if (DLC.isFile()) return DLC;
        File local = new File(context.getFilesDir(), DLC.getName());
        return local.isFile() ? local : null;
    }

    /** rgb: SIZE*SIZE*3 floats (RGB 0..1, NHWC). Returns raw relative inverse depth. */
    synchronized float[] infer(float[] rgb) throws IOException {
        float[] out = new float[SIZE * SIZE];
        int rc = nativeRun(handle, rgb, out);
        if (rc != 0) throw new IOException("inference failed rc=" + rc + ": " + nativeInfo());
        return out;
    }

    private static native long nativeCreate(String libDir, String dlcPath, boolean allowDsp);
    private static native String nativeInfo();
    private static native int nativeRun(long handle, float[] in, float[] out);
}
