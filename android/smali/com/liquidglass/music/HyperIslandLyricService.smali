.class public Lcom/liquidglass/music/HyperIslandLyricService;
.super Landroid/app/Service;

.field public static volatile pendingNotification:Landroid/app/Notification;
.field public static volatile serviceRunning:Z
.field private static lastPublishedSig:Ljava/lang/String;
.field private static lastPublishedTrack:Ljava/lang/String;
.field private static lastPublishRealtime:J
.field private foregroundStarted:Z

.method static constructor <clinit>()V
    .locals 2
    const/4 v0, 0x0
    sput-boolean v0, Lcom/liquidglass/music/HyperIslandLyricService;->serviceRunning:Z
    const-wide/16 v0, 0x0
    sput-wide v0, Lcom/liquidglass/music/HyperIslandLyricService;->lastPublishRealtime:J
    return-void
.end method

.method public constructor <init>()V
    .locals 1
    invoke-direct {p0}, Landroid/app/Service;-><init>()V
    const/4 v0, 0x0
    iput-boolean v0, p0, Lcom/liquidglass/music/HyperIslandLyricService;->foregroundStarted:Z
    return-void
.end method

.method public onBind(Landroid/content/Intent;)Landroid/os/IBinder;
    .locals 1
    const/4 v0, 0x0
    return-object v0
.end method

.method public static publishOrStop(Landroid/content/Context;ZII)V
    .locals 10
    if-eqz p0, :done
    invoke-static {}, Lcom/liquidglass/music/VendorIslandHelper;->isHyperOs()Z
    move-result v0
    if-eqz v0, :done

    sget-boolean v0, Lcom/liquidglass/music/LiveIslandHelper;->atomicIslandEnabled:Z
    if-eqz v0, :stop_if_running
    if-eqz p1, :stop_if_running
    invoke-static {p0}, Lcom/liquidglass/music/VendorIslandHelper;->canPublishHyperFocusLyric(Landroid/content/Context;)Z
    move-result v0
    if-eqz v0, :stop_if_running

    # Deduplicate + throttle Focus V3 re-inflation (1350ms min cadence on same song, 0ms on track change!)
    sget-object v0, Lcom/liquidglass/music/MediaSessionHelper;->lastTitle:Ljava/lang/String;
    if-nez v0, :t_ok
    const-string v0, "LGMP"
    :t_ok
    sget-object v1, Lcom/liquidglass/music/MediaSessionHelper;->lastLyric:Ljava/lang/String;
    if-nez v1, :l_ok
    const-string v1, ""
    :l_ok
    invoke-virtual {v1}, Ljava/lang/String;->trim()Ljava/lang/String;
    move-result-object v1
    new-instance v2, Ljava/lang/StringBuilder;
    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V
    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    const/16 v3, 0x7c
    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;
    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;
    sget-object v1, Lcom/liquidglass/music/MediaSessionHelper;->lastCoverBitmap:Landroid/graphics/Bitmap;
    if-eqz v1, :no_cov_gen
    invoke-virtual {v1}, Landroid/graphics/Bitmap;->getGenerationId()I
    move-result v1
    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    :no_cov_gen
    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v2

    sget-object v3, Lcom/liquidglass/music/HyperIslandLyricService;->lastPublishedSig:Ljava/lang/String;
    invoke-virtual {v2, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v3
    if-nez v3, :done

    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J
    move-result-wide v4
    sget-object v3, Lcom/liquidglass/music/HyperIslandLyricService;->lastPublishedTrack:Ljava/lang/String;
    invoke-virtual {v0, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v3
    if-eqz v3, :do_build
    sget-wide v6, Lcom/liquidglass/music/HyperIslandLyricService;->lastPublishRealtime:J
    sub-long v6, v4, v6
    const-wide/16 v8, 0x546
    cmp-long v3, v6, v8
    if-ltz v3, :done

    :do_build
    invoke-static {p0, p2, p3}, Lcom/liquidglass/music/VendorIslandHelper;->buildHyperFocusNotification(Landroid/content/Context;II)Landroid/app/Notification;
    move-result-object v3
    if-eqz v3, :done
    sput-object v2, Lcom/liquidglass/music/HyperIslandLyricService;->lastPublishedSig:Ljava/lang/String;
    sput-object v0, Lcom/liquidglass/music/HyperIslandLyricService;->lastPublishedTrack:Ljava/lang/String;
    sput-wide v4, Lcom/liquidglass/music/HyperIslandLyricService;->lastPublishRealtime:J
    invoke-static {p0, v3}, Lcom/liquidglass/music/ShizukuXmsfHelper;->dispatchFocusFgs(Landroid/content/Context;Landroid/app/Notification;)V
    return-void

    :stop_if_running
    invoke-static {p0}, Lcom/liquidglass/music/HyperIslandLyricService;->stopCleanly(Landroid/content/Context;)V
    :done
    return-void
.end method

.method public static startOrUpdateDirect(Landroid/content/Context;Landroid/app/Notification;)V
    .locals 3
    if-eqz p0, :done
    if-eqz p1, :done
    sput-object p1, Lcom/liquidglass/music/HyperIslandLyricService;->pendingNotification:Landroid/app/Notification;
    new-instance v0, Landroid/content/Intent;
    const-class v1, Lcom/liquidglass/music/HyperIslandLyricService;
    invoke-direct {v0, p0, v1}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V
    const-string v1, "ACTION_PUBLISH"
    invoke-virtual {v0, v1}, Landroid/content/Intent;->setAction(Ljava/lang/String;)Landroid/content/Intent;

    :try_start
    sget-boolean v1, Lcom/liquidglass/music/HyperIslandLyricService;->serviceRunning:Z
    if-eqz v1, :start_fgs
    invoke-virtual {p0, v0}, Landroid/content/Context;->startService(Landroid/content/Intent;)Landroid/content/ComponentName;
    return-void

    :start_fgs
    sget v1, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v2, 0x1a
    if-lt v1, v2, :legacy_s
    const-string v1, "EXTRA_FGS"
    const/4 v2, 0x1
    invoke-virtual {v0, v1, v2}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Z)Landroid/content/Intent;
    invoke-virtual {p0, v0}, Landroid/content/Context;->startForegroundService(Landroid/content/Intent;)Landroid/content/ComponentName;
    goto :mark_run
    :legacy_s
    invoke-virtual {p0, v0}, Landroid/content/Context;->startService(Landroid/content/Intent;)Landroid/content/ComponentName;
    :mark_run
    const/4 v1, 0x1
    sput-boolean v1, Lcom/liquidglass/music/HyperIslandLyricService;->serviceRunning:Z
    return-void
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :fallback_nm

    :fallback_nm
    move-exception v1
    const/4 v1, 0x0
    sput-boolean v1, Lcom/liquidglass/music/HyperIslandLyricService;->serviceRunning:Z
    :try_nm
    const-string v1, "notification"
    invoke-virtual {p0, v1}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v1
    check-cast v1, Landroid/app/NotificationManager;
    if-eqz v1, :done
    const/16 v2, 0x3eb
    invoke-virtual {v1, v2, p1}, Landroid/app/NotificationManager;->notify(ILandroid/app/Notification;)V
    :try_nm_end
    .catch Ljava/lang/Throwable; {:try_nm .. :try_nm_end} :done
    :done
    return-void
.end method

.method public static stopCleanly(Landroid/content/Context;)V
    .locals 3
    const/4 v0, 0x0
    sput-object v0, Lcom/liquidglass/music/HyperIslandLyricService;->lastPublishedSig:Ljava/lang/String;
    sput-object v0, Lcom/liquidglass/music/HyperIslandLyricService;->lastPublishedTrack:Ljava/lang/String;
    sget-boolean v1, Lcom/liquidglass/music/HyperIslandLyricService;->serviceRunning:Z
    if-eqz v1, :done
    const/4 v1, 0x0
    sput-boolean v1, Lcom/liquidglass/music/HyperIslandLyricService;->serviceRunning:Z
    sput-object v0, Lcom/liquidglass/music/HyperIslandLyricService;->pendingNotification:Landroid/app/Notification;
    :try_stop
    new-instance v0, Landroid/content/Intent;
    const-class v1, Lcom/liquidglass/music/HyperIslandLyricService;
    invoke-direct {v0, p0, v1}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V
    const-string v1, "ACTION_STOP"
    invoke-virtual {v0, v1}, Landroid/content/Intent;->setAction(Ljava/lang/String;)Landroid/content/Intent;
    invoke-virtual {p0, v0}, Landroid/content/Context;->startService(Landroid/content/Intent;)Landroid/content/ComponentName;
    :try_stop_end
    .catch Ljava/lang/Throwable; {:try_stop .. :try_stop_end} :cancel_nm
    :cancel_nm
    :try_c
    const-string v0, "notification"
    invoke-virtual {p0, v0}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v0
    check-cast v0, Landroid/app/NotificationManager;
    if-eqz v0, :done
    const/16 v1, 0x3eb
    invoke-virtual {v0, v1}, Landroid/app/NotificationManager;->cancel(I)V
    :try_c_end
    .catch Ljava/lang/Throwable; {:try_c .. :try_c_end} :done
    :done
    return-void
.end method

.method private satisfyFgsContractBeforeStop()V
    .locals 4
    :try_sat
    sget-object v0, Lcom/liquidglass/music/HyperIslandLyricService;->pendingNotification:Landroid/app/Notification;
    if-nez v0, :has_notif
    const-string v0, "lgmp_hyper_focus_v2"
    invoke-static {p0, v0}, Lcom/liquidglass/music/VendorIslandHelper;->buildMinimalFallbackNotification(Landroid/content/Context;Ljava/lang/String;)Landroid/app/Notification;
    move-result-object v0
    :has_notif
    if-eqz v0, :done_sat
    const/16 v1, 0x3eb
    sget v2, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v3, 0x1d
    if-lt v2, v3, :legacy_sat
    const/4 v2, 0x2
    invoke-virtual {p0, v1, v0, v2}, Landroid/app/Service;->startForeground(ILandroid/app/Notification;I)V
    goto :mark_sat
    :legacy_sat
    invoke-virtual {p0, v1, v0}, Landroid/app/Service;->startForeground(ILandroid/app/Notification;)V
    :mark_sat
    const/4 v0, 0x1
    iput-boolean v0, p0, Lcom/liquidglass/music/HyperIslandLyricService;->foregroundStarted:Z
    :try_sat_end
    .catch Ljava/lang/Throwable; {:try_sat .. :try_sat_end} :done_sat
    :done_sat
    return-void
.end method

.method public onStartCommand(Landroid/content/Intent;II)I
    .locals 5
    const/4 v4, 0x2
    const/4 v3, 0x0
    if-eqz p1, :chk_pending
    const-string v0, "EXTRA_FGS"
    invoke-virtual {p1, v0, v3}, Landroid/content/Intent;->getBooleanExtra(Ljava/lang/String;Z)Z
    move-result v3
    invoke-virtual {p1}, Landroid/content/Intent;->getAction()Ljava/lang/String;
    move-result-object v0
    const-string v1, "ACTION_STOP"
    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v0
    if-eqz v0, :chk_pending
    iget-boolean v0, p0, Lcom/liquidglass/music/HyperIslandLyricService;->foregroundStarted:Z
    if-nez v0, :do_stop_fg
    if-eqz v3, :do_stop_fg
    invoke-direct {p0}, Lcom/liquidglass/music/HyperIslandLyricService;->satisfyFgsContractBeforeStop()V
    :do_stop_fg
    const/4 v0, 0x0
    iput-boolean v0, p0, Lcom/liquidglass/music/HyperIslandLyricService;->foregroundStarted:Z
    sput-boolean v0, Lcom/liquidglass/music/HyperIslandLyricService;->serviceRunning:Z
    const/4 v0, 0x0
    sput-object v0, Lcom/liquidglass/music/HyperIslandLyricService;->pendingNotification:Landroid/app/Notification;
    const/4 v0, 0x1
    :try_sf
    invoke-virtual {p0, v0}, Landroid/app/Service;->stopForeground(Z)V
    :try_sf_end
    .catch Ljava/lang/Throwable; {:try_sf .. :try_sf_end} :after_sf
    :after_sf
    invoke-virtual {p0}, Landroid/app/Service;->stopSelf()V
    return v4

    :chk_pending
    sget-object v0, Lcom/liquidglass/music/HyperIslandLyricService;->pendingNotification:Landroid/app/Notification;
    if-nez v0, :publish_it
    iget-boolean v0, p0, Lcom/liquidglass/music/HyperIslandLyricService;->foregroundStarted:Z
    if-nez v0, :null_stop_fg
    if-eqz v3, :null_stop_only
    invoke-direct {p0}, Lcom/liquidglass/music/HyperIslandLyricService;->satisfyFgsContractBeforeStop()V
    :null_stop_fg
    const/4 v0, 0x1
    :try_sf2
    invoke-virtual {p0, v0}, Landroid/app/Service;->stopForeground(Z)V
    :try_sf2_end
    .catch Ljava/lang/Throwable; {:try_sf2 .. :try_sf2_end} :null_stop_only
    :null_stop_only
    const/4 v0, 0x0
    iput-boolean v0, p0, Lcom/liquidglass/music/HyperIslandLyricService;->foregroundStarted:Z
    sput-boolean v0, Lcom/liquidglass/music/HyperIslandLyricService;->serviceRunning:Z
    invoke-virtual {p0}, Landroid/app/Service;->stopSelf()V
    return v4

    :publish_it
    const/16 v1, 0x3eb
    iget-boolean v2, p0, Lcom/liquidglass/music/HyperIslandLyricService;->foregroundStarted:Z
    if-nez v2, :update_nm
    :try_fg
    sget v2, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v3, 0x1d
    if-lt v2, v3, :legacy_fg
    invoke-virtual {p0, v1, v0, v4}, Landroid/app/Service;->startForeground(ILandroid/app/Notification;I)V
    goto :fg_ok
    :legacy_fg
    invoke-virtual {p0, v1, v0}, Landroid/app/Service;->startForeground(ILandroid/app/Notification;)V
    :fg_ok
    const/4 v2, 0x1
    iput-boolean v2, p0, Lcom/liquidglass/music/HyperIslandLyricService;->foregroundStarted:Z
    sput-boolean v2, Lcom/liquidglass/music/HyperIslandLyricService;->serviceRunning:Z
    return v4
    :try_fg_end
    .catch Ljava/lang/Throwable; {:try_fg .. :try_fg_end} :update_nm

    :update_nm
    :try_unm
    const-string v2, "notification"
    invoke-virtual {p0, v2}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v2
    check-cast v2, Landroid/app/NotificationManager;
    if-eqz v2, :ret_not_sticky
    invoke-virtual {v2, v1, v0}, Landroid/app/NotificationManager;->notify(ILandroid/app/Notification;)V
    :try_unm_end
    .catch Ljava/lang/Throwable; {:try_unm .. :try_unm_end} :ret_not_sticky
    :ret_not_sticky
    return v4
.end method

.method public onDestroy()V
    .locals 1
    const/4 v0, 0x0
    iput-boolean v0, p0, Lcom/liquidglass/music/HyperIslandLyricService;->foregroundStarted:Z
    sput-boolean v0, Lcom/liquidglass/music/HyperIslandLyricService;->serviceRunning:Z
    invoke-static {p0}, Lcom/liquidglass/music/ShizukuXmsfHelper;->healXmsfIfPermitted(Landroid/content/Context;)V
    invoke-super {p0}, Landroid/app/Service;->onDestroy()V
    return-void
.end method
