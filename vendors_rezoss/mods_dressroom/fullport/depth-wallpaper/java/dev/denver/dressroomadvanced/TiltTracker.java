// Copyright (c) 2026 Rezoss
// SPDX-License-Identifier: GPL-3.0-or-later
package dev.denver.dressroomadvanced;

import android.hardware.SensorManager;

/**
 * Relative device tilt in [-1, 1] from rotation-vector samples. A slowly following baseline makes
 * the current holding angle neutral, so an upright phone does not pin the effect at one extreme
 * (absolute pitch is about -90 degrees when the phone is held upright).
 */
final class TiltTracker {
    private static final float RANGE_RAD = .18f, BASELINE_FOLLOW = .004f, SMOOTHING = .18f;
    private final float[] rotation = new float[9], orientation = new float[3];
    private float basePitch, baseRoll, x, y;
    private boolean hasBase;

    void reset() { hasBase = false; x = y = 0f; }

    float x() { return x; }
    float y() { return y; }

    /** Returns true when the smoothed tilt changed noticeably. */
    boolean update(float[] rotationVector) {
        SensorManager.getRotationMatrixFromVector(rotation, rotationVector);
        SensorManager.getOrientation(rotation, orientation);
        float pitch = orientation[1], roll = orientation[2];
        if (!hasBase) { basePitch = pitch; baseRoll = roll; hasBase = true; }
        basePitch += (pitch - basePitch) * BASELINE_FOLLOW;
        baseRoll += (roll - baseRoll) * BASELINE_FOLLOW;
        float tx = clamp((roll - baseRoll) / RANGE_RAD), ty = clamp((pitch - basePitch) / RANGE_RAD);
        float nx = x + (tx - x) * SMOOTHING, ny = y + (ty - y) * SMOOTHING;
        boolean changed = Math.abs(nx - x) > .002f || Math.abs(ny - y) > .002f;
        x = nx; y = ny;
        return changed;
    }

    private static float clamp(float v) { return v < -1f ? -1f : (v > 1f ? 1f : v); }
}
