.class public final synthetic Lio/mesalabs/unica/ota/OtaCheckJobService$$ExternalSyntheticLambda0;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/lang/Runnable;


# instance fields
.field public final synthetic f$0:Lio/mesalabs/unica/ota/OtaCheckJobService;

.field public final synthetic f$1:Landroid/app/job/JobParameters;


# direct methods
.method public synthetic constructor <init>(Lio/mesalabs/unica/ota/OtaCheckJobService;Landroid/app/job/JobParameters;)V
    .locals 0

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lio/mesalabs/unica/ota/OtaCheckJobService$$ExternalSyntheticLambda0;->f$0:Lio/mesalabs/unica/ota/OtaCheckJobService;

    iput-object p2, p0, Lio/mesalabs/unica/ota/OtaCheckJobService$$ExternalSyntheticLambda0;->f$1:Landroid/app/job/JobParameters;

    return-void
.end method


# virtual methods
.method public final run()V
    .locals 2

    .line 0
    iget-object v0, p0, Lio/mesalabs/unica/ota/OtaCheckJobService$$ExternalSyntheticLambda0;->f$0:Lio/mesalabs/unica/ota/OtaCheckJobService;

    iget-object v1, p0, Lio/mesalabs/unica/ota/OtaCheckJobService$$ExternalSyntheticLambda0;->f$1:Landroid/app/job/JobParameters;

    invoke-virtual {v0, v1}, Lio/mesalabs/unica/ota/OtaCheckJobService;->lambda$onStartJob$0$io-mesalabs-unica-ota-OtaCheckJobService(Landroid/app/job/JobParameters;)V

    return-void
.end method
