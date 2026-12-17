// Copyright (c) 2026 Rezoss
// SPDX-License-Identifier: GPL-3.0-or-later
package io.mesalabs.dressroom.depth;

import java.util.Arrays;

/** Turns raw model output into a render-ready 0..1 near-ness map. */
final class DepthMap {
    private DepthMap() {}

    /**
     * Robust normalisation (2..98 percentile), then a small max-filter so foreground edges
     * grow into the background (mesh stretching lands on the background side), then blur.
     */
    static float[] prepare(float[] raw, int w, int h) {
        float[] sorted = Arrays.copyOf(raw, raw.length);
        Arrays.sort(sorted);
        float lo = sorted[(int) (sorted.length * 0.02f)];
        float hi = sorted[(int) (sorted.length * 0.98f)];
        float range = Math.max(hi - lo, 1e-6f);
        float[] d = new float[raw.length];
        for (int i = 0; i < raw.length; i++) d[i] = clamp((raw[i] - lo) / range);
        d = maxFilter(d, w, h, 3);
        d = boxBlur(d, w, h, 2);
        d = boxBlur(d, w, h, 2);
        return d;
    }

    /** Mean near-ness, used as the zero-parallax (focus) plane. */
    static float focus(float[] d) {
        double s = 0;
        for (float v : d) s += v;
        return (float) (s / d.length);
    }

    private static float clamp(float v) { return v < 0 ? 0 : (v > 1 ? 1 : v); }

    private static float[] maxFilter(float[] src, int w, int h, int r) {
        float[] tmp = new float[src.length], out = new float[src.length];
        for (int y = 0; y < h; y++)
            for (int x = 0; x < w; x++) {
                float m = 0;
                for (int k = Math.max(0, x - r); k <= Math.min(w - 1, x + r); k++) m = Math.max(m, src[y * w + k]);
                tmp[y * w + x] = m;
            }
        for (int y = 0; y < h; y++)
            for (int x = 0; x < w; x++) {
                float m = 0;
                for (int k = Math.max(0, y - r); k <= Math.min(h - 1, y + r); k++) m = Math.max(m, tmp[k * w + x]);
                out[y * w + x] = m;
            }
        return out;
    }

    private static float[] boxBlur(float[] src, int w, int h, int r) {
        float[] tmp = new float[src.length], out = new float[src.length];
        for (int y = 0; y < h; y++)
            for (int x = 0; x < w; x++) {
                float s = 0; int n = 0;
                for (int k = Math.max(0, x - r); k <= Math.min(w - 1, x + r); k++) { s += src[y * w + k]; n++; }
                tmp[y * w + x] = s / n;
            }
        for (int y = 0; y < h; y++)
            for (int x = 0; x < w; x++) {
                float s = 0; int n = 0;
                for (int k = Math.max(0, y - r); k <= Math.min(h - 1, y + r); k++) { s += tmp[k * w + x]; n++; }
                out[y * w + x] = s / n;
            }
        return out;
    }
}
