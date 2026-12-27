.class final Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;
.super Landroid/view/View;
.source "OtaActivity.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lio/mesalabs/unica/ota/OtaActivity;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x12
    name = "StatusIconView"
.end annotation


# static fields
.field static final ICON_ALERT:I = 0x2

.field static final ICON_CHECK:I = 0x0

.field static final ICON_SHIELD:I = 0x1


# instance fields
.field private final bgPaint:Landroid/graphics/Paint;

.field private final path:Landroid/graphics/Path;

.field private final ringPaint:Landroid/graphics/Paint;

.field private final strokePaint:Landroid/graphics/Paint;

.field final synthetic this$0:Lio/mesalabs/unica/ota/OtaActivity;

.field private final type:I


# direct methods
.method constructor <init>(Lio/mesalabs/unica/ota/OtaActivity;Landroid/content/Context;III)V
    .locals 1
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x1010,
            0x0,
            0x0,
            0x0,
            0x0
        }
        names = {
            null,
            null,
            null,
            null,
            null
        }
    .end annotation

    .line 1071
    iput-object p1, p0, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->this$0:Lio/mesalabs/unica/ota/OtaActivity;

    .line 1072
    invoke-direct {p0, p2}, Landroid/view/View;-><init>(Landroid/content/Context;)V

    .line 1066
    new-instance p1, Landroid/graphics/Paint;

    const/4 p2, 0x1

    invoke-direct {p1, p2}, Landroid/graphics/Paint;-><init>(I)V

    iput-object p1, p0, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->bgPaint:Landroid/graphics/Paint;

    .line 1067
    new-instance p1, Landroid/graphics/Paint;

    invoke-direct {p1, p2}, Landroid/graphics/Paint;-><init>(I)V

    iput-object p1, p0, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->ringPaint:Landroid/graphics/Paint;

    .line 1068
    new-instance p1, Landroid/graphics/Paint;

    invoke-direct {p1, p2}, Landroid/graphics/Paint;-><init>(I)V

    iput-object p1, p0, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->strokePaint:Landroid/graphics/Paint;

    .line 1069
    new-instance p1, Landroid/graphics/Path;

    invoke-direct {p1}, Landroid/graphics/Path;-><init>()V

    iput-object p1, p0, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->path:Landroid/graphics/Path;

    .line 1073
    iput p3, p0, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->type:I

    .line 1074
    iget-object p1, p0, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->bgPaint:Landroid/graphics/Paint;

    sget-object p2, Landroid/graphics/Paint$Style;->FILL:Landroid/graphics/Paint$Style;

    invoke-virtual {p1, p2}, Landroid/graphics/Paint;->setStyle(Landroid/graphics/Paint$Style;)V

    .line 1075
    iget-object p1, p0, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->bgPaint:Landroid/graphics/Paint;

    invoke-virtual {p1, p5}, Landroid/graphics/Paint;->setColor(I)V

    .line 1077
    iget-object p1, p0, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->ringPaint:Landroid/graphics/Paint;

    sget-object p2, Landroid/graphics/Paint$Style;->STROKE:Landroid/graphics/Paint$Style;

    invoke-virtual {p1, p2}, Landroid/graphics/Paint;->setStyle(Landroid/graphics/Paint$Style;)V

    .line 1078
    iget-object p1, p0, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->ringPaint:Landroid/graphics/Paint;

    const/high16 p2, 0x3f800000    # 1.0f

    invoke-direct {p0, p2}, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->dp(F)I

    move-result p2

    int-to-float p2, p2

    invoke-virtual {p1, p2}, Landroid/graphics/Paint;->setStrokeWidth(F)V

    .line 1079
    iget-object p1, p0, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->ringPaint:Landroid/graphics/Paint;

    invoke-static {p4}, Landroid/graphics/Color;->red(I)I

    move-result p2

    invoke-static {p4}, Landroid/graphics/Color;->green(I)I

    move-result p3

    invoke-static {p4}, Landroid/graphics/Color;->blue(I)I

    move-result p5

    const/16 v0, 0x34

    invoke-static {v0, p2, p3, p5}, Landroid/graphics/Color;->argb(IIII)I

    move-result p2

    invoke-virtual {p1, p2}, Landroid/graphics/Paint;->setColor(I)V

    .line 1081
    iget-object p1, p0, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->strokePaint:Landroid/graphics/Paint;

    sget-object p2, Landroid/graphics/Paint$Style;->STROKE:Landroid/graphics/Paint$Style;

    invoke-virtual {p1, p2}, Landroid/graphics/Paint;->setStyle(Landroid/graphics/Paint$Style;)V

    .line 1082
    iget-object p1, p0, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->strokePaint:Landroid/graphics/Paint;

    const p2, 0x4019999a    # 2.4f

    invoke-direct {p0, p2}, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->dp(F)I

    move-result p2

    int-to-float p2, p2

    invoke-virtual {p1, p2}, Landroid/graphics/Paint;->setStrokeWidth(F)V

    .line 1083
    iget-object p1, p0, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->strokePaint:Landroid/graphics/Paint;

    sget-object p2, Landroid/graphics/Paint$Cap;->ROUND:Landroid/graphics/Paint$Cap;

    invoke-virtual {p1, p2}, Landroid/graphics/Paint;->setStrokeCap(Landroid/graphics/Paint$Cap;)V

    .line 1084
    iget-object p1, p0, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->strokePaint:Landroid/graphics/Paint;

    sget-object p2, Landroid/graphics/Paint$Join;->ROUND:Landroid/graphics/Paint$Join;

    invoke-virtual {p1, p2}, Landroid/graphics/Paint;->setStrokeJoin(Landroid/graphics/Paint$Join;)V

    .line 1085
    iget-object p1, p0, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->strokePaint:Landroid/graphics/Paint;

    invoke-virtual {p1, p4}, Landroid/graphics/Paint;->setColor(I)V

    .line 1086
    return-void
.end method

.method private dp(F)I
    .locals 2

    .line 1089
    nop

    .line 1090
    invoke-virtual {p0}, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->getResources()Landroid/content/res/Resources;

    move-result-object v0

    invoke-virtual {v0}, Landroid/content/res/Resources;->getDisplayMetrics()Landroid/util/DisplayMetrics;

    move-result-object v0

    .line 1089
    const/4 v1, 0x1

    invoke-static {v1, p1, v0}, Landroid/util/TypedValue;->applyDimension(IFLandroid/util/DisplayMetrics;)F

    move-result p1

    invoke-static {p1}, Ljava/lang/Math;->round(F)I

    move-result p1

    return p1
.end method


# virtual methods
.method protected onDraw(Landroid/graphics/Canvas;)V
    .locals 12

    .line 1095
    invoke-super {p0, p1}, Landroid/view/View;->onDraw(Landroid/graphics/Canvas;)V

    .line 1096
    invoke-virtual {p0}, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->getWidth()I

    move-result v0

    int-to-float v0, v0

    const/high16 v1, 0x40000000    # 2.0f

    div-float v3, v0, v1

    .line 1097
    invoke-virtual {p0}, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->getHeight()I

    move-result v0

    int-to-float v0, v0

    div-float/2addr v0, v1

    .line 1098
    invoke-static {v3, v0}, Ljava/lang/Math;->min(FF)F

    move-result v1

    const/high16 v2, 0x3f800000    # 1.0f

    invoke-direct {p0, v2}, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->dp(F)I

    move-result v2

    int-to-float v2, v2

    sub-float/2addr v1, v2

    .line 1099
    iget-object v2, p0, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->bgPaint:Landroid/graphics/Paint;

    invoke-virtual {p1, v3, v0, v1, v2}, Landroid/graphics/Canvas;->drawCircle(FFFLandroid/graphics/Paint;)V

    .line 1100
    iget-object v2, p0, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->ringPaint:Landroid/graphics/Paint;

    invoke-virtual {p1, v3, v0, v1, v2}, Landroid/graphics/Canvas;->drawCircle(FFFLandroid/graphics/Paint;)V

    .line 1102
    const v2, 0x3ed70a3d    # 0.42f

    mul-float/2addr v1, v2

    .line 1103
    iget-object v4, p0, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->path:Landroid/graphics/Path;

    invoke-virtual {v4}, Landroid/graphics/Path;->reset()V

    .line 1104
    iget v4, p0, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->type:I

    const v5, 0x3f19999a    # 0.6f

    const/high16 v6, 0x3e800000    # 0.25f

    const v7, 0x3d4ccccd    # 0.05f

    const v8, 0x3f666666    # 0.9f

    if-nez v4, :cond_0

    .line 1105
    iget-object v2, p0, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->path:Landroid/graphics/Path;

    mul-float/2addr v8, v1

    sub-float v4, v3, v8

    mul-float/2addr v7, v1

    add-float/2addr v7, v0

    invoke-virtual {v2, v4, v7}, Landroid/graphics/Path;->moveTo(FF)V

    .line 1106
    iget-object v2, p0, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->path:Landroid/graphics/Path;

    mul-float/2addr v6, v1

    sub-float v4, v3, v6

    const v6, 0x3f333333    # 0.7f

    mul-float/2addr v6, v1

    add-float/2addr v6, v0

    invoke-virtual {v2, v4, v6}, Landroid/graphics/Path;->lineTo(FF)V

    .line 1107
    iget-object v2, p0, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->path:Landroid/graphics/Path;

    const v4, 0x3f733333    # 0.95f

    mul-float/2addr v4, v1

    add-float/2addr v3, v4

    mul-float/2addr v1, v5

    sub-float/2addr v0, v1

    invoke-virtual {v2, v3, v0}, Landroid/graphics/Path;->lineTo(FF)V

    .line 1108
    iget-object v0, p0, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->path:Landroid/graphics/Path;

    iget-object v1, p0, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->strokePaint:Landroid/graphics/Paint;

    invoke-virtual {p1, v0, v1}, Landroid/graphics/Canvas;->drawPath(Landroid/graphics/Path;Landroid/graphics/Paint;)V

    goto/16 :goto_0

    .line 1109
    :cond_0
    iget v4, p0, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->type:I

    const/4 v9, 0x1

    if-ne v4, v9, :cond_1

    .line 1110
    iget-object v4, p0, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->path:Landroid/graphics/Path;

    const v5, 0x3f866666    # 1.05f

    mul-float/2addr v5, v1

    sub-float v5, v0, v5

    invoke-virtual {v4, v3, v5}, Landroid/graphics/Path;->moveTo(FF)V

    .line 1111
    iget-object v4, p0, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->path:Landroid/graphics/Path;

    mul-float/2addr v8, v1

    add-float v5, v3, v8

    const v6, 0x3f266666    # 0.65f

    mul-float/2addr v6, v1

    sub-float v6, v0, v6

    invoke-virtual {v4, v5, v6}, Landroid/graphics/Path;->lineTo(FF)V

    .line 1112
    iget-object v4, p0, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->path:Landroid/graphics/Path;

    mul-float/2addr v7, v1

    add-float/2addr v7, v0

    invoke-virtual {v4, v5, v7}, Landroid/graphics/Path;->lineTo(FF)V

    .line 1113
    iget-object v4, p0, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->path:Landroid/graphics/Path;

    const v5, 0x3f59999a    # 0.85f

    mul-float/2addr v5, v1

    add-float v9, v3, v5

    const v10, 0x3f47ae14    # 0.78f

    mul-float/2addr v10, v1

    add-float/2addr v10, v0

    const v11, 0x3f8ccccd    # 1.1f

    mul-float/2addr v11, v1

    add-float/2addr v11, v0

    invoke-virtual {v4, v9, v10, v3, v11}, Landroid/graphics/Path;->quadTo(FFFF)V

    .line 1114
    iget-object v4, p0, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->path:Landroid/graphics/Path;

    sub-float v5, v3, v5

    sub-float v8, v3, v8

    invoke-virtual {v4, v5, v10, v8, v7}, Landroid/graphics/Path;->quadTo(FFFF)V

    .line 1115
    iget-object v4, p0, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->path:Landroid/graphics/Path;

    invoke-virtual {v4, v8, v6}, Landroid/graphics/Path;->lineTo(FF)V

    .line 1116
    iget-object v4, p0, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->path:Landroid/graphics/Path;

    invoke-virtual {v4}, Landroid/graphics/Path;->close()V

    .line 1117
    iget-object v4, p0, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->path:Landroid/graphics/Path;

    iget-object v5, p0, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->strokePaint:Landroid/graphics/Paint;

    invoke-virtual {p1, v4, v5}, Landroid/graphics/Canvas;->drawPath(Landroid/graphics/Path;Landroid/graphics/Paint;)V

    .line 1118
    iget-object v4, p0, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->path:Landroid/graphics/Path;

    invoke-virtual {v4}, Landroid/graphics/Path;->reset()V

    .line 1119
    iget-object v4, p0, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->path:Landroid/graphics/Path;

    mul-float/2addr v2, v1

    sub-float v2, v3, v2

    invoke-virtual {v4, v2, v7}, Landroid/graphics/Path;->moveTo(FF)V

    .line 1120
    iget-object v2, p0, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->path:Landroid/graphics/Path;

    const v4, 0x3dcccccd    # 0.1f

    mul-float/2addr v4, v1

    sub-float v4, v3, v4

    const v5, 0x3eb851ec    # 0.36f

    mul-float/2addr v5, v1

    add-float/2addr v5, v0

    invoke-virtual {v2, v4, v5}, Landroid/graphics/Path;->lineTo(FF)V

    .line 1121
    iget-object v2, p0, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->path:Landroid/graphics/Path;

    const v4, 0x3ee66666    # 0.45f

    mul-float/2addr v4, v1

    add-float/2addr v3, v4

    const v4, 0x3e8f5c29    # 0.28f

    mul-float/2addr v1, v4

    sub-float/2addr v0, v1

    invoke-virtual {v2, v3, v0}, Landroid/graphics/Path;->lineTo(FF)V

    .line 1122
    iget-object v0, p0, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->path:Landroid/graphics/Path;

    iget-object v1, p0, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->strokePaint:Landroid/graphics/Paint;

    invoke-virtual {p1, v0, v1}, Landroid/graphics/Canvas;->drawPath(Landroid/graphics/Path;Landroid/graphics/Paint;)V

    goto :goto_0

    .line 1124
    :cond_1
    mul-float/2addr v5, v1

    sub-float v4, v0, v5

    mul-float/2addr v6, v1

    add-float/2addr v6, v0

    iget-object v7, p0, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->strokePaint:Landroid/graphics/Paint;

    move v5, v3

    move-object v2, p1

    invoke-virtual/range {v2 .. v7}, Landroid/graphics/Canvas;->drawLine(FFFFLandroid/graphics/Paint;)V

    .line 1125
    const p1, 0x3f3851ec    # 0.72f

    mul-float/2addr v1, p1

    add-float/2addr v0, v1

    iget-object p1, p0, Lio/mesalabs/unica/ota/OtaActivity$StatusIconView;->strokePaint:Landroid/graphics/Paint;

    invoke-virtual {v2, v3, v0, p1}, Landroid/graphics/Canvas;->drawPoint(FFLandroid/graphics/Paint;)V

    .line 1127
    :goto_0
    return-void
.end method
