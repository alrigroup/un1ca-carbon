package io.mesalabs.unica.ota;

import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.app.job.JobInfo;
import android.app.job.JobParameters;
import android.app.job.JobScheduler;
import android.app.job.JobService;
import android.content.ComponentName;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import java.util.Locale;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import org.json.JSONObject;

/**
 * Periodic (12h) background OTA update checker for UN1CA Carbon IX.
 * Check-only: posts a One UI-style notification when a newer signed update is
 * published, with zero silent download or installation.
 */
public final class OtaCheckJobService extends JobService {
    static final int JOB_ID = 42091;
    static final int NOTIF_ID = 42092;
    static final String CHANNEL_ID = "unica_ota_updates";
    private static final String PREFS = "unica_ota_prefs";
    private static final String KEY_LAST_NOTIFIED = "last_notified_key";
    private static final long INTERVAL_MS = 12L * 60L * 60L * 1000L; // 12 hours

    private ExecutorService executor;

    static void schedule(Context context) {
        if (context == null) return;
        try {
            JobScheduler js = (JobScheduler) context.getSystemService(Context.JOB_SCHEDULER_SERVICE);
            if (js == null) return;
            if (js.getPendingJob(JOB_ID) != null) return;

            ComponentName comp = new ComponentName(context, OtaCheckJobService.class);
            JobInfo job = new JobInfo.Builder(JOB_ID, comp)
                    .setRequiredNetworkType(JobInfo.NETWORK_TYPE_ANY)
                    .setPeriodic(INTERVAL_MS)
                    .setPersisted(true)
                    .build();
            js.schedule(job);
        } catch (Throwable ignored) {}
    }

    static void clearNotification(Context context) {
        if (context == null) return;
        try {
            NotificationManager nm = (NotificationManager) context.getSystemService(Context.NOTIFICATION_SERVICE);
            if (nm != null) {
                nm.cancel(NOTIF_ID);
            }
        } catch (Throwable ignored) {}
    }

    @Override
    public boolean onStartJob(final JobParameters params) {
        if (executor == null) {
            executor = Executors.newSingleThreadExecutor();
        }
        executor.execute(() -> {
            try {
                String url = OtaManifestClient.resolveManifestUrl();
                JSONObject manifest = OtaManifestClient.fetchManifest(url);
                String dev = safeProp("ro.unica.device");
                if (dev.isEmpty()) dev = "dm1q";
                String ver = safeProp("ro.unica.version");
                long ts = parseLongSafe(safeProp("ro.unica.timestamp"), 0L);

                OtaManifestClient.Release best = OtaManifestClient.selectBestUpdate(manifest, dev, ver, ts);
                if (best != null) {
                    String notifyKey = !best.id.isEmpty() ? best.id : Long.toString(best.datetime);
                    SharedPreferences prefs = getSharedPreferences(PREFS, Context.MODE_PRIVATE);
                    String lastKey = prefs.getString(KEY_LAST_NOTIFIED, "");
                    if (!notifyKey.equals(lastKey)) {
                        postNotification(best);
                        prefs.edit().putString(KEY_LAST_NOTIFIED, notifyKey).apply();
                    }
                }
            } catch (Throwable ignored) {
                // Silent retry on next scheduled 12h window.
            } finally {
                jobFinished(params, false);
            }
        });
        return true;
    }

    @Override
    public boolean onStopJob(JobParameters params) {
        if (executor != null) {
            executor.shutdownNow();
            executor = null;
        }
        return false;
    }

    private void postNotification(OtaManifestClient.Release rel) {
        NotificationManager nm = (NotificationManager) getSystemService(Context.NOTIFICATION_SERVICE);
        if (nm == null) return;

        NotificationChannel ch = new NotificationChannel(
                CHANNEL_ID,
                "Atualizações de software",
                NotificationManager.IMPORTANCE_DEFAULT
        );
        ch.setDescription("Avisos quando uma nova versão da UN1CA Carbon IX estiver disponível.");
        nm.createNotificationChannel(ch);

        Intent intent = new Intent(this, OtaActivity.class);
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TOP);
        PendingIntent pi = PendingIntent.getActivity(
                this,
                0,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE
        );

        String ver = shortVersion(rel.version.isEmpty() ? rel.filename : rel.version);
        String body = rel.size > 0
                ? "UN1CA Carbon " + ver + " (" + formatBytes(rel.size) + ") pronta para baixar."
                : "UN1CA Carbon " + ver + " pronta para baixar.";

        Notification n = new Notification.Builder(this, CHANNEL_ID)
                .setSmallIcon(android.R.drawable.stat_sys_download_done)
                .setContentTitle("Atualização de software disponível")
                .setContentText(body)
                .setStyle(new Notification.BigTextStyle().bigText(body))
                .setAutoCancel(true)
                .setContentIntent(pi)
                .build();

        nm.notify(NOTIF_ID, n);
    }

    private static String safeProp(String key) {
        try {
            String v = OtaPackage.prop(key);
            return v == null ? "" : v.trim();
        } catch (Throwable ignored) {
            return "";
        }
    }

    private static long parseLongSafe(String s, long def) {
        try {
            return Long.parseLong(s.trim());
        } catch (Exception ignored) {
            return def;
        }
    }

    private static String shortVersion(String raw) {
        if (raw == null || raw.trim().isEmpty()) return "IX";
        String v = raw.trim();
        if (v.startsWith("UN1CA Carbon ")) {
            return v.substring("UN1CA Carbon ".length());
        }
        return v;
    }

    private static String formatBytes(long bytes) {
        if (bytes < 1024L) return bytes + " B";
        double kb = bytes / 1024.0;
        if (kb < 1024.0) return String.format(Locale.US, "%.0f KB", kb);
        double mb = kb / 1024.0;
        if (mb < 1024.0) return String.format(Locale.US, "%.0f MB", mb);
        return String.format(Locale.US, "%.1f GB", mb / 1024.0).replace('.', ',');
    }
}
