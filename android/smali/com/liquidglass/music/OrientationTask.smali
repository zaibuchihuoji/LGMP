.class public Lcom/liquidglass/music/OrientationTask;
.super Ljava/lang/Object;
.implements Ljava/lang/Runnable;

.field private final act:Landroid/app/Activity;
.field private final landscape:Z

.method public constructor <init>(Landroid/app/Activity;Z)V
    .registers 3
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/liquidglass/music/OrientationTask;->act:Landroid/app/Activity;
    iput-boolean p2, p0, Lcom/liquidglass/music/OrientationTask;->landscape:Z
    return-void
.end method

.method public run()V
    .registers 4
    :try_start
    iget-object v0, p0, Lcom/liquidglass/music/OrientationTask;->act:Landroid/app/Activity;
    if-eqz v0, :done
    iget-boolean v1, p0, Lcom/liquidglass/music/OrientationTask;->landscape:Z
    if-eqz v1, :portrait_or_tablet
    const/4 v1, 0x6
    goto :apply_orientation
    :portrait_or_tablet
    invoke-virtual {v0}, Landroid/app/Activity;->getResources()Landroid/content/res/Resources;
    move-result-object v1
    invoke-virtual {v1}, Landroid/content/res/Resources;->getConfiguration()Landroid/content/res/Configuration;
    move-result-object v1
    iget v1, v1, Landroid/content/res/Configuration;->smallestScreenWidthDp:I
    const/16 v2, 0x258
    if-lt v1, v2, :phone_portrait
    const/4 v1, -0x1
    goto :apply_orientation
    :phone_portrait
    const/4 v1, 0x1
    :apply_orientation
    invoke-virtual {v0, v1}, Landroid/app/Activity;->setRequestedOrientation(I)V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_err
    goto :done
    :catch_err
    move-exception v0
    :done
    return-void
.end method
