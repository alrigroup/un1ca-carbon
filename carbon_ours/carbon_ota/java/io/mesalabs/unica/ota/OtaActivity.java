package io.mesalabs.unica.ota;

import android.animation.ValueAnimator;
import android.app.Activity;
import android.app.AlertDialog;
import android.content.Context;
import android.content.Intent;
import android.content.res.Configuration;
import android.graphics.Canvas;
import android.graphics.Color;
import android.graphics.Paint;
import android.graphics.Path;
import android.graphics.RectF;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.net.Uri;
import android.os.Bundle;
import android.os.PowerManager;
import android.system.Os;
import android.util.TypedValue;
import android.view.Gravity;
import android.view.MenuItem;
import android.view.View;
import android.view.ViewGroup;
import android.view.Window;
import android.view.animation.DecelerateInterpolator;
import android.view.animation.LinearInterpolator;
import android.widget.Button;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
import android.widget.PopupMenu;
import android.widget.ScrollView;
import android.widget.TextView;
import android.widget.Toast;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.lang.reflect.Method;
import java.nio.charset.StandardCharsets;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.Locale;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.atomic.AtomicBoolean;
import org.json.JSONObject;

/**
 * UN1CA Carbon IX — One UI 9.0 × Carbon Monochrome OTA Updater (dm1q).
 * Clean single-focus state views with 120Hz CarbonRingView animations.
 */
public final class OtaActivity extends Activity {
    private static final int PICK_ZIP_REQUEST = 4201;
    private static final int MENU_LOCAL_ZIP = 1;
    private static final int MENU_DELETE_OLD_ZIP = 2;
    private static final File REQUEST_DIR = new File("/data/misc/unica_ota/request");
    private static final File ZIP_FILE = new File(REQUEST_DIR, "update.zip");
    private static final File ID_FILE = new File(REQUEST_DIR, "id");
    private static final File RESPONSE_FILE = new File("/data/misc/unica_ota/staged/response");
    private static final long STAGING_TIMEOUT_MS = 600_000L;
    private static final long MIN_SCAN_DISPLAY_MS = 950L;

    private final ExecutorService worker = Executors.newSingleThreadExecutor();
    private final AtomicBoolean cancelled = new AtomicBoolean(false);

    private boolean busy;
    private boolean verifiedReady;
    private boolean cleanupPromptShown;
    private OtaManifestClient.Release pendingRelease;
    private String readyVersionLabel = "";

    private boolean darkMode;
    private int bgColor;
    private int cardColor;
    private int cardBorder;
    private int dividerColor;
    private int textMain;
    private int textSecondary;
    private int textMuted;
    private int ctaBg;
    private int ctaFg;
    private int pillSecBg;
    private int pillSecFg;
    private int trackColor;
    private int orbitColor;
    private int okColor;
    private int okBg;
    private int warnColor;
    private int warnBg;
    private int errColor;
    private int errBg;

    private TextView menuBtn;
    private LinearLayout stateHost;
    private CarbonRingView activeRingView;
    private TextView downloadTitleView;
    private TextView downloadSubView;
    private View downloadBarFill;
    private int downloadBarWidthPx;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        requestWindowFeature(Window.FEATURE_NO_TITLE);
        super.onCreate(savedInstanceState);
        initPalette();

        Window window = getWindow();
        if (window != null) {
            window.setStatusBarColor(bgColor);
            window.setNavigationBarColor(bgColor);
            View decor = window.getDecorView();
            if (!darkMode) {
                decor.setSystemUiVisibility(
                        View.SYSTEM_UI_FLAG_LIGHT_STATUS_BAR | View.SYSTEM_UI_FLAG_LIGHT_NAVIGATION_BAR);
            }
        }

        setContentView(buildRoot());
        OtaCheckJobService.schedule(this);
        OtaCheckJobService.clearNotification(this);
        checkForUpdates();
    }

    @Override
    protected void onResume() {
        super.onResume();
        if (!busy && verifiedReady && !ZIP_FILE.exists()) {
            verifiedReady = false;
        }
    }

    @Override
    protected void onDestroy() {
        stopActiveRing();
        cancelled.set(true);
        worker.shutdownNow();
        super.onDestroy();
    }

    private void initPalette() {
        int mode = getResources().getConfiguration().uiMode & Configuration.UI_MODE_NIGHT_MASK;
        darkMode = mode == Configuration.UI_MODE_NIGHT_YES;
        if (darkMode) {
            bgColor = Color.parseColor("#000000");
            cardColor = Color.parseColor("#111114");
            cardBorder = Color.parseColor("#14FFFFFF");
            dividerColor = Color.parseColor("#14FFFFFF");
            textMain = Color.parseColor("#FAFAFA");
            textSecondary = Color.parseColor("#A1A1AA");
            textMuted = Color.parseColor("#63636B");
            ctaBg = Color.parseColor("#FAFAFA");
            ctaFg = Color.parseColor("#09090B");
            pillSecBg = Color.parseColor("#1C1C20");
            pillSecFg = Color.parseColor("#FAFAFA");
            trackColor = Color.parseColor("#1CFFFFFF");
            orbitColor = Color.parseColor("#0FFFFFFF");
            okColor = Color.parseColor("#22C55E");
            okBg = Color.parseColor("#1F22C55E");
            warnColor = Color.parseColor("#F59E0B");
            warnBg = Color.parseColor("#1AF59E0B");
            errColor = Color.parseColor("#EF4444");
            errBg = Color.parseColor("#1AEF4444");
        } else {
            bgColor = Color.parseColor("#F5F5F7");
            cardColor = Color.parseColor("#FFFFFF");
            cardBorder = Color.parseColor("#1409090B");
            dividerColor = Color.parseColor("#1209090B");
            textMain = Color.parseColor("#09090B");
            textSecondary = Color.parseColor("#52525B");
            textMuted = Color.parseColor("#8E8E96");
            ctaBg = Color.parseColor("#09090B");
            ctaFg = Color.parseColor("#FAFAFA");
            pillSecBg = Color.parseColor("#E8E8EC");
            pillSecFg = Color.parseColor("#09090B");
            trackColor = Color.parseColor("#1709090B");
            orbitColor = Color.parseColor("#0D09090B");
            okColor = Color.parseColor("#16A34A");
            okBg = Color.parseColor("#1A16A34A");
            warnColor = Color.parseColor("#B45309");
            warnBg = Color.parseColor("#1AD97706");
            errColor = Color.parseColor("#DC2626");
            errBg = Color.parseColor("#1ADC2626");
        }
    }

    private View buildRoot() {
        LinearLayout outer = new LinearLayout(this);
        outer.setOrientation(LinearLayout.VERTICAL);
        outer.setBackgroundColor(bgColor);
        outer.setOnApplyWindowInsetsListener((v, insets) -> {
            v.setPadding(0, insets.getSystemWindowInsetTop(), 0, insets.getSystemWindowInsetBottom());
            return insets;
        });

        // Clean One UI Top App Bar
        LinearLayout topBar = new LinearLayout(this);
        topBar.setOrientation(LinearLayout.HORIZONTAL);
        topBar.setGravity(Gravity.CENTER_VERTICAL);
        topBar.setPadding(dp(6), dp(8), dp(8), dp(8));

        TextView backBtn = makeText("\u2039", 30, textMain, false);
        backBtn.setGravity(Gravity.CENTER);
        backBtn.setPadding(dp(12), dp(2), dp(12), dp(4));
        backBtn.setOnClickListener(v -> finish());
        topBar.addView(backBtn);

        TextView title = makeText("Atualização de software", 19, textMain, true);
        title.setLetterSpacing(-0.02f);
        title.setSingleLine(true);
        topBar.addView(title, new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));

        menuBtn = makeText("\u22EE", 22, textMain, true);
        menuBtn.setGravity(Gravity.CENTER);
        menuBtn.setPadding(dp(14), dp(6), dp(14), dp(6));
        menuBtn.setOnClickListener(this::showOverflowMenu);
        topBar.addView(menuBtn);
        outer.addView(topBar);

        // Subtle local test override indicator (only shown when persist.sys.unica.ota_url is set)
        if (OtaManifestClient.isOverrideActive()) {
            TextView overrideNote = makeMono("TESTE • " + OtaManifestClient.resolveManifestUrl(), 10, warnColor, false);
            overrideNote.setGravity(Gravity.CENTER_HORIZONTAL);
            overrideNote.setSingleLine(true);
            overrideNote.setPadding(dp(16), dp(0), dp(16), dp(4));
            outer.addView(overrideNote);
        }

        // Scrollable full-height state container
        ScrollView scroll = new ScrollView(this);
        scroll.setFillViewport(true);
        scroll.setVerticalScrollBarEnabled(false);
        outer.addView(scroll, new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f));

        stateHost = new LinearLayout(this);
        stateHost.setOrientation(LinearLayout.VERTICAL);
        stateHost.setPadding(dp(20), dp(8), dp(20), dp(12));
        scroll.addView(stateHost, new ViewGroup.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT));

        // Minimal Carbon footer
        TextView footer = makeText("UN1CA Carbon \u2022 ALRI Development", 10, textMuted, false);
        footer.setLetterSpacing(0.06f);
        footer.setAlpha(0.72f);
        footer.setGravity(Gravity.CENTER_HORIZONTAL);
        footer.setPadding(dp(16), dp(2), dp(16), dp(10));
        outer.addView(footer);

        return outer;
    }

    private void showOverflowMenu(View anchor) {
        PopupMenu menu = new PopupMenu(this, anchor);
        MenuItem localItem = menu.getMenu().add(0, MENU_LOCAL_ZIP, 0, "Instalar pacote local (.zip)");
        localItem.setEnabled(!busy);
        if (!busy && ZIP_FILE.exists() && ZIP_FILE.length() > 0L) {
            menu.getMenu().add(0, MENU_DELETE_OLD_ZIP, 1, "Limpar pacote baixado");
        }
        menu.setOnMenuItemClickListener(item -> {
            if (item.getItemId() == MENU_LOCAL_ZIP) {
                pickLocalZip();
                return true;
            }
            if (item.getItemId() == MENU_DELETE_OLD_ZIP) {
                showDeleteOldPackageDialog();
                return true;
            }
            return false;
        });
        menu.show();
    }

    private void stopActiveRing() {
        if (activeRingView != null) {
            activeRingView.stop();
            activeRingView = null;
        }
        downloadTitleView = null;
        downloadSubView = null;
        downloadBarFill = null;
    }

    private void swapStateView(View view) {
        stateHost.removeAllViews();
        stateHost.addView(view, new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT));
        view.setAlpha(0f);
        view.setTranslationY(dp(10));
        view.animate()
                .alpha(1f)
                .translationY(0f)
                .setDuration(240L)
                .setInterpolator(new DecelerateInterpolator())
                .start();
    }

    // =========================================================================
    // State 1: Checking / Verifying / Staging (centered 120Hz CarbonRingView)
    // =========================================================================
    private void renderLoadingState(String title, String subtitle, boolean verifyMode) {
        stopActiveRing();
        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setGravity(Gravity.CENTER);
        root.setPadding(dp(12), dp(24), dp(12), dp(48));

        CarbonRingView ring = new CarbonRingView(this);
        LinearLayout.LayoutParams rLp = new LinearLayout.LayoutParams(dp(112), dp(112));
        rLp.bottomMargin = dp(28);
        root.addView(ring, rLp);
        if (verifyMode) {
            ring.setVerifyMode();
        } else {
            ring.setScanMode();
        }
        activeRingView = ring;

        root.addView(makeEyebrow("UN1CA CARBON IX"), centeredLp(8));
        TextView tvTitle = makeText(title, 18, textMain, true);
        tvTitle.setLetterSpacing(-0.01f);
        tvTitle.setGravity(Gravity.CENTER_HORIZONTAL);
        root.addView(tvTitle, centeredLp(6));

        TextView tvSub = makeText(subtitle, 13, textSecondary, false);
        tvSub.setGravity(Gravity.CENTER_HORIZONTAL);
        root.addView(tvSub, centeredLp(0));

        swapStateView(root);
    }

    // =========================================================================
    // State 2: Up to date / Error
    // =========================================================================
    private void renderUpToDateState() {
        stopActiveRing();
        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setPadding(0, dp(36), 0, dp(4));

        LinearLayout top = new LinearLayout(this);
        top.setOrientation(LinearLayout.VERTICAL);
        top.setGravity(Gravity.CENTER_HORIZONTAL);

        StatusIconView icon = new StatusIconView(this, StatusIconView.ICON_CHECK, okColor, okBg);
        LinearLayout.LayoutParams iLp = new LinearLayout.LayoutParams(dp(64), dp(64));
        iLp.bottomMargin = dp(24);
        top.addView(icon, iLp);

        top.addView(makeEyebrow("UN1CA CARBON IX"), centeredLp(8));

        TextView headline = makeText("Seu software está atualizado", 22, textMain, true);
        headline.setLetterSpacing(-0.02f);
        headline.setGravity(Gravity.CENTER_HORIZONTAL);
        top.addView(headline, centeredLp(0));

        LinearLayout infoCard = makeCarbonCard(20, 16);
        String curVer = shortCarbonVersion(prop("ro.unica.version"));
        String curPatch = prop("ro.build.version.security_patch");
        infoCard.addView(makeKeyValueRow("Versão atual", curVer, textMain));
        infoCard.addView(makeHairline(12));
        infoCard.addView(makeKeyValueRow("Patch de segurança", formatPatchLabel(curPatch), textMain));

        LinearLayout.LayoutParams cLp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        cLp.topMargin = dp(32);
        top.addView(infoCard, cLp);

        root.addView(top, new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f));

        Button recheckBtn = makeSecondaryPill("Verificar novamente");
        recheckBtn.setOnClickListener(v -> checkForUpdates());
        root.addView(recheckBtn, pillLp(16));

        swapStateView(root);
        maybePromptDeleteOldPackage();
    }

    private void maybePromptDeleteOldPackage() {
        if (!busy && !verifiedReady && !cleanupPromptShown && ZIP_FILE.exists() && ZIP_FILE.length() > 0L) {
            cleanupPromptShown = true;
            showDeleteOldPackageDialog();
        }
    }

    private void showDeleteOldPackageDialog() {
        if (!ZIP_FILE.exists() || ZIP_FILE.length() <= 0L) return;
        new AlertDialog.Builder(this)
                .setTitle("Apagar pacote de atualização?")
                .setMessage("O arquivo da atualização anterior (" + formatBytes(ZIP_FILE.length())
                        + ") ainda está salvo no armazenamento. Deseja apagá-lo para liberar espaço?")
                .setPositiveButton("Apagar", (d, w) -> {
                    ZIP_FILE.delete();
                    ID_FILE.delete();
                    verifiedReady = false;
                    Toast.makeText(this, "Pacote antigo removido.", Toast.LENGTH_SHORT).show();
                })
                .setNegativeButton("Manter", null)
                .show();
    }

    private void renderErrorState(String title, String message, Runnable retryAction, String retryLabel) {
        stopActiveRing();
        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setPadding(0, dp(36), 0, dp(4));

        LinearLayout top = new LinearLayout(this);
        top.setOrientation(LinearLayout.VERTICAL);
        top.setGravity(Gravity.CENTER_HORIZONTAL);

        StatusIconView icon = new StatusIconView(this, StatusIconView.ICON_ALERT, errColor, errBg);
        LinearLayout.LayoutParams iLp = new LinearLayout.LayoutParams(dp(64), dp(64));
        iLp.bottomMargin = dp(24);
        top.addView(icon, iLp);

        top.addView(makeEyebrow("UN1CA CARBON IX"), centeredLp(8));

        TextView headline = makeText(title, 22, textMain, true);
        headline.setLetterSpacing(-0.02f);
        headline.setGravity(Gravity.CENTER_HORIZONTAL);
        top.addView(headline, centeredLp(8));

        TextView detail = makeText(message == null ? "Tente novamente em alguns instantes." : message,
                13, textSecondary, false);
        detail.setGravity(Gravity.CENTER_HORIZONTAL);
        detail.setLineSpacing(dp(3), 1.0f);
        detail.setPadding(dp(12), 0, dp(12), 0);
        top.addView(detail, centeredLp(0));

        root.addView(top, new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f));

        Button retryBtn = makePrimaryPill(retryLabel);
        retryBtn.setOnClickListener(v -> retryAction.run());
        root.addView(retryBtn, pillLp(16));

        swapStateView(root);
    }

    // =========================================================================
    // State 3: Update Available
    // =========================================================================
    private void renderAvailableState(OtaManifestClient.Release rel) {
        stopActiveRing();
        pendingRelease = rel;

        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setPadding(0, dp(12), 0, dp(4));

        LinearLayout top = new LinearLayout(this);
        top.setOrientation(LinearLayout.VERTICAL);

        LinearLayout hero = new LinearLayout(this);
        hero.setOrientation(LinearLayout.VERTICAL);
        hero.setPadding(dp(4), 0, dp(4), dp(16));
        hero.addView(makeEyebrow("UN1CA CARBON IX"), startLp(6));

        TextView headline = makeText("Atualização disponível", 25, textMain, true);
        headline.setLetterSpacing(-0.025f);
        hero.addView(headline, startLp(4));

        String dev = prop("ro.unica.device");
        if (dev.isEmpty()) dev = "dm1q";
        String verShort = shortCarbonVersion(rel.version.isEmpty() ? rel.filename : rel.version);
        String typeTag = rel.incremental ? "Delta" : "Full";
        hero.addView(makeText(verShort + " \u2022 Galaxy S23 (" + dev + ") \u2022 " + typeTag,
                13, textSecondary, false));
        top.addView(hero);

        LinearLayout card = makeCarbonCard(20, 20);
        TextView whatsNew = makeText("O que há de novo", 14, textMain, true);
        whatsNew.setLetterSpacing(-0.01f);
        card.addView(whatsNew, startLp(10));

        String changelogText = rel.changelog.isEmpty()
                ? "Melhorias de estabilidade, segurança e desempenho para UN1CA Carbon IX."
                : rel.changelog;
        TextView cl = makeText(changelogText, 13, textSecondary, false);
        cl.setLineSpacing(dp(4), 1.0f);
        card.addView(cl);

        card.addView(makeHairline(16));
        card.addView(makeKeyValueRow("Versão", verShort, textMain));
        card.addView(spacer(10));
        card.addView(makeKeyValueRow("Tamanho", rel.size > 0 ? formatBytes(rel.size) : "-", textMain));
        if (!rel.patch.isEmpty()) {
            card.addView(spacer(10));
            card.addView(makeKeyValueRow("Patch de segurança", formatPatchLabel(rel.patch), textMain));
        }

        top.addView(card);

        root.addView(top, new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f));

        Button downloadBtn = makePrimaryPill("Baixar e instalar");
        downloadBtn.setOnClickListener(v -> startDownload(rel));
        root.addView(downloadBtn, pillLp(16));

        swapStateView(root);
    }

    // =========================================================================
    // State 4: Downloading (120Hz % ring + thin bar + Cancel)
    // =========================================================================
    private void renderDownloadingState(int percent, String subLabel) {
        stopActiveRing();
        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setPadding(0, dp(24), 0, dp(4));

        LinearLayout center = new LinearLayout(this);
        center.setOrientation(LinearLayout.VERTICAL);
        center.setGravity(Gravity.CENTER);
        center.setPadding(0, 0, 0, dp(24));

        CarbonRingView ring = new CarbonRingView(this);
        LinearLayout.LayoutParams rLp = new LinearLayout.LayoutParams(dp(132), dp(132));
        rLp.bottomMargin = dp(28);
        center.addView(ring, rLp);
        if (percent >= 0) {
            ring.setProgressMode(percent);
        } else {
            ring.setScanMode();
        }
        activeRingView = ring;

        center.addView(makeEyebrow("UN1CA CARBON IX"), centeredLp(8));

        downloadTitleView = makeText("Baixando atualização…", 19, textMain, true);
        downloadTitleView.setLetterSpacing(-0.015f);
        downloadTitleView.setGravity(Gravity.CENTER_HORIZONTAL);
        center.addView(downloadTitleView, centeredLp(6));

        downloadSubView = makeText(subLabel, 13, textSecondary, false);
        downloadSubView.setGravity(Gravity.CENTER_HORIZONTAL);
        center.addView(downloadSubView, centeredLp(20));

        // Minimal 3dp progress bar
        downloadBarWidthPx = dp(176);
        FrameLayout barTrack = new FrameLayout(this);
        barTrack.setBackground(roundedRect(999, trackColor, Color.TRANSPARENT, 0));
        downloadBarFill = new View(this);
        downloadBarFill.setBackground(roundedRect(999, textMain, Color.TRANSPARENT, 0));
        int fillW = percent >= 0 ? Math.max(dp(4), (downloadBarWidthPx * Math.min(100, percent)) / 100) : dp(36);
        barTrack.addView(downloadBarFill, new FrameLayout.LayoutParams(fillW, dp(3)));
        center.addView(barTrack, new LinearLayout.LayoutParams(downloadBarWidthPx, dp(3)));

        root.addView(center, new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f));

        Button cancelBtn = makeSecondaryPill("Cancelar");
        cancelBtn.setOnClickListener(v -> {
            cancelled.set(true);
            if (downloadTitleView != null) downloadTitleView.setText("Cancelando…");
            if (downloadSubView != null) downloadSubView.setText("Removendo arquivo temporário.");
        });
        root.addView(cancelBtn, pillLp(16));

        swapStateView(root);
    }

    private void updateDownloadProgress(int percent, String subLabel) {
        if (activeRingView != null) {
            if (percent >= 0) {
                activeRingView.setProgressMode(percent);
            } else {
                activeRingView.setScanMode();
            }
        }
        if (downloadSubView != null) {
            downloadSubView.setText(subLabel);
        }
        if (downloadBarFill != null && downloadBarWidthPx > 0 && percent >= 0) {
            ViewGroup.LayoutParams lp = downloadBarFill.getLayoutParams();
            lp.width = Math.max(dp(4), (downloadBarWidthPx * Math.min(100, percent)) / 100);
            downloadBarFill.setLayoutParams(lp);
        }
    }

    // =========================================================================
    // State 5: Ready to Install (RSA-4096 verified)
    // =========================================================================
    private void renderReadyState(String versionLabel) {
        stopActiveRing();
        readyVersionLabel = shortCarbonVersion(versionLabel);

        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setPadding(0, dp(36), 0, dp(4));

        LinearLayout top = new LinearLayout(this);
        top.setOrientation(LinearLayout.VERTICAL);
        top.setGravity(Gravity.CENTER_HORIZONTAL);

        StatusIconView icon = new StatusIconView(this, StatusIconView.ICON_SHIELD, okColor, okBg);
        LinearLayout.LayoutParams iLp = new LinearLayout.LayoutParams(dp(64), dp(64));
        iLp.bottomMargin = dp(24);
        top.addView(icon, iLp);

        top.addView(makeEyebrow("UN1CA CARBON IX"), centeredLp(8));

        TextView headline = makeText("Pronto para instalar", 22, textMain, true);
        headline.setLetterSpacing(-0.02f);
        headline.setGravity(Gravity.CENTER_HORIZONTAL);
        top.addView(headline, centeredLp(8));

        TextView desc = makeText(
                "Assinatura verificada. O aparelho reiniciará no Carbon Recovery para concluir.",
                13, textSecondary, false);
        desc.setGravity(Gravity.CENTER_HORIZONTAL);
        desc.setLineSpacing(dp(3), 1.0f);
        desc.setPadding(dp(12), 0, dp(12), 0);
        top.addView(desc, centeredLp(0));

        LinearLayout infoCard = makeCarbonCard(20, 16);
        infoCard.addView(makeKeyValueRow("Nova versão", readyVersionLabel, textMain));
        infoCard.addView(makeHairline(12));
        infoCard.addView(makeKeyValueRow("Integridade", "Verificada", okColor));
        LinearLayout.LayoutParams cLp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        cLp.topMargin = dp(28);
        top.addView(infoCard, cLp);

        root.addView(top, new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f));

        Button installNowBtn = makePrimaryPill("Instalar agora");
        installNowBtn.setOnClickListener(v -> confirmAndInstall());
        root.addView(installNowBtn, pillLp(12));

        TextView laterBtn = makeText("Mais tarde", 14, textSecondary, true);
        laterBtn.setGravity(Gravity.CENTER);
        laterBtn.setPadding(dp(16), dp(12), dp(16), dp(8));
        laterBtn.setOnClickListener(v -> {
            if (pendingRelease != null) {
                renderAvailableState(pendingRelease);
            } else {
                checkForUpdates();
            }
        });
        root.addView(laterBtn, new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT));

        swapStateView(root);
    }

    // =========================================================================
    // OTA Core Logic (unchanged contract with OtaManifestClient / unica-ota-stage)
    // =========================================================================
    private void checkForUpdates() {
        if (busy) return;
        setBusy(true);
        renderLoadingState("Verificando atualizações…", "Aguarde um instante.", false);

        final long startMs = System.currentTimeMillis();
        worker.execute(() -> {
            try {
                String url = OtaManifestClient.resolveManifestUrl();
                JSONObject manifest = OtaManifestClient.fetchManifest(url);
                String dev = prop("ro.unica.device");
                if (dev.isEmpty()) dev = "dm1q";
                String ver = prop("ro.unica.version");
                long ts = parseLongSafe(prop("ro.unica.timestamp"), 0L);

                OtaManifestClient.Release best = OtaManifestClient.selectBestUpdate(manifest, dev, ver, ts);
                long elapsed = System.currentTimeMillis() - startMs;
                if (elapsed < MIN_SCAN_DISPLAY_MS) {
                    Thread.sleep(MIN_SCAN_DISPLAY_MS - elapsed);
                }

                runOnUiThread(() -> {
                    setBusy(false);
                    if (best == null) {
                        renderUpToDateState();
                    } else {
                        renderAvailableState(best);
                    }
                });
            } catch (Exception e) {
                long elapsed = System.currentTimeMillis() - startMs;
                if (elapsed < MIN_SCAN_DISPLAY_MS) {
                    try { Thread.sleep(MIN_SCAN_DISPLAY_MS - elapsed); } catch (InterruptedException ignored) {}
                }
                String msg = e.getMessage() == null ? e.getClass().getSimpleName() : e.getMessage();
                runOnUiThread(() -> {
                    setBusy(false);
                    renderErrorState("Falha ao verificar", msg, this::checkForUpdates, "Tentar novamente");
                });
            }
        });
    }

    private void startDownload(OtaManifestClient.Release rel) {
        if (busy) return;
        cancelled.set(false);
        verifiedReady = false;
        setBusy(true);
        renderDownloadingState(0, "Conectando ao servidor…");

        worker.execute(() -> {
            try {
                OtaDownloader.downloadWithFallback(
                        rel.urls,
                        ZIP_FILE,
                        rel.sha256,
                        cancelled,
                        (dl, total, pct) -> runOnUiThread(() -> {
                            if (pct >= 0) {
                                updateDownloadProgress(pct, formatBytes(dl) + " de " + formatBytes(total));
                            } else {
                                updateDownloadProgress(-1, formatBytes(dl) + " baixados");
                            }
                        })
                );

                runOnUiThread(() -> renderLoadingState(
                        "Verificando assinatura…",
                        "Validando pacote com trust.der",
                        true));
                OtaPackage.verify(ZIP_FILE);

                final String verLabel = rel.version.isEmpty() ? rel.filename : rel.version;
                runOnUiThread(() -> {
                    verifiedReady = true;
                    setBusy(false);
                    renderReadyState(verLabel);
                });
            } catch (Exception e) {
                String msg = e.getMessage() == null ? e.getClass().getSimpleName() : e.getMessage();
                runOnUiThread(() -> {
                    setBusy(false);
                    if (cancelled.get()) {
                        renderAvailableState(rel);
                    } else {
                        renderErrorState("Falha na atualização", msg,
                                () -> renderAvailableState(rel), "Voltar");
                    }
                });
            }
        });
    }

    private void pickLocalZip() {
        if (busy) return;
        Intent intent = new Intent(Intent.ACTION_OPEN_DOCUMENT);
        intent.addCategory(Intent.CATEGORY_OPENABLE);
        intent.setType("application/zip");
        try {
            startActivityForResult(intent, PICK_ZIP_REQUEST);
        } catch (Exception e) {
            renderErrorState("Seletor indisponível", "Nenhum gerenciador de arquivos encontrado.",
                    this::checkForUpdates, "Voltar");
        }
    }

    @Override
    protected void onActivityResult(int requestCode, int resultCode, Intent data) {
        super.onActivityResult(requestCode, resultCode, data);
        if (requestCode != PICK_ZIP_REQUEST || resultCode != RESULT_OK || data == null || data.getData() == null) {
            return;
        }
        final Uri uri = data.getData();
        cancelled.set(false);
        verifiedReady = false;
        setBusy(true);
        renderLoadingState("Validando pacote local…", "Copiando e verificando assinatura.", true);

        worker.execute(() -> {
            try {
                if (!REQUEST_DIR.exists() && !REQUEST_DIR.mkdirs()) {
                    throw new IOException("Falha ao criar " + REQUEST_DIR.getAbsolutePath());
                }
                try (InputStream in = getContentResolver().openInputStream(uri);
                     FileOutputStream out = new FileOutputStream(ZIP_FILE)) {
                    if (in == null) {
                        throw new IOException("Não foi possível abrir o ZIP selecionado");
                    }
                    byte[] buf = new byte[64 * 1024];
                    int n;
                    while ((n = in.read(buf)) != -1) {
                        out.write(buf, 0, n);
                    }
                    out.flush();
                    Os.fchmod(out.getFD(), 0640);
                    out.getFD().sync();
                }
                OtaPackage.verify(ZIP_FILE);
                runOnUiThread(() -> {
                    verifiedReady = true;
                    setBusy(false);
                    renderReadyState("Pacote local (.zip)");
                });
            } catch (Exception e) {
                String msg = e.getMessage() == null ? e.getClass().getSimpleName() : e.getMessage();
                runOnUiThread(() -> {
                    setBusy(false);
                    renderErrorState("ZIP local inválido", msg, this::checkForUpdates, "Voltar");
                });
            }
        });
    }

    private void confirmAndInstall() {
        if (busy || !verifiedReady || !ZIP_FILE.exists()) return;
        new AlertDialog.Builder(this)
                .setTitle("Instalar atualização")
                .setMessage("O Galaxy S23 reiniciará no Carbon Recovery (TWRP) para instalar o pacote verificado.")
                .setPositiveButton("Instalar agora", (d, w) -> stageAndReboot())
                .setNegativeButton("Cancelar", null)
                .show();
    }

    private void stageAndReboot() {
        if (busy) return;
        setBusy(true);
        renderLoadingState("Preparando instalação…", "Aguardando unica-ota-stage.", true);

        worker.execute(() -> {
            try {
                OtaPackage.verify(ZIP_FILE);
                String id = Long.toString(System.currentTimeMillis());
                try (FileOutputStream out = new FileOutputStream(ID_FILE)) {
                    out.write(id.getBytes(StandardCharsets.UTF_8));
                    out.flush();
                    Os.fchmod(out.getFD(), 0640);
                    out.getFD().sync();
                }
                setSystemProperty("sys.unica.ota.request", id);

                long deadline = System.currentTimeMillis() + STAGING_TIMEOUT_MS;
                String prefix = id + " ";
                String readyToken = id + " ready";
                while (System.currentTimeMillis() < deadline) {
                    if (RESPONSE_FILE.exists()) {
                        String resp;
                        try (FileInputStream in = new FileInputStream(RESPONSE_FILE)) {
                            resp = new String(OtaPackage.read(in, 4096), StandardCharsets.UTF_8).trim();
                        }
                        if (resp.startsWith(prefix)) {
                            if (resp.equals(readyToken)) {
                                runOnUiThread(() -> renderLoadingState(
                                        "Reiniciando…",
                                        "Não desligue o aparelho.",
                                        true));
                                PowerManager pm = (PowerManager) getSystemService(POWER_SERVICE);
                                if (pm != null) pm.reboot("recovery");
                                return;
                            }
                            throw new IOException(resp.substring(prefix.length()));
                        }
                    }
                    Thread.sleep(1000L);
                }
                throw new IOException("Tempo esgotado aguardando unica-ota-stage.");
            } catch (Exception e) {
                String msg = e.getMessage() == null ? e.getClass().getSimpleName() : e.getMessage();
                runOnUiThread(() -> {
                    setBusy(false);
                    renderErrorState("Erro ao preparar instalação", msg,
                            () -> renderReadyState(readyVersionLabel), "Voltar");
                });
            }
        });
    }

    private void setBusy(boolean isBusy) {
        busy = isBusy;
        if (menuBtn != null) {
            menuBtn.setAlpha(isBusy ? 0.4f : 1.0f);
        }
    }

    // =========================================================================
    // Helpers
    // =========================================================================
    private static void setSystemProperty(String key, String value) throws Exception {
        Class<?> sp = Class.forName("android.os.SystemProperties");
        Method set = sp.getMethod("set", String.class, String.class);
        set.invoke(null, key, value);
    }

    private static String prop(String key) {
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

    private static String shortCarbonVersion(String raw) {
        if (raw == null || raw.trim().isEmpty()) return "IX 1.4";
        String v = raw.trim();
        if (v.startsWith("UN1CA Carbon ")) {
            return v.substring("UN1CA Carbon ".length());
        }
        return v;
    }

    private static String formatPatchLabel(String isoDate) {
        if (isoDate == null || isoDate.trim().isEmpty()) return "-";
        try {
            Date d = new SimpleDateFormat("yyyy-MM-dd", Locale.US).parse(isoDate.trim());
            if (d != null) {
                return new SimpleDateFormat("d 'de' MMM 'de' yyyy", new Locale("pt", "BR")).format(d);
            }
        } catch (Exception ignored) {}
        return isoDate.trim();
    }

    private static String formatBytes(long bytes) {
        if (bytes < 1024L) return bytes + " B";
        double kb = bytes / 1024.0;
        if (kb < 1024.0) return String.format(Locale.US, "%.0f KB", kb);
        double mb = kb / 1024.0;
        if (mb < 1024.0) return String.format(Locale.US, "%.0f MB", mb);
        return String.format(Locale.US, "%.1f GB", mb / 1024.0).replace('.', ',');
    }

    private TextView makeEyebrow(String text) {
        TextView tv = makeText(text, 10, textMuted, true);
        tv.setLetterSpacing(0.16f);
        return tv;
    }

    private LinearLayout makeCarbonCard(int padH, int padV) {
        LinearLayout card = new LinearLayout(this);
        card.setOrientation(LinearLayout.VERTICAL);
        card.setPadding(dp(padH), dp(padV), dp(padH), dp(padV));
        card.setBackground(roundedRect(26, cardColor, cardBorder, 1));
        return card;
    }

    private LinearLayout makeKeyValueRow(String key, String value, int valueColor) {
        LinearLayout row = new LinearLayout(this);
        row.setOrientation(LinearLayout.HORIZONTAL);
        row.setGravity(Gravity.CENTER_VERTICAL);
        TextView k = makeText(key, 13, textSecondary, false);
        row.addView(k, new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
        TextView v = makeText(value, 13, valueColor, true);
        v.setGravity(Gravity.END);
        row.addView(v);
        return row;
    }

    private View makeHairline(int marginDp) {
        View v = new View(this);
        v.setBackgroundColor(dividerColor);
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, Math.max(1, dp(1)));
        lp.topMargin = dp(marginDp);
        lp.bottomMargin = dp(marginDp);
        v.setLayoutParams(lp);
        return v;
    }

    private View spacer(int heightDp) {
        View v = new View(this);
        v.setLayoutParams(new LinearLayout.LayoutParams(1, dp(heightDp)));
        return v;
    }

    private TextView makeText(String text, int sp, int color, boolean bold) {
        TextView tv = new TextView(this);
        tv.setText(text);
        tv.setTextSize(TypedValue.COMPLEX_UNIT_SP, sp);
        tv.setTextColor(color);
        if (bold) tv.setTypeface(Typeface.DEFAULT_BOLD);
        return tv;
    }

    private TextView makeMono(String text, int sp, int color, boolean bold) {
        TextView tv = new TextView(this);
        tv.setText(text);
        tv.setTextSize(TypedValue.COMPLEX_UNIT_SP, sp);
        tv.setTextColor(color);
        tv.setTypeface(Typeface.MONOSPACE, bold ? Typeface.BOLD : Typeface.NORMAL);
        return tv;
    }

    private Button makePrimaryPill(String text) {
        Button b = new Button(this);
        b.setText(text);
        b.setAllCaps(false);
        b.setTextColor(ctaFg);
        b.setTextSize(TypedValue.COMPLEX_UNIT_SP, 15);
        b.setTypeface(Typeface.DEFAULT_BOLD);
        b.setBackground(roundedRect(999, ctaBg, Color.TRANSPARENT, 0));
        b.setPadding(dp(20), dp(14), dp(20), dp(14));
        b.setStateListAnimator(null);
        return b;
    }

    private Button makeSecondaryPill(String text) {
        Button b = new Button(this);
        b.setText(text);
        b.setAllCaps(false);
        b.setTextColor(pillSecFg);
        b.setTextSize(TypedValue.COMPLEX_UNIT_SP, 15);
        b.setTypeface(Typeface.DEFAULT_BOLD);
        b.setBackground(roundedRect(999, pillSecBg, cardBorder, 1));
        b.setPadding(dp(20), dp(14), dp(20), dp(14));
        b.setStateListAnimator(null);
        return b;
    }

    private GradientDrawable roundedRect(int radiusDp, int fillColor, int strokeColor, int strokeDp) {
        GradientDrawable d = new GradientDrawable();
        d.setCornerRadius(dp(radiusDp));
        d.setColor(fillColor);
        if (strokeDp > 0) {
            d.setStroke(dp(strokeDp), strokeColor);
        }
        return d;
    }

    private LinearLayout.LayoutParams centeredLp(int bottomMarginDp) {
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        lp.gravity = Gravity.CENTER_HORIZONTAL;
        lp.bottomMargin = dp(bottomMarginDp);
        return lp;
    }

    private LinearLayout.LayoutParams startLp(int bottomMarginDp) {
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        lp.bottomMargin = dp(bottomMarginDp);
        return lp;
    }

    private LinearLayout.LayoutParams pillLp(int topMarginDp) {
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        lp.topMargin = dp(topMarginDp);
        return lp;
    }

    private int dp(int v) {
        return Math.round(TypedValue.applyDimension(
                TypedValue.COMPLEX_UNIT_DIP, v, getResources().getDisplayMetrics()));
    }

    // =========================================================================
    // Vector-drawn semantic icon circle (no external drawable resources needed)
    // =========================================================================
    private final class StatusIconView extends View {
        static final int ICON_CHECK = 0;
        static final int ICON_SHIELD = 1;
        static final int ICON_ALERT = 2;

        private final int type;
        private final Paint bgPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
        private final Paint ringPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
        private final Paint strokePaint = new Paint(Paint.ANTI_ALIAS_FLAG);
        private final Path path = new Path();

        StatusIconView(Context ctx, int type, int fg, int bg) {
            super(ctx);
            this.type = type;
            bgPaint.setStyle(Paint.Style.FILL);
            bgPaint.setColor(bg);

            ringPaint.setStyle(Paint.Style.STROKE);
            ringPaint.setStrokeWidth(dp(1));
            ringPaint.setColor(Color.argb(52, Color.red(fg), Color.green(fg), Color.blue(fg)));

            strokePaint.setStyle(Paint.Style.STROKE);
            strokePaint.setStrokeWidth(dp(2.4f));
            strokePaint.setStrokeCap(Paint.Cap.ROUND);
            strokePaint.setStrokeJoin(Paint.Join.ROUND);
            strokePaint.setColor(fg);
        }

        private int dp(float v) {
            return Math.round(TypedValue.applyDimension(
                    TypedValue.COMPLEX_UNIT_DIP, v, getResources().getDisplayMetrics()));
        }

        @Override
        protected void onDraw(Canvas canvas) {
            super.onDraw(canvas);
            float cx = getWidth() / 2f;
            float cy = getHeight() / 2f;
            float r = Math.min(cx, cy) - dp(1);
            canvas.drawCircle(cx, cy, r, bgPaint);
            canvas.drawCircle(cx, cy, r, ringPaint);

            float s = r * 0.42f;
            path.reset();
            if (type == ICON_CHECK) {
                path.moveTo(cx - s * 0.9f, cy + s * 0.05f);
                path.lineTo(cx - s * 0.25f, cy + s * 0.7f);
                path.lineTo(cx + s * 0.95f, cy - s * 0.6f);
                canvas.drawPath(path, strokePaint);
            } else if (type == ICON_SHIELD) {
                path.moveTo(cx, cy - s * 1.05f);
                path.lineTo(cx + s * 0.9f, cy - s * 0.65f);
                path.lineTo(cx + s * 0.9f, cy + s * 0.05f);
                path.quadTo(cx + s * 0.85f, cy + s * 0.78f, cx, cy + s * 1.1f);
                path.quadTo(cx - s * 0.85f, cy + s * 0.78f, cx - s * 0.9f, cy + s * 0.05f);
                path.lineTo(cx - s * 0.9f, cy - s * 0.65f);
                path.close();
                canvas.drawPath(path, strokePaint);
                path.reset();
                path.moveTo(cx - s * 0.42f, cy + s * 0.05f);
                path.lineTo(cx - s * 0.1f, cy + s * 0.36f);
                path.lineTo(cx + s * 0.45f, cy - s * 0.28f);
                canvas.drawPath(path, strokePaint);
            } else {
                canvas.drawLine(cx, cy - s * 0.6f, cx, cy + s * 0.25f, strokePaint);
                canvas.drawPoint(cx, cy + s * 0.72f, strokePaint);
            }
        }
    }

    // =========================================================================
    // Custom 120Hz One UI × Carbon breathing ring & progress view
    // =========================================================================
    private final class CarbonRingView extends View {
        private static final int MODE_SCAN = 0;
        private static final int MODE_PROGRESS = 1;
        private static final int MODE_VERIFY = 2;

        private final Paint orbitPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
        private final Paint trackPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
        private final Paint arcPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
        private final Paint dotPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
        private final Paint textPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
        private final RectF arcBounds = new RectF();

        private int mode = MODE_SCAN;
        private float timeSec;
        private int progressPercent;
        private ValueAnimator anim;

        CarbonRingView(Context ctx) {
            super(ctx);
            orbitPaint.setStyle(Paint.Style.STROKE);
            orbitPaint.setStrokeWidth(Math.max(1, dp(1)));
            orbitPaint.setColor(orbitColor);

            trackPaint.setStyle(Paint.Style.STROKE);
            trackPaint.setStrokeWidth(dp(4));
            trackPaint.setColor(trackColor);

            arcPaint.setStyle(Paint.Style.STROKE);
            arcPaint.setStrokeWidth(dp(4));
            arcPaint.setStrokeCap(Paint.Cap.ROUND);
            arcPaint.setColor(textMain);

            dotPaint.setStyle(Paint.Style.FILL);
            dotPaint.setColor(textMain);

            textPaint.setTypeface(Typeface.DEFAULT_BOLD);
            textPaint.setTextSize(TypedValue.applyDimension(
                    TypedValue.COMPLEX_UNIT_SP, 26, getResources().getDisplayMetrics()));
            textPaint.setTextAlign(Paint.Align.CENTER);
            textPaint.setColor(textMain);
        }

        void setScanMode() {
            mode = MODE_SCAN;
            arcPaint.setColor(textMain);
            dotPaint.setColor(textMain);
            ensureAnimator();
            invalidate();
        }

        void setVerifyMode() {
            mode = MODE_VERIFY;
            arcPaint.setColor(okColor);
            dotPaint.setColor(okColor);
            ensureAnimator();
            invalidate();
        }

        void setProgressMode(int percent) {
            mode = MODE_PROGRESS;
            progressPercent = Math.max(0, Math.min(100, percent));
            arcPaint.setColor(textMain);
            stop();
            invalidate();
        }

        private void ensureAnimator() {
            if (anim != null && anim.isRunning()) return;
            anim = ValueAnimator.ofFloat(0f, (float) (Math.PI * 20));
            anim.setDuration(26000L);
            anim.setRepeatCount(ValueAnimator.INFINITE);
            anim.setInterpolator(new LinearInterpolator());
            anim.addUpdateListener(a -> {
                timeSec = (float) a.getAnimatedValue();
                invalidate();
            });
            anim.start();
        }

        void stop() {
            if (anim != null) {
                anim.cancel();
                anim = null;
            }
        }

        @Override
        protected void onDetachedFromWindow() {
            stop();
            super.onDetachedFromWindow();
        }

        @Override
        protected void onDraw(Canvas canvas) {
            super.onDraw(canvas);
            float cx = getWidth() / 2f;
            float cy = getHeight() / 2f;
            float outerR = Math.min(cx, cy) - dp(6);
            float innerR = outerR * 0.78f;

            // Inner Carbon hairline orbit
            canvas.drawCircle(cx, cy, innerR, orbitPaint);

            if (mode == MODE_PROGRESS) {
                trackPaint.setStrokeWidth(dp(5));
                arcPaint.setStrokeWidth(dp(5));
                canvas.drawCircle(cx, cy, outerR, trackPaint);
                arcBounds.set(cx - outerR, cy - outerR, cx + outerR, cy + outerR);
                float sweep = (progressPercent / 100f) * 360f;
                canvas.drawArc(arcBounds, -90f, sweep, false, arcPaint);
                String label = progressPercent + "%";
                float ty = cy - (textPaint.descent() + textPaint.ascent()) / 2f;
                canvas.drawText(label, cx, ty, textPaint);
            } else {
                trackPaint.setStrokeWidth(dp(4));
                arcPaint.setStrokeWidth(dp(4));
                canvas.drawCircle(cx, cy, outerR, trackPaint);
                arcBounds.set(cx - outerR, cy - outerR, cx + outerR, cy + outerR);

                float speed = mode == MODE_VERIFY ? 1.5f : 1.0f;
                float rotDeg = (float) Math.toDegrees(timeSec * 2.3f * speed) % 360f;
                float sweepDeg = (float) Math.toDegrees(0.8f + 1.4f * (0.5f + 0.5f * Math.sin(timeSec * 1.9f * speed)));
                canvas.drawArc(arcBounds, rotDeg, sweepDeg, false, arcPaint);

                // Delicate counter-orbiting micro dot
                double a2 = -timeSec * 1.15f * speed;
                float dx = cx + (float) Math.cos(a2) * innerR;
                float dy = cy + (float) Math.sin(a2) * innerR;
                dotPaint.setAlpha(115);
                canvas.drawCircle(dx, dy, dp(2), dotPaint);
            }
        }
    }
}
