.class final Lio/mesalabs/unica/ota/OtaManifestClient$Release;
.super Ljava/lang/Object;
.source "OtaManifestClient.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lio/mesalabs/unica/ota/OtaManifestClient;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x18
    name = "Release"
.end annotation


# instance fields
.field final changelog:Ljava/lang/String;

.field final datetime:J

.field final device:Ljava/lang/String;

.field final filename:Ljava/lang/String;

.field final id:Ljava/lang/String;

.field final incremental:Z

.field final patch:Ljava/lang/String;

.field final sha256:Ljava/lang/String;

.field final size:J

.field final sourceDatetime:J

.field final sourceVersion:Ljava/lang/String;

.field final url:Ljava/lang/String;

.field final urls:Ljava/util/List;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/List<",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation
.end field

.field final version:Ljava/lang/String;


# direct methods
.method constructor <init>(Ljava/lang/String;JLjava/lang/String;Ljava/lang/String;Ljava/lang/String;ZLjava/lang/String;JLjava/lang/String;Ljava/lang/String;JLjava/util/List;Ljava/lang/String;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/lang/String;",
            "J",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            "Z",
            "Ljava/lang/String;",
            "J",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            "J",
            "Ljava/util/List<",
            "Ljava/lang/String;",
            ">;",
            "Ljava/lang/String;",
            ")V"
        }
    .end annotation

    .line 52
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 53
    iput-object p1, p0, Lio/mesalabs/unica/ota/OtaManifestClient$Release;->version:Ljava/lang/String;

    .line 54
    iput-wide p2, p0, Lio/mesalabs/unica/ota/OtaManifestClient$Release;->datetime:J

    .line 55
    iput-object p4, p0, Lio/mesalabs/unica/ota/OtaManifestClient$Release;->device:Ljava/lang/String;

    .line 56
    iput-object p5, p0, Lio/mesalabs/unica/ota/OtaManifestClient$Release;->filename:Ljava/lang/String;

    .line 57
    iput-object p6, p0, Lio/mesalabs/unica/ota/OtaManifestClient$Release;->id:Ljava/lang/String;

    .line 58
    iput-boolean p7, p0, Lio/mesalabs/unica/ota/OtaManifestClient$Release;->incremental:Z

    .line 59
    iput-object p8, p0, Lio/mesalabs/unica/ota/OtaManifestClient$Release;->sourceVersion:Ljava/lang/String;

    .line 60
    iput-wide p9, p0, Lio/mesalabs/unica/ota/OtaManifestClient$Release;->sourceDatetime:J

    .line 61
    iput-object p11, p0, Lio/mesalabs/unica/ota/OtaManifestClient$Release;->patch:Ljava/lang/String;

    .line 62
    iput-object p12, p0, Lio/mesalabs/unica/ota/OtaManifestClient$Release;->sha256:Ljava/lang/String;

    .line 63
    iput-wide p13, p0, Lio/mesalabs/unica/ota/OtaManifestClient$Release;->size:J

    .line 64
    new-instance p1, Ljava/util/ArrayList;

    invoke-direct {p1, p15}, Ljava/util/ArrayList;-><init>(Ljava/util/Collection;)V

    invoke-static {p1}, Ljava/util/Collections;->unmodifiableList(Ljava/util/List;)Ljava/util/List;

    move-result-object p1

    iput-object p1, p0, Lio/mesalabs/unica/ota/OtaManifestClient$Release;->urls:Ljava/util/List;

    .line 65
    iget-object p1, p0, Lio/mesalabs/unica/ota/OtaManifestClient$Release;->urls:Ljava/util/List;

    invoke-interface {p1}, Ljava/util/List;->isEmpty()Z

    move-result p1

    if-eqz p1, :cond_0

    const-string p1, ""

    goto :goto_0

    :cond_0
    iget-object p1, p0, Lio/mesalabs/unica/ota/OtaManifestClient$Release;->urls:Ljava/util/List;

    const/4 p2, 0x0

    invoke-interface {p1, p2}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Ljava/lang/String;

    :goto_0
    iput-object p1, p0, Lio/mesalabs/unica/ota/OtaManifestClient$Release;->url:Ljava/lang/String;

    .line 66
    move-object/from16 p1, p16

    iput-object p1, p0, Lio/mesalabs/unica/ota/OtaManifestClient$Release;->changelog:Ljava/lang/String;

    .line 67
    return-void
.end method
