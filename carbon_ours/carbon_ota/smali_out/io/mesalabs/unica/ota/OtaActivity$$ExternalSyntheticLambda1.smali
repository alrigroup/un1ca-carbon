.class public final synthetic Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda1;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Lio/mesalabs/unica/ota/OtaDownloader$ProgressListener;


# instance fields
.field public final synthetic f$0:Lio/mesalabs/unica/ota/OtaActivity;


# direct methods
.method public synthetic constructor <init>(Lio/mesalabs/unica/ota/OtaActivity;)V
    .locals 0

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda1;->f$0:Lio/mesalabs/unica/ota/OtaActivity;

    return-void
.end method


# virtual methods
.method public final onProgress(JJI)V
    .locals 1

    .line 0
    iget-object v0, p0, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda1;->f$0:Lio/mesalabs/unica/ota/OtaActivity;

    move-object p0, v0

    invoke-virtual/range {p0 .. p5}, Lio/mesalabs/unica/ota/OtaActivity;->lambda$startDownload$1$io-mesalabs-unica-ota-OtaActivity(JJI)V

    return-void
.end method
