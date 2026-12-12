.class public Lcom/liquidglass/music/RefreshSessionTask;
.super Ljava/lang/Object;
.implements Ljava/lang/Runnable;

.method public constructor <init>()V
    .locals 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    return-void
.end method

.method public run()V
    .locals 1
    :try_start
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->refreshSessionAndNotification()V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_err
    return-void
    :catch_err
    move-exception v0
    return-void
.end method
