.class public final synthetic Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda4;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/lang/Runnable;


# instance fields
.field public final synthetic f$0:Lio/mesalabs/unica/ota/OtaActivity;

.field public final synthetic f$1:Lio/mesalabs/unica/ota/OtaManifestClient$Release;

.field public final synthetic f$2:Ljava/lang/String;


# direct methods
.method public synthetic constructor <init>(Lio/mesalabs/unica/ota/OtaActivity;Lio/mesalabs/unica/ota/OtaManifestClient$Release;Ljava/lang/String;)V
    .locals 0

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda4;->f$0:Lio/mesalabs/unica/ota/OtaActivity;

    iput-object p2, p0, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda4;->f$1:Lio/mesalabs/unica/ota/OtaManifestClient$Release;

    iput-object p3, p0, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda4;->f$2:Ljava/lang/String;

    return-void
.end method


# virtual methods
.method public final run()V
    .locals 3

    .line 0
    iget-object v0, p0, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda4;->f$0:Lio/mesalabs/unica/ota/OtaActivity;

    iget-object v1, p0, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda4;->f$1:Lio/mesalabs/unica/ota/OtaManifestClient$Release;

    iget-object v2, p0, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda4;->f$2:Ljava/lang/String;

    invoke-virtual {v0, v1, v2}, Lio/mesalabs/unica/ota/OtaActivity;->lambda$startDownload$5$io-mesalabs-unica-ota-OtaActivity(Lio/mesalabs/unica/ota/OtaManifestClient$Release;Ljava/lang/String;)V

    return-void
.end method
