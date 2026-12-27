.class public final Lio/mesalabs/unica/ota/OtaBootReceiver;
.super Landroid/content/BroadcastReceiver;
.source "OtaBootReceiver.java"


# direct methods
.method public constructor <init>()V
    .locals 0

    .line 10
    invoke-direct {p0}, Landroid/content/BroadcastReceiver;-><init>()V

    return-void
.end method


# virtual methods
.method public onReceive(Landroid/content/Context;Landroid/content/Intent;)V
    .locals 1

    .line 13
    if-eqz p1, :cond_3

    if-nez p2, :cond_0

    goto :goto_0

    .line 14
    :cond_0
    invoke-virtual {p2}, Landroid/content/Intent;->getAction()Ljava/lang/String;

    move-result-object p2

    .line 15
    const-string v0, "android.intent.action.BOOT_COMPLETED"

    invoke-virtual {v0, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_1

    .line 16
    const-string v0, "android.intent.action.MY_PACKAGE_REPLACED"

    invoke-virtual {v0, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p2

    if-eqz p2, :cond_2

    .line 17
    :cond_1
    invoke-static {p1}, Lio/mesalabs/unica/ota/OtaCheckJobService;->schedule(Landroid/content/Context;)V

    .line 19
    :cond_2
    return-void

    .line 13
    :cond_3
    :goto_0
    return-void
.end method
