.class public final synthetic Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda25;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Landroid/view/View$OnClickListener;


# instance fields
.field public final synthetic f$0:Lio/mesalabs/unica/ota/OtaActivity;

.field public final synthetic f$1:Lio/mesalabs/unica/ota/OtaManifestClient$Release;


# direct methods
.method public synthetic constructor <init>(Lio/mesalabs/unica/ota/OtaActivity;Lio/mesalabs/unica/ota/OtaManifestClient$Release;)V
    .locals 0

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda25;->f$0:Lio/mesalabs/unica/ota/OtaActivity;

    iput-object p2, p0, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda25;->f$1:Lio/mesalabs/unica/ota/OtaManifestClient$Release;

    return-void
.end method


# virtual methods
.method public final onClick(Landroid/view/View;)V
    .locals 2

    .line 0
    iget-object v0, p0, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda25;->f$0:Lio/mesalabs/unica/ota/OtaActivity;

    iget-object v1, p0, Lio/mesalabs/unica/ota/OtaActivity$$ExternalSyntheticLambda25;->f$1:Lio/mesalabs/unica/ota/OtaManifestClient$Release;

    invoke-virtual {v0, v1, p1}, Lio/mesalabs/unica/ota/OtaActivity;->lambda$renderAvailableState$0$io-mesalabs-unica-ota-OtaActivity(Lio/mesalabs/unica/ota/OtaManifestClient$Release;Landroid/view/View;)V

    return-void
.end method
