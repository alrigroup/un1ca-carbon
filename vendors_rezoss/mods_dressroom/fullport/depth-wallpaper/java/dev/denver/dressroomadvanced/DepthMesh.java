// Copyright (c) 2026 Rezoss
// SPDX-License-Identifier: GPL-3.0-or-later
package dev.denver.dressroomadvanced;

import android.graphics.Bitmap;
import android.graphics.BitmapShader;
import android.graphics.Canvas;
import android.graphics.Matrix;
import android.graphics.Paint;

/**
 * Depth-displaced image mesh for the Live effect ("rubber sheet" 2.5D parallax, same model as the
 * Depth Wallpaper Lab renderer).
 *
 * <p>The depth map comes from the on-device Depth Anything V2 engine (near = white). Every vertex
 * moves by {@code (depth - meanDepth) * unit} around a zero-parallax plane at the mean depth.
 * Each connected region of the Object Capture subject mask moves rigidly at its own mean depth so
 * faces never skew; the rigid area extends exactly one mesh cell past the outline and then blends
 * into the background over two cells. Cells are square (~10 px on a QHD+ screen), so the band of
 * background carried with a person stays about one cell wide. Weights fade to zero near the image
 * border so the sheet never pulls away from the screen edges. {@link #subjectOffset} is the
 * subject weight published as the subject motion so clock/widget occlusion follows the subject.
 */
final class DepthMesh {
    /** Columns; rows follow the source aspect so cells stay square. */
    static final int COLUMNS = 144;
    private static final int MAX_ROWS = 360;
    /** Shift per unit of (depth - mean) at strength 1, as a fraction of the view width. */
    static final float SHIFT = .045f;
    static final float DEFAULT_STRENGTH = .6f, MAX_STRENGTH = 3f;
    private static final float EDGE = .05f;
    private final int cols, rows;
    private final float[] weights, verts, texs;
    /**
     * Triangles of the rigid subject cells, drawn again on top so a folded background band (when
     * the depth model judges nearby background nearer than the subject) never covers the subject.
     */
    private short[] subjectIndices;
    private final Paint subjectPaint = new Paint(Paint.ANTI_ALIAS_FLAG | Paint.FILTER_BITMAP_FLAG);
    private Bitmap shaderBitmap;
    /** Masked subject depth minus the mean depth (its weight before edge fading). */
    final float subjectOffset;

    private DepthMesh(int cols, int rows, float subjectOffset) {
        this.cols = cols;
        this.rows = rows;
        this.subjectOffset = subjectOffset;
        weights = new float[(cols + 1) * (rows + 1)];
        verts = new float[(cols + 1) * (rows + 1) * 2];
        texs = new float[(cols + 1) * (rows + 1) * 2];
    }

    static float strength(float value) {
        return Float.isNaN(value) ? DEFAULT_STRENGTH : Math.max(0f, Math.min(MAX_STRENGTH, value));
    }

    /** depth: grayscale near-ness map; mask: subject alpha in the same normalized space, or null. */
    static DepthMesh create(Bitmap depth, Bitmap mask) {
        if (depth == null || depth.isRecycled() || depth.getWidth() < 2 || depth.getHeight() < 2)
            throw new IllegalArgumentException("Invalid live depth map");
        int dw = depth.getWidth(), dh = depth.getHeight();
        int[] px = new int[dw * dh];
        depth.getPixels(px, 0, dw, 0, 0, dw, dh);
        float[] d = new float[px.length];
        double sum = 0;
        for (int i = 0; i < px.length; i++) { d[i] = (px[i] & 0xff) / 255f; sum += d[i]; }
        float focus = (float) (sum / d.length);

        boolean hasMask = mask != null && !mask.isRecycled() && mask.getWidth() > 1 && mask.getHeight() > 1;
        int cols = COLUMNS;
        int rows = hasMask
                ? Math.max(16, Math.min(MAX_ROWS, Math.round(COLUMNS * mask.getHeight() / (float) mask.getWidth())))
                : COLUMNS;
        int nx = cols + 1, ny = rows + 1, count = nx * ny;
        float[] depthGrid = new float[count], maskGrid = new float[count];
        int[] maskPixels = null;
        int mw = 0, mh = 0;
        if (hasMask) {
            mw = mask.getWidth();
            mh = mask.getHeight();
            maskPixels = new int[mw * mh];
            mask.getPixels(maskPixels, 0, mw, 0, 0, mw, mh);
        }
        for (int gy = 0; gy < ny; gy++)
            for (int gx = 0; gx < nx; gx++) {
                float u = gx / (float) cols, v = gy / (float) rows;
                depthGrid[gy * nx + gx] = sample(d, dw, dh, u, v);
                if (hasMask) maskGrid[gy * nx + gx] = maskAt(maskPixels, mw, mh, u, v, cols, rows);
            }
        float[] finalDepth = blur(depthGrid, null, nx, ny, 3);
        float subjectOffset = 0f;
        float[] insideCells = null;
        if (hasMask) {
            float[] background = finalDepth;
            float[] grown = dilate(maskGrid, nx, ny, 1);
            int[] label = new int[count];
            int regions = labelRegions(grown, nx, ny, label);
            double[] regionSum = new double[regions + 1], regionWeight = new double[regions + 1];
            for (int i = 0; i < count; i++) {
                if (label[i] == 0) continue;
                double w = Math.max(maskGrid[i], .05f);
                regionSum[label[i]] += depthGrid[i] * w;
                regionWeight[label[i]] += w;
            }
            float[] solid = new float[count], inside = new float[count];
            double subjectSum = 0, weightSum = 0;
            for (int i = 0; i < count; i++) {
                if (label[i] == 0) continue;
                float level = (float) (regionSum[label[i]] / regionWeight[label[i]]);
                solid[i] = level;
                inside[i] = 1f;
                subjectSum += level * maskGrid[i];
                weightSum += maskGrid[i];
            }
            // Carry each region's level two cells outward and blend there, background side only;
            // every cell inside a region keeps exactly its region's constant depth.
            float[] carry = blur(solid, inside, nx, ny, 2);
            float[] soft = blur(inside, null, nx, ny, 2);
            finalDepth = new float[count];
            for (int i = 0; i < count; i++) {
                float m = inside[i] > 0 ? 1f : Math.max(0f, Math.min(1f, soft[i] * 2f));
                float level = inside[i] > 0 ? solid[i] : carry[i];
                finalDepth[i] = background[i] + (level - background[i]) * m;
            }
            if (weightSum > 4) subjectOffset = (float) (subjectSum / weightSum) - focus;
            insideCells = inside;
        }
        DepthMesh mesh = new DepthMesh(cols, rows, subjectOffset);
        if (insideCells != null) mesh.subjectIndices = subjectTriangles(insideCells, cols, rows);
        for (int gy = 0; gy < ny; gy++)
            for (int gx = 0; gx < nx; gx++) {
                float u = gx / (float) cols, v = gy / (float) rows;
                float edge = Math.min(Math.min(u, 1 - u), Math.min(v, 1 - v)) / EDGE;
                edge = Math.max(0f, Math.min(1f, edge));
                edge = edge * edge * (3 - 2 * edge);
                // Subjects move uniformly even at the screen edge, so Samsung's own subject
                // cutout layer (shifted rigidly) stays aligned with them.
                if (insideCells != null && insideCells[gy * nx + gx] > 0) edge = 1f;
                mesh.weights[gy * nx + gx] = (finalDepth[gy * nx + gx] - focus) * edge;
            }
        return mesh;
    }

    /**
     * Draws {@code image} through the mesh. {@code toCanvas} maps image pixels into the canvas'
     * current coordinate space; (ux, uy) is the shift of one depth unit in those coordinates.
     */
    void draw(Canvas canvas, Bitmap image, Matrix toCanvas, float ux, float uy, Paint paint) {
        float iw = image.getWidth(), ih = image.getHeight();
        int nx = cols + 1;
        for (int gy = 0, k = 0; gy <= rows; gy++)
            for (int gx = 0; gx < nx; gx++, k++) {
                texs[2 * k] = verts[2 * k] = gx * iw / cols;
                texs[2 * k + 1] = verts[2 * k + 1] = gy * ih / rows;
            }
        toCanvas.mapPoints(verts);
        for (int k = 0; k < weights.length; k++) {
            verts[2 * k] += ux * weights[k];
            verts[2 * k + 1] += uy * weights[k];
        }
        canvas.drawBitmapMesh(image, cols, rows, verts, 0, null, 0, paint);
        if (subjectIndices == null || subjectIndices.length == 0) return;
        if (shaderBitmap != image) {
            subjectPaint.setShader(new BitmapShader(image, android.graphics.Shader.TileMode.CLAMP,
                    android.graphics.Shader.TileMode.CLAMP));
            shaderBitmap = image;
        }
        canvas.drawVertices(Canvas.VertexMode.TRIANGLES, verts.length, verts, 0, texs, 0,
                null, 0, subjectIndices, 0, subjectIndices.length, subjectPaint);
    }

    /** Two triangles per cell whose four corners are all inside a rigid subject region. */
    private static short[] subjectTriangles(float[] inside, int cols, int rows) {
        int nx = cols + 1;
        java.util.ArrayList<Integer> list = new java.util.ArrayList<>();
        for (int y = 0; y < rows; y++)
            for (int x = 0; x < cols; x++) {
                int a = y * nx + x, b = a + 1, c = a + nx, d = c + 1;
                if (inside[a] <= 0 || inside[b] <= 0 || inside[c] <= 0 || inside[d] <= 0) continue;
                list.add(a); list.add(c); list.add(b);
                list.add(b); list.add(c); list.add(d);
            }
        short[] out = new short[list.size()];
        // Vertex indices fit in 16 bits unsigned (<= 145 x 361); Skia reads them as uint16.
        for (int i = 0; i < out.length; i++) out[i] = (short) (int) list.get(i);
        return out;
    }

    /** 4-connected regions where the grown mask is set; returns the region count, labels 1..n. */
    private static int labelRegions(float[] grown, int nx, int ny, int[] label) {
        int regions = 0;
        int[] queue = new int[nx * ny];
        for (int start = 0; start < nx * ny; start++) {
            if (label[start] != 0 || grown[start] < .35f) continue;
            regions++;
            int head = 0, tail = 0;
            queue[tail++] = start;
            label[start] = regions;
            while (head < tail) {
                int i = queue[head++], x = i % nx, y = i / nx;
                int[] next = {x > 0 ? i - 1 : -1, x < nx - 1 ? i + 1 : -1, y > 0 ? i - nx : -1, y < ny - 1 ? i + nx : -1};
                for (int j : next)
                    if (j >= 0 && label[j] == 0 && grown[j] >= .35f) { label[j] = regions; queue[tail++] = j; }
            }
        }
        return regions;
    }

    /** Subject alpha averaged over the mesh cell around (u, v). */
    private static float maskAt(int[] px, int mw, int mh, float u, float v, int cols, int rows) {
        int cx = Math.round(u * (mw - 1)), cy = Math.round(v * (mh - 1));
        int rx = Math.max(1, mw / (cols * 2)), ry = Math.max(1, mh / (rows * 2));
        float total = 0;
        int count = 0;
        for (int dy = -1; dy <= 1; dy++)
            for (int dx = -1; dx <= 1; dx++) {
                int x = Math.max(0, Math.min(mw - 1, cx + dx * rx));
                int y = Math.max(0, Math.min(mh - 1, cy + dy * ry));
                total += (px[y * mw + x] >>> 24) / 255f;
                count++;
            }
        return total / count;
    }

    private static float[] dilate(float[] src, int nx, int ny, int r) {
        float[] tmp = new float[src.length], out = new float[src.length];
        for (int y = 0; y < ny; y++)
            for (int x = 0; x < nx; x++) {
                float m = 0;
                for (int k = Math.max(0, x - r); k <= Math.min(nx - 1, x + r); k++) m = Math.max(m, src[y * nx + k]);
                tmp[y * nx + x] = m;
            }
        for (int y = 0; y < ny; y++)
            for (int x = 0; x < nx; x++) {
                float m = 0;
                for (int k = Math.max(0, y - r); k <= Math.min(ny - 1, y + r); k++) m = Math.max(m, tmp[k * nx + x]);
                out[y * nx + x] = m;
            }
        return out;
    }

    /** Box blur; with a weight grid it is a normalized (weight-masked) average. */
    private static float[] blur(float[] src, float[] weight, int nx, int ny, int r) {
        float[] value = new float[src.length], norm = new float[src.length];
        for (int i = 0; i < src.length; i++) {
            float w = weight == null ? 1f : Math.max(0f, weight[i]);
            value[i] = src[i] * w;
            norm[i] = w;
        }
        for (int pass = 0; pass < 2; pass++) {
            float[] v2 = new float[src.length], n2 = new float[src.length];
            for (int y = 0; y < ny; y++)
                for (int x = 0; x < nx; x++) {
                    float sv = 0, sn = 0;
                    for (int k = -r; k <= r; k++) {
                        int xx = pass == 0 ? Math.max(0, Math.min(nx - 1, x + k)) : x;
                        int yy = pass == 1 ? Math.max(0, Math.min(ny - 1, y + k)) : y;
                        sv += value[yy * nx + xx];
                        sn += norm[yy * nx + xx];
                    }
                    v2[y * nx + x] = sv;
                    n2[y * nx + x] = sn;
                }
            value = v2;
            norm = n2;
        }
        float[] out = new float[src.length];
        for (int i = 0; i < src.length; i++) out[i] = norm[i] > 1e-4f ? value[i] / norm[i] : src[i];
        return out;
    }

    private static float sample(float[] d, int w, int h, float u, float v) {
        float x = Math.max(0, Math.min(w - 1, u * (w - 1))), y = Math.max(0, Math.min(h - 1, v * (h - 1)));
        int x0 = (int) x, y0 = (int) y, x1 = Math.min(w - 1, x0 + 1), y1 = Math.min(h - 1, y0 + 1);
        float fx = x - x0, fy = y - y0;
        float top = d[y0 * w + x0] * (1 - fx) + d[y0 * w + x1] * fx;
        float bottom = d[y1 * w + x0] * (1 - fx) + d[y1 * w + x1] * fx;
        return top * (1 - fy) + bottom * fy;
    }
}
