package dev.denver.dressroomadvanced;

import android.app.WallpaperManager;
import android.content.Context;
import android.content.Intent;
import android.database.ContentObserver;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Canvas;
import android.graphics.Color;
import android.graphics.Matrix;
import android.graphics.Paint;
import android.graphics.PorterDuff;
import android.graphics.PorterDuffXfermode;
import android.graphics.Rect;
import android.graphics.RectF;
import android.graphics.drawable.BitmapDrawable;
import android.graphics.drawable.Drawable;
import android.hardware.Sensor;
import android.hardware.SensorEvent;
import android.hardware.SensorEventListener;
import android.hardware.SensorManager;
import android.net.Uri;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.os.PowerManager;
import android.util.Log;

import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.security.MessageDigest;
import java.util.LinkedHashMap;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

/** Explicit callbacks from Samsung's layered renderer and wallpaper command endpoint. */
public final class NativeWallpaper {
    private static final String TAG = "Dressroom-Advanced";
    private static final Uri SETTINGS = Uri.parse("content://io.mesalabs.unica.dressroomadvanced.settings");
    private static final Uri SETTINGS_MASKS = Uri.parse("content://io.mesalabs.unica.dressroomadvanced.settings/masks");
    private static final int MAX_MASK_BYTES = 16 * 1024 * 1024;
    private static final int MAX_PIXELS = 8 * 1024 * 1024;
    private static final float MAX_TILT_SHIFT = .025f;
    private static final ThreadLocal<Pass> pass = new ThreadLocal<>();
    private static final LinkedHashMap<String, WallpaperMotionChannel.Sink> clients = new LinkedHashMap<>();
    private static final WallpaperMotionPacket.Frame[] latest = new WallpaperMotionPacket.Frame[WallpaperMotionPacket.SLOTS];
    private static final Handler main = new Handler(Looper.getMainLooper());
    private static final ExecutorService loader = Executors.newSingleThreadExecutor(r -> {
        Thread thread = new Thread(r, "Dressroom-wallpaper-profile");
        thread.setPriority(Thread.MIN_PRIORITY);
        return thread;
    });
    private static boolean signalled, observerRegistered, sensorRegistered;
    private static Context appContext;
    private static ContentObserver settingsObserver;
    private static SensorManager sensorManager;
    private static Sensor tiltSensor;
    private static volatile float tiltX, tiltY;
    private static final TiltTracker tracker = new TiltTracker();
    /** Lock-screen engine of the pinned SpriteWallpaper build; redrawn on tilt for the Live effect. */
    private static java.lang.ref.WeakReference<Object> liveEngine = new java.lang.ref.WeakReference<>(null);
    private static java.lang.reflect.Method engineReady, engineHolder, engineDraw;
    private static boolean redrawQueued;
    private static volatile Profile profile;
    private static String requestedProfile = "";
    private static Bitmap cutout;
    private static Canvas cutoutCanvas;
    private static int cutoutWidth, cutoutHeight;
    private static final Paint cutoutPaint = new Paint(Paint.ANTI_ALIAS_FLAG | Paint.FILTER_BITMAP_FLAG);
    private static final Paint maskPaint = new Paint(Paint.ANTI_ALIAS_FLAG | Paint.FILTER_BITMAP_FLAG);
    private static final Paint meshPaint = new Paint(Paint.ANTI_ALIAS_FLAG | Paint.FILTER_BITMAP_FLAG);
    private static final Runnable settled = () -> { signalled = false; signal(); };

    static { maskPaint.setXfermode(new PorterDuffXfermode(PorterDuff.Mode.DST_IN)); }

    private static final class Profile {
        final int wallpaper, orientation;
        final String digest;
        final Bitmap mask;
        /** Live effect: depth-displaced mesh from the on-device depth engine, else null. */
        final DepthMesh liveMesh;
        /** Live effect depth strength 0..1 (DressRoom Advanced > Depth slider). */
        final float strength;
        Profile(int wallpaper, int orientation, String digest, Bitmap mask, DepthMesh liveMesh,
                float strength) {
            this.wallpaper = wallpaper; this.orientation = orientation; this.digest = digest;
            this.mask = mask; this.liveMesh = liveMesh; this.strength = strength;
        }
        void recycle() {
            if (!mask.isRecycled()) mask.recycle();
        }
    }

    private static final class Pass {
        final int which, wallpaper;
        final Pass previous;
        Matrix imageMatrix;
        boolean captured;
        /** The full-screen image layer the mesh replaces; Samsung's layered wallpapers draw
         *  further layers (MASKED/OBJECT subject cutouts) through the same image-layer code. */
        Drawable background;
        Pass(int which, int wallpaper, Pass previous) {
            this.which = which; this.wallpaper = wallpaper; this.previous = previous;
        }
    }

    private NativeWallpaper() {}

    public static void begin(Object engine) {
        Pass previous = pass.get();
        pass.set(new Pass(0, -1, previous));
        try {
            int flags = ((Number) engine.getClass().getMethod("getWhich").invoke(engine)).intValue();
            int which = (flags & 2) == 0 ? flags : (flags & ~3) | 2;
            if ((which & 3) != 2) return;
            Context context = (Context) engine.getClass().getMethod("getAppContext").invoke(engine);
            int source = ((Number) engine.getClass().getMethod("getSourceWhich").invoke(engine)).intValue();
            int wallpaper = WallpaperManager.getInstance(context).getWallpaperId(source);
            int orientationValue = context.getResources().getConfiguration().orientation;
            pass.set(new Pass(which, wallpaper, previous));
            if (liveEngine.get() != engine) liveEngine = new java.lang.ref.WeakReference<>(engine);
            if (wallpaper >= 0) {
                prepareContext(context);
                requestProfile(context, wallpaper, orientationValue);
            }
        } catch (ReflectiveOperationException | RuntimeException failure) {
            Log.w(TAG, "Wallpaper frame identity unavailable", failure);
        }
    }

    public static void end() {
        Pass current = pass.get();
        if (current == null || current.previous == null) pass.remove();
        else pass.set(current.previous);
    }

    /** Capture the base transform immediately before the bitmap Drawable is drawn. */
    @SuppressWarnings("deprecation")
    public static void bitmap(Canvas canvas, Drawable drawable) {
        Pass identity = pass.get();
        if (identity != null && identity.captured && drawable != identity.background && canvas != null) {
            shiftForeground(identity, canvas);
            return;
        }
        if (identity == null || identity.captured || identity.which == 0 || canvas == null) return;
        identity.background = drawable;
        try {
            Matrix matrix = new Matrix();
            canvas.getMatrix(matrix);
            float[] values = new float[9];
            matrix.getValues(values);
            if (values[1] != 0 || values[3] != 0 || values[6] != 0 || values[7] != 0 || values[8] != 1
                    || canvas.getWidth() <= 0 || canvas.getHeight() <= 0) return;
            identity.imageMatrix = matrix;
            Profile active = profile;
            boolean matched;
            synchronized (NativeWallpaper.class) {
                matched = active != null && !active.mask.isRecycled()
                        && active.wallpaper == identity.wallpaper
                        && active.orientation == (appContext == null ? 0 : appContext.getResources().getConfiguration().orientation)
                        && drawable instanceof BitmapDrawable
                        && Math.abs((double) active.mask.getWidth() * canvas.getHeight()
                                / ((double) active.mask.getHeight() * canvas.getWidth()) - 1) < .01;
            }
            float sx, sy;
            if (active != null && active.liveMesh != null) {
                // Depth mesh: the subject moves by its own depth weight; both shifts derive from
                // one width-based unit, published as fractions of width and height.
                float unit = DepthMesh.SHIFT * active.strength * active.liveMesh.subjectOffset;
                sx = matched ? tiltX * unit : 0;
                sy = matched ? tiltY * unit * canvas.getWidth() / (float) canvas.getHeight() : 0;
            } else {
                sx = matched ? clamp(tiltX * MAX_TILT_SHIFT) : 0;
                sy = matched ? clamp(tiltY * MAX_TILT_SHIFT) : 0;
            }
            WallpaperMotionPacket.Frame frame = new WallpaperMotionPacket.Frame(0, identity.wallpaper,
                    identity.which, canvas.getWidth(), canvas.getHeight(), values[0], values[4],
                    values[2] / canvas.getWidth(), values[5] / canvas.getHeight(), sx, sy);
            if (frame.valid()) publish(frame);
        } catch (RuntimeException failure) {
            Log.w(TAG, "Wallpaper matrix unavailable", failure);
        }
        identity.captured = true;
    }

    /** Draw the masked foreground (or the Live effect depth mesh) with one identity and transform. */
    @SuppressWarnings("deprecation")
    public static void subject(Canvas canvas, Drawable drawable) {
        Pass identity = pass.get();
        if (identity == null || !identity.captured || identity.imageMatrix == null
                || canvas == null || !(drawable instanceof BitmapDrawable)
                || drawable != identity.background) return;
        int width = canvas.getWidth(), height = canvas.getHeight();
        if (width <= 0 || height <= 0) return;
        float dx = clamp(tiltX * MAX_TILT_SHIFT) * width;
        float dy = clamp(tiltY * MAX_TILT_SHIFT) * height;
        try {
            synchronized (NativeWallpaper.class) {
                Profile active = profile;
                int currentOrientation = appContext == null ? 0
                        : appContext.getResources().getConfiguration().orientation;
                if (active == null || active.mask.isRecycled()
                        || active.wallpaper != identity.wallpaper
                        || active.orientation != currentOrientation
                        || width <= 0 || height <= 0 || (long) width * height > MAX_PIXELS
                        || Math.abs((double) active.mask.getWidth() * height
                                / ((double) active.mask.getHeight() * width) - 1) >= .01) return;
                if (active.liveMesh != null) {
                    // The source image is already drawn underneath, so mesh edges never expose
                    // empty canvas. The canvas still carries imageMatrix (axis-aligned, checked in
                    // bitmap()), so convert the screen shift into drawable-local units.
                    if (tiltX == 0 && tiltY == 0) return;
                    Bitmap image = ((BitmapDrawable) drawable).getBitmap();
                    if (image == null || image.isRecycled()) return;
                    float[] m = new float[9];
                    identity.imageMatrix.getValues(m);
                    if (m[0] == 0 || m[4] == 0) return;
                    Matrix toLocal = new Matrix();
                    toLocal.setRectToRect(new RectF(0, 0, image.getWidth(), image.getHeight()),
                            new RectF(drawable.getBounds()), Matrix.ScaleToFit.FILL);
                    float unit = DepthMesh.SHIFT * active.strength * width;
                    float ux = tiltX * unit / m[0], uy = tiltY * unit / m[4];
                    active.liveMesh.draw(canvas, image, toLocal, ux, uy, meshPaint);
                    return;
                }
                if (dx == 0 && dy == 0) return;
                ensureCutout(width, height);
                cutout.eraseColor(Color.TRANSPARENT);
                cutoutCanvas.setMatrix(identity.imageMatrix);
                drawable.draw(cutoutCanvas);
                cutoutCanvas.setMatrix(new Matrix());
                cutoutCanvas.drawBitmap(active.mask, null, new Rect(0, 0, width, height), maskPaint);

                Matrix inverse = new Matrix();
                if (!identity.imageMatrix.invert(inverse)) return;
                Matrix screenShift = new Matrix();
                screenShift.setTranslate(dx, dy);
                Matrix bitmapMatrix = new Matrix();
                bitmapMatrix.setConcat(inverse, screenShift);
                canvas.drawBitmap(cutout, bitmapMatrix, cutoutPaint);
            }
        } catch (RuntimeException | OutOfMemoryError failure) {
            Log.w(TAG, "Depth parallax cutout skipped", failure);
        }
    }

    /**
     * Samsung layered wallpaper: a MASKED/OBJECT layer (the subject cut out by Samsung's own
     * mask) is drawn above the background. Move it by the same rigid subject shift as the depth
     * mesh so the two subject copies coincide. Called before that layer's Drawable.draw, inside
     * the layer's own save/restore, so the translation never leaks to other layers.
     */
    private static void shiftForeground(Pass identity, Canvas canvas) {
        Profile active = profile;
        if (active == null || active.liveMesh == null || active.wallpaper != identity.wallpaper
                || (tiltX == 0 && tiltY == 0)) return;
        float[] m = new float[9];
        Matrix matrix = new Matrix();
        canvas.getMatrix(matrix);
        matrix.getValues(m);
        if (m[0] == 0 || m[4] == 0) return;
        float unit = DepthMesh.SHIFT * active.strength * canvas.getWidth() * active.liveMesh.subjectOffset;
        canvas.translate(tiltX * unit / m[0], tiltY * unit / m[4]);
    }

    private static void ensureCutout(int width, int height) {
        if (cutout != null && cutoutWidth == width && cutoutHeight == height) return;
        if (cutout != null) cutout.recycle();
        cutout = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888);
        cutoutCanvas = new Canvas(cutout);
        cutoutWidth = width; cutoutHeight = height;
    }

    private static synchronized void prepareContext(Context context) {
        Context app = context.getApplicationContext();
        appContext = app == null ? context : app;
        if (!observerRegistered) {
            settingsObserver = new ContentObserver(new Handler(Looper.getMainLooper())) {
                @Override public void onChange(boolean selfChange) {
                    synchronized (NativeWallpaper.class) {
                        Profile old = profile;
                        profile = null;
                        requestedProfile = "";
                        if (old != null) old.recycle();
                    }
                }
            };
            appContext.getContentResolver().registerContentObserver(SETTINGS, false, settingsObserver);
            observerRegistered = true;
            android.content.IntentFilter filter = new android.content.IntentFilter();
            filter.addAction(Intent.ACTION_SCREEN_OFF);
            filter.addAction(Intent.ACTION_SCREEN_ON);
            appContext.registerReceiver(new android.content.BroadcastReceiver() {
                @Override public void onReceive(Context receiverContext, android.content.Intent intent) {
                    if (Intent.ACTION_SCREEN_OFF.equals(intent.getAction())) stopSensor();
                    else if (profile != null) startSensor(appContext);
                }
            }, filter, Context.RECEIVER_NOT_EXPORTED);
        }
    }

    private static void requestProfile(Context context, int wallpaper, int orientationValue) {
        String key = wallpaper + ":" + orientationValue;
        synchronized (NativeWallpaper.class) {
            Profile current = profile;
            if (current != null && current.wallpaper == wallpaper && current.orientation == orientationValue) {
                startSensor(context);
                return;
            }
            if (key.equals(requestedProfile)) return;
            requestedProfile = key;
        }
        Context app = context.getApplicationContext();
        if (app == null) app = context;
        final Context source = app;
        loader.execute(() -> {
            Profile loaded = loadProfile(source, wallpaper, orientationValue);
            synchronized (NativeWallpaper.class) {
                if (!key.equals(requestedProfile)) {
                    if (loaded != null) loaded.recycle();
                    return;
                }
                Profile old = profile;
                profile = loaded;
                if (old != null && old != loaded) old.recycle();
                if (loaded != null) main.post(() -> startSensor(source));
                else stopSensor();
            }
        });
    }

    private static Profile loadProfile(Context context, int wallpaper, int orientationValue) {
        Bitmap mask = null, liveDepth = null;
        DepthMesh liveMesh = null;
        float strength = DepthMesh.DEFAULT_STRENGTH;
        try {
            Bundle identity = new Bundle();
            identity.putInt("wallpaperId", wallpaper);
            identity.putInt("layoutScreen", 0);
            identity.putInt("layoutOrientation", orientationValue);
            Bundle result = context.getContentResolver().call(SETTINGS, "readWallpaperDepth", null, identity);
            if (result == null || !result.getBoolean("depthEnabled")) return null;
            String digest = result.getString("depthMaskRef", "");
            if (!digest.matches("[0-9a-f]{64}")) return null;
            byte[] maskBytes = readProfileBlob(context, digest);
            if (maskBytes == null) return null;
            mask = BitmapFactory.decodeByteArray(maskBytes, 0, maskBytes.length);
            if (!validProfileBitmap(mask)) { if (mask != null) mask.recycle(); return null; }

            boolean liveEffect = result.getBoolean("experimentalLiveEffect");
            if (liveEffect) {
                String depthRef = result.getString("liveDepthRef", "");
                if (!depthRef.matches("[0-9a-f]{64}")) { mask.recycle(); return null; }
                byte[] depthBytes = readProfileBlob(context, depthRef);
                if (depthBytes == null) { mask.recycle(); return null; }
                liveDepth = BitmapFactory.decodeByteArray(depthBytes, 0, depthBytes.length);
                if (!validProfileBitmap(liveDepth)) {
                    mask.recycle();
                    if (liveDepth != null) liveDepth.recycle();
                    return null;
                }
                // Depth and mask share the editor's normalized source space.
                liveMesh = DepthMesh.create(liveDepth, mask);
                strength = DepthMesh.strength(result.getFloat("liveEffectStrength", Float.NaN));
                Log.i(TAG, "Live effect depth mesh loaded for wallpaper " + wallpaper
                        + " (rigid subjects)");
                liveDepth.recycle();
                liveDepth = null;
            }
            return new Profile(wallpaper, orientationValue, digest, mask, liveMesh, strength);
        } catch (Exception | LinkageError failure) {
            Log.w(TAG, "Depth wallpaper profile unavailable", failure);
            if (mask != null && !mask.isRecycled()) mask.recycle();
            if (liveDepth != null && !liveDepth.isRecycled()) liveDepth.recycle();
            return null;
        }
    }

    private static byte[] readProfileBlob(Context context, String digest) throws Exception {
        Uri uri = SETTINGS_MASKS.buildUpon().appendPath(digest).build();
        try (InputStream input = context.getContentResolver().openInputStream(uri);
                ByteArrayOutputStream output = new ByteArrayOutputStream()) {
            if (input == null) return null;
            byte[] chunk = new byte[16384]; int count;
            while ((count = input.read(chunk)) != -1) {
                if (output.size() + count > MAX_MASK_BYTES) return null;
                output.write(chunk, 0, count);
            }
            byte[] bytes = output.toByteArray();
            byte[] hash = MessageDigest.getInstance("SHA-256").digest(bytes);
            StringBuilder hex = new StringBuilder(64);
            for (byte b : hash) hex.append(Character.forDigit((b >>> 4) & 15, 16))
                    .append(Character.forDigit(b & 15, 16));
            return digest.equals(hex.toString()) ? bytes : null;
        }
    }

    private static boolean validProfileBitmap(Bitmap bitmap) {
        return bitmap != null && !bitmap.isRecycled() && bitmap.getWidth() > 0
                && bitmap.getHeight() > 0
                && (long) bitmap.getWidth() * bitmap.getHeight() <= MAX_PIXELS;
    }

    private static synchronized void startSensor(Context context) {
        PowerManager power = context.getSystemService(PowerManager.class);
        if (power != null && !power.isInteractive()) return;
        if (sensorManager == null) {
            sensorManager = context.getSystemService(SensorManager.class);
            if (sensorManager == null) return;
            tiltSensor = sensorManager.getDefaultSensor(Sensor.TYPE_GAME_ROTATION_VECTOR);
            if (tiltSensor == null) tiltSensor = sensorManager.getDefaultSensor(Sensor.TYPE_ROTATION_VECTOR);
            if (tiltSensor == null) return;
        }
        if (!sensorRegistered) {
            sensorRegistered = sensorManager.registerListener(sensorListener, tiltSensor,
                    SensorManager.SENSOR_DELAY_GAME, new Handler(Looper.getMainLooper()));
        }
    }

    private static synchronized void stopSensor() {
        if (sensorRegistered && sensorManager != null) sensorManager.unregisterListener(sensorListener);
        sensorRegistered = false;
        tracker.reset();
        tiltX = tiltY = 0;
    }

    private static final SensorEventListener sensorListener = new SensorEventListener() {
        @Override public void onSensorChanged(SensorEvent event) {
            if (event == null || event.values == null || profile == null) return;
            try {
                // Relative to a slowly following baseline: absolute pitch pinned the subject
                // at one extreme whenever the phone was held upright.
                boolean changed = tracker.update(event.values);
                tiltX = tracker.x();
                tiltY = tracker.y();
                Profile active = profile;
                if (changed && active != null && active.liveMesh != null) scheduleRedraw();
            } catch (RuntimeException ignored) { }
        }
        @Override public void onAccuracyChanged(Sensor sensor, int accuracy) { }
    };

    private static float clamp(float value) { return Math.max(-1f, Math.min(1f, value)); }

    /**
     * Static image wallpapers only redraw on events, so the depth mesh asks the engine for one
     * frame per vsync while the tilt changes (sensor runs on the main looper). Uses the engine's
     * own public draw entry (f3.a.b(SurfaceHolder)) gated by WallpaperService.Engine.isVisible().
     * (f3.a.d() is updateDarkModeFilter, true only when the filter changes - not a visibility check.)
     */
    private static void scheduleRedraw() {
        if (redrawQueued) return;
        redrawQueued = true;
        android.view.Choreographer.getInstance().postFrameCallback(time -> {
            redrawQueued = false;
            Object engine = liveEngine.get();
            if (engine == null) return;
            try {
                if (engineDraw == null) {
                    Class<?> type = engine.getClass();
                    engineReady = type.getMethod("isVisible");
                    engineHolder = type.getMethod("getSurfaceHolder");
                    engineDraw = type.getMethod("b", android.view.SurfaceHolder.class);
                }
                if (!Boolean.TRUE.equals(engineReady.invoke(engine))) return;
                Object holder = engineHolder.invoke(engine);
                if (holder != null) engineDraw.invoke(engine, holder);
            } catch (ReflectiveOperationException | RuntimeException failure) {
                Log.w(TAG, "Live effect redraw unavailable", failure);
                liveEngine = new java.lang.ref.WeakReference<>(null);
            }
        });
    }

    public static boolean command(String action, Bundle data) {
        if (!WallpaperMotionChannel.COMMAND.equals(action)) return false;
        if (data != null) try {
            accept(new WallpaperMotionChannel.Sink(data));
        } catch (Exception | LinkageError failure) {
            Log.w(TAG, "Wallpaper motion channel rejected", failure);
        }
        return true;
    }

    private static synchronized void accept(WallpaperMotionChannel.Sink sink) {
        WallpaperMotionChannel.Sink old = clients.remove(sink.key);
        if (old != null) old.close();
        if (clients.size() >= 4) clients.remove(clients.keySet().iterator().next()).close();
        clients.put(sink.key, sink);
        for (WallpaperMotionPacket.Frame frame : latest) if (frame != null) sink.write(frame);
        sink.signal();
    }

    private static synchronized void signal() {
        for (WallpaperMotionChannel.Sink sink : clients.values()) sink.signal();
    }

    private static synchronized void publish(WallpaperMotionPacket.Frame frame) {
        latest[WallpaperMotionPacket.slot(frame.which())] = frame;
        boolean changed = false;
        for (WallpaperMotionChannel.Sink sink : clients.values()) changed |= sink.write(frame);
        if (!changed) return;
        main.post(() -> {
            if (!signalled) { signalled = true; signal(); }
            main.removeCallbacks(settled);
            main.postDelayed(settled, 100);
        });
    }
}
