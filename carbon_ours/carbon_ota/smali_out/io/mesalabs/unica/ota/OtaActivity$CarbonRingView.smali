.class final Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;
.super Landroid/view/View;
.source "OtaActivity.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lio/mesalabs/unica/ota/OtaActivity;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x12
    name = "CarbonRingView"
.end annotation


# static fields
.field private static final MODE_PROGRESS:I = 0x1

.field private static final MODE_SCAN:I = 0x0

.field private static final MODE_VERIFY:I = 0x2


# instance fields
.field private anim:Landroid/animation/ValueAnimator;

.field private final arcBounds:Landroid/graphics/RectF;

.field private final arcPaint:Landroid/graphics/Paint;

.field private final dotPaint:Landroid/graphics/Paint;

.field private mode:I

.field private final orbitPaint:Landroid/graphics/Paint;

.field private progressPercent:I

.field private final textPaint:Landroid/graphics/Paint;

.field final synthetic this$0:Lio/mesalabs/unica/ota/OtaActivity;

.field private timeSec:F

.field private final trackPaint:Landroid/graphics/Paint;


# direct methods
.method constructor <init>(Lio/mesalabs/unica/ota/OtaActivity;Landroid/content/Context;)V
    .locals 3
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x1010,
            0x0
        }
        names = {
            null,
            null
        }
    .end annotation

    .line 1150
    iput-object p1, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->this$0:Lio/mesalabs/unica/ota/OtaActivity;

    .line 1151
    invoke-direct {p0, p2}, Landroid/view/View;-><init>(Landroid/content/Context;)V

    .line 1138
    new-instance p2, Landroid/graphics/Paint;

    const/4 v0, 0x1

    invoke-direct {p2, v0}, Landroid/graphics/Paint;-><init>(I)V

    iput-object p2, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->orbitPaint:Landroid/graphics/Paint;

    .line 1139
    new-instance p2, Landroid/graphics/Paint;

    invoke-direct {p2, v0}, Landroid/graphics/Paint;-><init>(I)V

    iput-object p2, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->trackPaint:Landroid/graphics/Paint;

    .line 1140
    new-instance p2, Landroid/graphics/Paint;

    invoke-direct {p2, v0}, Landroid/graphics/Paint;-><init>(I)V

    iput-object p2, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->arcPaint:Landroid/graphics/Paint;

    .line 1141
    new-instance p2, Landroid/graphics/Paint;

    invoke-direct {p2, v0}, Landroid/graphics/Paint;-><init>(I)V

    iput-object p2, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->dotPaint:Landroid/graphics/Paint;

    .line 1142
    new-instance p2, Landroid/graphics/Paint;

    invoke-direct {p2, v0}, Landroid/graphics/Paint;-><init>(I)V

    iput-object p2, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->textPaint:Landroid/graphics/Paint;

    .line 1143
    new-instance p2, Landroid/graphics/RectF;

    invoke-direct {p2}, Landroid/graphics/RectF;-><init>()V

    iput-object p2, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->arcBounds:Landroid/graphics/RectF;

    .line 1145
    const/4 p2, 0x0

    iput p2, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->mode:I

    .line 1152
    iget-object p2, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->orbitPaint:Landroid/graphics/Paint;

    sget-object v1, Landroid/graphics/Paint$Style;->STROKE:Landroid/graphics/Paint$Style;

    invoke-virtual {p2, v1}, Landroid/graphics/Paint;->setStyle(Landroid/graphics/Paint$Style;)V

    .line 1153
    iget-object p2, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->orbitPaint:Landroid/graphics/Paint;

    invoke-static {p1, v0}, Lio/mesalabs/unica/ota/OtaActivity;->-$$Nest$mdp(Lio/mesalabs/unica/ota/OtaActivity;I)I

    move-result v1

    invoke-static {v0, v1}, Ljava/lang/Math;->max(II)I

    move-result v0

    int-to-float v0, v0

    invoke-virtual {p2, v0}, Landroid/graphics/Paint;->setStrokeWidth(F)V

    .line 1154
    iget-object p2, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->orbitPaint:Landroid/graphics/Paint;

    invoke-static {p1}, Lio/mesalabs/unica/ota/OtaActivity;->-$$Nest$fgetorbitColor(Lio/mesalabs/unica/ota/OtaActivity;)I

    move-result v0

    invoke-virtual {p2, v0}, Landroid/graphics/Paint;->setColor(I)V

    .line 1156
    iget-object p2, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->trackPaint:Landroid/graphics/Paint;

    sget-object v0, Landroid/graphics/Paint$Style;->STROKE:Landroid/graphics/Paint$Style;

    invoke-virtual {p2, v0}, Landroid/graphics/Paint;->setStyle(Landroid/graphics/Paint$Style;)V

    .line 1157
    iget-object p2, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->trackPaint:Landroid/graphics/Paint;

    const/4 v0, 0x4

    invoke-static {p1, v0}, Lio/mesalabs/unica/ota/OtaActivity;->-$$Nest$mdp(Lio/mesalabs/unica/ota/OtaActivity;I)I

    move-result v1

    int-to-float v1, v1

    invoke-virtual {p2, v1}, Landroid/graphics/Paint;->setStrokeWidth(F)V

    .line 1158
    iget-object p2, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->trackPaint:Landroid/graphics/Paint;

    invoke-static {p1}, Lio/mesalabs/unica/ota/OtaActivity;->-$$Nest$fgettrackColor(Lio/mesalabs/unica/ota/OtaActivity;)I

    move-result v1

    invoke-virtual {p2, v1}, Landroid/graphics/Paint;->setColor(I)V

    .line 1160
    iget-object p2, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->arcPaint:Landroid/graphics/Paint;

    sget-object v1, Landroid/graphics/Paint$Style;->STROKE:Landroid/graphics/Paint$Style;

    invoke-virtual {p2, v1}, Landroid/graphics/Paint;->setStyle(Landroid/graphics/Paint$Style;)V

    .line 1161
    iget-object p2, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->arcPaint:Landroid/graphics/Paint;

    invoke-static {p1, v0}, Lio/mesalabs/unica/ota/OtaActivity;->-$$Nest$mdp(Lio/mesalabs/unica/ota/OtaActivity;I)I

    move-result v0

    int-to-float v0, v0

    invoke-virtual {p2, v0}, Landroid/graphics/Paint;->setStrokeWidth(F)V

    .line 1162
    iget-object p2, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->arcPaint:Landroid/graphics/Paint;

    sget-object v0, Landroid/graphics/Paint$Cap;->ROUND:Landroid/graphics/Paint$Cap;

    invoke-virtual {p2, v0}, Landroid/graphics/Paint;->setStrokeCap(Landroid/graphics/Paint$Cap;)V

    .line 1163
    iget-object p2, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->arcPaint:Landroid/graphics/Paint;

    invoke-static {p1}, Lio/mesalabs/unica/ota/OtaActivity;->-$$Nest$fgettextMain(Lio/mesalabs/unica/ota/OtaActivity;)I

    move-result v0

    invoke-virtual {p2, v0}, Landroid/graphics/Paint;->setColor(I)V

    .line 1165
    iget-object p2, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->dotPaint:Landroid/graphics/Paint;

    sget-object v0, Landroid/graphics/Paint$Style;->FILL:Landroid/graphics/Paint$Style;

    invoke-virtual {p2, v0}, Landroid/graphics/Paint;->setStyle(Landroid/graphics/Paint$Style;)V

    .line 1166
    iget-object p2, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->dotPaint:Landroid/graphics/Paint;

    invoke-static {p1}, Lio/mesalabs/unica/ota/OtaActivity;->-$$Nest$fgettextMain(Lio/mesalabs/unica/ota/OtaActivity;)I

    move-result v0

    invoke-virtual {p2, v0}, Landroid/graphics/Paint;->setColor(I)V

    .line 1168
    iget-object p2, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->textPaint:Landroid/graphics/Paint;

    sget-object v0, Landroid/graphics/Typeface;->DEFAULT_BOLD:Landroid/graphics/Typeface;

    invoke-virtual {p2, v0}, Landroid/graphics/Paint;->setTypeface(Landroid/graphics/Typeface;)Landroid/graphics/Typeface;

    .line 1169
    iget-object p2, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->textPaint:Landroid/graphics/Paint;

    .line 1170
    invoke-virtual {p0}, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->getResources()Landroid/content/res/Resources;

    move-result-object v0

    invoke-virtual {v0}, Landroid/content/res/Resources;->getDisplayMetrics()Landroid/util/DisplayMetrics;

    move-result-object v0

    .line 1169
    const/4 v1, 0x2

    const/high16 v2, 0x41d00000    # 26.0f

    invoke-static {v1, v2, v0}, Landroid/util/TypedValue;->applyDimension(IFLandroid/util/DisplayMetrics;)F

    move-result v0

    invoke-virtual {p2, v0}, Landroid/graphics/Paint;->setTextSize(F)V

    .line 1171
    iget-object p2, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->textPaint:Landroid/graphics/Paint;

    sget-object v0, Landroid/graphics/Paint$Align;->CENTER:Landroid/graphics/Paint$Align;

    invoke-virtual {p2, v0}, Landroid/graphics/Paint;->setTextAlign(Landroid/graphics/Paint$Align;)V

    .line 1172
    iget-object p2, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->textPaint:Landroid/graphics/Paint;

    invoke-static {p1}, Lio/mesalabs/unica/ota/OtaActivity;->-$$Nest$fgettextMain(Lio/mesalabs/unica/ota/OtaActivity;)I

    move-result p1

    invoke-virtual {p2, p1}, Landroid/graphics/Paint;->setColor(I)V

    .line 1173
    return-void
.end method

.method private ensureAnimator()V
    .locals 3

    .line 1200
    iget-object v0, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->anim:Landroid/animation/ValueAnimator;

    if-eqz v0, :cond_0

    iget-object v0, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->anim:Landroid/animation/ValueAnimator;

    invoke-virtual {v0}, Landroid/animation/ValueAnimator;->isRunning()Z

    move-result v0

    if-eqz v0, :cond_0

    return-void

    .line 1201
    :cond_0
    const/4 v0, 0x2

    new-array v0, v0, [F

    fill-array-data v0, :array_0

    invoke-static {v0}, Landroid/animation/ValueAnimator;->ofFloat([F)Landroid/animation/ValueAnimator;

    move-result-object v0

    iput-object v0, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->anim:Landroid/animation/ValueAnimator;

    .line 1202
    iget-object v0, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->anim:Landroid/animation/ValueAnimator;

    const-wide/16 v1, 0x6590

    invoke-virtual {v0, v1, v2}, Landroid/animation/ValueAnimator;->setDuration(J)Landroid/animation/ValueAnimator;

    .line 1203
    iget-object v0, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->anim:Landroid/animation/ValueAnimator;

    const/4 v1, -0x1

    invoke-virtual {v0, v1}, Landroid/animation/ValueAnimator;->setRepeatCount(I)V

    .line 1204
    iget-object v0, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->anim:Landroid/animation/ValueAnimator;

    new-instance v1, Landroid/view/animation/LinearInterpolator;

    invoke-direct {v1}, Landroid/view/animation/LinearInterpolator;-><init>()V

    invoke-virtual {v0, v1}, Landroid/animation/ValueAnimator;->setInterpolator(Landroid/animation/TimeInterpolator;)V

    .line 1205
    iget-object v0, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->anim:Landroid/animation/ValueAnimator;

    new-instance v1, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView$$ExternalSyntheticLambda0;

    invoke-direct {v1, p0}, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView$$ExternalSyntheticLambda0;-><init>(Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;)V

    invoke-virtual {v0, v1}, Landroid/animation/ValueAnimator;->addUpdateListener(Landroid/animation/ValueAnimator$AnimatorUpdateListener;)V

    .line 1209
    iget-object v0, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->anim:Landroid/animation/ValueAnimator;

    invoke-virtual {v0}, Landroid/animation/ValueAnimator;->start()V

    .line 1210
    return-void

    :array_0
    .array-data 4
        0x0
        0x427b53d1
    .end array-data
.end method


# virtual methods
.method synthetic lambda$ensureAnimator$0$io-mesalabs-unica-ota-OtaActivity$CarbonRingView(Landroid/animation/ValueAnimator;)V
    .locals 0

    .line 1206
    invoke-virtual {p1}, Landroid/animation/ValueAnimator;->getAnimatedValue()Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Ljava/lang/Float;

    invoke-virtual {p1}, Ljava/lang/Float;->floatValue()F

    move-result p1

    iput p1, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->timeSec:F

    .line 1207
    invoke-virtual {p0}, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->invalidate()V

    .line 1208
    return-void
.end method

.method protected onDetachedFromWindow()V
    .locals 0

    .line 1221
    invoke-virtual {p0}, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->stop()V

    .line 1222
    invoke-super {p0}, Landroid/view/View;->onDetachedFromWindow()V

    .line 1223
    return-void
.end method

.method protected onDraw(Landroid/graphics/Canvas;)V
    .locals 14

    .line 1227
    invoke-super/range {p0 .. p1}, Landroid/view/View;->onDraw(Landroid/graphics/Canvas;)V

    .line 1228
    invoke-virtual {p0}, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->getWidth()I

    move-result v2

    int-to-float v2, v2

    const/high16 v7, 0x40000000    # 2.0f

    div-float v8, v2, v7

    .line 1229
    invoke-virtual {p0}, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->getHeight()I

    move-result v2

    int-to-float v2, v2

    div-float v9, v2, v7

    .line 1230
    invoke-static {v8, v9}, Ljava/lang/Math;->min(FF)F

    move-result v2

    iget-object v3, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->this$0:Lio/mesalabs/unica/ota/OtaActivity;

    const/4 v4, 0x6

    invoke-static {v3, v4}, Lio/mesalabs/unica/ota/OtaActivity;->-$$Nest$mdp(Lio/mesalabs/unica/ota/OtaActivity;I)I

    move-result v3

    int-to-float v3, v3

    sub-float/2addr v2, v3

    .line 1231
    const v3, 0x3f47ae14    # 0.78f

    mul-float v10, v2, v3

    .line 1234
    iget-object v3, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->orbitPaint:Landroid/graphics/Paint;

    invoke-virtual {p1, v8, v9, v10, v3}, Landroid/graphics/Canvas;->drawCircle(FFFLandroid/graphics/Paint;)V

    .line 1236
    iget v3, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->mode:I

    const/4 v4, 0x1

    const/high16 v5, 0x43b40000    # 360.0f

    if-ne v3, v4, :cond_0

    .line 1237
    iget-object v3, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->trackPaint:Landroid/graphics/Paint;

    iget-object v4, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->this$0:Lio/mesalabs/unica/ota/OtaActivity;

    const/4 v6, 0x5

    invoke-static {v4, v6}, Lio/mesalabs/unica/ota/OtaActivity;->-$$Nest$mdp(Lio/mesalabs/unica/ota/OtaActivity;I)I

    move-result v4

    int-to-float v4, v4

    invoke-virtual {v3, v4}, Landroid/graphics/Paint;->setStrokeWidth(F)V

    .line 1238
    iget-object v3, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->arcPaint:Landroid/graphics/Paint;

    iget-object v4, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->this$0:Lio/mesalabs/unica/ota/OtaActivity;

    invoke-static {v4, v6}, Lio/mesalabs/unica/ota/OtaActivity;->-$$Nest$mdp(Lio/mesalabs/unica/ota/OtaActivity;I)I

    move-result v4

    int-to-float v4, v4

    invoke-virtual {v3, v4}, Landroid/graphics/Paint;->setStrokeWidth(F)V

    .line 1239
    iget-object v3, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->trackPaint:Landroid/graphics/Paint;

    invoke-virtual {p1, v8, v9, v2, v3}, Landroid/graphics/Canvas;->drawCircle(FFFLandroid/graphics/Paint;)V

    .line 1240
    iget-object v3, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->arcBounds:Landroid/graphics/RectF;

    sub-float v4, v8, v2

    sub-float v6, v9, v2

    add-float v10, v8, v2

    add-float/2addr v2, v9

    invoke-virtual {v3, v4, v6, v10, v2}, Landroid/graphics/RectF;->set(FFFF)V

    .line 1241
    iget v2, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->progressPercent:I

    int-to-float v2, v2

    const/high16 v3, 0x42c80000    # 100.0f

    div-float/2addr v2, v3

    mul-float v4, v2, v5

    .line 1242
    iget-object v2, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->arcBounds:Landroid/graphics/RectF;

    const/4 v5, 0x0

    iget-object v6, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->arcPaint:Landroid/graphics/Paint;

    const/high16 v3, -0x3d4c0000    # -90.0f

    move-object v1, p1

    invoke-virtual/range {v1 .. v6}, Landroid/graphics/Canvas;->drawArc(Landroid/graphics/RectF;FFZLandroid/graphics/Paint;)V

    .line 1243
    iget v2, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->progressPercent:I

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v3, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, "%"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    .line 1244
    iget-object v3, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->textPaint:Landroid/graphics/Paint;

    invoke-virtual {v3}, Landroid/graphics/Paint;->descent()F

    move-result v3

    iget-object v4, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->textPaint:Landroid/graphics/Paint;

    invoke-virtual {v4}, Landroid/graphics/Paint;->ascent()F

    move-result v4

    add-float/2addr v3, v4

    div-float/2addr v3, v7

    sub-float/2addr v9, v3

    .line 1245
    iget-object v0, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->textPaint:Landroid/graphics/Paint;

    invoke-virtual {p1, v2, v8, v9, v0}, Landroid/graphics/Canvas;->drawText(Ljava/lang/String;FFLandroid/graphics/Paint;)V

    .line 1246
    goto/16 :goto_1

    .line 1247
    :cond_0
    iget-object v3, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->trackPaint:Landroid/graphics/Paint;

    iget-object v4, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->this$0:Lio/mesalabs/unica/ota/OtaActivity;

    const/4 v6, 0x4

    invoke-static {v4, v6}, Lio/mesalabs/unica/ota/OtaActivity;->-$$Nest$mdp(Lio/mesalabs/unica/ota/OtaActivity;I)I

    move-result v4

    int-to-float v4, v4

    invoke-virtual {v3, v4}, Landroid/graphics/Paint;->setStrokeWidth(F)V

    .line 1248
    iget-object v3, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->arcPaint:Landroid/graphics/Paint;

    iget-object v4, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->this$0:Lio/mesalabs/unica/ota/OtaActivity;

    invoke-static {v4, v6}, Lio/mesalabs/unica/ota/OtaActivity;->-$$Nest$mdp(Lio/mesalabs/unica/ota/OtaActivity;I)I

    move-result v4

    int-to-float v4, v4

    invoke-virtual {v3, v4}, Landroid/graphics/Paint;->setStrokeWidth(F)V

    .line 1249
    iget-object v3, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->trackPaint:Landroid/graphics/Paint;

    invoke-virtual {p1, v8, v9, v2, v3}, Landroid/graphics/Canvas;->drawCircle(FFFLandroid/graphics/Paint;)V

    .line 1250
    iget-object v3, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->arcBounds:Landroid/graphics/RectF;

    sub-float v4, v8, v2

    sub-float v6, v9, v2

    add-float v7, v8, v2

    add-float/2addr v2, v9

    invoke-virtual {v3, v4, v6, v7, v2}, Landroid/graphics/RectF;->set(FFFF)V

    .line 1252
    iget v2, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->mode:I

    const/4 v7, 0x2

    if-ne v2, v7, :cond_1

    const/high16 v2, 0x3fc00000    # 1.5f

    goto :goto_0

    :cond_1
    const/high16 v2, 0x3f800000    # 1.0f

    :goto_0
    move v11, v2

    .line 1253
    iget v2, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->timeSec:F

    const v3, 0x40133333    # 2.3f

    mul-float/2addr v2, v3

    mul-float/2addr v2, v11

    float-to-double v2, v2

    invoke-static {v2, v3}, Ljava/lang/Math;->toDegrees(D)D

    move-result-wide v2

    double-to-float v2, v2

    rem-float v3, v2, v5

    .line 1254
    iget v2, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->timeSec:F

    const v4, 0x3ff33333    # 1.9f

    mul-float/2addr v2, v4

    mul-float/2addr v2, v11

    float-to-double v4, v2

    invoke-static {v4, v5}, Ljava/lang/Math;->sin(D)D

    move-result-wide v4

    const-wide/high16 v12, 0x3fe0000000000000L    # 0.5

    mul-double/2addr v4, v12

    add-double/2addr v4, v12

    const-wide v12, 0x3ff6666660000000L    # 1.399999976158142

    mul-double/2addr v4, v12

    const-wide v12, 0x3fe99999a0000000L    # 0.800000011920929

    add-double/2addr v4, v12

    invoke-static {v4, v5}, Ljava/lang/Math;->toDegrees(D)D

    move-result-wide v4

    double-to-float v4, v4

    .line 1255
    iget-object v2, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->arcBounds:Landroid/graphics/RectF;

    const/4 v5, 0x0

    iget-object v6, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->arcPaint:Landroid/graphics/Paint;

    move-object v1, p1

    invoke-virtual/range {v1 .. v6}, Landroid/graphics/Canvas;->drawArc(Landroid/graphics/RectF;FFZLandroid/graphics/Paint;)V

    .line 1258
    iget v2, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->timeSec:F

    neg-float v2, v2

    const v3, 0x3f933333    # 1.15f

    mul-float/2addr v2, v3

    mul-float/2addr v2, v11

    float-to-double v2, v2

    .line 1259
    invoke-static {v2, v3}, Ljava/lang/Math;->cos(D)D

    move-result-wide v4

    double-to-float v4, v4

    mul-float/2addr v4, v10

    add-float/2addr v8, v4

    .line 1260
    invoke-static {v2, v3}, Ljava/lang/Math;->sin(D)D

    move-result-wide v2

    double-to-float v2, v2

    mul-float/2addr v2, v10

    add-float/2addr v9, v2

    .line 1261
    iget-object v2, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->dotPaint:Landroid/graphics/Paint;

    const/16 v3, 0x73

    invoke-virtual {v2, v3}, Landroid/graphics/Paint;->setAlpha(I)V

    .line 1262
    iget-object v2, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->this$0:Lio/mesalabs/unica/ota/OtaActivity;

    invoke-static {v2, v7}, Lio/mesalabs/unica/ota/OtaActivity;->-$$Nest$mdp(Lio/mesalabs/unica/ota/OtaActivity;I)I

    move-result v2

    int-to-float v2, v2

    iget-object v0, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->dotPaint:Landroid/graphics/Paint;

    invoke-virtual {p1, v8, v9, v2, v0}, Landroid/graphics/Canvas;->drawCircle(FFFLandroid/graphics/Paint;)V

    .line 1264
    :goto_1
    return-void
.end method

.method setProgressMode(I)V
    .locals 1

    .line 1192
    const/4 v0, 0x1

    iput v0, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->mode:I

    .line 1193
    const/16 v0, 0x64

    invoke-static {v0, p1}, Ljava/lang/Math;->min(II)I

    move-result p1

    const/4 v0, 0x0

    invoke-static {v0, p1}, Ljava/lang/Math;->max(II)I

    move-result p1

    iput p1, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->progressPercent:I

    .line 1194
    iget-object p1, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->arcPaint:Landroid/graphics/Paint;

    iget-object v0, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->this$0:Lio/mesalabs/unica/ota/OtaActivity;

    invoke-static {v0}, Lio/mesalabs/unica/ota/OtaActivity;->-$$Nest$fgettextMain(Lio/mesalabs/unica/ota/OtaActivity;)I

    move-result v0

    invoke-virtual {p1, v0}, Landroid/graphics/Paint;->setColor(I)V

    .line 1195
    invoke-virtual {p0}, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->stop()V

    .line 1196
    invoke-virtual {p0}, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->invalidate()V

    .line 1197
    return-void
.end method

.method setScanMode()V
    .locals 2

    .line 1176
    const/4 v0, 0x0

    iput v0, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->mode:I

    .line 1177
    iget-object v0, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->arcPaint:Landroid/graphics/Paint;

    iget-object v1, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->this$0:Lio/mesalabs/unica/ota/OtaActivity;

    invoke-static {v1}, Lio/mesalabs/unica/ota/OtaActivity;->-$$Nest$fgettextMain(Lio/mesalabs/unica/ota/OtaActivity;)I

    move-result v1

    invoke-virtual {v0, v1}, Landroid/graphics/Paint;->setColor(I)V

    .line 1178
    iget-object v0, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->dotPaint:Landroid/graphics/Paint;

    iget-object v1, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->this$0:Lio/mesalabs/unica/ota/OtaActivity;

    invoke-static {v1}, Lio/mesalabs/unica/ota/OtaActivity;->-$$Nest$fgettextMain(Lio/mesalabs/unica/ota/OtaActivity;)I

    move-result v1

    invoke-virtual {v0, v1}, Landroid/graphics/Paint;->setColor(I)V

    .line 1179
    invoke-direct {p0}, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->ensureAnimator()V

    .line 1180
    invoke-virtual {p0}, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->invalidate()V

    .line 1181
    return-void
.end method

.method setVerifyMode()V
    .locals 2

    .line 1184
    const/4 v0, 0x2

    iput v0, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->mode:I

    .line 1185
    iget-object v0, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->arcPaint:Landroid/graphics/Paint;

    iget-object v1, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->this$0:Lio/mesalabs/unica/ota/OtaActivity;

    invoke-static {v1}, Lio/mesalabs/unica/ota/OtaActivity;->-$$Nest$fgetokColor(Lio/mesalabs/unica/ota/OtaActivity;)I

    move-result v1

    invoke-virtual {v0, v1}, Landroid/graphics/Paint;->setColor(I)V

    .line 1186
    iget-object v0, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->dotPaint:Landroid/graphics/Paint;

    iget-object v1, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->this$0:Lio/mesalabs/unica/ota/OtaActivity;

    invoke-static {v1}, Lio/mesalabs/unica/ota/OtaActivity;->-$$Nest$fgetokColor(Lio/mesalabs/unica/ota/OtaActivity;)I

    move-result v1

    invoke-virtual {v0, v1}, Landroid/graphics/Paint;->setColor(I)V

    .line 1187
    invoke-direct {p0}, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->ensureAnimator()V

    .line 1188
    invoke-virtual {p0}, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->invalidate()V

    .line 1189
    return-void
.end method

.method stop()V
    .locals 1

    .line 1213
    iget-object v0, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->anim:Landroid/animation/ValueAnimator;

    if-eqz v0, :cond_0

    .line 1214
    iget-object v0, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->anim:Landroid/animation/ValueAnimator;

    invoke-virtual {v0}, Landroid/animation/ValueAnimator;->cancel()V

    .line 1215
    const/4 v0, 0x0

    iput-object v0, p0, Lio/mesalabs/unica/ota/OtaActivity$CarbonRingView;->anim:Landroid/animation/ValueAnimator;

    .line 1217
    :cond_0
    return-void
.end method
