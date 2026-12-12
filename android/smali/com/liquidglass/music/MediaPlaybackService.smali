.class public Lcom/liquidglass/music/MediaPlaybackService;
.super Landroid/app/Service;

.field public static isRunning:Z

.method public constructor <init>()V
    .locals 0
    invoke-direct {p0}, Landroid/app/Service;-><init>()V
    return-void
.end method

.method public onBind(Landroid/content/Intent;)Landroid/os/IBinder;
    .locals 1
    const/4 v0, 0x0
    return-object v0
.end method

.method public onStartCommand(Landroid/content/Intent;II)I
    .locals 4
    :try_start
    sget-object v0, Lcom/liquidglass/music/MediaSessionHelper;->lastNotification:Landroid/app/Notification;
    if-eqz v0, :done
    const/16 v1, 0x3e9
    sget v2, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v3, 0x1d
    if-lt v2, v3, :legacy_fg
    # Explicit FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK = 2 (0x2) for Android 14/15/16 & OriginOS 7 Atomic Island
    const/4 v2, 0x2
    invoke-virtual {p0, v1, v0, v2}, Landroid/app/Service;->startForeground(ILandroid/app/Notification;I)V
    goto :fg_ok
    :legacy_fg
    invoke-virtual {p0, v1, v0}, Landroid/app/Service;->startForeground(ILandroid/app/Notification;)V
    :fg_ok
    const/4 v1, 0x1
    sput-boolean v1, Lcom/liquidglass/music/MediaPlaybackService;->isRunning:Z
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_all
    goto :done
    :catch_all
    move-exception v0
    :done
    const/4 v0, 0x2
    return v0
.end method

.method public onDestroy()V
    .locals 1
    const/4 v0, 0x0
    sput-boolean v0, Lcom/liquidglass/music/MediaPlaybackService;->isRunning:Z
    invoke-super {p0}, Landroid/app/Service;->onDestroy()V
    return-void
.end method
