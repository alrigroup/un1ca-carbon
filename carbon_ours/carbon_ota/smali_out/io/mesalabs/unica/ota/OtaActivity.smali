.class public final Lio/mesalabs/unica/ota/OtaActivity;
.super Landroid/app/Activity;
.source "OtaActivity.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;,
        Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;
    }
.end annotation


# static fields
.field private static final ID_FILE:Ljava/io/File;

.field private static final MENU_DELETE_OLD_ZIP:I = 0x2

.field private static final MENU_LOCAL_ZIP:I = 0x1

.field private static final MIN_SCAN_DISPLAY_MS:J = 0x3b6L

.field private static final PICK_ZIP_REQUEST:I = 0x1069

.field private static final REQUEST_DIR:Ljava/io/File;

.field private static final RESPONSE_FILE:Ljava/io/File;

.field private static final STAGING_TIMEOUT_MS:J = 0x927c0L

.field private static final ZIP_FILE:Ljava/io/File;


# instance fields
.field private activeRingView:Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;

.field private bgColor:I

.field private busy:Z

.field private final cancelled:Ljava/util/concurrent/atomic/AtomicBoolean;

.field private cardBorder:I

.field private cardColor:I

.field private cleanupPromptShown:Z

.field private ctaBg:I

.field private ctaFg:I

.field private darkMode:Z

.field private dividerColor:I

.field private downloadBarFill:Landroid/view/View;

.field private downloadBarWidthPx:I

.field private downloadSubView:Landroid/widget/TextView;

.field private downloadTitleView:Landroid/widget/TextView;

.field private errBg:I

.field private errColor:I

.field private menuBtn:Landroid/widget/TextView;

.field private okBg:I

.field private okColor:I

.field private orbitColor:I

.field private pendingRelease:Lio/mesalabs/unica/ota/OtaManifestClient$Release;

.field private pillSecBg:I

.field private pillSecFg:I

.field private readyVersionLabel:Ljava/lang/String;

.field private stateHost:Landroid/widget/LinearLayout;

.field private textMain:I

.field private textMuted:I

.field private textSecondary:I

.field private trackColor:I

.field private verifiedReady:Z

.field private warnBg:I

.field private warnColor:I

.field private final worker:Ljava/util/concurrent/ExecutorService;


# direct methods
.method public static synthetic $r8$lambda$1m44GnQ_yc1c3--dUR2kSnMMRmQ(Lio/mesalabs/unica/ota/OtaActivity;)V
    .locals 0

    invoke-direct {p0}, Lio/mesalabs/unica/ota/OtaActivity;->checkForUpdates()V

    return-void
.end method

.method public static synthetic $r8$lambda$sqn-3c5fDf0MJYSK0RACG9E4Ty8(Lio/mesalabs/unica/ota/OtaActivity;Landroid/view/View;)V
    .locals 0

    invoke-direct {p0, p1}, Lio/mesalabs/unica/ota/OtaActivity;->showOverflowMenu(Landroid/view/View;)V

    return-void
.end method

.method static bridge synthetic -$$Nest$fgetokColor(Lio/mesalabs/unica/ota/OtaActivity;)I
    .locals 0

    iget p0, p0, Lio/mesalabs/unica/ota/OtaActivity;->okColor:I

    return p0
.end method

.method static bridge synthetic -$$Nest$fgetorbitColor(Lio/mesalabs/unica/ota/OtaActivity;)I
    .locals 0

    iget p0, p0, Lio/mesalabs/unica/ota/OtaActivity;->orbitColor:I

    return p0
.end method

.method static bridge synthetic -$$Nest$fgettextMain(Lio/mesalabs/unica/ota/OtaActivity;)I
    .locals 0

    iget p0, p0, Lio/mesalabs/unica/ota/OtaActivity;->textMain:I

    return p0
.end method

.method static bridge synthetic -$$Nest$fgettrackColor(Lio/mesalabs/unica/ota/OtaActivity;)I
    .locals 0

    iget p0, p0, Lio/mesalabs/unica/ota/OtaActivity;->trackColor:I

    return p0
.end method

.method static bridge synthetic -$$Nest$mdp(Lio/mesalabs/unica/ota/OtaActivity;I)I
    .locals 0

    invoke-direct {p0, p1}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result p0

    return p0
.end method

.method static constructor <clinit>()V
    .locals 3

    .line 58
    new-instance v0, Ljava/io/File;

    const-string v1, "/data/misc/unica_ota/request"

    invoke-direct {v0, v1}, Ljava/io/File;-><init>(Ljava/lang/String;)V

    sput-object v0, Lio/mesalabs/unica/ota/OtaActivity;->REQUEST_DIR:Ljava/io/File;

    .line 59
    new-instance v0, Ljava/io/File;

    sget-object v1, Lio/mesalabs/unica/ota/OtaActivity;->REQUEST_DIR:Ljava/io/File;

    const-string v2, "update.zip"

    invoke-direct {v0, v1, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    sput-object v0, Lio/mesalabs/unica/ota/OtaActivity;->ZIP_FILE:Ljava/io/File;

    .line 60
    new-instance v0, Ljava/io/File;

    sget-object v1, Lio/mesalabs/unica/ota/OtaActivity;->REQUEST_DIR:Ljava/io/File;

    const-string v2, "id"

    invoke-direct {v0, v1, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    sput-object v0, Lio/mesalabs/unica/ota/OtaActivity;->ID_FILE:Ljava/io/File;

    .line 61
    new-instance v0, Ljava/io/File;

    const-string v1, "/data/misc/unica_ota/staged/response"

    invoke-direct {v0, v1}, Ljava/io/File;-><init>(Ljava/lang/String;)V

    sput-object v0, Lio/mesalabs/unica/ota/OtaActivity;->RESPONSE_FILE:Ljava/io/File;

    return-void
.end method

.method public constructor <init>()V
    .locals 2

    .line 54
    invoke-direct {p0}, Landroid/app/Activity;-><init>()V

    .line 65
    invoke-static {}, Ljava/util/concurrent/Executors;->newSingleThreadExecutor()Ljava/util/concurrent/ExecutorService;

    move-result-object v0

    iput-object v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->worker:Ljava/util/concurrent/ExecutorService;

    .line 66
    new-instance v0, Ljava/util/concurrent/atomic/AtomicBoolean;

    const/4 v1, 0x0

    invoke-direct {v0, v1}, Ljava/util/concurrent/atomic/AtomicBoolean;-><init>(Z)V

    iput-object v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->cancelled:Ljava/util/concurrent/atomic/AtomicBoolean;

    .line 72
    const-string v0, ""

    iput-object v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->readyVersionLabel:Ljava/lang/String;

    return-void
.end method

.method private buildRoot()Landroid/view/View;
    .locals 16

    .line 189
    move-object/from16 v0, p0

    new-instance v1, Landroid/widget/LinearLayout;

    invoke-direct {v1, v0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    .line 190
    const/4 v2, 0x1

    invoke-virtual {v1, v2}, Landroid/widget/LinearLayout;->setOrientation(I)V

    .line 191
    iget v3, v0, Lio/mesalabs/unica/ota/OtaActivity;->bgColor:I

    invoke-virtual {v1, v3}, Landroid/widget/LinearLayout;->setBackgroundColor(I)V

    .line 192
    new-instance v3, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda26;

    invoke-direct {v3}, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda26;-><init>()V

    invoke-virtual {v1, v3}, Landroid/widget/LinearLayout;->setOnApplyWindowInsetsListener(Landroid/view/View$OnApplyWindowInsetsListener;)V

    .line 198
    new-instance v3, Landroid/widget/LinearLayout;

    invoke-direct {v3, v0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    .line 199
    const/4 v4, 0x0

    invoke-virtual {v3, v4}, Landroid/widget/LinearLayout;->setOrientation(I)V

    .line 200
    const/16 v5, 0x10

    invoke-virtual {v3, v5}, Landroid/widget/LinearLayout;->setGravity(I)V

    .line 201
    const/4 v6, 0x6

    invoke-direct {v0, v6}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v7

    const/16 v8, 0x8

    invoke-direct {v0, v8}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v9

    invoke-direct {v0, v8}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v10

    invoke-direct {v0, v8}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v11

    invoke-virtual {v3, v7, v9, v10, v11}, Landroid/widget/LinearLayout;->setPadding(IIII)V

    .line 203
    const/16 v7, 0x1e

    iget v9, v0, Lio/mesalabs/unica/ota/OtaActivity;->textMain:I

    const-string v10, "\u2039"

    invoke-direct {v0, v10, v7, v9, v4}, Lio/mesalabs/unica/ota/OtaActivity;->makeText(Ljava/lang/String;IIZ)Landroid/widget/TextView;

    move-result-object v7

    .line 204
    const/16 v9, 0x11

    invoke-virtual {v7, v9}, Landroid/widget/TextView;->setGravity(I)V

    .line 205
    const/16 v10, 0xc

    invoke-direct {v0, v10}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v11

    const/4 v12, 0x2

    invoke-direct {v0, v12}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v13

    invoke-direct {v0, v10}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v14

    const/4 v15, 0x4

    invoke-direct {v0, v15}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v12

    invoke-virtual {v7, v11, v13, v14, v12}, Landroid/widget/TextView;->setPadding(IIII)V

    .line 206
    new-instance v11, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda27;

    invoke-direct {v11, v0}, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda27;-><init>(Lio/mesalabs/unica/ota/OtaActivity;)V

    invoke-virtual {v7, v11}, Landroid/widget/TextView;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 207
    invoke-virtual {v3, v7}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 209
    const/16 v7, 0x13

    iget v11, v0, Lio/mesalabs/unica/ota/OtaActivity;->textMain:I

    const-string v12, "Atualiza\u00e7\u00e3o de software"

    invoke-direct {v0, v12, v7, v11, v2}, Lio/mesalabs/unica/ota/OtaActivity;->makeText(Ljava/lang/String;IIZ)Landroid/widget/TextView;

    move-result-object v7

    .line 210
    const v11, -0x435c28f6    # -0.02f

    invoke-virtual {v7, v11}, Landroid/widget/TextView;->setLetterSpacing(F)V

    .line 211
    invoke-virtual {v7, v2}, Landroid/widget/TextView;->setSingleLine(Z)V

    .line 212
    new-instance v11, Landroid/widget/LinearLayout$LayoutParams;

    const/4 v12, -0x2

    const/high16 v13, 0x3f800000    # 1.0f

    invoke-direct {v11, v4, v12, v13}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v3, v7, v11}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 214
    const/16 v7, 0x16

    iget v11, v0, Lio/mesalabs/unica/ota/OtaActivity;->textMain:I

    const-string v12, "\u22ee"

    invoke-direct {v0, v12, v7, v11, v2}, Lio/mesalabs/unica/ota/OtaActivity;->makeText(Ljava/lang/String;IIZ)Landroid/widget/TextView;

    move-result-object v7

    iput-object v7, v0, Lio/mesalabs/unica/ota/OtaActivity;->menuBtn:Landroid/widget/TextView;

    .line 215
    iget-object v7, v0, Lio/mesalabs/unica/ota/OtaActivity;->menuBtn:Landroid/widget/TextView;

    invoke-virtual {v7, v9}, Landroid/widget/TextView;->setGravity(I)V

    .line 216
    iget-object v7, v0, Lio/mesalabs/unica/ota/OtaActivity;->menuBtn:Landroid/widget/TextView;

    const/16 v9, 0xe

    invoke-direct {v0, v9}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v11

    invoke-direct {v0, v6}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v12

    invoke-direct {v0, v9}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v9

    invoke-direct {v0, v6}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v6

    invoke-virtual {v7, v11, v12, v9, v6}, Landroid/widget/TextView;->setPadding(IIII)V

    .line 217
    iget-object v6, v0, Lio/mesalabs/unica/ota/OtaActivity;->menuBtn:Landroid/widget/TextView;

    new-instance v7, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda28;

    invoke-direct {v7, v0}, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda28;-><init>(Lio/mesalabs/unica/ota/OtaActivity;)V

    invoke-virtual {v6, v7}, Landroid/widget/TextView;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 218
    iget-object v6, v0, Lio/mesalabs/unica/ota/OtaActivity;->menuBtn:Landroid/widget/TextView;

    invoke-virtual {v3, v6}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 219
    invoke-virtual {v1, v3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 222
    invoke-static {}, Lio/mesalabs/unica/ota/OtaManifestClient;->isOverrideActive()Z

    move-result v3

    const/16 v6, 0xa

    if-eqz v3, :cond_0

    .line 223
    invoke-static {}, Lio/mesalabs/unica/ota/OtaManifestClient;->resolveManifestUrl()Ljava/lang/String;

    move-result-object v3

    new-instance v7, Ljava/lang/StringBuilder;

    invoke-direct {v7}, Ljava/lang/StringBuilder;-><init>()V

    const-string v9, "TESTE \u2022 "

    invoke-virtual {v7, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    invoke-virtual {v7, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    iget v7, v0, Lio/mesalabs/unica/ota/OtaActivity;->warnColor:I

    invoke-direct {v0, v3, v6, v7, v4}, Lio/mesalabs/unica/ota/OtaActivity;->makeMono(Ljava/lang/String;IIZ)Landroid/widget/TextView;

    move-result-object v3

    .line 224
    invoke-virtual {v3, v2}, Landroid/widget/TextView;->setGravity(I)V

    .line 225
    invoke-virtual {v3, v2}, Landroid/widget/TextView;->setSingleLine(Z)V

    .line 226
    invoke-direct {v0, v5}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v7

    invoke-direct {v0, v4}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v9

    invoke-direct {v0, v5}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v11

    invoke-direct {v0, v15}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v12

    invoke-virtual {v3, v7, v9, v11, v12}, Landroid/widget/TextView;->setPadding(IIII)V

    .line 227
    invoke-virtual {v1, v3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 231
    :cond_0
    new-instance v3, Landroid/widget/ScrollView;

    invoke-direct {v3, v0}, Landroid/widget/ScrollView;-><init>(Landroid/content/Context;)V

    .line 232
    invoke-virtual {v3, v2}, Landroid/widget/ScrollView;->setFillViewport(Z)V

    .line 233
    invoke-virtual {v3, v4}, Landroid/widget/ScrollView;->setVerticalScrollBarEnabled(Z)V

    .line 234
    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    const/4 v9, -0x1

    invoke-direct {v7, v9, v4, v13}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v1, v3, v7}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 237
    new-instance v7, Landroid/widget/LinearLayout;

    invoke-direct {v7, v0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    iput-object v7, v0, Lio/mesalabs/unica/ota/OtaActivity;->stateHost:Landroid/widget/LinearLayout;

    .line 238
    iget-object v7, v0, Lio/mesalabs/unica/ota/OtaActivity;->stateHost:Landroid/widget/LinearLayout;

    invoke-virtual {v7, v2}, Landroid/widget/LinearLayout;->setOrientation(I)V

    .line 239
    iget-object v7, v0, Lio/mesalabs/unica/ota/OtaActivity;->stateHost:Landroid/widget/LinearLayout;

    const/16 v11, 0x14

    invoke-direct {v0, v11}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v12

    invoke-direct {v0, v8}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v8

    invoke-direct {v0, v11}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v11

    invoke-direct {v0, v10}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v10

    invoke-virtual {v7, v12, v8, v11, v10}, Landroid/widget/LinearLayout;->setPadding(IIII)V

    .line 240
    iget-object v7, v0, Lio/mesalabs/unica/ota/OtaActivity;->stateHost:Landroid/widget/LinearLayout;

    new-instance v8, Landroid/view/ViewGroup$LayoutParams;

    invoke-direct {v8, v9, v9}, Landroid/view/ViewGroup$LayoutParams;-><init>(II)V

    invoke-virtual {v3, v7, v8}, Landroid/widget/ScrollView;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 244
    const-string v3, "UN1CA Carbon \u2022 ALRI Development"

    iget v7, v0, Lio/mesalabs/unica/ota/OtaActivity;->textMuted:I

    invoke-direct {v0, v3, v6, v7, v4}, Lio/mesalabs/unica/ota/OtaActivity;->makeText(Ljava/lang/String;IIZ)Landroid/widget/TextView;

    move-result-object v3

    .line 245
    const v4, 0x3d75c28f    # 0.06f

    invoke-virtual {v3, v4}, Landroid/widget/TextView;->setLetterSpacing(F)V

    .line 246
    const v4, 0x3f3851ec    # 0.72f

    invoke-virtual {v3, v4}, Landroid/widget/TextView;->setAlpha(F)V

    .line 247
    invoke-virtual {v3, v2}, Landroid/widget/TextView;->setGravity(I)V

    .line 248
    invoke-direct {v0, v5}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v2

    const/4 v4, 0x2

    invoke-direct {v0, v4}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v4

    invoke-direct {v0, v5}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v5

    invoke-direct {v0, v6}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v0

    invoke-virtual {v3, v2, v4, v5, v0}, Landroid/widget/TextView;->setPadding(IIII)V

    .line 249
    invoke-virtual {v1, v3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 251
    return-object v1
.end method

.method private centeredLp(I)Landroid/widget/LinearLayout$LayoutParams;
    .locals 2

    .line 1031
    new-instance v0, Landroid/widget/LinearLayout$LayoutParams;

    const/4 v1, -0x2

    invoke-direct {v0, v1, v1}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    .line 1033
    const/4 v1, 0x1

    iput v1, v0, Landroid/widget/LinearLayout$LayoutParams;->gravity:I

    .line 1034
    invoke-direct {p0, p1}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result p1

    iput p1, v0, Landroid/widget/LinearLayout$LayoutParams;->bottomMargin:I

    .line 1035
    return-object v0
.end method

.method private checkForUpdates()V
    .locals 4

    .line 656
    iget-boolean v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->busy:Z

    if-eqz v0, :cond_0

    return-void

    .line 657
    :cond_0
    const/4 v0, 0x1

    invoke-direct {p0, v0}, Lio/mesalabs/unica/ota/OtaActivity;->setBusy(Z)V

    .line 658
    const-string v0, "Aguarde um instante."

    const/4 v1, 0x0

    const-string v2, "Verificando atualiza\u00e7\u00f5es\u2026"

    invoke-direct {p0, v2, v0, v1}, Lio/mesalabs/unica/ota/OtaActivity;->renderLoadingState(Ljava/lang/String;Ljava/lang/String;Z)V

    .line 660
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v0

    .line 661
    iget-object v2, p0, Lio/mesalabs/unica/ota/OtaActivity;->worker:Ljava/util/concurrent/ExecutorService;

    new-instance v3, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda21;

    invoke-direct {v3, p0, v0, v1}, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda21;-><init>(Lio/mesalabs/unica/ota/OtaActivity;J)V

    invoke-interface {v2, v3}, Ljava/util/concurrent/ExecutorService;->execute(Ljava/lang/Runnable;)V

    .line 696
    return-void
.end method

.method private confirmAndInstall()V
    .locals 3

    .line 809
    iget-boolean v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->busy:Z

    if-nez v0, :cond_1

    iget-boolean v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->verifiedReady:Z

    if-eqz v0, :cond_1

    sget-object v0, Lio/mesalabs/unica/ota/OtaActivity;->ZIP_FILE:Ljava/io/File;

    invoke-virtual {v0}, Ljava/io/File;->exists()Z

    move-result v0

    if-nez v0, :cond_0

    goto :goto_0

    .line 810
    :cond_0
    new-instance v0, Landroid/app/AlertDialog$Builder;

    invoke-direct {v0, p0}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V

    .line 811
    const-string v1, "Instalar atualiza\u00e7\u00e3o"

    invoke-virtual {v0, v1}, Landroid/app/AlertDialog$Builder;->setTitle(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object v0

    .line 812
    const-string v1, "O Galaxy S23 reiniciar\u00e1 no Carbon Recovery (TWRP) para instalar o pacote verificado."

    invoke-virtual {v0, v1}, Landroid/app/AlertDialog$Builder;->setMessage(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object v0

    new-instance v1, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda7;

    invoke-direct {v1, p0}, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda7;-><init>(Lio/mesalabs/unica/ota/OtaActivity;)V

    .line 813
    const-string v2, "Instalar agora"

    invoke-virtual {v0, v2, v1}, Landroid/app/AlertDialog$Builder;->setPositiveButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object v0

    .line 814
    const-string v1, "Cancelar"

    const/4 v2, 0x0

    invoke-virtual {v0, v1, v2}, Landroid/app/AlertDialog$Builder;->setNegativeButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object v0

    .line 815
    invoke-virtual {v0}, Landroid/app/AlertDialog$Builder;->show()Landroid/app/AlertDialog;

    .line 816
    return-void

    .line 809
    :cond_1
    :goto_0
    return-void
.end method

.method private dp(I)I
    .locals 2

    .line 1053
    int-to-float p1, p1

    .line 1054
    invoke-virtual {p0}, Lio/mesalabs/unica/ota/OtaActivity;->getResources()Landroid/content/res/Resources;

    move-result-object v0

    invoke-virtual {v0}, Landroid/content/res/Resources;->getDisplayMetrics()Landroid/util/DisplayMetrics;

    move-result-object v0

    .line 1053
    const/4 v1, 0x1

    invoke-static {v1, p1, v0}, Landroid/util/TypedValue;->applyDimension(IFLandroid/util/DisplayMetrics;)F

    move-result p1

    invoke-static {p1}, Ljava/lang/Math;->round(F)I

    move-result p1

    return p1
.end method

.method private static formatBytes(J)Ljava/lang/String;
    .locals 3

    .line 925
    const-wide/16 v0, 0x400

    cmp-long v0, p0, v0

    if-gez v0, :cond_0

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0, p0, p1}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string p1, " B"

    invoke-virtual {p0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0

    .line 926
    :cond_0
    long-to-double p0, p0

    const-wide/high16 v0, 0x4090000000000000L    # 1024.0

    div-double/2addr p0, v0

    .line 927
    cmpg-double v2, p0, v0

    if-gez v2, :cond_1

    sget-object v0, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-static {p0, p1}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object p0

    filled-new-array {p0}, [Ljava/lang/Object;

    move-result-object p0

    const-string p1, "%.0f KB"

    invoke-static {v0, p1, p0}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p0

    return-object p0

    .line 928
    :cond_1
    div-double/2addr p0, v0

    .line 929
    cmpg-double v2, p0, v0

    if-gez v2, :cond_2

    sget-object v0, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-static {p0, p1}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object p0

    filled-new-array {p0}, [Ljava/lang/Object;

    move-result-object p0

    const-string p1, "%.0f MB"

    invoke-static {v0, p1, p0}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p0

    return-object p0

    .line 930
    :cond_2
    sget-object v2, Ljava/util/Locale;->US:Ljava/util/Locale;

    div-double/2addr p0, v0

    invoke-static {p0, p1}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object p0

    filled-new-array {p0}, [Ljava/lang/Object;

    move-result-object p0

    const-string p1, "%.1f GB"

    invoke-static {v2, p1, p0}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p0

    const/16 p1, 0x2e

    const/16 v0, 0x2c

    invoke-virtual {p0, p1, v0}, Ljava/lang/String;->replace(CC)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private static formatPatchLabel(Ljava/lang/String;)Ljava/lang/String;
    .locals 6

    .line 914
    if-eqz p0, :cond_2

    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_0

    goto :goto_0

    .line 916
    :cond_0
    :try_start_0
    new-instance v0, Ljava/text/SimpleDateFormat;

    const-string v1, "yyyy-MM-dd"

    sget-object v2, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-direct {v0, v1, v2}, Ljava/text/SimpleDateFormat;-><init>(Ljava/lang/String;Ljava/util/Locale;)V

    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/text/SimpleDateFormat;->parse(Ljava/lang/String;)Ljava/util/Date;

    move-result-object v0

    .line 917
    if-eqz v0, :cond_1

    .line 918
    new-instance v1, Ljava/text/SimpleDateFormat;

    const-string v2, "d \'de\' MMM \'de\' yyyy"

    new-instance v3, Ljava/util/Locale;

    const-string v4, "pt"

    const-string v5, "BR"

    invoke-direct {v3, v4, v5}, Ljava/util/Locale;-><init>(Ljava/lang/String;Ljava/lang/String;)V

    invoke-direct {v1, v2, v3}, Ljava/text/SimpleDateFormat;-><init>(Ljava/lang/String;Ljava/util/Locale;)V

    invoke-virtual {v1, v0}, Ljava/text/SimpleDateFormat;->format(Ljava/util/Date;)Ljava/lang/String;

    move-result-object p0
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    return-object p0

    .line 920
    :catch_0
    move-exception v0

    :cond_1
    nop

    .line 921
    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p0

    return-object p0

    .line 914
    :cond_2
    :goto_0
    const-string p0, "-"

    return-object p0
.end method

.method private initPalette()V
    .locals 4

    .line 143
    invoke-virtual {p0}, Lio/mesalabs/unica/ota/OtaActivity;->getResources()Landroid/content/res/Resources;

    move-result-object v0

    invoke-virtual {v0}, Landroid/content/res/Resources;->getConfiguration()Landroid/content/res/Configuration;

    move-result-object v0

    iget v0, v0, Landroid/content/res/Configuration;->uiMode:I

    and-int/lit8 v0, v0, 0x30

    .line 144
    const/16 v1, 0x20

    if-ne v0, v1, :cond_0

    const/4 v0, 0x1

    goto :goto_0

    :cond_0
    const/4 v0, 0x0

    :goto_0
    iput-boolean v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->darkMode:Z

    .line 145
    iget-boolean v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->darkMode:Z

    const-string v1, "#FAFAFA"

    const-string v2, "#09090B"

    if-eqz v0, :cond_1

    .line 146
    const-string v0, "#000000"

    invoke-static {v0}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v0

    iput v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->bgColor:I

    .line 147
    const-string v0, "#111114"

    invoke-static {v0}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v0

    iput v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->cardColor:I

    .line 148
    const-string v0, "#14FFFFFF"

    invoke-static {v0}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v3

    iput v3, p0, Lio/mesalabs/unica/ota/OtaActivity;->cardBorder:I

    .line 149
    invoke-static {v0}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v0

    iput v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->dividerColor:I

    .line 150
    invoke-static {v1}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v0

    iput v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->textMain:I

    .line 151
    const-string v0, "#A1A1AA"

    invoke-static {v0}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v0

    iput v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->textSecondary:I

    .line 152
    const-string v0, "#63636B"

    invoke-static {v0}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v0

    iput v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->textMuted:I

    .line 153
    invoke-static {v1}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v0

    iput v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->ctaBg:I

    .line 154
    invoke-static {v2}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v0

    iput v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->ctaFg:I

    .line 155
    const-string v0, "#1C1C20"

    invoke-static {v0}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v0

    iput v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->pillSecBg:I

    .line 156
    invoke-static {v1}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v0

    iput v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->pillSecFg:I

    .line 157
    const-string v0, "#1CFFFFFF"

    invoke-static {v0}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v0

    iput v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->trackColor:I

    .line 158
    const-string v0, "#0FFFFFFF"

    invoke-static {v0}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v0

    iput v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->orbitColor:I

    .line 159
    const-string v0, "#22C55E"

    invoke-static {v0}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v0

    iput v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->okColor:I

    .line 160
    const-string v0, "#1F22C55E"

    invoke-static {v0}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v0

    iput v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->okBg:I

    .line 161
    const-string v0, "#F59E0B"

    invoke-static {v0}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v0

    iput v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->warnColor:I

    .line 162
    const-string v0, "#1AF59E0B"

    invoke-static {v0}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v0

    iput v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->warnBg:I

    .line 163
    const-string v0, "#EF4444"

    invoke-static {v0}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v0

    iput v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->errColor:I

    .line 164
    const-string v0, "#1AEF4444"

    invoke-static {v0}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v0

    iput v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->errBg:I

    goto/16 :goto_1

    .line 166
    :cond_1
    const-string v0, "#F5F5F7"

    invoke-static {v0}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v0

    iput v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->bgColor:I

    .line 167
    const-string v0, "#FFFFFF"

    invoke-static {v0}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v0

    iput v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->cardColor:I

    .line 168
    const-string v0, "#1409090B"

    invoke-static {v0}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v0

    iput v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->cardBorder:I

    .line 169
    const-string v0, "#1209090B"

    invoke-static {v0}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v0

    iput v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->dividerColor:I

    .line 170
    invoke-static {v2}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v0

    iput v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->textMain:I

    .line 171
    const-string v0, "#52525B"

    invoke-static {v0}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v0

    iput v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->textSecondary:I

    .line 172
    const-string v0, "#8E8E96"

    invoke-static {v0}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v0

    iput v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->textMuted:I

    .line 173
    invoke-static {v2}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v0

    iput v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->ctaBg:I

    .line 174
    invoke-static {v1}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v0

    iput v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->ctaFg:I

    .line 175
    const-string v0, "#E8E8EC"

    invoke-static {v0}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v0

    iput v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->pillSecBg:I

    .line 176
    invoke-static {v2}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v0

    iput v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->pillSecFg:I

    .line 177
    const-string v0, "#1709090B"

    invoke-static {v0}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v0

    iput v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->trackColor:I

    .line 178
    const-string v0, "#0D09090B"

    invoke-static {v0}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v0

    iput v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->orbitColor:I

    .line 179
    const-string v0, "#16A34A"

    invoke-static {v0}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v0

    iput v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->okColor:I

    .line 180
    const-string v0, "#1A16A34A"

    invoke-static {v0}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v0

    iput v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->okBg:I

    .line 181
    const-string v0, "#B45309"

    invoke-static {v0}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v0

    iput v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->warnColor:I

    .line 182
    const-string v0, "#1AD97706"

    invoke-static {v0}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v0

    iput v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->warnBg:I

    .line 183
    const-string v0, "#DC2626"

    invoke-static {v0}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v0

    iput v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->errColor:I

    .line 184
    const-string v0, "#1ADC2626"

    invoke-static {v0}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v0

    iput v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->errBg:I

    .line 186
    :goto_1
    return-void
.end method

.method static synthetic lambda$buildRoot$0(Landroid/view/View;Landroid/view/WindowInsets;)Landroid/view/WindowInsets;
    .locals 3

    .line 193
    invoke-virtual {p1}, Landroid/view/WindowInsets;->getSystemWindowInsetTop()I

    move-result v0

    invoke-virtual {p1}, Landroid/view/WindowInsets;->getSystemWindowInsetBottom()I

    move-result v1

    const/4 v2, 0x0

    invoke-virtual {p0, v2, v0, v2, v1}, Landroid/view/View;->setPadding(IIII)V

    .line 194
    return-object p1
.end method

.method static synthetic lambda$renderErrorState$0(Ljava/lang/Runnable;Landroid/view/View;)V
    .locals 0

    .line 437
    invoke-interface {p0}, Ljava/lang/Runnable;->run()V

    return-void
.end method

.method private makeCarbonCard(II)Landroid/widget/LinearLayout;
    .locals 4

    .line 940
    new-instance v0, Landroid/widget/LinearLayout;

    invoke-direct {v0, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    .line 941
    const/4 v1, 0x1

    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->setOrientation(I)V

    .line 942
    invoke-direct {p0, p1}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v2

    invoke-direct {p0, p2}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v3

    invoke-direct {p0, p1}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result p1

    invoke-direct {p0, p2}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result p2

    invoke-virtual {v0, v2, v3, p1, p2}, Landroid/widget/LinearLayout;->setPadding(IIII)V

    .line 943
    iget p1, p0, Lio/mesalabs/unica/ota/OtaActivity;->cardColor:I

    iget p2, p0, Lio/mesalabs/unica/ota/OtaActivity;->cardBorder:I

    const/16 v2, 0x1a

    invoke-direct {p0, v2, p1, p2, v1}, Lio/mesalabs/unica/ota/OtaActivity;->roundedRect(IIII)Landroid/graphics/drawable/GradientDrawable;

    move-result-object p1

    invoke-virtual {v0, p1}, Landroid/widget/LinearLayout;->setBackground(Landroid/graphics/drawable/Drawable;)V

    .line 944
    return-object v0
.end method

.method private makeEyebrow(Ljava/lang/String;)Landroid/widget/TextView;
    .locals 3

    .line 934
    iget v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->textMuted:I

    const/4 v1, 0x1

    const/16 v2, 0xa

    invoke-direct {p0, p1, v2, v0, v1}, Lio/mesalabs/unica/ota/OtaActivity;->makeText(Ljava/lang/String;IIZ)Landroid/widget/TextView;

    move-result-object p1

    .line 935
    const v0, 0x3e23d70a    # 0.16f

    invoke-virtual {p1, v0}, Landroid/widget/TextView;->setLetterSpacing(F)V

    .line 936
    return-object p1
.end method

.method private makeHairline(I)Landroid/view/View;
    .locals 4

    .line 960
    new-instance v0, Landroid/view/View;

    invoke-direct {v0, p0}, Landroid/view/View;-><init>(Landroid/content/Context;)V

    .line 961
    iget v1, p0, Lio/mesalabs/unica/ota/OtaActivity;->dividerColor:I

    invoke-virtual {v0, v1}, Landroid/view/View;->setBackgroundColor(I)V

    .line 962
    new-instance v1, Landroid/widget/LinearLayout$LayoutParams;

    .line 963
    const/4 v2, 0x1

    invoke-direct {p0, v2}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v3

    invoke-static {v2, v3}, Ljava/lang/Math;->max(II)I

    move-result v2

    const/4 v3, -0x1

    invoke-direct {v1, v3, v2}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    .line 964
    invoke-direct {p0, p1}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v2

    iput v2, v1, Landroid/widget/LinearLayout$LayoutParams;->topMargin:I

    .line 965
    invoke-direct {p0, p1}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result p1

    iput p1, v1, Landroid/widget/LinearLayout$LayoutParams;->bottomMargin:I

    .line 966
    invoke-virtual {v0, v1}, Landroid/view/View;->setLayoutParams(Landroid/view/ViewGroup$LayoutParams;)V

    .line 967
    return-object v0
.end method

.method private makeKeyValueRow(Ljava/lang/String;Ljava/lang/String;I)Landroid/widget/LinearLayout;
    .locals 6

    .line 948
    new-instance v0, Landroid/widget/LinearLayout;

    invoke-direct {v0, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    .line 949
    const/4 v1, 0x0

    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->setOrientation(I)V

    .line 950
    const/16 v2, 0x10

    invoke-virtual {v0, v2}, Landroid/widget/LinearLayout;->setGravity(I)V

    .line 951
    iget v2, p0, Lio/mesalabs/unica/ota/OtaActivity;->textSecondary:I

    const/16 v3, 0xd

    invoke-direct {p0, p1, v3, v2, v1}, Lio/mesalabs/unica/ota/OtaActivity;->makeText(Ljava/lang/String;IIZ)Landroid/widget/TextView;

    move-result-object p1

    .line 952
    new-instance v2, Landroid/widget/LinearLayout$LayoutParams;

    const/4 v4, -0x2

    const/high16 v5, 0x3f800000    # 1.0f

    invoke-direct {v2, v1, v4, v5}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v0, p1, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 953
    const/4 p1, 0x1

    invoke-direct {p0, p2, v3, p3, p1}, Lio/mesalabs/unica/ota/OtaActivity;->makeText(Ljava/lang/String;IIZ)Landroid/widget/TextView;

    move-result-object p1

    .line 954
    const p2, 0x800005

    invoke-virtual {p1, p2}, Landroid/widget/TextView;->setGravity(I)V

    .line 955
    invoke-virtual {v0, p1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 956
    return-object v0
.end method

.method private makeMono(Ljava/lang/String;IIZ)Landroid/widget/TextView;
    .locals 1

    .line 986
    new-instance v0, Landroid/widget/TextView;

    invoke-direct {v0, p0}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    .line 987
    invoke-virtual {v0, p1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 988
    const/4 p1, 0x2

    int-to-float p2, p2

    invoke-virtual {v0, p1, p2}, Landroid/widget/TextView;->setTextSize(IF)V

    .line 989
    invoke-virtual {v0, p3}, Landroid/widget/TextView;->setTextColor(I)V

    .line 990
    sget-object p1, Landroid/graphics/Typeface;->MONOSPACE:Landroid/graphics/Typeface;

    invoke-virtual {v0, p1, p4}, Landroid/widget/TextView;->setTypeface(Landroid/graphics/Typeface;I)V

    .line 991
    return-object v0
.end method

.method private makePrimaryPill(Ljava/lang/String;)Landroid/widget/Button;
    .locals 4

    .line 995
    new-instance v0, Landroid/widget/Button;

    invoke-direct {v0, p0}, Landroid/widget/Button;-><init>(Landroid/content/Context;)V

    .line 996
    invoke-virtual {v0, p1}, Landroid/widget/Button;->setText(Ljava/lang/CharSequence;)V

    .line 997
    const/4 p1, 0x0

    invoke-virtual {v0, p1}, Landroid/widget/Button;->setAllCaps(Z)V

    .line 998
    iget v1, p0, Lio/mesalabs/unica/ota/OtaActivity;->ctaFg:I

    invoke-virtual {v0, v1}, Landroid/widget/Button;->setTextColor(I)V

    .line 999
    const/4 v1, 0x2

    const/high16 v2, 0x41700000    # 15.0f

    invoke-virtual {v0, v1, v2}, Landroid/widget/Button;->setTextSize(IF)V

    .line 1000
    sget-object v1, Landroid/graphics/Typeface;->DEFAULT_BOLD:Landroid/graphics/Typeface;

    invoke-virtual {v0, v1}, Landroid/widget/Button;->setTypeface(Landroid/graphics/Typeface;)V

    .line 1001
    const/16 v1, 0x3e7

    iget v2, p0, Lio/mesalabs/unica/ota/OtaActivity;->ctaBg:I

    invoke-direct {p0, v1, v2, p1, p1}, Lio/mesalabs/unica/ota/OtaActivity;->roundedRect(IIII)Landroid/graphics/drawable/GradientDrawable;

    move-result-object p1

    invoke-virtual {v0, p1}, Landroid/widget/Button;->setBackground(Landroid/graphics/drawable/Drawable;)V

    .line 1002
    const/16 p1, 0x14

    invoke-direct {p0, p1}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v1

    const/16 v2, 0xe

    invoke-direct {p0, v2}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v3

    invoke-direct {p0, p1}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result p1

    invoke-direct {p0, v2}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v2

    invoke-virtual {v0, v1, v3, p1, v2}, Landroid/widget/Button;->setPadding(IIII)V

    .line 1003
    const/4 p1, 0x0

    invoke-virtual {v0, p1}, Landroid/widget/Button;->setStateListAnimator(Landroid/animation/StateListAnimator;)V

    .line 1004
    return-object v0
.end method

.method private makeSecondaryPill(Ljava/lang/String;)Landroid/widget/Button;
    .locals 4

    .line 1008
    new-instance v0, Landroid/widget/Button;

    invoke-direct {v0, p0}, Landroid/widget/Button;-><init>(Landroid/content/Context;)V

    .line 1009
    invoke-virtual {v0, p1}, Landroid/widget/Button;->setText(Ljava/lang/CharSequence;)V

    .line 1010
    const/4 p1, 0x0

    invoke-virtual {v0, p1}, Landroid/widget/Button;->setAllCaps(Z)V

    .line 1011
    iget p1, p0, Lio/mesalabs/unica/ota/OtaActivity;->pillSecFg:I

    invoke-virtual {v0, p1}, Landroid/widget/Button;->setTextColor(I)V

    .line 1012
    const/4 p1, 0x2

    const/high16 v1, 0x41700000    # 15.0f

    invoke-virtual {v0, p1, v1}, Landroid/widget/Button;->setTextSize(IF)V

    .line 1013
    sget-object p1, Landroid/graphics/Typeface;->DEFAULT_BOLD:Landroid/graphics/Typeface;

    invoke-virtual {v0, p1}, Landroid/widget/Button;->setTypeface(Landroid/graphics/Typeface;)V

    .line 1014
    iget p1, p0, Lio/mesalabs/unica/ota/OtaActivity;->pillSecBg:I

    iget v1, p0, Lio/mesalabs/unica/ota/OtaActivity;->cardBorder:I

    const/4 v2, 0x1

    const/16 v3, 0x3e7

    invoke-direct {p0, v3, p1, v1, v2}, Lio/mesalabs/unica/ota/OtaActivity;->roundedRect(IIII)Landroid/graphics/drawable/GradientDrawable;

    move-result-object p1

    invoke-virtual {v0, p1}, Landroid/widget/Button;->setBackground(Landroid/graphics/drawable/Drawable;)V

    .line 1015
    const/16 p1, 0x14

    invoke-direct {p0, p1}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v1

    const/16 v2, 0xe

    invoke-direct {p0, v2}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v3

    invoke-direct {p0, p1}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result p1

    invoke-direct {p0, v2}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v2

    invoke-virtual {v0, v1, v3, p1, v2}, Landroid/widget/Button;->setPadding(IIII)V

    .line 1016
    const/4 p1, 0x0

    invoke-virtual {v0, p1}, Landroid/widget/Button;->setStateListAnimator(Landroid/animation/StateListAnimator;)V

    .line 1017
    return-object v0
.end method

.method private makeText(Ljava/lang/String;IIZ)Landroid/widget/TextView;
    .locals 1

    .line 977
    new-instance v0, Landroid/widget/TextView;

    invoke-direct {v0, p0}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    .line 978
    invoke-virtual {v0, p1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 979
    const/4 p1, 0x2

    int-to-float p2, p2

    invoke-virtual {v0, p1, p2}, Landroid/widget/TextView;->setTextSize(IF)V

    .line 980
    invoke-virtual {v0, p3}, Landroid/widget/TextView;->setTextColor(I)V

    .line 981
    if-eqz p4, :cond_0

    sget-object p1, Landroid/graphics/Typeface;->DEFAULT_BOLD:Landroid/graphics/Typeface;

    invoke-virtual {v0, p1}, Landroid/widget/TextView;->setTypeface(Landroid/graphics/Typeface;)V

    .line 982
    :cond_0
    return-object v0
.end method

.method private maybePromptDeleteOldPackage()V
    .locals 4

    .line 382
    iget-boolean v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->busy:Z

    if-nez v0, :cond_0

    iget-boolean v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->verifiedReady:Z

    if-nez v0, :cond_0

    iget-boolean v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->cleanupPromptShown:Z

    if-nez v0, :cond_0

    sget-object v0, Lio/mesalabs/unica/ota/OtaActivity;->ZIP_FILE:Ljava/io/File;

    invoke-virtual {v0}, Ljava/io/File;->exists()Z

    move-result v0

    if-eqz v0, :cond_0

    sget-object v0, Lio/mesalabs/unica/ota/OtaActivity;->ZIP_FILE:Ljava/io/File;

    invoke-virtual {v0}, Ljava/io/File;->length()J

    move-result-wide v0

    const-wide/16 v2, 0x0

    cmp-long v0, v0, v2

    if-lez v0, :cond_0

    .line 383
    const/4 v0, 0x1

    iput-boolean v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->cleanupPromptShown:Z

    .line 384
    invoke-direct {p0}, Lio/mesalabs/unica/ota/OtaActivity;->showDeleteOldPackageDialog()V

    .line 386
    :cond_0
    return-void
.end method

.method private static parseLongSafe(Ljava/lang/String;J)J
    .locals 0

    .line 898
    :try_start_0
    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p0

    invoke-static {p0}, Ljava/lang/Long;->parseLong(Ljava/lang/String;)J

    move-result-wide p0
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    return-wide p0

    .line 899
    :catch_0
    move-exception p0

    .line 900
    return-wide p1
.end method

.method private pickLocalZip()V
    .locals 4

    .line 749
    iget-boolean v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->busy:Z

    if-eqz v0, :cond_0

    return-void

    .line 750
    :cond_0
    new-instance v0, Landroid/content/Intent;

    const-string v1, "android.intent.action.OPEN_DOCUMENT"

    invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V

    .line 751
    const-string v1, "android.intent.category.OPENABLE"

    invoke-virtual {v0, v1}, Landroid/content/Intent;->addCategory(Ljava/lang/String;)Landroid/content/Intent;

    .line 752
    const-string v1, "application/zip"

    invoke-virtual {v0, v1}, Landroid/content/Intent;->setType(Ljava/lang/String;)Landroid/content/Intent;

    .line 754
    const/16 v1, 0x1069

    :try_start_0
    invoke-virtual {p0, v0, v1}, Lio/mesalabs/unica/ota/OtaActivity;->startActivityForResult(Landroid/content/Intent;I)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 758
    goto :goto_0

    .line 755
    :catch_0
    move-exception v0

    .line 756
    new-instance v0, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda11;

    invoke-direct {v0, p0}, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda11;-><init>(Lio/mesalabs/unica/ota/OtaActivity;)V

    const-string v1, "Voltar"

    const-string v2, "Seletor indispon\u00edvel"

    const-string v3, "Nenhum gerenciador de arquivos encontrado."

    invoke-direct {p0, v2, v3, v0, v1}, Lio/mesalabs/unica/ota/OtaActivity;->renderErrorState(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Runnable;Ljava/lang/String;)V

    .line 759
    :goto_0
    return-void
.end method

.method private pillLp(I)Landroid/widget/LinearLayout$LayoutParams;
    .locals 3

    .line 1046
    new-instance v0, Landroid/widget/LinearLayout$LayoutParams;

    const/4 v1, -0x1

    const/4 v2, -0x2

    invoke-direct {v0, v1, v2}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    .line 1048
    invoke-direct {p0, p1}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result p1

    iput p1, v0, Landroid/widget/LinearLayout$LayoutParams;->topMargin:I

    .line 1049
    return-object v0
.end method

.method private static prop(Ljava/lang/String;)Ljava/lang/String;
    .locals 1

    .line 889
    const-string v0, ""

    :try_start_0
    invoke-static {p0}, Lio/mesalabs/unica/ota/OtaPackage;->prop(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    .line 890
    if-nez p0, :cond_0

    goto :goto_0

    :cond_0
    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :goto_0
    return-object v0

    .line 891
    :catchall_0
    move-exception p0

    .line 892
    return-object v0
.end method

.method private renderAvailableState(Lio/mesalabs/unica/ota/OtaManifestClient$Release;)V
    .locals 14

    .line 447
    invoke-direct {p0}, Lio/mesalabs/unica/ota/OtaActivity;->stopActiveRing()V

    .line 448
    iput-object p1, p0, Lio/mesalabs/unica/ota/OtaActivity;->pendingRelease:Lio/mesalabs/unica/ota/OtaManifestClient$Release;

    .line 450
    new-instance v0, Landroid/widget/LinearLayout;

    invoke-direct {v0, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    .line 451
    const/4 v1, 0x1

    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->setOrientation(I)V

    .line 452
    const/16 v2, 0xc

    invoke-direct {p0, v2}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v2

    const/4 v3, 0x4

    invoke-direct {p0, v3}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v4

    const/4 v5, 0x0

    invoke-virtual {v0, v5, v2, v5, v4}, Landroid/widget/LinearLayout;->setPadding(IIII)V

    .line 454
    new-instance v2, Landroid/widget/LinearLayout;

    invoke-direct {v2, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    .line 455
    invoke-virtual {v2, v1}, Landroid/widget/LinearLayout;->setOrientation(I)V

    .line 457
    new-instance v4, Landroid/widget/LinearLayout;

    invoke-direct {v4, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    .line 458
    invoke-virtual {v4, v1}, Landroid/widget/LinearLayout;->setOrientation(I)V

    .line 459
    invoke-direct {p0, v3}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v6

    invoke-direct {p0, v3}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v7

    const/16 v8, 0x10

    invoke-direct {p0, v8}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v9

    invoke-virtual {v4, v6, v5, v7, v9}, Landroid/widget/LinearLayout;->setPadding(IIII)V

    .line 460
    const-string v6, "UN1CA CARBON IX"

    invoke-direct {p0, v6}, Lio/mesalabs/unica/ota/OtaActivity;->makeEyebrow(Ljava/lang/String;)Landroid/widget/TextView;

    move-result-object v6

    const/4 v7, 0x6

    invoke-direct {p0, v7}, Lio/mesalabs/unica/ota/OtaActivity;->startLp(I)Landroid/widget/LinearLayout$LayoutParams;

    move-result-object v7

    invoke-virtual {v4, v6, v7}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 462
    const/16 v6, 0x19

    iget v7, p0, Lio/mesalabs/unica/ota/OtaActivity;->textMain:I

    const-string v9, "Atualiza\u00e7\u00e3o dispon\u00edvel"

    invoke-direct {p0, v9, v6, v7, v1}, Lio/mesalabs/unica/ota/OtaActivity;->makeText(Ljava/lang/String;IIZ)Landroid/widget/TextView;

    move-result-object v6

    .line 463
    const v7, -0x43333333    # -0.025f

    invoke-virtual {v6, v7}, Landroid/widget/TextView;->setLetterSpacing(F)V

    .line 464
    invoke-direct {p0, v3}, Lio/mesalabs/unica/ota/OtaActivity;->startLp(I)Landroid/widget/LinearLayout$LayoutParams;

    move-result-object v7

    invoke-virtual {v4, v6, v7}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 466
    const-string v6, "ro.unica.device"

    invoke-static {v6}, Lio/mesalabs/unica/ota/OtaActivity;->prop(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v6

    .line 467
    invoke-virtual {v6}, Ljava/lang/String;->isEmpty()Z

    move-result v7

    if-eqz v7, :cond_0

    const-string v6, "dm1q"

    .line 468
    :cond_0
    iget-object v7, p1, Lio/mesalabs/unica/ota/OtaManifestClient$Release;->version:Ljava/lang/String;

    invoke-virtual {v7}, Ljava/lang/String;->isEmpty()Z

    move-result v7

    if-eqz v7, :cond_1

    iget-object v7, p1, Lio/mesalabs/unica/ota/OtaManifestClient$Release;->filename:Ljava/lang/String;

    goto :goto_0

    :cond_1
    iget-object v7, p1, Lio/mesalabs/unica/ota/OtaManifestClient$Release;->version:Ljava/lang/String;

    :goto_0
    invoke-static {v7}, Lio/mesalabs/unica/ota/OtaActivity;->shortCarbonVersion(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    .line 469
    iget-boolean v9, p1, Lio/mesalabs/unica/ota/OtaManifestClient$Release;->incremental:Z

    if-eqz v9, :cond_2

    const-string v9, "Delta"

    goto :goto_1

    :cond_2
    const-string v9, "Full"

    .line 470
    :goto_1
    new-instance v10, Ljava/lang/StringBuilder;

    invoke-direct {v10}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v10, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v10

    const-string v11, " \u2022 Galaxy S23 ("

    invoke-virtual {v10, v11}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v10

    invoke-virtual {v10, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    const-string v10, ") \u2022 "

    invoke-virtual {v6, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v6

    iget v9, p0, Lio/mesalabs/unica/ota/OtaActivity;->textSecondary:I

    const/16 v10, 0xd

    invoke-direct {p0, v6, v10, v9, v5}, Lio/mesalabs/unica/ota/OtaActivity;->makeText(Ljava/lang/String;IIZ)Landroid/widget/TextView;

    move-result-object v6

    invoke-virtual {v4, v6}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 472
    invoke-virtual {v2, v4}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 474
    const/16 v4, 0x14

    invoke-direct {p0, v4, v4}, Lio/mesalabs/unica/ota/OtaActivity;->makeCarbonCard(II)Landroid/widget/LinearLayout;

    move-result-object v4

    .line 475
    const/16 v6, 0xe

    iget v9, p0, Lio/mesalabs/unica/ota/OtaActivity;->textMain:I

    const-string v11, "O que h\u00e1 de novo"

    invoke-direct {p0, v11, v6, v9, v1}, Lio/mesalabs/unica/ota/OtaActivity;->makeText(Ljava/lang/String;IIZ)Landroid/widget/TextView;

    move-result-object v1

    .line 476
    const v6, -0x43dc28f6    # -0.01f

    invoke-virtual {v1, v6}, Landroid/widget/TextView;->setLetterSpacing(F)V

    .line 477
    const/16 v6, 0xa

    invoke-direct {p0, v6}, Lio/mesalabs/unica/ota/OtaActivity;->startLp(I)Landroid/widget/LinearLayout$LayoutParams;

    move-result-object v9

    invoke-virtual {v4, v1, v9}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 479
    iget-object v1, p1, Lio/mesalabs/unica/ota/OtaManifestClient$Release;->changelog:Ljava/lang/String;

    invoke-virtual {v1}, Ljava/lang/String;->isEmpty()Z

    move-result v1

    if-eqz v1, :cond_3

    .line 480
    const-string v1, "Melhorias de estabilidade, seguran\u00e7a e desempenho para UN1CA Carbon IX."

    goto :goto_2

    .line 481
    :cond_3
    iget-object v1, p1, Lio/mesalabs/unica/ota/OtaManifestClient$Release;->changelog:Ljava/lang/String;

    .line 482
    :goto_2
    iget v9, p0, Lio/mesalabs/unica/ota/OtaActivity;->textSecondary:I

    invoke-direct {p0, v1, v10, v9, v5}, Lio/mesalabs/unica/ota/OtaActivity;->makeText(Ljava/lang/String;IIZ)Landroid/widget/TextView;

    move-result-object v1

    .line 483
    invoke-direct {p0, v3}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v3

    int-to-float v3, v3

    const/high16 v9, 0x3f800000    # 1.0f

    invoke-virtual {v1, v3, v9}, Landroid/widget/TextView;->setLineSpacing(FF)V

    .line 484
    invoke-virtual {v4, v1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 486
    invoke-direct {p0, v8}, Lio/mesalabs/unica/ota/OtaActivity;->makeHairline(I)Landroid/view/View;

    move-result-object v1

    invoke-virtual {v4, v1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 487
    const-string v1, "Vers\u00e3o"

    iget v3, p0, Lio/mesalabs/unica/ota/OtaActivity;->textMain:I

    invoke-direct {p0, v1, v7, v3}, Lio/mesalabs/unica/ota/OtaActivity;->makeKeyValueRow(Ljava/lang/String;Ljava/lang/String;I)Landroid/widget/LinearLayout;

    move-result-object v1

    invoke-virtual {v4, v1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 488
    invoke-direct {p0, v6}, Lio/mesalabs/unica/ota/OtaActivity;->spacer(I)Landroid/view/View;

    move-result-object v1

    invoke-virtual {v4, v1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 489
    iget-wide v10, p1, Lio/mesalabs/unica/ota/OtaManifestClient$Release;->size:J

    const-wide/16 v12, 0x0

    cmp-long v1, v10, v12

    if-lez v1, :cond_4

    iget-wide v10, p1, Lio/mesalabs/unica/ota/OtaManifestClient$Release;->size:J

    invoke-static {v10, v11}, Lio/mesalabs/unica/ota/OtaActivity;->formatBytes(J)Ljava/lang/String;

    move-result-object v1

    goto :goto_3

    :cond_4
    const-string v1, "-"

    :goto_3
    iget v3, p0, Lio/mesalabs/unica/ota/OtaActivity;->textMain:I

    const-string v7, "Tamanho"

    invoke-direct {p0, v7, v1, v3}, Lio/mesalabs/unica/ota/OtaActivity;->makeKeyValueRow(Ljava/lang/String;Ljava/lang/String;I)Landroid/widget/LinearLayout;

    move-result-object v1

    invoke-virtual {v4, v1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 490
    iget-object v1, p1, Lio/mesalabs/unica/ota/OtaManifestClient$Release;->patch:Ljava/lang/String;

    invoke-virtual {v1}, Ljava/lang/String;->isEmpty()Z

    move-result v1

    if-nez v1, :cond_5

    .line 491
    invoke-direct {p0, v6}, Lio/mesalabs/unica/ota/OtaActivity;->spacer(I)Landroid/view/View;

    move-result-object v1

    invoke-virtual {v4, v1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 492
    iget-object v1, p1, Lio/mesalabs/unica/ota/OtaManifestClient$Release;->patch:Ljava/lang/String;

    invoke-static {v1}, Lio/mesalabs/unica/ota/OtaActivity;->formatPatchLabel(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    iget v3, p0, Lio/mesalabs/unica/ota/OtaActivity;->textMain:I

    const-string v6, "Patch de seguran\u00e7a"

    invoke-direct {p0, v6, v1, v3}, Lio/mesalabs/unica/ota/OtaActivity;->makeKeyValueRow(Ljava/lang/String;Ljava/lang/String;I)Landroid/widget/LinearLayout;

    move-result-object v1

    invoke-virtual {v4, v1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 495
    :cond_5
    invoke-virtual {v2, v4}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 497
    new-instance v1, Landroid/widget/LinearLayout$LayoutParams;

    const/4 v3, -0x1

    invoke-direct {v1, v3, v5, v9}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v0, v2, v1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 500
    const-string v1, "Baixar e instalar"

    invoke-direct {p0, v1}, Lio/mesalabs/unica/ota/OtaActivity;->makePrimaryPill(Ljava/lang/String;)Landroid/widget/Button;

    move-result-object v1

    .line 501
    new-instance v2, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda25;

    invoke-direct {v2, p0, p1}, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda25;-><init>(Lio/mesalabs/unica/ota/OtaActivity;Lio/mesalabs/unica/ota/OtaManifestClient$Release;)V

    invoke-virtual {v1, v2}, Landroid/widget/Button;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 502
    invoke-direct {p0, v8}, Lio/mesalabs/unica/ota/OtaActivity;->pillLp(I)Landroid/widget/LinearLayout$LayoutParams;

    move-result-object p1

    invoke-virtual {v0, v1, p1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 504
    invoke-direct {p0, v0}, Lio/mesalabs/unica/ota/OtaActivity;->swapStateView(Landroid/view/View;)V

    .line 505
    return-void
.end method

.method private renderDownloadingState(ILjava/lang/String;)V
    .locals 9

    .line 511
    invoke-direct {p0}, Lio/mesalabs/unica/ota/OtaActivity;->stopActiveRing()V

    .line 512
    new-instance v0, Landroid/widget/LinearLayout;

    invoke-direct {v0, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    .line 513
    const/4 v1, 0x1

    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->setOrientation(I)V

    .line 514
    const/16 v2, 0x18

    invoke-direct {p0, v2}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v3

    const/4 v4, 0x4

    invoke-direct {p0, v4}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v5

    const/4 v6, 0x0

    invoke-virtual {v0, v6, v3, v6, v5}, Landroid/widget/LinearLayout;->setPadding(IIII)V

    .line 516
    new-instance v3, Landroid/widget/LinearLayout;

    invoke-direct {v3, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    .line 517
    invoke-virtual {v3, v1}, Landroid/widget/LinearLayout;->setOrientation(I)V

    .line 518
    const/16 v5, 0x11

    invoke-virtual {v3, v5}, Landroid/widget/LinearLayout;->setGravity(I)V

    .line 519
    invoke-direct {p0, v2}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v2

    invoke-virtual {v3, v6, v6, v6, v2}, Landroid/widget/LinearLayout;->setPadding(IIII)V

    .line 521
    new-instance v2, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;

    invoke-direct {v2, p0, p0}, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;-><init>(Lio/mesalabs/unica/ota/OtaActivity;Landroid/content/Context;)V

    .line 522
    new-instance v5, Landroid/widget/LinearLayout$LayoutParams;

    const/16 v7, 0x84

    invoke-direct {p0, v7}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v8

    invoke-direct {p0, v7}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v7

    invoke-direct {v5, v8, v7}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    .line 523
    const/16 v7, 0x1c

    invoke-direct {p0, v7}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v7

    iput v7, v5, Landroid/widget/LinearLayout$LayoutParams;->bottomMargin:I

    .line 524
    invoke-virtual {v3, v2, v5}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 525
    if-ltz p1, :cond_0

    .line 526
    invoke-virtual {v2, p1}, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->setProgressMode(I)V

    goto :goto_0

    .line 528
    :cond_0
    invoke-virtual {v2}, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->setScanMode()V

    .line 530
    :goto_0
    iput-object v2, p0, Lio/mesalabs/unica/ota/OtaActivity;->activeRingView:Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;

    .line 532
    const-string v2, "UN1CA CARBON IX"

    invoke-direct {p0, v2}, Lio/mesalabs/unica/ota/OtaActivity;->makeEyebrow(Ljava/lang/String;)Landroid/widget/TextView;

    move-result-object v2

    const/16 v5, 0x8

    invoke-direct {p0, v5}, Lio/mesalabs/unica/ota/OtaActivity;->centeredLp(I)Landroid/widget/LinearLayout$LayoutParams;

    move-result-object v5

    invoke-virtual {v3, v2, v5}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 534
    const/16 v2, 0x13

    iget v5, p0, Lio/mesalabs/unica/ota/OtaActivity;->textMain:I

    const-string v7, "Baixando atualiza\u00e7\u00e3o\u2026"

    invoke-direct {p0, v7, v2, v5, v1}, Lio/mesalabs/unica/ota/OtaActivity;->makeText(Ljava/lang/String;IIZ)Landroid/widget/TextView;

    move-result-object v2

    iput-object v2, p0, Lio/mesalabs/unica/ota/OtaActivity;->downloadTitleView:Landroid/widget/TextView;

    .line 535
    iget-object v2, p0, Lio/mesalabs/unica/ota/OtaActivity;->downloadTitleView:Landroid/widget/TextView;

    const v5, -0x438a3d71    # -0.015f

    invoke-virtual {v2, v5}, Landroid/widget/TextView;->setLetterSpacing(F)V

    .line 536
    iget-object v2, p0, Lio/mesalabs/unica/ota/OtaActivity;->downloadTitleView:Landroid/widget/TextView;

    invoke-virtual {v2, v1}, Landroid/widget/TextView;->setGravity(I)V

    .line 537
    iget-object v2, p0, Lio/mesalabs/unica/ota/OtaActivity;->downloadTitleView:Landroid/widget/TextView;

    const/4 v5, 0x6

    invoke-direct {p0, v5}, Lio/mesalabs/unica/ota/OtaActivity;->centeredLp(I)Landroid/widget/LinearLayout$LayoutParams;

    move-result-object v5

    invoke-virtual {v3, v2, v5}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 539
    const/16 v2, 0xd

    iget v5, p0, Lio/mesalabs/unica/ota/OtaActivity;->textSecondary:I

    invoke-direct {p0, p2, v2, v5, v6}, Lio/mesalabs/unica/ota/OtaActivity;->makeText(Ljava/lang/String;IIZ)Landroid/widget/TextView;

    move-result-object p2

    iput-object p2, p0, Lio/mesalabs/unica/ota/OtaActivity;->downloadSubView:Landroid/widget/TextView;

    .line 540
    iget-object p2, p0, Lio/mesalabs/unica/ota/OtaActivity;->downloadSubView:Landroid/widget/TextView;

    invoke-virtual {p2, v1}, Landroid/widget/TextView;->setGravity(I)V

    .line 541
    iget-object p2, p0, Lio/mesalabs/unica/ota/OtaActivity;->downloadSubView:Landroid/widget/TextView;

    const/16 v1, 0x14

    invoke-direct {p0, v1}, Lio/mesalabs/unica/ota/OtaActivity;->centeredLp(I)Landroid/widget/LinearLayout$LayoutParams;

    move-result-object v1

    invoke-virtual {v3, p2, v1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 544
    const/16 p2, 0xb0

    invoke-direct {p0, p2}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result p2

    iput p2, p0, Lio/mesalabs/unica/ota/OtaActivity;->downloadBarWidthPx:I

    .line 545
    new-instance p2, Landroid/widget/FrameLayout;

    invoke-direct {p2, p0}, Landroid/widget/FrameLayout;-><init>(Landroid/content/Context;)V

    .line 546
    iget v1, p0, Lio/mesalabs/unica/ota/OtaActivity;->trackColor:I

    const/16 v2, 0x3e7

    invoke-direct {p0, v2, v1, v6, v6}, Lio/mesalabs/unica/ota/OtaActivity;->roundedRect(IIII)Landroid/graphics/drawable/GradientDrawable;

    move-result-object v1

    invoke-virtual {p2, v1}, Landroid/widget/FrameLayout;->setBackground(Landroid/graphics/drawable/Drawable;)V

    .line 547
    new-instance v1, Landroid/view/View;

    invoke-direct {v1, p0}, Landroid/view/View;-><init>(Landroid/content/Context;)V

    iput-object v1, p0, Lio/mesalabs/unica/ota/OtaActivity;->downloadBarFill:Landroid/view/View;

    .line 548
    iget-object v1, p0, Lio/mesalabs/unica/ota/OtaActivity;->downloadBarFill:Landroid/view/View;

    iget v5, p0, Lio/mesalabs/unica/ota/OtaActivity;->textMain:I

    invoke-direct {p0, v2, v5, v6, v6}, Lio/mesalabs/unica/ota/OtaActivity;->roundedRect(IIII)Landroid/graphics/drawable/GradientDrawable;

    move-result-object v2

    invoke-virtual {v1, v2}, Landroid/view/View;->setBackground(Landroid/graphics/drawable/Drawable;)V

    .line 549
    if-ltz p1, :cond_1

    invoke-direct {p0, v4}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v1

    iget v2, p0, Lio/mesalabs/unica/ota/OtaActivity;->downloadBarWidthPx:I

    const/16 v4, 0x64

    invoke-static {v4, p1}, Ljava/lang/Math;->min(II)I

    move-result p1

    mul-int/2addr v2, p1

    div-int/2addr v2, v4

    invoke-static {v1, v2}, Ljava/lang/Math;->max(II)I

    move-result p1

    goto :goto_1

    :cond_1
    const/16 p1, 0x24

    invoke-direct {p0, p1}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result p1

    .line 550
    :goto_1
    iget-object v1, p0, Lio/mesalabs/unica/ota/OtaActivity;->downloadBarFill:Landroid/view/View;

    new-instance v2, Landroid/widget/FrameLayout$LayoutParams;

    const/4 v4, 0x3

    invoke-direct {p0, v4}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v5

    invoke-direct {v2, p1, v5}, Landroid/widget/FrameLayout$LayoutParams;-><init>(II)V

    invoke-virtual {p2, v1, v2}, Landroid/widget/FrameLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 551
    new-instance p1, Landroid/widget/LinearLayout$LayoutParams;

    iget v1, p0, Lio/mesalabs/unica/ota/OtaActivity;->downloadBarWidthPx:I

    invoke-direct {p0, v4}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v2

    invoke-direct {p1, v1, v2}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v3, p2, p1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 553
    new-instance p1, Landroid/widget/LinearLayout$LayoutParams;

    const/4 p2, -0x1

    const/high16 v1, 0x3f800000    # 1.0f

    invoke-direct {p1, p2, v6, v1}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v0, v3, p1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 556
    const-string p1, "Cancelar"

    invoke-direct {p0, p1}, Lio/mesalabs/unica/ota/OtaActivity;->makeSecondaryPill(Ljava/lang/String;)Landroid/widget/Button;

    move-result-object p1

    .line 557
    new-instance p2, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda10;

    invoke-direct {p2, p0}, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda10;-><init>(Lio/mesalabs/unica/ota/OtaActivity;)V

    invoke-virtual {p1, p2}, Landroid/widget/Button;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 562
    const/16 p2, 0x10

    invoke-direct {p0, p2}, Lio/mesalabs/unica/ota/OtaActivity;->pillLp(I)Landroid/widget/LinearLayout$LayoutParams;

    move-result-object p2

    invoke-virtual {v0, p1, p2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 564
    invoke-direct {p0, v0}, Lio/mesalabs/unica/ota/OtaActivity;->swapStateView(Landroid/view/View;)V

    .line 565
    return-void
.end method

.method private renderErrorState(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Runnable;Ljava/lang/String;)V
    .locals 11

    .line 405
    invoke-direct {p0}, Lio/mesalabs/unica/ota/OtaActivity;->stopActiveRing()V

    .line 406
    new-instance v0, Landroid/widget/LinearLayout;

    invoke-direct {v0, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    .line 407
    const/4 v1, 0x1

    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->setOrientation(I)V

    .line 408
    const/16 v2, 0x24

    invoke-direct {p0, v2}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v2

    const/4 v3, 0x4

    invoke-direct {p0, v3}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v3

    const/4 v4, 0x0

    invoke-virtual {v0, v4, v2, v4, v3}, Landroid/widget/LinearLayout;->setPadding(IIII)V

    .line 410
    new-instance v2, Landroid/widget/LinearLayout;

    invoke-direct {v2, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    .line 411
    invoke-virtual {v2, v1}, Landroid/widget/LinearLayout;->setOrientation(I)V

    .line 412
    invoke-virtual {v2, v1}, Landroid/widget/LinearLayout;->setGravity(I)V

    .line 414
    new-instance v5, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;

    iget v9, p0, Lio/mesalabs/unica/ota/OtaActivity;->errColor:I

    iget v10, p0, Lio/mesalabs/unica/ota/OtaActivity;->errBg:I

    const/4 v8, 0x2

    move-object v7, p0

    move-object v6, p0

    invoke-direct/range {v5 .. v10}, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;-><init>(Lio/mesalabs/unica/ota/OtaActivity;Landroid/content/Context;III)V

    .line 415
    new-instance v3, Landroid/widget/LinearLayout$LayoutParams;

    const/16 v7, 0x40

    invoke-direct {p0, v7}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v8

    invoke-direct {p0, v7}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v7

    invoke-direct {v3, v8, v7}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    .line 416
    const/16 v7, 0x18

    invoke-direct {p0, v7}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v7

    iput v7, v3, Landroid/widget/LinearLayout$LayoutParams;->bottomMargin:I

    .line 417
    invoke-virtual {v2, v5, v3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 419
    const-string v3, "UN1CA CARBON IX"

    invoke-direct {p0, v3}, Lio/mesalabs/unica/ota/OtaActivity;->makeEyebrow(Ljava/lang/String;)Landroid/widget/TextView;

    move-result-object v3

    const/16 v5, 0x8

    invoke-direct {p0, v5}, Lio/mesalabs/unica/ota/OtaActivity;->centeredLp(I)Landroid/widget/LinearLayout$LayoutParams;

    move-result-object v7

    invoke-virtual {v2, v3, v7}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 421
    const/16 v3, 0x16

    iget v7, v6, Lio/mesalabs/unica/ota/OtaActivity;->textMain:I

    invoke-direct {p0, p1, v3, v7, v1}, Lio/mesalabs/unica/ota/OtaActivity;->makeText(Ljava/lang/String;IIZ)Landroid/widget/TextView;

    move-result-object p1

    .line 422
    const v3, -0x435c28f6    # -0.02f

    invoke-virtual {p1, v3}, Landroid/widget/TextView;->setLetterSpacing(F)V

    .line 423
    invoke-virtual {p1, v1}, Landroid/widget/TextView;->setGravity(I)V

    .line 424
    invoke-direct {p0, v5}, Lio/mesalabs/unica/ota/OtaActivity;->centeredLp(I)Landroid/widget/LinearLayout$LayoutParams;

    move-result-object v3

    invoke-virtual {v2, p1, v3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 426
    if-nez p2, :cond_0

    const-string p2, "Tente novamente em alguns instantes."

    :cond_0
    const/16 p1, 0xd

    iget v3, v6, Lio/mesalabs/unica/ota/OtaActivity;->textSecondary:I

    invoke-direct {p0, p2, p1, v3, v4}, Lio/mesalabs/unica/ota/OtaActivity;->makeText(Ljava/lang/String;IIZ)Landroid/widget/TextView;

    move-result-object p1

    .line 428
    invoke-virtual {p1, v1}, Landroid/widget/TextView;->setGravity(I)V

    .line 429
    const/4 p2, 0x3

    invoke-direct {p0, p2}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result p2

    int-to-float p2, p2

    const/high16 v1, 0x3f800000    # 1.0f

    invoke-virtual {p1, p2, v1}, Landroid/widget/TextView;->setLineSpacing(FF)V

    .line 430
    const/16 p2, 0xc

    invoke-direct {p0, p2}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v3

    invoke-direct {p0, p2}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result p2

    invoke-virtual {p1, v3, v4, p2, v4}, Landroid/widget/TextView;->setPadding(IIII)V

    .line 431
    invoke-direct {p0, v4}, Lio/mesalabs/unica/ota/OtaActivity;->centeredLp(I)Landroid/widget/LinearLayout$LayoutParams;

    move-result-object p2

    invoke-virtual {v2, p1, p2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 433
    new-instance p1, Landroid/widget/LinearLayout$LayoutParams;

    const/4 p2, -0x1

    invoke-direct {p1, p2, v4, v1}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v0, v2, p1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 436
    invoke-direct {p0, p4}, Lio/mesalabs/unica/ota/OtaActivity;->makePrimaryPill(Ljava/lang/String;)Landroid/widget/Button;

    move-result-object p1

    .line 437
    new-instance p2, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda29;

    invoke-direct {p2, p3}, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda29;-><init>(Ljava/lang/Runnable;)V

    invoke-virtual {p1, p2}, Landroid/widget/Button;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 438
    const/16 p2, 0x10

    invoke-direct {p0, p2}, Lio/mesalabs/unica/ota/OtaActivity;->pillLp(I)Landroid/widget/LinearLayout$LayoutParams;

    move-result-object p2

    invoke-virtual {v0, p1, p2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 440
    invoke-direct {p0, v0}, Lio/mesalabs/unica/ota/OtaActivity;->swapStateView(Landroid/view/View;)V

    .line 441
    return-void
.end method

.method private renderLoadingState(Ljava/lang/String;Ljava/lang/String;Z)V
    .locals 6

    .line 303
    invoke-direct {p0}, Lio/mesalabs/unica/ota/OtaActivity;->stopActiveRing()V

    .line 304
    new-instance v0, Landroid/widget/LinearLayout;

    invoke-direct {v0, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    .line 305
    const/4 v1, 0x1

    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->setOrientation(I)V

    .line 306
    const/16 v2, 0x11

    invoke-virtual {v0, v2}, Landroid/widget/LinearLayout;->setGravity(I)V

    .line 307
    const/16 v2, 0xc

    invoke-direct {p0, v2}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v3

    const/16 v4, 0x18

    invoke-direct {p0, v4}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v4

    invoke-direct {p0, v2}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v2

    const/16 v5, 0x30

    invoke-direct {p0, v5}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v5

    invoke-virtual {v0, v3, v4, v2, v5}, Landroid/widget/LinearLayout;->setPadding(IIII)V

    .line 309
    new-instance v2, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;

    invoke-direct {v2, p0, p0}, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;-><init>(Lio/mesalabs/unica/ota/OtaActivity;Landroid/content/Context;)V

    .line 310
    new-instance v3, Landroid/widget/LinearLayout$LayoutParams;

    const/16 v4, 0x70

    invoke-direct {p0, v4}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v5

    invoke-direct {p0, v4}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v4

    invoke-direct {v3, v5, v4}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    .line 311
    const/16 v4, 0x1c

    invoke-direct {p0, v4}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v4

    iput v4, v3, Landroid/widget/LinearLayout$LayoutParams;->bottomMargin:I

    .line 312
    invoke-virtual {v0, v2, v3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 313
    if-eqz p3, :cond_0

    .line 314
    invoke-virtual {v2}, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->setVerifyMode()V

    goto :goto_0

    .line 316
    :cond_0
    invoke-virtual {v2}, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->setScanMode()V

    .line 318
    :goto_0
    iput-object v2, p0, Lio/mesalabs/unica/ota/OtaActivity;->activeRingView:Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;

    .line 320
    const-string p3, "UN1CA CARBON IX"

    invoke-direct {p0, p3}, Lio/mesalabs/unica/ota/OtaActivity;->makeEyebrow(Ljava/lang/String;)Landroid/widget/TextView;

    move-result-object p3

    const/16 v2, 0x8

    invoke-direct {p0, v2}, Lio/mesalabs/unica/ota/OtaActivity;->centeredLp(I)Landroid/widget/LinearLayout$LayoutParams;

    move-result-object v2

    invoke-virtual {v0, p3, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 321
    const/16 p3, 0x12

    iget v2, p0, Lio/mesalabs/unica/ota/OtaActivity;->textMain:I

    invoke-direct {p0, p1, p3, v2, v1}, Lio/mesalabs/unica/ota/OtaActivity;->makeText(Ljava/lang/String;IIZ)Landroid/widget/TextView;

    move-result-object p1

    .line 322
    const p3, -0x43dc28f6    # -0.01f

    invoke-virtual {p1, p3}, Landroid/widget/TextView;->setLetterSpacing(F)V

    .line 323
    invoke-virtual {p1, v1}, Landroid/widget/TextView;->setGravity(I)V

    .line 324
    const/4 p3, 0x6

    invoke-direct {p0, p3}, Lio/mesalabs/unica/ota/OtaActivity;->centeredLp(I)Landroid/widget/LinearLayout$LayoutParams;

    move-result-object p3

    invoke-virtual {v0, p1, p3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 326
    const/16 p1, 0xd

    iget p3, p0, Lio/mesalabs/unica/ota/OtaActivity;->textSecondary:I

    const/4 v2, 0x0

    invoke-direct {p0, p2, p1, p3, v2}, Lio/mesalabs/unica/ota/OtaActivity;->makeText(Ljava/lang/String;IIZ)Landroid/widget/TextView;

    move-result-object p1

    .line 327
    invoke-virtual {p1, v1}, Landroid/widget/TextView;->setGravity(I)V

    .line 328
    invoke-direct {p0, v2}, Lio/mesalabs/unica/ota/OtaActivity;->centeredLp(I)Landroid/widget/LinearLayout$LayoutParams;

    move-result-object p2

    invoke-virtual {v0, p1, p2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 330
    invoke-direct {p0, v0}, Lio/mesalabs/unica/ota/OtaActivity;->swapStateView(Landroid/view/View;)V

    .line 331
    return-void
.end method

.method private renderReadyState(Ljava/lang/String;)V
    .locals 13

    .line 589
    invoke-direct {p0}, Lio/mesalabs/unica/ota/OtaActivity;->stopActiveRing()V

    .line 590
    invoke-static {p1}, Lio/mesalabs/unica/ota/OtaActivity;->shortCarbonVersion(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    iput-object p1, p0, Lio/mesalabs/unica/ota/OtaActivity;->readyVersionLabel:Ljava/lang/String;

    .line 592
    new-instance p1, Landroid/widget/LinearLayout;

    invoke-direct {p1, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    .line 593
    const/4 v0, 0x1

    invoke-virtual {p1, v0}, Landroid/widget/LinearLayout;->setOrientation(I)V

    .line 594
    const/16 v1, 0x24

    invoke-direct {p0, v1}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v1

    const/4 v2, 0x4

    invoke-direct {p0, v2}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v2

    const/4 v3, 0x0

    invoke-virtual {p1, v3, v1, v3, v2}, Landroid/widget/LinearLayout;->setPadding(IIII)V

    .line 596
    new-instance v1, Landroid/widget/LinearLayout;

    invoke-direct {v1, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    .line 597
    invoke-virtual {v1, v0}, Landroid/widget/LinearLayout;->setOrientation(I)V

    .line 598
    invoke-virtual {v1, v0}, Landroid/widget/LinearLayout;->setGravity(I)V

    .line 600
    new-instance v4, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;

    iget v8, p0, Lio/mesalabs/unica/ota/OtaActivity;->okColor:I

    iget v9, p0, Lio/mesalabs/unica/ota/OtaActivity;->okBg:I

    const/4 v7, 0x1

    move-object v6, p0

    move-object v5, p0

    invoke-direct/range {v4 .. v9}, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;-><init>(Lio/mesalabs/unica/ota/OtaActivity;Landroid/content/Context;III)V

    .line 601
    new-instance v2, Landroid/widget/LinearLayout$LayoutParams;

    const/16 v6, 0x40

    invoke-direct {p0, v6}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v7

    invoke-direct {p0, v6}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v6

    invoke-direct {v2, v7, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    .line 602
    const/16 v6, 0x18

    invoke-direct {p0, v6}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v6

    iput v6, v2, Landroid/widget/LinearLayout$LayoutParams;->bottomMargin:I

    .line 603
    invoke-virtual {v1, v4, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 605
    const-string v2, "UN1CA CARBON IX"

    invoke-direct {p0, v2}, Lio/mesalabs/unica/ota/OtaActivity;->makeEyebrow(Ljava/lang/String;)Landroid/widget/TextView;

    move-result-object v2

    const/16 v4, 0x8

    invoke-direct {p0, v4}, Lio/mesalabs/unica/ota/OtaActivity;->centeredLp(I)Landroid/widget/LinearLayout$LayoutParams;

    move-result-object v6

    invoke-virtual {v1, v2, v6}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 607
    const/16 v2, 0x16

    iget v6, v5, Lio/mesalabs/unica/ota/OtaActivity;->textMain:I

    const-string v7, "Pronto para instalar"

    invoke-direct {p0, v7, v2, v6, v0}, Lio/mesalabs/unica/ota/OtaActivity;->makeText(Ljava/lang/String;IIZ)Landroid/widget/TextView;

    move-result-object v2

    .line 608
    const v6, -0x435c28f6    # -0.02f

    invoke-virtual {v2, v6}, Landroid/widget/TextView;->setLetterSpacing(F)V

    .line 609
    invoke-virtual {v2, v0}, Landroid/widget/TextView;->setGravity(I)V

    .line 610
    invoke-direct {p0, v4}, Lio/mesalabs/unica/ota/OtaActivity;->centeredLp(I)Landroid/widget/LinearLayout$LayoutParams;

    move-result-object v6

    invoke-virtual {v1, v2, v6}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 612
    const/16 v2, 0xd

    iget v6, v5, Lio/mesalabs/unica/ota/OtaActivity;->textSecondary:I

    const-string v7, "Assinatura verificada. O aparelho reiniciar\u00e1 no Carbon Recovery para concluir."

    invoke-direct {p0, v7, v2, v6, v3}, Lio/mesalabs/unica/ota/OtaActivity;->makeText(Ljava/lang/String;IIZ)Landroid/widget/TextView;

    move-result-object v2

    .line 615
    invoke-virtual {v2, v0}, Landroid/widget/TextView;->setGravity(I)V

    .line 616
    const/4 v6, 0x3

    invoke-direct {p0, v6}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v6

    int-to-float v6, v6

    const/high16 v7, 0x3f800000    # 1.0f

    invoke-virtual {v2, v6, v7}, Landroid/widget/TextView;->setLineSpacing(FF)V

    .line 617
    const/16 v6, 0xc

    invoke-direct {p0, v6}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v8

    invoke-direct {p0, v6}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v9

    invoke-virtual {v2, v8, v3, v9, v3}, Landroid/widget/TextView;->setPadding(IIII)V

    .line 618
    invoke-direct {p0, v3}, Lio/mesalabs/unica/ota/OtaActivity;->centeredLp(I)Landroid/widget/LinearLayout$LayoutParams;

    move-result-object v8

    invoke-virtual {v1, v2, v8}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 620
    const/16 v2, 0x14

    const/16 v8, 0x10

    invoke-direct {p0, v2, v8}, Lio/mesalabs/unica/ota/OtaActivity;->makeCarbonCard(II)Landroid/widget/LinearLayout;

    move-result-object v2

    .line 621
    iget-object v9, v5, Lio/mesalabs/unica/ota/OtaActivity;->readyVersionLabel:Ljava/lang/String;

    iget v10, v5, Lio/mesalabs/unica/ota/OtaActivity;->textMain:I

    const-string v11, "Nova vers\u00e3o"

    invoke-direct {p0, v11, v9, v10}, Lio/mesalabs/unica/ota/OtaActivity;->makeKeyValueRow(Ljava/lang/String;Ljava/lang/String;I)Landroid/widget/LinearLayout;

    move-result-object v9

    invoke-virtual {v2, v9}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 622
    invoke-direct {p0, v6}, Lio/mesalabs/unica/ota/OtaActivity;->makeHairline(I)Landroid/view/View;

    move-result-object v9

    invoke-virtual {v2, v9}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 623
    const-string v9, "Verificada"

    iget v10, v5, Lio/mesalabs/unica/ota/OtaActivity;->okColor:I

    const-string v11, "Integridade"

    invoke-direct {p0, v11, v9, v10}, Lio/mesalabs/unica/ota/OtaActivity;->makeKeyValueRow(Ljava/lang/String;Ljava/lang/String;I)Landroid/widget/LinearLayout;

    move-result-object v9

    invoke-virtual {v2, v9}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 624
    new-instance v9, Landroid/widget/LinearLayout$LayoutParams;

    const/4 v10, -0x1

    const/4 v11, -0x2

    invoke-direct {v9, v10, v11}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    .line 626
    const/16 v12, 0x1c

    invoke-direct {p0, v12}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v12

    iput v12, v9, Landroid/widget/LinearLayout$LayoutParams;->topMargin:I

    .line 627
    invoke-virtual {v1, v2, v9}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 629
    new-instance v2, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v2, v10, v3, v7}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {p1, v1, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 632
    const-string v1, "Instalar agora"

    invoke-direct {p0, v1}, Lio/mesalabs/unica/ota/OtaActivity;->makePrimaryPill(Ljava/lang/String;)Landroid/widget/Button;

    move-result-object v1

    .line 633
    new-instance v2, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda5;

    invoke-direct {v2, p0}, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda5;-><init>(Lio/mesalabs/unica/ota/OtaActivity;)V

    invoke-virtual {v1, v2}, Landroid/widget/Button;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 634
    invoke-direct {p0, v6}, Lio/mesalabs/unica/ota/OtaActivity;->pillLp(I)Landroid/widget/LinearLayout$LayoutParams;

    move-result-object v2

    invoke-virtual {p1, v1, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 636
    const/16 v1, 0xe

    iget v2, v5, Lio/mesalabs/unica/ota/OtaActivity;->textSecondary:I

    const-string v3, "Mais tarde"

    invoke-direct {p0, v3, v1, v2, v0}, Lio/mesalabs/unica/ota/OtaActivity;->makeText(Ljava/lang/String;IIZ)Landroid/widget/TextView;

    move-result-object v0

    .line 637
    const/16 v1, 0x11

    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setGravity(I)V

    .line 638
    invoke-direct {p0, v8}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v1

    invoke-direct {p0, v6}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v2

    invoke-direct {p0, v8}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v3

    invoke-direct {p0, v4}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v4

    invoke-virtual {v0, v1, v2, v3, v4}, Landroid/widget/TextView;->setPadding(IIII)V

    .line 639
    new-instance v1, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda6;

    invoke-direct {v1, p0}, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda6;-><init>(Lio/mesalabs/unica/ota/OtaActivity;)V

    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 646
    new-instance v1, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v1, v10, v11}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {p1, v0, v1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 649
    invoke-direct {p0, p1}, Lio/mesalabs/unica/ota/OtaActivity;->swapStateView(Landroid/view/View;)V

    .line 650
    return-void
.end method

.method private renderUpToDateState()V
    .locals 11

    .line 337
    invoke-direct {p0}, Lio/mesalabs/unica/ota/OtaActivity;->stopActiveRing()V

    .line 338
    new-instance v0, Landroid/widget/LinearLayout;

    invoke-direct {v0, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    .line 339
    const/4 v1, 0x1

    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->setOrientation(I)V

    .line 340
    const/16 v2, 0x24

    invoke-direct {p0, v2}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v2

    const/4 v3, 0x4

    invoke-direct {p0, v3}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v3

    const/4 v4, 0x0

    invoke-virtual {v0, v4, v2, v4, v3}, Landroid/widget/LinearLayout;->setPadding(IIII)V

    .line 342
    new-instance v2, Landroid/widget/LinearLayout;

    invoke-direct {v2, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    .line 343
    invoke-virtual {v2, v1}, Landroid/widget/LinearLayout;->setOrientation(I)V

    .line 344
    invoke-virtual {v2, v1}, Landroid/widget/LinearLayout;->setGravity(I)V

    .line 346
    new-instance v5, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;

    iget v9, p0, Lio/mesalabs/unica/ota/OtaActivity;->okColor:I

    iget v10, p0, Lio/mesalabs/unica/ota/OtaActivity;->okBg:I

    const/4 v8, 0x0

    move-object v7, p0

    move-object v6, p0

    invoke-direct/range {v5 .. v10}, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;-><init>(Lio/mesalabs/unica/ota/OtaActivity;Landroid/content/Context;III)V

    .line 347
    new-instance v3, Landroid/widget/LinearLayout$LayoutParams;

    const/16 v7, 0x40

    invoke-direct {p0, v7}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v8

    invoke-direct {p0, v7}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v7

    invoke-direct {v3, v8, v7}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    .line 348
    const/16 v7, 0x18

    invoke-direct {p0, v7}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v7

    iput v7, v3, Landroid/widget/LinearLayout$LayoutParams;->bottomMargin:I

    .line 349
    invoke-virtual {v2, v5, v3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 351
    const-string v3, "UN1CA CARBON IX"

    invoke-direct {p0, v3}, Lio/mesalabs/unica/ota/OtaActivity;->makeEyebrow(Ljava/lang/String;)Landroid/widget/TextView;

    move-result-object v3

    const/16 v5, 0x8

    invoke-direct {p0, v5}, Lio/mesalabs/unica/ota/OtaActivity;->centeredLp(I)Landroid/widget/LinearLayout$LayoutParams;

    move-result-object v5

    invoke-virtual {v2, v3, v5}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 353
    const/16 v3, 0x16

    iget v5, v6, Lio/mesalabs/unica/ota/OtaActivity;->textMain:I

    const-string v7, "Seu software est\u00e1 atualizado"

    invoke-direct {p0, v7, v3, v5, v1}, Lio/mesalabs/unica/ota/OtaActivity;->makeText(Ljava/lang/String;IIZ)Landroid/widget/TextView;

    move-result-object v3

    .line 354
    const v5, -0x435c28f6    # -0.02f

    invoke-virtual {v3, v5}, Landroid/widget/TextView;->setLetterSpacing(F)V

    .line 355
    invoke-virtual {v3, v1}, Landroid/widget/TextView;->setGravity(I)V

    .line 356
    invoke-direct {p0, v4}, Lio/mesalabs/unica/ota/OtaActivity;->centeredLp(I)Landroid/widget/LinearLayout$LayoutParams;

    move-result-object v1

    invoke-virtual {v2, v3, v1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 358
    const/16 v1, 0x14

    const/16 v3, 0x10

    invoke-direct {p0, v1, v3}, Lio/mesalabs/unica/ota/OtaActivity;->makeCarbonCard(II)Landroid/widget/LinearLayout;

    move-result-object v1

    .line 359
    const-string v5, "ro.unica.version"

    invoke-static {v5}, Lio/mesalabs/unica/ota/OtaActivity;->prop(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    invoke-static {v5}, Lio/mesalabs/unica/ota/OtaActivity;->shortCarbonVersion(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    .line 360
    const-string v7, "ro.build.version.security_patch"

    invoke-static {v7}, Lio/mesalabs/unica/ota/OtaActivity;->prop(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    .line 361
    const-string v8, "Vers\u00e3o atual"

    iget v9, v6, Lio/mesalabs/unica/ota/OtaActivity;->textMain:I

    invoke-direct {p0, v8, v5, v9}, Lio/mesalabs/unica/ota/OtaActivity;->makeKeyValueRow(Ljava/lang/String;Ljava/lang/String;I)Landroid/widget/LinearLayout;

    move-result-object v5

    invoke-virtual {v1, v5}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 362
    const/16 v5, 0xc

    invoke-direct {p0, v5}, Lio/mesalabs/unica/ota/OtaActivity;->makeHairline(I)Landroid/view/View;

    move-result-object v5

    invoke-virtual {v1, v5}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 363
    invoke-static {v7}, Lio/mesalabs/unica/ota/OtaActivity;->formatPatchLabel(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    iget v7, v6, Lio/mesalabs/unica/ota/OtaActivity;->textMain:I

    const-string v8, "Patch de seguran\u00e7a"

    invoke-direct {p0, v8, v5, v7}, Lio/mesalabs/unica/ota/OtaActivity;->makeKeyValueRow(Ljava/lang/String;Ljava/lang/String;I)Landroid/widget/LinearLayout;

    move-result-object v5

    invoke-virtual {v1, v5}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 365
    new-instance v5, Landroid/widget/LinearLayout$LayoutParams;

    const/4 v7, -0x2

    const/4 v8, -0x1

    invoke-direct {v5, v8, v7}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    .line 367
    const/16 v7, 0x20

    invoke-direct {p0, v7}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v7

    iput v7, v5, Landroid/widget/LinearLayout$LayoutParams;->topMargin:I

    .line 368
    invoke-virtual {v2, v1, v5}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 370
    new-instance v1, Landroid/widget/LinearLayout$LayoutParams;

    const/high16 v5, 0x3f800000    # 1.0f

    invoke-direct {v1, v8, v4, v5}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v0, v2, v1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 373
    const-string v1, "Verificar novamente"

    invoke-direct {p0, v1}, Lio/mesalabs/unica/ota/OtaActivity;->makeSecondaryPill(Ljava/lang/String;)Landroid/widget/Button;

    move-result-object v1

    .line 374
    new-instance v2, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda17;

    invoke-direct {v2, p0}, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda17;-><init>(Lio/mesalabs/unica/ota/OtaActivity;)V

    invoke-virtual {v1, v2}, Landroid/widget/Button;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 375
    invoke-direct {p0, v3}, Lio/mesalabs/unica/ota/OtaActivity;->pillLp(I)Landroid/widget/LinearLayout$LayoutParams;

    move-result-object v2

    invoke-virtual {v0, v1, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 377
    invoke-direct {p0, v0}, Lio/mesalabs/unica/ota/OtaActivity;->swapStateView(Landroid/view/View;)V

    .line 378
    invoke-direct {p0}, Lio/mesalabs/unica/ota/OtaActivity;->maybePromptDeleteOldPackage()V

    .line 379
    return-void
.end method

.method private roundedRect(IIII)Landroid/graphics/drawable/GradientDrawable;
    .locals 1

    .line 1021
    new-instance v0, Landroid/graphics/drawable/GradientDrawable;

    invoke-direct {v0}, Landroid/graphics/drawable/GradientDrawable;-><init>()V

    .line 1022
    invoke-direct {p0, p1}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result p1

    int-to-float p1, p1

    invoke-virtual {v0, p1}, Landroid/graphics/drawable/GradientDrawable;->setCornerRadius(F)V

    .line 1023
    invoke-virtual {v0, p2}, Landroid/graphics/drawable/GradientDrawable;->setColor(I)V

    .line 1024
    if-lez p4, :cond_0

    .line 1025
    invoke-direct {p0, p4}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result p1

    invoke-virtual {v0, p1, p3}, Landroid/graphics/drawable/GradientDrawable;->setStroke(II)V

    .line 1027
    :cond_0
    return-object v0
.end method

.method private setBusy(Z)V
    .locals 1

    .line 872
    iput-boolean p1, p0, Lio/mesalabs/unica/ota/OtaActivity;->busy:Z

    .line 873
    iget-object v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->menuBtn:Landroid/widget/TextView;

    if-eqz v0, :cond_1

    .line 874
    iget-object v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->menuBtn:Landroid/widget/TextView;

    if-eqz p1, :cond_0

    const p1, 0x3ecccccd    # 0.4f

    goto :goto_0

    :cond_0
    const/high16 p1, 0x3f800000    # 1.0f

    :goto_0
    invoke-virtual {v0, p1}, Landroid/widget/TextView;->setAlpha(F)V

    .line 876
    :cond_1
    return-void
.end method

.method private static setSystemProperty(Ljava/lang/String;Ljava/lang/String;)V
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 882
    const-string v0, "android.os.SystemProperties"

    invoke-static {v0}, Ljava/lang/Class;->forName(Ljava/lang/String;)Ljava/lang/Class;

    move-result-object v0

    .line 883
    const-class v1, Ljava/lang/String;

    const-class v2, Ljava/lang/String;

    filled-new-array {v1, v2}, [Ljava/lang/Class;

    move-result-object v1

    const-string v2, "set"

    invoke-virtual {v0, v2, v1}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v0

    .line 884
    const/4 v1, 0x0

    filled-new-array {p0, p1}, [Ljava/lang/Object;

    move-result-object p0

    invoke-virtual {v0, v1, p0}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;

    .line 885
    return-void
.end method

.method private static shortCarbonVersion(Ljava/lang/String;)Ljava/lang/String;
    .locals 2

    .line 905
    if-eqz p0, :cond_2

    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_0

    goto :goto_0

    .line 906
    :cond_0
    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p0

    .line 907
    const-string v0, "UN1CA Carbon "

    invoke-virtual {p0, v0}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_1

    .line 908
    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v0

    invoke-virtual {p0, v0}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object p0

    return-object p0

    .line 910
    :cond_1
    return-object p0

    .line 905
    :cond_2
    :goto_0
    const-string p0, "IX 1.4"

    return-object p0
.end method

.method private showDeleteOldPackageDialog()V
    .locals 4

    .line 389
    sget-object v0, Lio/mesalabs/unica/ota/OtaActivity;->ZIP_FILE:Ljava/io/File;

    invoke-virtual {v0}, Ljava/io/File;->exists()Z

    move-result v0

    if-eqz v0, :cond_1

    sget-object v0, Lio/mesalabs/unica/ota/OtaActivity;->ZIP_FILE:Ljava/io/File;

    invoke-virtual {v0}, Ljava/io/File;->length()J

    move-result-wide v0

    const-wide/16 v2, 0x0

    cmp-long v0, v0, v2

    if-gtz v0, :cond_0

    goto :goto_0

    .line 390
    :cond_0
    new-instance v0, Landroid/app/AlertDialog$Builder;

    invoke-direct {v0, p0}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V

    .line 391
    const-string v1, "Apagar pacote de atualiza\u00e7\u00e3o?"

    invoke-virtual {v0, v1}, Landroid/app/AlertDialog$Builder;->setTitle(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object v0

    sget-object v1, Lio/mesalabs/unica/ota/OtaActivity;->ZIP_FILE:Ljava/io/File;

    .line 392
    invoke-virtual {v1}, Ljava/io/File;->length()J

    move-result-wide v1

    invoke-static {v1, v2}, Lio/mesalabs/unica/ota/OtaActivity;->formatBytes(J)Ljava/lang/String;

    move-result-object v1

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "O arquivo da atualiza\u00e7\u00e3o anterior ("

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, ") ainda est\u00e1 salvo no armazenamento. Deseja apag\u00e1-lo para liberar espa\u00e7o?"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Landroid/app/AlertDialog$Builder;->setMessage(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object v0

    new-instance v1, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda9;

    invoke-direct {v1, p0}, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda9;-><init>(Lio/mesalabs/unica/ota/OtaActivity;)V

    .line 394
    const-string v2, "Apagar"

    invoke-virtual {v0, v2, v1}, Landroid/app/AlertDialog$Builder;->setPositiveButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object v0

    .line 400
    const-string v1, "Manter"

    const/4 v2, 0x0

    invoke-virtual {v0, v1, v2}, Landroid/app/AlertDialog$Builder;->setNegativeButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object v0

    .line 401
    invoke-virtual {v0}, Landroid/app/AlertDialog$Builder;->show()Landroid/app/AlertDialog;

    .line 402
    return-void

    .line 389
    :cond_1
    :goto_0
    return-void
.end method

.method private showOverflowMenu(Landroid/view/View;)V
    .locals 8

    .line 255
    new-instance v0, Landroid/widget/PopupMenu;

    invoke-direct {v0, p0, p1}, Landroid/widget/PopupMenu;-><init>(Landroid/content/Context;Landroid/view/View;)V

    .line 256
    invoke-virtual {v0}, Landroid/widget/PopupMenu;->getMenu()Landroid/view/Menu;

    move-result-object p1

    const-string v1, "Instalar pacote local (.zip)"

    const/4 v2, 0x0

    const/4 v3, 0x1

    invoke-interface {p1, v2, v3, v2, v1}, Landroid/view/Menu;->add(IIILjava/lang/CharSequence;)Landroid/view/MenuItem;

    move-result-object p1

    .line 257
    iget-boolean v1, p0, Lio/mesalabs/unica/ota/OtaActivity;->busy:Z

    xor-int/2addr v1, v3

    invoke-interface {p1, v1}, Landroid/view/MenuItem;->setEnabled(Z)Landroid/view/MenuItem;

    .line 258
    iget-boolean p1, p0, Lio/mesalabs/unica/ota/OtaActivity;->busy:Z

    if-nez p1, :cond_0

    sget-object p1, Lio/mesalabs/unica/ota/OtaActivity;->ZIP_FILE:Ljava/io/File;

    invoke-virtual {p1}, Ljava/io/File;->exists()Z

    move-result p1

    if-eqz p1, :cond_0

    sget-object p1, Lio/mesalabs/unica/ota/OtaActivity;->ZIP_FILE:Ljava/io/File;

    invoke-virtual {p1}, Ljava/io/File;->length()J

    move-result-wide v4

    const-wide/16 v6, 0x0

    cmp-long p1, v4, v6

    if-lez p1, :cond_0

    .line 259
    invoke-virtual {v0}, Landroid/widget/PopupMenu;->getMenu()Landroid/view/Menu;

    move-result-object p1

    const/4 v1, 0x2

    const-string v4, "Limpar pacote baixado"

    invoke-interface {p1, v2, v1, v3, v4}, Landroid/view/Menu;->add(IIILjava/lang/CharSequence;)Landroid/view/MenuItem;

    .line 261
    :cond_0
    new-instance p1, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda23;

    invoke-direct {p1, p0}, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda23;-><init>(Lio/mesalabs/unica/ota/OtaActivity;)V

    invoke-virtual {v0, p1}, Landroid/widget/PopupMenu;->setOnMenuItemClickListener(Landroid/widget/PopupMenu$OnMenuItemClickListener;)V

    .line 272
    invoke-virtual {v0}, Landroid/widget/PopupMenu;->show()V

    .line 273
    return-void
.end method

.method private spacer(I)Landroid/view/View;
    .locals 3

    .line 971
    new-instance v0, Landroid/view/View;

    invoke-direct {v0, p0}, Landroid/view/View;-><init>(Landroid/content/Context;)V

    .line 972
    new-instance v1, Landroid/widget/LinearLayout$LayoutParams;

    const/4 v2, 0x1

    invoke-direct {p0, p1}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result p1

    invoke-direct {v1, v2, p1}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v0, v1}, Landroid/view/View;->setLayoutParams(Landroid/view/ViewGroup$LayoutParams;)V

    .line 973
    return-object v0
.end method

.method private stageAndReboot()V
    .locals 3

    .line 819
    iget-boolean v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->busy:Z

    if-eqz v0, :cond_0

    return-void

    .line 820
    :cond_0
    const/4 v0, 0x1

    invoke-direct {p0, v0}, Lio/mesalabs/unica/ota/OtaActivity;->setBusy(Z)V

    .line 821
    const-string v1, "Preparando instala\u00e7\u00e3o\u2026"

    const-string v2, "Aguardando unica-ota-stage."

    invoke-direct {p0, v1, v2, v0}, Lio/mesalabs/unica/ota/OtaActivity;->renderLoadingState(Ljava/lang/String;Ljava/lang/String;Z)V

    .line 823
    iget-object v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->worker:Ljava/util/concurrent/ExecutorService;

    new-instance v1, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda22;

    invoke-direct {v1, p0}, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda22;-><init>(Lio/mesalabs/unica/ota/OtaActivity;)V

    invoke-interface {v0, v1}, Ljava/util/concurrent/ExecutorService;->execute(Ljava/lang/Runnable;)V

    .line 869
    return-void
.end method

.method private startDownload(Lio/mesalabs/unica/ota/OtaManifestClient$Release;)V
    .locals 2

    .line 699
    iget-boolean v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->busy:Z

    if-eqz v0, :cond_0

    return-void

    .line 700
    :cond_0
    iget-object v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->cancelled:Ljava/util/concurrent/atomic/AtomicBoolean;

    const/4 v1, 0x0

    invoke-virtual {v0, v1}, Ljava/util/concurrent/atomic/AtomicBoolean;->set(Z)V

    .line 701
    iput-boolean v1, p0, Lio/mesalabs/unica/ota/OtaActivity;->verifiedReady:Z

    .line 702
    const/4 v0, 0x1

    invoke-direct {p0, v0}, Lio/mesalabs/unica/ota/OtaActivity;->setBusy(Z)V

    .line 703
    const-string v0, "Conectando ao servidor\u2026"

    invoke-direct {p0, v1, v0}, Lio/mesalabs/unica/ota/OtaActivity;->renderDownloadingState(ILjava/lang/String;)V

    .line 705
    iget-object v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->worker:Ljava/util/concurrent/ExecutorService;

    new-instance v1, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda16;

    invoke-direct {v1, p0, p1}, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda16;-><init>(Lio/mesalabs/unica/ota/OtaActivity;Lio/mesalabs/unica/ota/OtaManifestClient$Release;)V

    invoke-interface {v0, v1}, Ljava/util/concurrent/ExecutorService;->execute(Ljava/lang/Runnable;)V

    .line 746
    return-void
.end method

.method private startLp(I)Landroid/widget/LinearLayout$LayoutParams;
    .locals 2

    .line 1039
    new-instance v0, Landroid/widget/LinearLayout$LayoutParams;

    const/4 v1, -0x2

    invoke-direct {v0, v1, v1}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    .line 1041
    invoke-direct {p0, p1}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result p1

    iput p1, v0, Landroid/widget/LinearLayout$LayoutParams;->bottomMargin:I

    .line 1042
    return-object v0
.end method

.method private stopActiveRing()V
    .locals 2

    .line 276
    iget-object v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->activeRingView:Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;

    const/4 v1, 0x0

    if-eqz v0, :cond_0

    .line 277
    iget-object v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->activeRingView:Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;

    invoke-virtual {v0}, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->stop()V

    .line 278
    iput-object v1, p0, Lio/mesalabs/unica/ota/OtaActivity;->activeRingView:Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;

    .line 280
    :cond_0
    iput-object v1, p0, Lio/mesalabs/unica/ota/OtaActivity;->downloadTitleView:Landroid/widget/TextView;

    .line 281
    iput-object v1, p0, Lio/mesalabs/unica/ota/OtaActivity;->downloadSubView:Landroid/widget/TextView;

    .line 282
    iput-object v1, p0, Lio/mesalabs/unica/ota/OtaActivity;->downloadBarFill:Landroid/view/View;

    .line 283
    return-void
.end method

.method private swapStateView(Landroid/view/View;)V
    .locals 3

    .line 286
    iget-object v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->stateHost:Landroid/widget/LinearLayout;

    invoke-virtual {v0}, Landroid/widget/LinearLayout;->removeAllViews()V

    .line 287
    iget-object v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->stateHost:Landroid/widget/LinearLayout;

    new-instance v1, Landroid/widget/LinearLayout$LayoutParams;

    const/4 v2, -0x1

    invoke-direct {v1, v2, v2}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v0, p1, v1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 289
    const/4 v0, 0x0

    invoke-virtual {p1, v0}, Landroid/view/View;->setAlpha(F)V

    .line 290
    const/16 v1, 0xa

    invoke-direct {p0, v1}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v1

    int-to-float v1, v1

    invoke-virtual {p1, v1}, Landroid/view/View;->setTranslationY(F)V

    .line 291
    invoke-virtual {p1}, Landroid/view/View;->animate()Landroid/view/ViewPropertyAnimator;

    move-result-object p1

    .line 292
    const/high16 v1, 0x3f800000    # 1.0f

    invoke-virtual {p1, v1}, Landroid/view/ViewPropertyAnimator;->alpha(F)Landroid/view/ViewPropertyAnimator;

    move-result-object p1

    .line 293
    invoke-virtual {p1, v0}, Landroid/view/ViewPropertyAnimator;->translationY(F)Landroid/view/ViewPropertyAnimator;

    move-result-object p1

    .line 294
    const-wide/16 v0, 0xf0

    invoke-virtual {p1, v0, v1}, Landroid/view/ViewPropertyAnimator;->setDuration(J)Landroid/view/ViewPropertyAnimator;

    move-result-object p1

    new-instance v0, Landroid/view/animation/DecelerateInterpolator;

    invoke-direct {v0}, Landroid/view/animation/DecelerateInterpolator;-><init>()V

    .line 295
    invoke-virtual {p1, v0}, Landroid/view/ViewPropertyAnimator;->setInterpolator(Landroid/animation/TimeInterpolator;)Landroid/view/ViewPropertyAnimator;

    move-result-object p1

    .line 296
    invoke-virtual {p1}, Landroid/view/ViewPropertyAnimator;->start()V

    .line 297
    return-void
.end method

.method private updateDownloadProgress(ILjava/lang/String;)V
    .locals 3

    .line 568
    iget-object v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->activeRingView:Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;

    if-eqz v0, :cond_1

    .line 569
    if-ltz p1, :cond_0

    .line 570
    iget-object v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->activeRingView:Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;

    invoke-virtual {v0, p1}, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->setProgressMode(I)V

    goto :goto_0

    .line 572
    :cond_0
    iget-object v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->activeRingView:Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;

    invoke-virtual {v0}, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->setScanMode()V

    .line 575
    :cond_1
    :goto_0
    iget-object v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->downloadSubView:Landroid/widget/TextView;

    if-eqz v0, :cond_2

    .line 576
    iget-object v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->downloadSubView:Landroid/widget/TextView;

    invoke-virtual {v0, p2}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 578
    :cond_2
    iget-object p2, p0, Lio/mesalabs/unica/ota/OtaActivity;->downloadBarFill:Landroid/view/View;

    if-eqz p2, :cond_3

    iget p2, p0, Lio/mesalabs/unica/ota/OtaActivity;->downloadBarWidthPx:I

    if-lez p2, :cond_3

    if-ltz p1, :cond_3

    .line 579
    iget-object p2, p0, Lio/mesalabs/unica/ota/OtaActivity;->downloadBarFill:Landroid/view/View;

    invoke-virtual {p2}, Landroid/view/View;->getLayoutParams()Landroid/view/ViewGroup$LayoutParams;

    move-result-object p2

    .line 580
    const/4 v0, 0x4

    invoke-direct {p0, v0}, Lio/mesalabs/unica/ota/OtaActivity;->dp(I)I

    move-result v0

    iget v1, p0, Lio/mesalabs/unica/ota/OtaActivity;->downloadBarWidthPx:I

    const/16 v2, 0x64

    invoke-static {v2, p1}, Ljava/lang/Math;->min(II)I

    move-result p1

    mul-int/2addr v1, p1

    div-int/2addr v1, v2

    invoke-static {v0, v1}, Ljava/lang/Math;->max(II)I

    move-result p1

    iput p1, p2, Landroid/view/ViewGroup$LayoutParams;->width:I

    .line 581
    iget-object p1, p0, Lio/mesalabs/unica/ota/OtaActivity;->downloadBarFill:Landroid/view/View;

    invoke-virtual {p1, p2}, Landroid/view/View;->setLayoutParams(Landroid/view/ViewGroup$LayoutParams;)V

    .line 583
    :cond_3
    return-void
.end method


# virtual methods
.method synthetic lambda$buildRoot$1$io-mesalabs-unica-ota-OtaActivity(Landroid/view/View;)V
    .locals 0

    .line 206
    invoke-virtual {p0}, Lio/mesalabs/unica/ota/OtaActivity;->finish()V

    return-void
.end method

.method synthetic lambda$checkForUpdates$0$io-mesalabs-unica-ota-OtaActivity(J)V
    .locals 8

    .line 663
    const-wide/16 v0, 0x3b6

    :try_start_0
    invoke-static {}, Lio/mesalabs/unica/ota/OtaManifestClient;->resolveManifestUrl()Ljava/lang/String;

    move-result-object v2

    .line 664
    invoke-static {v2}, Lio/mesalabs/unica/ota/OtaManifestClient;->fetchManifest(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v2

    .line 665
    const-string v3, "ro.unica.device"

    invoke-static {v3}, Lio/mesalabs/unica/ota/OtaActivity;->prop(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    .line 666
    invoke-virtual {v3}, Ljava/lang/String;->isEmpty()Z

    move-result v4

    if-eqz v4, :cond_0

    const-string v3, "dm1q"

    .line 667
    :cond_0
    const-string v4, "ro.unica.version"

    invoke-static {v4}, Lio/mesalabs/unica/ota/OtaActivity;->prop(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    .line 668
    const-string v5, "ro.unica.timestamp"

    invoke-static {v5}, Lio/mesalabs/unica/ota/OtaActivity;->prop(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    const-wide/16 v6, 0x0

    invoke-static {v5, v6, v7}, Lio/mesalabs/unica/ota/OtaActivity;->parseLongSafe(Ljava/lang/String;J)J

    move-result-wide v5

    .line 670
    invoke-static {v2, v3, v4, v5, v6}, Lio/mesalabs/unica/ota/OtaManifestClient;->selectBestUpdate(Lorg/json/JSONObject;Ljava/lang/String;Ljava/lang/String;J)Lio/mesalabs/unica/ota/OtaManifestClient$Release;

    move-result-object v2

    .line 671
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v3

    sub-long/2addr v3, p1

    .line 672
    cmp-long v5, v3, v0

    if-gez v5, :cond_1

    .line 673
    sub-long v3, v0, v3

    invoke-static {v3, v4}, Ljava/lang/Thread;->sleep(J)V

    .line 676
    :cond_1
    new-instance v3, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda12;

    invoke-direct {v3, p0, v2}, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda12;-><init>(Lio/mesalabs/unica/ota/OtaActivity;Lio/mesalabs/unica/ota/OtaManifestClient$Release;)V

    invoke-virtual {p0, v3}, Lio/mesalabs/unica/ota/OtaActivity;->runOnUiThread(Ljava/lang/Runnable;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 694
    goto :goto_2

    .line 684
    :catch_0
    move-exception v2

    .line 685
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v3

    sub-long/2addr v3, p1

    .line 686
    cmp-long p1, v3, v0

    if-gez p1, :cond_2

    .line 687
    sub-long/2addr v0, v3

    :try_start_1
    invoke-static {v0, v1}, Ljava/lang/Thread;->sleep(J)V
    :try_end_1
    .catch Ljava/lang/InterruptedException; {:try_start_1 .. :try_end_1} :catch_1

    goto :goto_0

    :catch_1
    move-exception p1

    .line 689
    :cond_2
    :goto_0
    invoke-virtual {v2}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object p1

    if-nez p1, :cond_3

    invoke-virtual {v2}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object p1

    goto :goto_1

    :cond_3
    invoke-virtual {v2}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object p1

    .line 690
    :goto_1
    new-instance p2, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda13;

    invoke-direct {p2, p0, p1}, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda13;-><init>(Lio/mesalabs/unica/ota/OtaActivity;Ljava/lang/String;)V

    invoke-virtual {p0, p2}, Lio/mesalabs/unica/ota/OtaActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 695
    :goto_2
    return-void
.end method

.method synthetic lambda$checkForUpdates$1$io-mesalabs-unica-ota-OtaActivity(Lio/mesalabs/unica/ota/OtaManifestClient$Release;)V
    .locals 1

    .line 677
    const/4 v0, 0x0

    invoke-direct {p0, v0}, Lio/mesalabs/unica/ota/OtaActivity;->setBusy(Z)V

    .line 678
    if-nez p1, :cond_0

    .line 679
    invoke-direct {p0}, Lio/mesalabs/unica/ota/OtaActivity;->renderUpToDateState()V

    goto :goto_0

    .line 681
    :cond_0
    invoke-direct {p0, p1}, Lio/mesalabs/unica/ota/OtaActivity;->renderAvailableState(Lio/mesalabs/unica/ota/OtaManifestClient$Release;)V

    .line 683
    :goto_0
    return-void
.end method

.method synthetic lambda$checkForUpdates$2$io-mesalabs-unica-ota-OtaActivity(Ljava/lang/String;)V
    .locals 3

    .line 691
    const/4 v0, 0x0

    invoke-direct {p0, v0}, Lio/mesalabs/unica/ota/OtaActivity;->setBusy(Z)V

    .line 692
    new-instance v0, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda11;

    invoke-direct {v0, p0}, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda11;-><init>(Lio/mesalabs/unica/ota/OtaActivity;)V

    const-string v1, "Tentar novamente"

    const-string v2, "Falha ao verificar"

    invoke-direct {p0, v2, p1, v0, v1}, Lio/mesalabs/unica/ota/OtaActivity;->renderErrorState(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Runnable;Ljava/lang/String;)V

    .line 693
    return-void
.end method

.method synthetic lambda$confirmAndInstall$0$io-mesalabs-unica-ota-OtaActivity(Landroid/content/DialogInterface;I)V
    .locals 0

    .line 813
    invoke-direct {p0}, Lio/mesalabs/unica/ota/OtaActivity;->stageAndReboot()V

    return-void
.end method

.method synthetic lambda$onActivityResult$0$io-mesalabs-unica-ota-OtaActivity(Landroid/net/Uri;)V
    .locals 4

    .line 775
    :try_start_0
    sget-object v0, Lio/mesalabs/unica/ota/OtaActivity;->REQUEST_DIR:Ljava/io/File;

    invoke-virtual {v0}, Ljava/io/File;->exists()Z

    move-result v0

    if-nez v0, :cond_1

    sget-object v0, Lio/mesalabs/unica/ota/OtaActivity;->REQUEST_DIR:Ljava/io/File;

    invoke-virtual {v0}, Ljava/io/File;->mkdirs()Z

    move-result v0

    if-eqz v0, :cond_0

    goto :goto_0

    .line 776
    :cond_0
    new-instance p1, Ljava/io/IOException;

    sget-object v0, Lio/mesalabs/unica/ota/OtaActivity;->REQUEST_DIR:Ljava/io/File;

    invoke-virtual {v0}, Ljava/io/File;->getAbsolutePath()Ljava/lang/String;

    move-result-object v0

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "Falha ao criar "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {p1, v0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1

    .line 778
    :cond_1
    :goto_0
    invoke-virtual {p0}, Lio/mesalabs/unica/ota/OtaActivity;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object v0

    invoke-virtual {v0, p1}, Landroid/content/ContentResolver;->openInputStream(Landroid/net/Uri;)Ljava/io/InputStream;

    move-result-object p1
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 779
    :try_start_1
    new-instance v0, Ljava/io/FileOutputStream;

    sget-object v1, Lio/mesalabs/unica/ota/OtaActivity;->ZIP_FILE:Ljava/io/File;

    invoke-direct {v0, v1}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_2

    .line 780
    if-eqz p1, :cond_4

    .line 783
    const/high16 v1, 0x10000

    :try_start_2
    new-array v1, v1, [B

    .line 785
    :goto_1
    invoke-virtual {p1, v1}, Ljava/io/InputStream;->read([B)I

    move-result v2

    const/4 v3, -0x1

    if-eq v2, v3, :cond_2

    .line 786
    const/4 v3, 0x0

    invoke-virtual {v0, v1, v3, v2}, Ljava/io/FileOutputStream;->write([BII)V

    goto :goto_1

    .line 788
    :cond_2
    invoke-virtual {v0}, Ljava/io/FileOutputStream;->flush()V

    .line 789
    invoke-virtual {v0}, Ljava/io/FileOutputStream;->getFD()Ljava/io/FileDescriptor;

    move-result-object v1

    const/16 v2, 0x1a0

    invoke-static {v1, v2}, Landroid/system/Os;->fchmod(Ljava/io/FileDescriptor;I)V

    .line 790
    invoke-virtual {v0}, Ljava/io/FileOutputStream;->getFD()Ljava/io/FileDescriptor;

    move-result-object v1

    invoke-virtual {v1}, Ljava/io/FileDescriptor;->sync()V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    .line 791
    :try_start_3
    invoke-virtual {v0}, Ljava/io/FileOutputStream;->close()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_2

    if-eqz p1, :cond_3

    :try_start_4
    invoke-virtual {p1}, Ljava/io/InputStream;->close()V

    .line 792
    :cond_3
    sget-object p1, Lio/mesalabs/unica/ota/OtaActivity;->ZIP_FILE:Ljava/io/File;

    invoke-static {p1}, Lio/mesalabs/unica/ota/OtaPackage;->verify(Ljava/io/File;)Lorg/json/JSONObject;

    .line 793
    new-instance p1, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda19;

    invoke-direct {p1, p0}, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda19;-><init>(Lio/mesalabs/unica/ota/OtaActivity;)V

    invoke-virtual {p0, p1}, Lio/mesalabs/unica/ota/OtaActivity;->runOnUiThread(Ljava/lang/Runnable;)V
    :try_end_4
    .catch Ljava/lang/Exception; {:try_start_4 .. :try_end_4} :catch_0

    .line 804
    goto :goto_6

    .line 778
    :catchall_0
    move-exception v1

    goto :goto_2

    .line 781
    :cond_4
    :try_start_5
    new-instance v1, Ljava/io/IOException;

    const-string v2, "N\u00e3o foi poss\u00edvel abrir o ZIP selecionado"

    invoke-direct {v1, v2}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v1
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_0

    .line 778
    :goto_2
    :try_start_6
    invoke-virtual {v0}, Ljava/io/FileOutputStream;->close()V
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_1

    goto :goto_3

    :catchall_1
    move-exception v0

    :try_start_7
    invoke-virtual {v1, v0}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_3
    throw v1
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_2

    :catchall_2
    move-exception v0

    if-eqz p1, :cond_5

    :try_start_8
    invoke-virtual {p1}, Ljava/io/InputStream;->close()V
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_3

    goto :goto_4

    :catchall_3
    move-exception p1

    :try_start_9
    invoke-virtual {v0, p1}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_5
    :goto_4
    throw v0
    :try_end_9
    .catch Ljava/lang/Exception; {:try_start_9 .. :try_end_9} :catch_0

    .line 798
    :catch_0
    move-exception p1

    .line 799
    invoke-virtual {p1}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object v0

    if-nez v0, :cond_6

    invoke-virtual {p1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object p1

    goto :goto_5

    :cond_6
    invoke-virtual {p1}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object p1

    .line 800
    :goto_5
    new-instance v0, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda20;

    invoke-direct {v0, p0, p1}, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda20;-><init>(Lio/mesalabs/unica/ota/OtaActivity;Ljava/lang/String;)V

    invoke-virtual {p0, v0}, Lio/mesalabs/unica/ota/OtaActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 805
    :goto_6
    return-void
.end method

.method synthetic lambda$onActivityResult$1$io-mesalabs-unica-ota-OtaActivity()V
    .locals 1

    .line 794
    const/4 v0, 0x1

    iput-boolean v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->verifiedReady:Z

    .line 795
    const/4 v0, 0x0

    invoke-direct {p0, v0}, Lio/mesalabs/unica/ota/OtaActivity;->setBusy(Z)V

    .line 796
    const-string v0, "Pacote local (.zip)"

    invoke-direct {p0, v0}, Lio/mesalabs/unica/ota/OtaActivity;->renderReadyState(Ljava/lang/String;)V

    .line 797
    return-void
.end method

.method synthetic lambda$onActivityResult$2$io-mesalabs-unica-ota-OtaActivity(Ljava/lang/String;)V
    .locals 3

    .line 801
    const/4 v0, 0x0

    invoke-direct {p0, v0}, Lio/mesalabs/unica/ota/OtaActivity;->setBusy(Z)V

    .line 802
    new-instance v0, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda11;

    invoke-direct {v0, p0}, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda11;-><init>(Lio/mesalabs/unica/ota/OtaActivity;)V

    const-string v1, "Voltar"

    const-string v2, "ZIP local inv\u00e1lido"

    invoke-direct {p0, v2, p1, v0, v1}, Lio/mesalabs/unica/ota/OtaActivity;->renderErrorState(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Runnable;Ljava/lang/String;)V

    .line 803
    return-void
.end method

.method synthetic lambda$renderAvailableState$0$io-mesalabs-unica-ota-OtaActivity(Lio/mesalabs/unica/ota/OtaManifestClient$Release;Landroid/view/View;)V
    .locals 0

    .line 501
    invoke-direct {p0, p1}, Lio/mesalabs/unica/ota/OtaActivity;->startDownload(Lio/mesalabs/unica/ota/OtaManifestClient$Release;)V

    return-void
.end method

.method synthetic lambda$renderDownloadingState$0$io-mesalabs-unica-ota-OtaActivity(Landroid/view/View;)V
    .locals 1

    .line 558
    iget-object p1, p0, Lio/mesalabs/unica/ota/OtaActivity;->cancelled:Ljava/util/concurrent/atomic/AtomicBoolean;

    const/4 v0, 0x1

    invoke-virtual {p1, v0}, Ljava/util/concurrent/atomic/AtomicBoolean;->set(Z)V

    .line 559
    iget-object p1, p0, Lio/mesalabs/unica/ota/OtaActivity;->downloadTitleView:Landroid/widget/TextView;

    if-eqz p1, :cond_0

    iget-object p1, p0, Lio/mesalabs/unica/ota/OtaActivity;->downloadTitleView:Landroid/widget/TextView;

    const-string v0, "Cancelando\u2026"

    invoke-virtual {p1, v0}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 560
    :cond_0
    iget-object p1, p0, Lio/mesalabs/unica/ota/OtaActivity;->downloadSubView:Landroid/widget/TextView;

    if-eqz p1, :cond_1

    iget-object p1, p0, Lio/mesalabs/unica/ota/OtaActivity;->downloadSubView:Landroid/widget/TextView;

    const-string v0, "Removendo arquivo tempor\u00e1rio."

    invoke-virtual {p1, v0}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 561
    :cond_1
    return-void
.end method

.method synthetic lambda$renderReadyState$0$io-mesalabs-unica-ota-OtaActivity(Landroid/view/View;)V
    .locals 0

    .line 633
    invoke-direct {p0}, Lio/mesalabs/unica/ota/OtaActivity;->confirmAndInstall()V

    return-void
.end method

.method synthetic lambda$renderReadyState$1$io-mesalabs-unica-ota-OtaActivity(Landroid/view/View;)V
    .locals 0

    .line 640
    iget-object p1, p0, Lio/mesalabs/unica/ota/OtaActivity;->pendingRelease:Lio/mesalabs/unica/ota/OtaManifestClient$Release;

    if-eqz p1, :cond_0

    .line 641
    iget-object p1, p0, Lio/mesalabs/unica/ota/OtaActivity;->pendingRelease:Lio/mesalabs/unica/ota/OtaManifestClient$Release;

    invoke-direct {p0, p1}, Lio/mesalabs/unica/ota/OtaActivity;->renderAvailableState(Lio/mesalabs/unica/ota/OtaManifestClient$Release;)V

    goto :goto_0

    .line 643
    :cond_0
    invoke-direct {p0}, Lio/mesalabs/unica/ota/OtaActivity;->checkForUpdates()V

    .line 645
    :goto_0
    return-void
.end method

.method synthetic lambda$renderUpToDateState$0$io-mesalabs-unica-ota-OtaActivity(Landroid/view/View;)V
    .locals 0

    .line 374
    invoke-direct {p0}, Lio/mesalabs/unica/ota/OtaActivity;->checkForUpdates()V

    return-void
.end method

.method synthetic lambda$showDeleteOldPackageDialog$0$io-mesalabs-unica-ota-OtaActivity(Landroid/content/DialogInterface;I)V
    .locals 0

    .line 395
    sget-object p1, Lio/mesalabs/unica/ota/OtaActivity;->ZIP_FILE:Ljava/io/File;

    invoke-virtual {p1}, Ljava/io/File;->delete()Z

    .line 396
    sget-object p1, Lio/mesalabs/unica/ota/OtaActivity;->ID_FILE:Ljava/io/File;

    invoke-virtual {p1}, Ljava/io/File;->delete()Z

    .line 397
    const/4 p1, 0x0

    iput-boolean p1, p0, Lio/mesalabs/unica/ota/OtaActivity;->verifiedReady:Z

    .line 398
    const-string p2, "Pacote antigo removido."

    invoke-static {p0, p2, p1}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object p1

    invoke-virtual {p1}, Landroid/widget/Toast;->show()V

    .line 399
    return-void
.end method

.method synthetic lambda$showOverflowMenu$0$io-mesalabs-unica-ota-OtaActivity(Landroid/view/MenuItem;)Z
    .locals 2

    .line 262
    invoke-interface {p1}, Landroid/view/MenuItem;->getItemId()I

    move-result v0

    const/4 v1, 0x1

    if-ne v0, v1, :cond_0

    .line 263
    invoke-direct {p0}, Lio/mesalabs/unica/ota/OtaActivity;->pickLocalZip()V

    .line 264
    return v1

    .line 266
    :cond_0
    invoke-interface {p1}, Landroid/view/MenuItem;->getItemId()I

    move-result p1

    const/4 v0, 0x2

    if-ne p1, v0, :cond_1

    .line 267
    invoke-direct {p0}, Lio/mesalabs/unica/ota/OtaActivity;->showDeleteOldPackageDialog()V

    .line 268
    return v1

    .line 270
    :cond_1
    const/4 p1, 0x0

    return p1
.end method

.method synthetic lambda$stageAndReboot$0$io-mesalabs-unica-ota-OtaActivity()V
    .locals 8

    .line 825
    :try_start_0
    sget-object v0, Lio/mesalabs/unica/ota/OtaActivity;->ZIP_FILE:Ljava/io/File;

    invoke-static {v0}, Lio/mesalabs/unica/ota/OtaPackage;->verify(Ljava/io/File;)Lorg/json/JSONObject;

    .line 826
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v0

    invoke-static {v0, v1}, Ljava/lang/Long;->toString(J)Ljava/lang/String;

    move-result-object v0

    .line 827
    new-instance v1, Ljava/io/FileOutputStream;

    sget-object v2, Lio/mesalabs/unica/ota/OtaActivity;->ID_FILE:Ljava/io/File;

    invoke-direct {v1, v2}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 828
    :try_start_1
    sget-object v2, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-virtual {v0, v2}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/io/FileOutputStream;->write([B)V

    .line 829
    invoke-virtual {v1}, Ljava/io/FileOutputStream;->flush()V

    .line 830
    invoke-virtual {v1}, Ljava/io/FileOutputStream;->getFD()Ljava/io/FileDescriptor;

    move-result-object v2

    const/16 v3, 0x1a0

    invoke-static {v2, v3}, Landroid/system/Os;->fchmod(Ljava/io/FileDescriptor;I)V

    .line 831
    invoke-virtual {v1}, Ljava/io/FileOutputStream;->getFD()Ljava/io/FileDescriptor;

    move-result-object v2

    invoke-virtual {v2}, Ljava/io/FileDescriptor;->sync()V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_2

    .line 832
    :try_start_2
    invoke-virtual {v1}, Ljava/io/FileOutputStream;->close()V

    .line 833
    const-string v1, "sys.unica.ota.request"

    invoke-static {v1, v0}, Lio/mesalabs/unica/ota/OtaActivity;->setSystemProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 835
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v1

    const-wide/32 v3, 0x927c0

    add-long/2addr v1, v3

    .line 836
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, " "

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    .line 837
    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v4, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v4, " ready"

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 838
    :goto_0
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v4

    cmp-long v4, v4, v1

    if-gez v4, :cond_3

    .line 839
    sget-object v4, Lio/mesalabs/unica/ota/OtaActivity;->RESPONSE_FILE:Ljava/io/File;

    invoke-virtual {v4}, Ljava/io/File;->exists()Z

    move-result v4

    if-eqz v4, :cond_2

    .line 841
    new-instance v4, Ljava/io/FileInputStream;

    sget-object v5, Lio/mesalabs/unica/ota/OtaActivity;->RESPONSE_FILE:Ljava/io/File;

    invoke-direct {v4, v5}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_0

    .line 842
    :try_start_3
    new-instance v5, Ljava/lang/String;

    const/16 v6, 0x1000

    invoke-static {v4, v6}, Lio/mesalabs/unica/ota/OtaPackage;->read(Ljava/io/InputStream;I)[B

    move-result-object v6

    sget-object v7, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-direct {v5, v6, v7}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V

    invoke-virtual {v5}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v5
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    .line 843
    :try_start_4
    invoke-virtual {v4}, Ljava/io/FileInputStream;->close()V

    .line 844
    invoke-virtual {v5, v3}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v4

    if-eqz v4, :cond_2

    .line 845
    invoke-virtual {v5, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_1

    .line 846
    new-instance v0, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda14;

    invoke-direct {v0, p0}, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda14;-><init>(Lio/mesalabs/unica/ota/OtaActivity;)V

    invoke-virtual {p0, v0}, Lio/mesalabs/unica/ota/OtaActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 850
    const-string v0, "power"

    invoke-virtual {p0, v0}, Lio/mesalabs/unica/ota/OtaActivity;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/os/PowerManager;

    .line 851
    if-eqz v0, :cond_0

    const-string v1, "recovery"

    invoke-virtual {v0, v1}, Landroid/os/PowerManager;->reboot(Ljava/lang/String;)V

    .line 852
    :cond_0
    return-void

    .line 854
    :cond_1
    new-instance v0, Ljava/io/IOException;

    invoke-virtual {v3}, Ljava/lang/String;->length()I

    move-result v1

    invoke-virtual {v5, v1}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object v1

    invoke-direct {v0, v1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0
    :try_end_4
    .catch Ljava/lang/Exception; {:try_start_4 .. :try_end_4} :catch_0

    .line 841
    :catchall_0
    move-exception v0

    :try_start_5
    invoke-virtual {v4}, Ljava/io/FileInputStream;->close()V
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_1

    goto :goto_1

    :catchall_1
    move-exception v1

    :try_start_6
    invoke-virtual {v0, v1}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_1
    throw v0

    .line 857
    :cond_2
    const-wide/16 v4, 0x3e8

    invoke-static {v4, v5}, Ljava/lang/Thread;->sleep(J)V

    goto :goto_0

    .line 859
    :cond_3
    new-instance v0, Ljava/io/IOException;

    const-string v1, "Tempo esgotado aguardando unica-ota-stage."

    invoke-direct {v0, v1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0
    :try_end_6
    .catch Ljava/lang/Exception; {:try_start_6 .. :try_end_6} :catch_0

    .line 827
    :catchall_2
    move-exception v0

    :try_start_7
    invoke-virtual {v1}, Ljava/io/FileOutputStream;->close()V
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_3

    goto :goto_2

    :catchall_3
    move-exception v1

    :try_start_8
    invoke-virtual {v0, v1}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_2
    throw v0
    :try_end_8
    .catch Ljava/lang/Exception; {:try_start_8 .. :try_end_8} :catch_0

    .line 860
    :catch_0
    move-exception v0

    .line 861
    invoke-virtual {v0}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object v1

    if-nez v1, :cond_4

    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v0

    goto :goto_3

    :cond_4
    invoke-virtual {v0}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object v0

    .line 862
    :goto_3
    new-instance v1, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda15;

    invoke-direct {v1, p0, v0}, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda15;-><init>(Lio/mesalabs/unica/ota/OtaActivity;Ljava/lang/String;)V

    invoke-virtual {p0, v1}, Lio/mesalabs/unica/ota/OtaActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 868
    return-void
.end method

.method synthetic lambda$stageAndReboot$1$io-mesalabs-unica-ota-OtaActivity()V
    .locals 3

    .line 846
    const-string v0, "N\u00e3o desligue o aparelho."

    const/4 v1, 0x1

    const-string v2, "Reiniciando\u2026"

    invoke-direct {p0, v2, v0, v1}, Lio/mesalabs/unica/ota/OtaActivity;->renderLoadingState(Ljava/lang/String;Ljava/lang/String;Z)V

    return-void
.end method

.method synthetic lambda$stageAndReboot$2$io-mesalabs-unica-ota-OtaActivity(Ljava/lang/String;)V
    .locals 3

    .line 863
    const/4 v0, 0x0

    invoke-direct {p0, v0}, Lio/mesalabs/unica/ota/OtaActivity;->setBusy(Z)V

    .line 864
    new-instance v0, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda24;

    invoke-direct {v0, p0}, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda24;-><init>(Lio/mesalabs/unica/ota/OtaActivity;)V

    const-string v1, "Voltar"

    const-string v2, "Erro ao preparar instala\u00e7\u00e3o"

    invoke-direct {p0, v2, p1, v0, v1}, Lio/mesalabs/unica/ota/OtaActivity;->renderErrorState(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Runnable;Ljava/lang/String;)V

    .line 866
    return-void
.end method

.method synthetic lambda$stageAndReboot$3$io-mesalabs-unica-ota-OtaActivity()V
    .locals 1

    .line 865
    iget-object v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->readyVersionLabel:Ljava/lang/String;

    invoke-direct {p0, v0}, Lio/mesalabs/unica/ota/OtaActivity;->renderReadyState(Ljava/lang/String;)V

    return-void
.end method

.method synthetic lambda$startDownload$0$io-mesalabs-unica-ota-OtaActivity(Lio/mesalabs/unica/ota/OtaManifestClient$Release;)V
    .locals 5

    .line 707
    :try_start_0
    iget-object v0, p1, Lio/mesalabs/unica/ota/OtaManifestClient$Release;->urls:Ljava/util/List;

    sget-object v1, Lio/mesalabs/unica/ota/OtaActivity;->ZIP_FILE:Ljava/io/File;

    iget-object v2, p1, Lio/mesalabs/unica/ota/OtaManifestClient$Release;->sha256:Ljava/lang/String;

    iget-object v3, p0, Lio/mesalabs/unica/ota/OtaActivity;->cancelled:Ljava/util/concurrent/atomic/AtomicBoolean;

    new-instance v4, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda1;

    invoke-direct {v4, p0}, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda1;-><init>(Lio/mesalabs/unica/ota/OtaActivity;)V

    invoke-static {v0, v1, v2, v3, v4}, Lio/mesalabs/unica/ota/OtaDownloader;->downloadWithFallback(Ljava/util/List;Ljava/io/File;Ljava/lang/String;Ljava/util/concurrent/atomic/AtomicBoolean;Lio/mesalabs/unica/ota/OtaDownloader$ProgressListener;)Ljava/io/File;

    .line 721
    new-instance v0, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda2;

    invoke-direct {v0, p0}, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda2;-><init>(Lio/mesalabs/unica/ota/OtaActivity;)V

    invoke-virtual {p0, v0}, Lio/mesalabs/unica/ota/OtaActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 725
    sget-object v0, Lio/mesalabs/unica/ota/OtaActivity;->ZIP_FILE:Ljava/io/File;

    invoke-static {v0}, Lio/mesalabs/unica/ota/OtaPackage;->verify(Ljava/io/File;)Lorg/json/JSONObject;

    .line 727
    iget-object v0, p1, Lio/mesalabs/unica/ota/OtaManifestClient$Release;->version:Ljava/lang/String;

    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_0

    iget-object v0, p1, Lio/mesalabs/unica/ota/OtaManifestClient$Release;->filename:Ljava/lang/String;

    goto :goto_0

    :cond_0
    iget-object v0, p1, Lio/mesalabs/unica/ota/OtaManifestClient$Release;->version:Ljava/lang/String;

    .line 728
    :goto_0
    new-instance v1, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda3;

    invoke-direct {v1, p0, v0}, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda3;-><init>(Lio/mesalabs/unica/ota/OtaActivity;Ljava/lang/String;)V

    invoke-virtual {p0, v1}, Lio/mesalabs/unica/ota/OtaActivity;->runOnUiThread(Ljava/lang/Runnable;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 744
    goto :goto_2

    .line 733
    :catch_0
    move-exception v0

    .line 734
    invoke-virtual {v0}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object v1

    if-nez v1, :cond_1

    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v0

    goto :goto_1

    :cond_1
    invoke-virtual {v0}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object v0

    .line 735
    :goto_1
    new-instance v1, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda4;

    invoke-direct {v1, p0, p1, v0}, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda4;-><init>(Lio/mesalabs/unica/ota/OtaActivity;Lio/mesalabs/unica/ota/OtaManifestClient$Release;Ljava/lang/String;)V

    invoke-virtual {p0, v1}, Lio/mesalabs/unica/ota/OtaActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 745
    :goto_2
    return-void
.end method

.method synthetic lambda$startDownload$1$io-mesalabs-unica-ota-OtaActivity(JJI)V
    .locals 7

    .line 712
    new-instance v0, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda18;

    move-object v1, p0

    move-wide v3, p1

    move-wide v5, p3

    move v2, p5

    invoke-direct/range {v0 .. v6}, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda18;-><init>(Lio/mesalabs/unica/ota/OtaActivity;IJJ)V

    invoke-virtual {p0, v0}, Lio/mesalabs/unica/ota/OtaActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    return-void
.end method

.method synthetic lambda$startDownload$2$io-mesalabs-unica-ota-OtaActivity(IJJ)V
    .locals 0

    .line 713
    if-ltz p1, :cond_0

    .line 714
    invoke-static {p2, p3}, Lio/mesalabs/unica/ota/OtaActivity;->formatBytes(J)Ljava/lang/String;

    move-result-object p2

    invoke-static {p4, p5}, Lio/mesalabs/unica/ota/OtaActivity;->formatBytes(J)Ljava/lang/String;

    move-result-object p3

    new-instance p4, Ljava/lang/StringBuilder;

    invoke-direct {p4}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {p4, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    const-string p4, " de "

    invoke-virtual {p2, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-direct {p0, p1, p2}, Lio/mesalabs/unica/ota/OtaActivity;->updateDownloadProgress(ILjava/lang/String;)V

    goto :goto_0

    .line 716
    :cond_0
    invoke-static {p2, p3}, Lio/mesalabs/unica/ota/OtaActivity;->formatBytes(J)Ljava/lang/String;

    move-result-object p1

    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string p2, " baixados"

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    const/4 p2, -0x1

    invoke-direct {p0, p2, p1}, Lio/mesalabs/unica/ota/OtaActivity;->updateDownloadProgress(ILjava/lang/String;)V

    .line 718
    :goto_0
    return-void
.end method

.method synthetic lambda$startDownload$3$io-mesalabs-unica-ota-OtaActivity()V
    .locals 3

    .line 721
    const-string v0, "Validando pacote com trust.der"

    const/4 v1, 0x1

    const-string v2, "Verificando assinatura\u2026"

    invoke-direct {p0, v2, v0, v1}, Lio/mesalabs/unica/ota/OtaActivity;->renderLoadingState(Ljava/lang/String;Ljava/lang/String;Z)V

    return-void
.end method

.method synthetic lambda$startDownload$4$io-mesalabs-unica-ota-OtaActivity(Ljava/lang/String;)V
    .locals 1

    .line 729
    const/4 v0, 0x1

    iput-boolean v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->verifiedReady:Z

    .line 730
    const/4 v0, 0x0

    invoke-direct {p0, v0}, Lio/mesalabs/unica/ota/OtaActivity;->setBusy(Z)V

    .line 731
    invoke-direct {p0, p1}, Lio/mesalabs/unica/ota/OtaActivity;->renderReadyState(Ljava/lang/String;)V

    .line 732
    return-void
.end method

.method synthetic lambda$startDownload$5$io-mesalabs-unica-ota-OtaActivity(Lio/mesalabs/unica/ota/OtaManifestClient$Release;Ljava/lang/String;)V
    .locals 2

    .line 736
    const/4 v0, 0x0

    invoke-direct {p0, v0}, Lio/mesalabs/unica/ota/OtaActivity;->setBusy(Z)V

    .line 737
    iget-object v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->cancelled:Ljava/util/concurrent/atomic/AtomicBoolean;

    invoke-virtual {v0}, Ljava/util/concurrent/atomic/AtomicBoolean;->get()Z

    move-result v0

    if-eqz v0, :cond_0

    .line 738
    invoke-direct {p0, p1}, Lio/mesalabs/unica/ota/OtaActivity;->renderAvailableState(Lio/mesalabs/unica/ota/OtaManifestClient$Release;)V

    goto :goto_0

    .line 740
    :cond_0
    new-instance v0, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda0;

    invoke-direct {v0, p0, p1}, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda0;-><init>(Lio/mesalabs/unica/ota/OtaActivity;Lio/mesalabs/unica/ota/OtaManifestClient$Release;)V

    const-string p1, "Voltar"

    const-string v1, "Falha na atualiza\u00e7\u00e3o"

    invoke-direct {p0, v1, p2, v0, p1}, Lio/mesalabs/unica/ota/OtaActivity;->renderErrorState(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Runnable;Ljava/lang/String;)V

    .line 743
    :goto_0
    return-void
.end method

.method synthetic lambda$startDownload$6$io-mesalabs-unica-ota-OtaActivity(Lio/mesalabs/unica/ota/OtaManifestClient$Release;)V
    .locals 0

    .line 741
    invoke-direct {p0, p1}, Lio/mesalabs/unica/ota/OtaActivity;->renderAvailableState(Lio/mesalabs/unica/ota/OtaManifestClient$Release;)V

    return-void
.end method

.method protected onActivityResult(IILandroid/content/Intent;)V
    .locals 1

    .line 763
    invoke-super {p0, p1, p2, p3}, Landroid/app/Activity;->onActivityResult(IILandroid/content/Intent;)V

    .line 764
    const/16 v0, 0x1069

    if-ne p1, v0, :cond_1

    const/4 p1, -0x1

    if-ne p2, p1, :cond_1

    if-eqz p3, :cond_1

    invoke-virtual {p3}, Landroid/content/Intent;->getData()Landroid/net/Uri;

    move-result-object p1

    if-nez p1, :cond_0

    goto :goto_0

    .line 767
    :cond_0
    invoke-virtual {p3}, Landroid/content/Intent;->getData()Landroid/net/Uri;

    move-result-object p1

    .line 768
    iget-object p2, p0, Lio/mesalabs/unica/ota/OtaActivity;->cancelled:Ljava/util/concurrent/atomic/AtomicBoolean;

    const/4 p3, 0x0

    invoke-virtual {p2, p3}, Ljava/util/concurrent/atomic/AtomicBoolean;->set(Z)V

    .line 769
    iput-boolean p3, p0, Lio/mesalabs/unica/ota/OtaActivity;->verifiedReady:Z

    .line 770
    const/4 p2, 0x1

    invoke-direct {p0, p2}, Lio/mesalabs/unica/ota/OtaActivity;->setBusy(Z)V

    .line 771
    const-string p3, "Validando pacote local\u2026"

    const-string v0, "Copiando e verificando assinatura."

    invoke-direct {p0, p3, v0, p2}, Lio/mesalabs/unica/ota/OtaActivity;->renderLoadingState(Ljava/lang/String;Ljava/lang/String;Z)V

    .line 773
    iget-object p2, p0, Lio/mesalabs/unica/ota/OtaActivity;->worker:Ljava/util/concurrent/ExecutorService;

    new-instance p3, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda8;

    invoke-direct {p3, p0, p1}, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda8;-><init>(Lio/mesalabs/unica/ota/OtaActivity;Landroid/net/Uri;)V

    invoke-interface {p2, p3}, Ljava/util/concurrent/ExecutorService;->execute(Ljava/lang/Runnable;)V

    .line 806
    return-void

    .line 765
    :cond_1
    :goto_0
    return-void
.end method

.method protected onCreate(Landroid/os/Bundle;)V
    .locals 1

    .line 105
    const/4 v0, 0x1

    invoke-virtual {p0, v0}, Lio/mesalabs/unica/ota/OtaActivity;->requestWindowFeature(I)Z

    .line 106
    invoke-super {p0, p1}, Landroid/app/Activity;->onCreate(Landroid/os/Bundle;)V

    .line 107
    invoke-direct {p0}, Lio/mesalabs/unica/ota/OtaActivity;->initPalette()V

    .line 109
    invoke-virtual {p0}, Lio/mesalabs/unica/ota/OtaActivity;->getWindow()Landroid/view/Window;

    move-result-object p1

    .line 110
    if-eqz p1, :cond_0

    .line 111
    iget v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->bgColor:I

    invoke-virtual {p1, v0}, Landroid/view/Window;->setStatusBarColor(I)V

    .line 112
    iget v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->bgColor:I

    invoke-virtual {p1, v0}, Landroid/view/Window;->setNavigationBarColor(I)V

    .line 113
    invoke-virtual {p1}, Landroid/view/Window;->getDecorView()Landroid/view/View;

    move-result-object p1

    .line 114
    iget-boolean v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->darkMode:Z

    if-nez v0, :cond_0

    .line 115
    const/16 v0, 0x2010

    invoke-virtual {p1, v0}, Landroid/view/View;->setSystemUiVisibility(I)V

    .line 120
    :cond_0
    invoke-direct {p0}, Lio/mesalabs/unica/ota/OtaActivity;->buildRoot()Landroid/view/View;

    move-result-object p1

    invoke-virtual {p0, p1}, Lio/mesalabs/unica/ota/OtaActivity;->setContentView(Landroid/view/View;)V

    .line 121
    invoke-static {p0}, Lio/mesalabs/unica/ota/OtaCheckJobService;->schedule(Landroid/content/Context;)V

    .line 122
    invoke-static {p0}, Lio/mesalabs/unica/ota/OtaCheckJobService;->clearNotification(Landroid/content/Context;)V

    .line 123
    invoke-direct {p0}, Lio/mesalabs/unica/ota/OtaActivity;->checkForUpdates()V

    .line 124
    return-void
.end method

.method protected onDestroy()V
    .locals 2

    .line 136
    invoke-direct {p0}, Lio/mesalabs/unica/ota/OtaActivity;->stopActiveRing()V

    .line 137
    iget-object v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->cancelled:Ljava/util/concurrent/atomic/AtomicBoolean;

    const/4 v1, 0x1

    invoke-virtual {v0, v1}, Ljava/util/concurrent/atomic/AtomicBoolean;->set(Z)V

    .line 138
    iget-object v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->worker:Ljava/util/concurrent/ExecutorService;

    invoke-interface {v0}, Ljava/util/concurrent/ExecutorService;->shutdownNow()Ljava/util/List;

    .line 139
    invoke-super {p0}, Landroid/app/Activity;->onDestroy()V

    .line 140
    return-void
.end method

.method protected onResume()V
    .locals 1

    .line 128
    invoke-super {p0}, Landroid/app/Activity;->onResume()V

    .line 129
    iget-boolean v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->busy:Z

    if-nez v0, :cond_0

    iget-boolean v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->verifiedReady:Z

    if-eqz v0, :cond_0

    sget-object v0, Lio/mesalabs/unica/ota/OtaActivity;->ZIP_FILE:Ljava/io/File;

    invoke-virtual {v0}, Ljava/io/File;->exists()Z

    move-result v0

    if-nez v0, :cond_0

    .line 130
    const/4 v0, 0x0

    iput-boolean v0, p0, Lio/mesalabs/unica/ota/OtaActivity;->verifiedReady:Z

    .line 132
    :cond_0
    return-void
.end method
