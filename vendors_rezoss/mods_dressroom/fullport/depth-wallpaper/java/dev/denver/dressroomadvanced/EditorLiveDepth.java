// Copyright (c) 2026 Rezoss
// SPDX-License-Identifier: GPL-3.0-or-later
package dev.denver.dressroomadvanced;

import android.content.Context;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Canvas;
import android.graphics.Matrix;
import android.graphics.Paint;
import android.graphics.RectF;
import android.graphics.drawable.BitmapDrawable;
import android.graphics.drawable.Drawable;
import android.hardware.Sensor;
import android.hardware.SensorEvent;
import android.hardware.SensorEventListener;
import android.hardware.SensorManager;
import android.os.Handler;
import android.os.Looper;
import android.view.View;
import android.widget.ImageView;
import java.lang.ref.WeakReference;

/**
 * Live effect preview inside the DressRoom editor: Samsung's CropImageView draws the wallpaper
 * normally, then {@link #draw} overlays the same image through the depth mesh shifted by device
 * tilt. Clock and widget views are separate and draw on top, and {@link #applyShift} moves the
 * editor subject clip by the same amount so occlusion stays aligned while tilting.
 */
final class EditorLiveDepth {
    private static float strength = DepthMesh.DEFAULT_STRENGTH;
    private static final Paint paint = new Paint(Paint.ANTI_ALIAS_FLAG | Paint.FILTER_BITMAP_FLAG);
    private static final TiltTracker tracker = new TiltTracker();
    private static WeakReference<View> target = new WeakReference<>(null);
    private static DepthMesh mesh;
    private static SensorManager sensors;
    private static Sensor sensor;
    private static boolean listening, held;

    private static final SensorEventListener listener = new SensorEventListener() {
        @Override public void onSensorChanged(SensorEvent event) {
            View view = target.get();
            if (view == null || mesh == null || !view.isAttachedToWindow()) { stop(); return; }
            if (tracker.update(event.values)) view.postInvalidateOnAnimation();
        }
        @Override public void onAccuracyChanged(Sensor sensor, int accuracy) {}
    };

    private EditorLiveDepth() {}

    /** Starts the preview on the editor wallpaper view. Main thread. */
    static void start(View crop, byte[] depthPng, byte[] maskPng) { start(crop, depthPng, maskPng, null); }

    /** platePng is ignored (legacy Object Eraser clean plate; the rigid single mesh is used). */
    static void start(View crop, byte[] depthPng, byte[] maskPng, byte[] platePng) {
        stop();
        if (crop == null || depthPng == null) return;
        Bitmap depth = BitmapFactory.decodeByteArray(depthPng, 0, depthPng.length);
        Bitmap mask = maskPng == null ? null : BitmapFactory.decodeByteArray(maskPng, 0, maskPng.length);
        try {
            mesh = DepthMesh.create(depth, mask);
        } finally {
            if (depth != null) depth.recycle();
            if (mask != null) mask.recycle();
        }
        target = new WeakReference<>(crop);
        tracker.reset();
        Context context = crop.getContext();
        sensors = context.getSystemService(SensorManager.class);
        sensor = sensors == null ? null : sensors.getDefaultSensor(Sensor.TYPE_GAME_ROTATION_VECTOR);
        if (sensor == null && sensors != null) sensor = sensors.getDefaultSensor(Sensor.TYPE_ROTATION_VECTOR);
        held = false;
        listen();
        crop.invalidate();
        LiveEffectMenu.activated(true);
    }

    private static void listen() {
        if (sensor != null && sensors != null && !listening)
            listening = sensors.registerListener(listener, sensor, SensorManager.SENSOR_DELAY_GAME,
                    new Handler(Looper.getMainLooper()));
    }

    /**
     * Native Apply: freeze the preview at its current offset so tilt updates do not keep
     * re-recording the wallpaper view while Samsung redraws and snapshots the editor.
     */
    static void hold(boolean value) {
        if (held == value) return;
        held = value;
        if (value) {
            if (listening && sensors != null) sensors.unregisterListener(listener);
            listening = false;
        } else if (mesh != null) listen();
    }

    static void stop() {
        if (listening && sensors != null) sensors.unregisterListener(listener);
        listening = false;
        held = false;
        mesh = null;
        tracker.reset();
        View old = target.get();
        target = new WeakReference<>(null);
        if (old != null) { old.invalidate(); LiveEffectMenu.activated(false); }
    }

    static boolean active() { return mesh != null && target.get() != null; }

    /** Advanced > Depth "Depth strength" slider (0..MAX_STRENGTH); applies to the running preview at once. */
    static void setStrength(float value) {
        strength = DepthMesh.strength(value);
        View view = target.get();
        if (view != null) view.postInvalidateOnAnimation();
    }

    /** Shift of one depth unit in view pixels (width-based on both axes, like the lock screen). */
    private static float unit(View view) { return DepthMesh.SHIFT * strength * view.getWidth(); }

    /** Called by the patched CropImageView.draw after Samsung's own drawing. */
    static void draw(View view, Canvas canvas) {
        DepthMesh active = mesh;
        if (active == null || view != target.get()) return;
        // Never stop (invalidate + Samsung menu update) while a frame is being recorded.
        if (!view.isAttachedToWindow()) { new Handler(Looper.getMainLooper()).post(EditorLiveDepth::stop); return; }
        float unit = unit(view), ux = tracker.x() * unit, uy = tracker.y() * unit;
        if (ux == 0 && uy == 0) return;
        if (!(view instanceof ImageView image)) return;
        Drawable drawable = image.getDrawable();
        if (!(drawable instanceof BitmapDrawable bitmapDrawable)) return;
        Bitmap bitmap = bitmapDrawable.getBitmap();
        if (bitmap == null || bitmap.isRecycled() || drawable.getBounds().isEmpty()) return;
        // Same mapping ImageView.onDraw uses: padding, image matrix, drawable bounds.
        Matrix toView = new Matrix();
        toView.setRectToRect(new RectF(0, 0, bitmap.getWidth(), bitmap.getHeight()),
                new RectF(drawable.getBounds()), Matrix.ScaleToFit.FILL);
        toView.postConcat(image.getImageMatrix());
        toView.postTranslate(image.getPaddingLeft(), image.getPaddingTop());
        int save = canvas.save();
        try {
            canvas.clipRect(image.getPaddingLeft(), image.getPaddingTop(),
                    view.getWidth() - image.getPaddingRight(), view.getHeight() - image.getPaddingBottom());
            active.draw(canvas, bitmap, toView, ux, uy, paint);
        } catch (RuntimeException failure) {
            android.util.Log.w("Dressroom-Advanced", "Live effect preview frame skipped", failure);
        } finally {
            canvas.restoreToCount(save);
        }
    }

    /** Moves an editor subject transform (global coordinates) with the previewed subject. */
    static void applyShift(View view, Matrix global) {
        DepthMesh active = mesh;
        if (active == null || view != target.get() || global == null) return;
        float subject = active.subjectOffset * unit(view);
        float[] shift = {tracker.x() * subject, tracker.y() * subject};
        Matrix toGlobal = new Matrix();
        view.transformMatrixToGlobal(toGlobal);
        toGlobal.mapVectors(shift);
        global.postTranslate(shift[0], shift[1]);
    }
}
