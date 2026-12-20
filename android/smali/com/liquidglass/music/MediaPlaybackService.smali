.class public Lcom/liquidglass/music/MediaPlaybackService;
.super Landroid/app/Service;

.field public static volatile isRunning:Z
.field private foregroundStarted:Z

.method public constructor <init>()V
    .locals 1
    invoke-direct {p0}, Landroid/app/Service;-><init>()V
    const/4 v0, 0x0
    iput-boolean v0, p0, Lcom/liquidglass/music/MediaPlaybackService;->foregroundStarted:Z
    return-void
.end method

.method public onBind(Landroid/content/Intent;)Landroid/os/IBinder;
    .locals 1
    const/4 v0, 0x0
    return-object v0
.end method

.method private promoteForegroundInternal(Landroid/app/Notification;)V
    .locals 4
    sget-boolean v0, Lcom/liquidglass/music/MediaPlaybackService;->isRunning:Z
    xor-int/lit8 v2, v0, 0x1
    const/16 v0, 0x3e9
    sget v1, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v3, 0x1d
    if-lt v1, v3, :legacy_fg
    const/4 v3, 0x2
    invoke-virtual {p0, v0, p1, v3}, Landroid/app/Service;->startForeground(ILandroid/app/Notification;I)V
    goto :fg_ok
    :legacy_fg
    invoke-virtual {p0, v0, p1}, Landroid/app/Service;->startForeground(ILandroid/app/Notification;)V
    :fg_ok
    const/4 v0, 0x1
    iput-boolean v0, p0, Lcom/liquidglass/music/MediaPlaybackService;->foregroundStarted:Z
    sput-boolean v0, Lcom/liquidglass/music/MediaPlaybackService;->isRunning:Z
    if-eqz v2, :done_fg
    invoke-static {}, Lcom/liquidglass/music/VendorIslandHelper;->isVivo()Z
    move-result v0
    if-eqz v0, :done_fg
    const-wide/16 v0, 0x78
    invoke-static {v0, v1}, Lcom/liquidglass/music/MediaSessionHelper;->scheduleLrcConfirmDelayed(J)V
    :done_fg
    return-void
.end method

.method public onStartCommand(Landroid/content/Intent;II)I
    .locals 5
    const/4 v4, 0x2
    const/4 v0, 0x0
    if-eqz p1, :after_intent_parse
    const-string v1, "EXTRA_FGS"
    invoke-virtual {p1, v1, v0}, Landroid/content/Intent;->getBooleanExtra(Ljava/lang/String;Z)Z
    move-result v0
    invoke-virtual {p1}, Landroid/content/Intent;->getAction()Ljava/lang/String;
    move-result-object v1
    const-string v2, "ACTION_STOP_FG"
    invoke-virtual {v2, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v1
    if-eqz v1, :after_intent_parse

    # Guard against stale ACTION_STOP_FG racing with an immediate resume
    sget-boolean v1, Lcom/liquidglass/music/MediaSessionHelper;->lastPlaying:Z
    if-eqz v1, :not_playing_stop
    if-eqz v0, :ret_stop_fg
    iget-boolean v1, p0, Lcom/liquidglass/music/MediaPlaybackService;->foregroundStarted:Z
    if-nez v1, :ret_stop_fg
    sget-object v1, Lcom/liquidglass/music/MediaSessionHelper;->lastNotification:Landroid/app/Notification;
    if-eqz v1, :ret_stop_fg
    invoke-direct {p0, v1}, Lcom/liquidglass/music/MediaPlaybackService;->promoteForegroundInternal(Landroid/app/Notification;)V
    return v4

    :not_playing_stop
    # Stop foreground requested (e.g., playback paused -> keep card swipe-dismissible, release FGS)
    iget-boolean v1, p0, Lcom/liquidglass/music/MediaPlaybackService;->foregroundStarted:Z
    if-nez v1, :detach_fg_now
    if-eqz v0, :after_detach_fg
    :try_fgs_satisfy
    sget-object v1, Lcom/liquidglass/music/MediaSessionHelper;->lastNotification:Landroid/app/Notification;
    if-nez v1, :has_n_for_stop
    const-string v1, "liuli_media_silent_v3"
    invoke-static {p0, v1}, Lcom/liquidglass/music/VendorIslandHelper;->buildMinimalFallbackNotification(Landroid/content/Context;Ljava/lang/String;)Landroid/app/Notification;
    move-result-object v1
    :has_n_for_stop
    if-eqz v1, :detach_fg_now
    invoke-direct {p0, v1}, Lcom/liquidglass/music/MediaPlaybackService;->promoteForegroundInternal(Landroid/app/Notification;)V
    :try_fgs_satisfy_end
    .catch Ljava/lang/Throwable; {:try_fgs_satisfy .. :try_fgs_satisfy_end} :detach_fg_now

    :detach_fg_now
    sget-object v1, Lcom/liquidglass/music/MediaSessionHelper;->lastNotification:Landroid/app/Notification;
    if-nez v1, :keep_paused_card
    const/4 v1, 0x1
    goto :try_sfg
    :keep_paused_card
    const/4 v1, 0x0
    :try_sfg
    invoke-virtual {p0, v1}, Landroid/app/Service;->stopForeground(Z)V
    :try_sfg_end
    .catch Ljava/lang/Throwable; {:try_sfg .. :try_sfg_end} :after_detach_fg
    :after_detach_fg
    const/4 v1, 0x0
    iput-boolean v1, p0, Lcom/liquidglass/music/MediaPlaybackService;->foregroundStarted:Z
    sput-boolean v1, Lcom/liquidglass/music/MediaPlaybackService;->isRunning:Z
    invoke-virtual {p0}, Landroid/app/Service;->stopSelf()V

    # Re-post paused notification with ongoing=false so it stays visible and dismissible
    :try_repost
    sget-boolean v1, Lcom/liquidglass/music/MediaSessionHelper;->lastPlaying:Z
    if-nez v1, :ret_stop_fg
    sget-object v1, Lcom/liquidglass/music/MediaSessionHelper;->lastNotification:Landroid/app/Notification;
    if-eqz v1, :ret_stop_fg
    iget v2, v1, Landroid/app/Notification;->flags:I
    and-int/lit8 v2, v2, -0x23
    iput v2, v1, Landroid/app/Notification;->flags:I
    const-string v2, "notification"
    invoke-virtual {p0, v2}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v2
    check-cast v2, Landroid/app/NotificationManager;
    if-eqz v2, :ret_stop_fg
    const/16 v3, 0x3e9
    invoke-virtual {v2, v3, v1}, Landroid/app/NotificationManager;->notify(ILandroid/app/Notification;)V
    :try_repost_end
    .catch Ljava/lang/Throwable; {:try_repost .. :try_repost_end} :ret_stop_fg
    :ret_stop_fg
    return v4

    :after_intent_parse
    :try_start
    sget-object v1, Lcom/liquidglass/music/MediaSessionHelper;->lastNotification:Landroid/app/Notification;
    if-nez v1, :promote_valid
    # lastNotification is null: if started via startForegroundService, MUST call startForeground before stopSelf!
    iget-boolean v1, p0, Lcom/liquidglass/music/MediaPlaybackService;->foregroundStarted:Z
    if-nez v1, :null_stop
    if-eqz v0, :null_stop
    const-string v1, "liuli_media_silent_v3"
    invoke-static {p0, v1}, Lcom/liquidglass/music/VendorIslandHelper;->buildMinimalFallbackNotification(Landroid/content/Context;Ljava/lang/String;)Landroid/app/Notification;
    move-result-object v1
    if-eqz v1, :null_stop
    invoke-direct {p0, v1}, Lcom/liquidglass/music/MediaPlaybackService;->promoteForegroundInternal(Landroid/app/Notification;)V
    const/4 v1, 0x1
    invoke-virtual {p0, v1}, Landroid/app/Service;->stopForeground(Z)V
    :null_stop
    const/4 v1, 0x0
    iput-boolean v1, p0, Lcom/liquidglass/music/MediaPlaybackService;->foregroundStarted:Z
    sput-boolean v1, Lcom/liquidglass/music/MediaPlaybackService;->isRunning:Z
    invoke-virtual {p0}, Landroid/app/Service;->stopSelf()V
    return v4

    :promote_valid
    invoke-direct {p0, v1}, Lcom/liquidglass/music/MediaPlaybackService;->promoteForegroundInternal(Landroid/app/Notification;)V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_all
    return v4
    :catch_all
    move-exception v0
    return v4
.end method

.method public onTaskRemoved(Landroid/content/Intent;)V
    .locals 3
    sget-boolean v0, Lcom/liquidglass/music/MediaSessionHelper;->lastPlaying:Z
    if-eqz v0, :do_cleanup
    sget-object v0, Lcom/liquidglass/music/MediaSessionHelper;->webView:Landroid/webkit/WebView;
    if-nez v0, :done
    :do_cleanup
    const/4 v0, 0x0
    sput-boolean v0, Lcom/liquidglass/music/MediaSessionHelper;->lastPlaying:Z
    const/4 v1, 0x0
    sput-object v1, Lcom/liquidglass/music/MediaSessionHelper;->lastNotification:Landroid/app/Notification;
    :try_tr
    const/4 v1, 0x1
    invoke-virtual {p0, v1}, Landroid/app/Service;->stopForeground(Z)V
    const-string v1, "notification"
    invoke-virtual {p0, v1}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v1
    check-cast v1, Landroid/app/NotificationManager;
    if-eqz v1, :after_tr
    const/16 v2, 0x3e9
    invoke-virtual {v1, v2}, Landroid/app/NotificationManager;->cancel(I)V
    const/16 v2, 0x3ea
    invoke-virtual {v1, v2}, Landroid/app/NotificationManager;->cancel(I)V
    :try_tr_end
    .catch Ljava/lang/Throwable; {:try_tr .. :try_tr_end} :after_tr
    :after_tr
    iput-boolean v0, p0, Lcom/liquidglass/music/MediaPlaybackService;->foregroundStarted:Z
    sput-boolean v0, Lcom/liquidglass/music/MediaPlaybackService;->isRunning:Z
    invoke-virtual {p0}, Landroid/app/Service;->stopSelf()V
    :done
    invoke-super {p0, p1}, Landroid/app/Service;->onTaskRemoved(Landroid/content/Intent;)V
    return-void
.end method

.method public onDestroy()V
    .locals 1
    const/4 v0, 0x0
    iput-boolean v0, p0, Lcom/liquidglass/music/MediaPlaybackService;->foregroundStarted:Z
    sput-boolean v0, Lcom/liquidglass/music/MediaPlaybackService;->isRunning:Z
    invoke-super {p0}, Landroid/app/Service;->onDestroy()V
    return-void
.end method
