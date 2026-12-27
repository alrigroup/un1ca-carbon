.class public final Lio/mesalabs/unica/ota/OtaCheckJobService;
.super Landroid/app/job/JobService;
.source "OtaCheckJobService.java"


# static fields
.field static final CHANNEL_ID:Ljava/lang/String; = "unica_ota_updates"

.field private static final INTERVAL_MS:J = 0x2932e00L

.field static final JOB_ID:I = 0xa46b

.field private static final KEY_LAST_NOTIFIED:Ljava/lang/String; = "last_notified_key"

.field static final NOTIF_ID:I = 0xa46c

.field private static final PREFS:Ljava/lang/String; = "unica_ota_prefs"


# instance fields
.field private executor:Ljava/util/concurrent/ExecutorService;


# direct methods
.method public constructor <init>()V
    .locals 0

    .line 25
    invoke-direct {p0}, Landroid/app/job/JobService;-><init>()V

    return-void
.end method

.method static clearNotification(Landroid/content/Context;)V
    .locals 1

    .line 53
    if-nez p0, :cond_0

    return-void

    .line 55
    :cond_0
    :try_start_0
    const-string v0, "notification"

    invoke-virtual {p0, v0}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object p0

    check-cast p0, Landroid/app/NotificationManager;

    .line 56
    if-eqz p0, :cond_1

    .line 57
    const v0, 0xa46c

    invoke-virtual {p0, v0}, Landroid/app/NotificationManager;->cancel(I)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    goto :goto_0

    .line 59
    :catchall_0
    move-exception p0

    :cond_1
    :goto_0
    nop

    .line 60
    return-void
.end method

.method private static formatBytes(J)Ljava/lang/String;
    .locals 3

    .line 169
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

    .line 170
    :cond_0
    long-to-double p0, p0

    const-wide/high16 v0, 0x4090000000000000L    # 1024.0

    div-double/2addr p0, v0

    .line 171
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

    .line 172
    :cond_1
    div-double/2addr p0, v0

    .line 173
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

    .line 174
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

.method private static parseLongSafe(Ljava/lang/String;J)J
    .locals 0

    .line 153
    :try_start_0
    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p0

    invoke-static {p0}, Ljava/lang/Long;->parseLong(Ljava/lang/String;)J

    move-result-wide p0
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    return-wide p0

    .line 154
    :catch_0
    move-exception p0

    .line 155
    return-wide p1
.end method

.method private postNotification(Lio/mesalabs/unica/ota/OtaManifestClient$Release;)V
    .locals 9

    .line 105
    const-string v0, "notification"

    invoke-virtual {p0, v0}, Lio/mesalabs/unica/ota/OtaCheckJobService;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/app/NotificationManager;

    .line 106
    if-nez v0, :cond_0

    return-void

    .line 108
    :cond_0
    new-instance v1, Landroid/app/NotificationChannel;

    const-string v2, "Atualiza\u00e7\u00f5es de software"

    const/4 v3, 0x3

    const-string v4, "unica_ota_updates"

    invoke-direct {v1, v4, v2, v3}, Landroid/app/NotificationChannel;-><init>(Ljava/lang/String;Ljava/lang/CharSequence;I)V

    .line 113
    const-string v2, "Avisos quando uma nova vers\u00e3o da UN1CA Carbon IX estiver dispon\u00edvel."

    invoke-virtual {v1, v2}, Landroid/app/NotificationChannel;->setDescription(Ljava/lang/String;)V

    .line 114
    invoke-virtual {v0, v1}, Landroid/app/NotificationManager;->createNotificationChannel(Landroid/app/NotificationChannel;)V

    .line 116
    new-instance v1, Landroid/content/Intent;

    const-class v2, Lio/mesalabs/unica/ota/OtaActivity;

    invoke-direct {v1, p0, v2}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V

    .line 117
    const/high16 v2, 0x14000000

    invoke-virtual {v1, v2}, Landroid/content/Intent;->addFlags(I)Landroid/content/Intent;

    .line 118
    const/4 v2, 0x0

    const/high16 v3, 0xc000000

    invoke-static {p0, v2, v1, v3}, Landroid/app/PendingIntent;->getActivity(Landroid/content/Context;ILandroid/content/Intent;I)Landroid/app/PendingIntent;

    move-result-object v1

    .line 125
    iget-object v2, p1, Lio/mesalabs/unica/ota/OtaManifestClient$Release;->version:Ljava/lang/String;

    invoke-virtual {v2}, Ljava/lang/String;->isEmpty()Z

    move-result v2

    if-eqz v2, :cond_1

    iget-object v2, p1, Lio/mesalabs/unica/ota/OtaManifestClient$Release;->filename:Ljava/lang/String;

    goto :goto_0

    :cond_1
    iget-object v2, p1, Lio/mesalabs/unica/ota/OtaManifestClient$Release;->version:Ljava/lang/String;

    :goto_0
    invoke-static {v2}, Lio/mesalabs/unica/ota/OtaCheckJobService;->shortVersion(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    .line 126
    iget-wide v5, p1, Lio/mesalabs/unica/ota/OtaManifestClient$Release;->size:J

    const-wide/16 v7, 0x0

    cmp-long v3, v5, v7

    const-string v5, "UN1CA Carbon "

    if-lez v3, :cond_2

    .line 127
    iget-wide v6, p1, Lio/mesalabs/unica/ota/OtaManifestClient$Release;->size:J

    invoke-static {v6, v7}, Lio/mesalabs/unica/ota/OtaCheckJobService;->formatBytes(J)Ljava/lang/String;

    move-result-object p1

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v3, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, " ("

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v2, ") pronta para baixar."

    invoke-virtual {p1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    goto :goto_1

    .line 128
    :cond_2
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {p1, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v2, " pronta para baixar."

    invoke-virtual {p1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    .line 130
    :goto_1
    new-instance v2, Landroid/app/Notification$Builder;

    invoke-direct {v2, p0, v4}, Landroid/app/Notification$Builder;-><init>(Landroid/content/Context;Ljava/lang/String;)V

    .line 131
    const v3, 0x1080082

    invoke-virtual {v2, v3}, Landroid/app/Notification$Builder;->setSmallIcon(I)Landroid/app/Notification$Builder;

    move-result-object v2

    .line 132
    const-string v3, "Atualiza\u00e7\u00e3o de software dispon\u00edvel"

    invoke-virtual {v2, v3}, Landroid/app/Notification$Builder;->setContentTitle(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;

    move-result-object v2

    .line 133
    invoke-virtual {v2, p1}, Landroid/app/Notification$Builder;->setContentText(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;

    move-result-object v2

    new-instance v3, Landroid/app/Notification$BigTextStyle;

    invoke-direct {v3}, Landroid/app/Notification$BigTextStyle;-><init>()V

    .line 134
    invoke-virtual {v3, p1}, Landroid/app/Notification$BigTextStyle;->bigText(Ljava/lang/CharSequence;)Landroid/app/Notification$BigTextStyle;

    move-result-object p1

    invoke-virtual {v2, p1}, Landroid/app/Notification$Builder;->setStyle(Landroid/app/Notification$Style;)Landroid/app/Notification$Builder;

    move-result-object p1

    .line 135
    const/4 v2, 0x1

    invoke-virtual {p1, v2}, Landroid/app/Notification$Builder;->setAutoCancel(Z)Landroid/app/Notification$Builder;

    move-result-object p1

    .line 136
    invoke-virtual {p1, v1}, Landroid/app/Notification$Builder;->setContentIntent(Landroid/app/PendingIntent;)Landroid/app/Notification$Builder;

    move-result-object p1

    .line 137
    invoke-virtual {p1}, Landroid/app/Notification$Builder;->build()Landroid/app/Notification;

    move-result-object p1

    .line 139
    const v1, 0xa46c

    invoke-virtual {v0, v1, p1}, Landroid/app/NotificationManager;->notify(ILandroid/app/Notification;)V

    .line 140
    return-void
.end method

.method private static safeProp(Ljava/lang/String;)Ljava/lang/String;
    .locals 1

    .line 144
    const-string v0, ""

    :try_start_0
    invoke-static {p0}, Lio/mesalabs/unica/ota/OtaPackage;->prop(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    .line 145
    if-nez p0, :cond_0

    goto :goto_0

    :cond_0
    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :goto_0
    return-object v0

    .line 146
    :catchall_0
    move-exception p0

    .line 147
    return-object v0
.end method

.method static schedule(Landroid/content/Context;)V
    .locals 4

    .line 36
    if-nez p0, :cond_0

    return-void

    .line 38
    :cond_0
    :try_start_0
    const-string v0, "jobscheduler"

    invoke-virtual {p0, v0}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/app/job/JobScheduler;

    .line 39
    if-nez v0, :cond_1

    return-void

    .line 40
    :cond_1
    const v1, 0xa46b

    invoke-virtual {v0, v1}, Landroid/app/job/JobScheduler;->getPendingJob(I)Landroid/app/job/JobInfo;

    move-result-object v2

    if-eqz v2, :cond_2

    return-void

    .line 42
    :cond_2
    new-instance v2, Landroid/content/ComponentName;

    const-class v3, Lio/mesalabs/unica/ota/OtaCheckJobService;

    invoke-direct {v2, p0, v3}, Landroid/content/ComponentName;-><init>(Landroid/content/Context;Ljava/lang/Class;)V

    .line 43
    new-instance p0, Landroid/app/job/JobInfo$Builder;

    invoke-direct {p0, v1, v2}, Landroid/app/job/JobInfo$Builder;-><init>(ILandroid/content/ComponentName;)V

    .line 44
    const/4 v1, 0x1

    invoke-virtual {p0, v1}, Landroid/app/job/JobInfo$Builder;->setRequiredNetworkType(I)Landroid/app/job/JobInfo$Builder;

    move-result-object p0

    .line 45
    const-wide/32 v2, 0x2932e00

    invoke-virtual {p0, v2, v3}, Landroid/app/job/JobInfo$Builder;->setPeriodic(J)Landroid/app/job/JobInfo$Builder;

    move-result-object p0

    .line 46
    invoke-virtual {p0, v1}, Landroid/app/job/JobInfo$Builder;->setPersisted(Z)Landroid/app/job/JobInfo$Builder;

    move-result-object p0

    .line 47
    invoke-virtual {p0}, Landroid/app/job/JobInfo$Builder;->build()Landroid/app/job/JobInfo;

    move-result-object p0

    .line 48
    invoke-virtual {v0, p0}, Landroid/app/job/JobScheduler;->schedule(Landroid/app/job/JobInfo;)I
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    goto :goto_0

    .line 49
    :catchall_0
    move-exception p0

    :goto_0
    nop

    .line 50
    return-void
.end method

.method private static shortVersion(Ljava/lang/String;)Ljava/lang/String;
    .locals 2

    .line 160
    if-eqz p0, :cond_2

    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_0

    goto :goto_0

    .line 161
    :cond_0
    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p0

    .line 162
    const-string v0, "UN1CA Carbon "

    invoke-virtual {p0, v0}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_1

    .line 163
    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v0

    invoke-virtual {p0, v0}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object p0

    return-object p0

    .line 165
    :cond_1
    return-object p0

    .line 160
    :cond_2
    :goto_0
    const-string p0, "IX"

    return-object p0
.end method


# virtual methods
.method synthetic lambda$onStartJob$0$io-mesalabs-unica-ota-OtaCheckJobService(Landroid/app/job/JobParameters;)V
    .locals 8

    .line 69
    const-string v0, "last_notified_key"

    const/4 v1, 0x0

    :try_start_0
    invoke-static {}, Lio/mesalabs/unica/ota/OtaManifestClient;->resolveManifestUrl()Ljava/lang/String;

    move-result-object v2

    .line 70
    invoke-static {v2}, Lio/mesalabs/unica/ota/OtaManifestClient;->fetchManifest(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v2

    .line 71
    const-string v3, "ro.unica.device"

    invoke-static {v3}, Lio/mesalabs/unica/ota/OtaCheckJobService;->safeProp(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    .line 72
    invoke-virtual {v3}, Ljava/lang/String;->isEmpty()Z

    move-result v4

    if-eqz v4, :cond_0

    const-string v3, "dm1q"

    .line 73
    :cond_0
    const-string v4, "ro.unica.version"

    invoke-static {v4}, Lio/mesalabs/unica/ota/OtaCheckJobService;->safeProp(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    .line 74
    const-string v5, "ro.unica.timestamp"

    invoke-static {v5}, Lio/mesalabs/unica/ota/OtaCheckJobService;->safeProp(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    const-wide/16 v6, 0x0

    invoke-static {v5, v6, v7}, Lio/mesalabs/unica/ota/OtaCheckJobService;->parseLongSafe(Ljava/lang/String;J)J

    move-result-wide v5

    .line 76
    invoke-static {v2, v3, v4, v5, v6}, Lio/mesalabs/unica/ota/OtaManifestClient;->selectBestUpdate(Lorg/json/JSONObject;Ljava/lang/String;Ljava/lang/String;J)Lio/mesalabs/unica/ota/OtaManifestClient$Release;

    move-result-object v2

    .line 77
    if-eqz v2, :cond_2

    .line 78
    iget-object v3, v2, Lio/mesalabs/unica/ota/OtaManifestClient$Release;->id:Ljava/lang/String;

    invoke-virtual {v3}, Ljava/lang/String;->isEmpty()Z

    move-result v3

    if-nez v3, :cond_1

    iget-object v3, v2, Lio/mesalabs/unica/ota/OtaManifestClient$Release;->id:Ljava/lang/String;

    goto :goto_0

    :cond_1
    iget-wide v3, v2, Lio/mesalabs/unica/ota/OtaManifestClient$Release;->datetime:J

    invoke-static {v3, v4}, Ljava/lang/Long;->toString(J)Ljava/lang/String;

    move-result-object v3

    .line 79
    :goto_0
    const-string v4, "unica_ota_prefs"

    invoke-virtual {p0, v4, v1}, Lio/mesalabs/unica/ota/OtaCheckJobService;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v4

    .line 80
    const-string v5, ""

    invoke-interface {v4, v0, v5}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    .line 81
    invoke-virtual {v3, v5}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v5

    if-nez v5, :cond_2

    .line 82
    invoke-direct {p0, v2}, Lio/mesalabs/unica/ota/OtaCheckJobService;->postNotification(Lio/mesalabs/unica/ota/OtaManifestClient$Release;)V

    .line 83
    invoke-interface {v4}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v2

    invoke-interface {v2, v0, v3}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->apply()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    goto :goto_1

    .line 86
    :catchall_0
    move-exception v0

    .line 89
    :cond_2
    :goto_1
    invoke-virtual {p0, p1, v1}, Lio/mesalabs/unica/ota/OtaCheckJobService;->jobFinished(Landroid/app/job/JobParameters;Z)V

    .line 90
    nop

    .line 91
    return-void
.end method

.method public onStartJob(Landroid/app/job/JobParameters;)Z
    .locals 2

    .line 64
    iget-object v0, p0, Lio/mesalabs/unica/ota/OtaCheckJobService;->executor:Ljava/util/concurrent/ExecutorService;

    if-nez v0, :cond_0

    .line 65
    invoke-static {}, Ljava/util/concurrent/Executors;->newSingleThreadExecutor()Ljava/util/concurrent/ExecutorService;

    move-result-object v0

    iput-object v0, p0, Lio/mesalabs/unica/ota/OtaCheckJobService;->executor:Ljava/util/concurrent/ExecutorService;

    .line 67
    :cond_0
    iget-object v0, p0, Lio/mesalabs/unica/ota/OtaCheckJobService;->executor:Ljava/util/concurrent/ExecutorService;

    new-instance v1, Lio/mesalabs/unica/ota/OtaCheckJobService$$ExternalSyntheticLambda0;

    invoke-direct {v1, p0, p1}, Lio/mesalabs/unica/ota/OtaCheckJobService$$ExternalSyntheticLambda0;-><init>(Lio/mesalabs/unica/ota/OtaCheckJobService;Landroid/app/job/JobParameters;)V

    invoke-interface {v0, v1}, Ljava/util/concurrent/ExecutorService;->execute(Ljava/lang/Runnable;)V

    .line 92
    const/4 p1, 0x1

    return p1
.end method

.method public onStopJob(Landroid/app/job/JobParameters;)Z
    .locals 0

    .line 97
    iget-object p1, p0, Lio/mesalabs/unica/ota/OtaCheckJobService;->executor:Ljava/util/concurrent/ExecutorService;

    if-eqz p1, :cond_0

    .line 98
    iget-object p1, p0, Lio/mesalabs/unica/ota/OtaCheckJobService;->executor:Ljava/util/concurrent/ExecutorService;

    invoke-interface {p1}, Ljava/util/concurrent/ExecutorService;->shutdownNow()Ljava/util/List;

    .line 99
    const/4 p1, 0x0

    iput-object p1, p0, Lio/mesalabs/unica/ota/OtaCheckJobService;->executor:Ljava/util/concurrent/ExecutorService;

    .line 101
    :cond_0
    const/4 p1, 0x0

    return p1
.end method
