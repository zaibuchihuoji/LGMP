.class public Lcom/liquidglass/music/MediaSessionHelper;
.super Ljava/lang/Object;

.field public static appCtx:Landroid/content/Context;
.field public static webView:Landroid/webkit/WebView;
.field public static session:Landroid/media/session/MediaSession;
.field public static lastNotification:Landroid/app/Notification;
.field public static lastTitle:Ljava/lang/String;
.field public static lastArtist:Ljava/lang/String;
.field public static lastRealArtist:Ljava/lang/String;
.field public static lastAlbum:Ljava/lang/String;
.field public static lastCoverUrl:Ljava/lang/String;
.field public static lastCoverBitmap:Landroid/graphics/Bitmap;
.field public static lastLyric:Ljava/lang/String;
.field public static lastNextLyric:Ljava/lang/String;
.field public static lastColorOsLyricJson:Ljava/lang/String;
.field public static hasColorOsTranslation:Z
.field public static nativeCardLyricEnabled:Z
.field public static lastMediaId:Ljava/lang/String;
.field public static lastWholeLrc:Ljava/lang/String;
.field private static lastWholeLrcSentAt:J
.field private static lastPosAnchorRealtime:J
.field private static clockAdvancing:Z
.field private static lrcConfirmScheduled:Z
.field private static lrcKeepAliveScheduled:Z
.field public static browserBound:Z
.field private static browserReadyAtRealtime:J
.field private static postMetaSettleNeeded:Z
.field private static postBindConfirmedMediaId:Ljava/lang/String;
.field public static pendingTrackSwitch:Z
.field public static lastPlaying:Z
.field public static forceFreshAlert:Z
.field public static lastMetaSig:Ljava/lang/String;
.field public static lastNotifSig:Ljava/lang/String;
.field public static fallbackIconBitmap:Landroid/graphics/Bitmap;
.field public static lastPosMs:I
.field public static lastDurMs:I
.field public static lastPlaybackSpeed:F
.field private static playWakeLock:Landroid/os/PowerManager$WakeLock;
.field private static playWifiLock:Landroid/net/wifi/WifiManager$WifiLock;
.field private static noisyRegistered:Z
.field private static lastRendererPrioPlaying:I
.field private static pendingHyperState:Landroid/media/session/PlaybackState;

# Registers: v0=float(1.0f), v1=bool(false)
.method static constructor <clinit>()V
    .locals 2
    const/high16 v0, 0x3f800000
    sput v0, Lcom/liquidglass/music/MediaSessionHelper;->lastPlaybackSpeed:F
    const/4 v1, 0x0
    sput-boolean v1, Lcom/liquidglass/music/MediaSessionHelper;->clockAdvancing:Z
    return-void
.end method

.method public constructor <init>()V
    .locals 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    return-void
.end method

.method public static ensureSession(Landroid/content/Context;)V
    .locals 5
    :try_start
    invoke-virtual {p0}, Landroid/content/Context;->getApplicationContext()Landroid/content/Context;
    move-result-object v0
    sput-object v0, Lcom/liquidglass/music/MediaSessionHelper;->appCtx:Landroid/content/Context;
    invoke-static {v0}, Lcom/liquidglass/music/NotifViewsHelper;->initResIds(Landroid/content/Context;)V

    sget v1, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v2, 0x1a
    if-lt v1, v2, :skip_channel
    # Fresh channel ID with IMPORTANCE_DEFAULT (3) + silent sound so Android 16 Live Updates accepts promotion!
    new-instance v1, Landroid/app/NotificationChannel;
    const-string v2, "liuli_media_silent_v3"
    const-string v3, "\u6b63\u5728\u64ad\u653e"
    const/4 v4, 0x2
    invoke-direct {v1, v2, v3, v4}, Landroid/app/NotificationChannel;-><init>(Ljava/lang/String;Ljava/lang/CharSequence;I)V
    const/4 v2, 0x0
    invoke-virtual {v1, v2}, Landroid/app/NotificationChannel;->setShowBadge(Z)V
    invoke-virtual {v1, v2}, Landroid/app/NotificationChannel;->enableVibration(Z)V
    const/4 v2, 0x0
    const/4 v3, 0x0
    invoke-virtual {v1, v2, v3}, Landroid/app/NotificationChannel;->setSound(Landroid/net/Uri;Landroid/media/AudioAttributes;)V
    const/4 v2, 0x1
    invoke-virtual {v1, v2}, Landroid/app/NotificationChannel;->setLockscreenVisibility(I)V
    const-string v2, "notification"
    invoke-virtual {v0, v2}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v2
    check-cast v2, Landroid/app/NotificationManager;
    if-eqz v2, :skip_channel
    invoke-virtual {v2, v1}, Landroid/app/NotificationManager;->createNotificationChannel(Landroid/app/NotificationChannel;)V
    new-instance v1, Landroid/app/NotificationChannel;
    const-string v3, "lgmp_hyper_media_v4"
    const/4 v4, 0x3
    invoke-direct {v1, v3, v3, v4}, Landroid/app/NotificationChannel;-><init>(Ljava/lang/String;Ljava/lang/CharSequence;I)V
    const-string v3, "正在播放"
    invoke-virtual {v1, v3}, Landroid/app/NotificationChannel;->setName(Ljava/lang/CharSequence;)V
    const/4 v3, 0x0
    invoke-virtual {v1, v3}, Landroid/app/NotificationChannel;->setShowBadge(Z)V
    invoke-virtual {v1, v3}, Landroid/app/NotificationChannel;->enableVibration(Z)V
    const/4 v3, 0x0
    invoke-virtual {v1, v3, v3}, Landroid/app/NotificationChannel;->setSound(Landroid/net/Uri;Landroid/media/AudioAttributes;)V
    const/4 v3, 0x1
    invoke-virtual {v1, v3}, Landroid/app/NotificationChannel;->setLockscreenVisibility(I)V
    invoke-virtual {v2, v1}, Landroid/app/NotificationManager;->createNotificationChannel(Landroid/app/NotificationChannel;)V
    :skip_channel

    sget-object v1, Lcom/liquidglass/music/MediaSessionHelper;->session:Landroid/media/session/MediaSession;
    if-nez v1, :done
    new-instance v1, Landroid/media/session/MediaSession;
    const-string v2, "MediaSession"
    invoke-direct {v1, v0, v2}, Landroid/media/session/MediaSession;-><init>(Landroid/content/Context;Ljava/lang/String;)V
    const/4 v2, 0x3
    invoke-virtual {v1, v2}, Landroid/media/session/MediaSession;->setFlags(I)V
    const/4 v2, 0x1
    invoke-virtual {v1, v2}, Landroid/media/session/MediaSession;->setRatingType(I)V

    # AudioAttributes: USAGE_MEDIA (1) + CONTENT_TYPE_MUSIC (2)
    new-instance v2, Landroid/media/AudioAttributes$Builder;
    invoke-direct {v2}, Landroid/media/AudioAttributes$Builder;-><init>()V
    const/4 v3, 0x1
    invoke-virtual {v2, v3}, Landroid/media/AudioAttributes$Builder;->setUsage(I)Landroid/media/AudioAttributes$Builder;
    const/4 v3, 0x2
    invoke-virtual {v2, v3}, Landroid/media/AudioAttributes$Builder;->setContentType(I)Landroid/media/AudioAttributes$Builder;
    invoke-virtual {v2}, Landroid/media/AudioAttributes$Builder;->build()Landroid/media/AudioAttributes;
    move-result-object v2
    invoke-virtual {v1, v2}, Landroid/media/session/MediaSession;->setPlaybackToLocal(Landroid/media/AudioAttributes;)V

    # MediaButtonReceiver PendingIntent
    const-string v2, "android.intent.action.MEDIA_BUTTON"
    const/16 v3, 0x64
    invoke-static {v0, v2, v3}, Lcom/liquidglass/music/MediaSessionHelper;->makeActionPendingIntent(Landroid/content/Context;Ljava/lang/String;I)Landroid/app/PendingIntent;
    move-result-object v2
    invoke-virtual {v1, v2}, Landroid/media/session/MediaSession;->setMediaButtonReceiver(Landroid/app/PendingIntent;)V

    new-instance v2, Lcom/liquidglass/music/MediaSessionCallback;
    invoke-direct {v2}, Lcom/liquidglass/music/MediaSessionCallback;-><init>()V
    invoke-virtual {v1, v2}, Landroid/media/session/MediaSession;->setCallback(Landroid/media/session/MediaSession$Callback;)V

    new-instance v2, Landroid/content/Intent;
    const-class v3, Lcom/liquidglass/music/MainActivity;
    invoke-direct {v2, v0, v3}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V
    const/high16 v3, 0x20000000
    invoke-virtual {v2, v3}, Landroid/content/Intent;->setFlags(I)Landroid/content/Intent;
    const/4 v3, 0x0
    const/high16 v4, 0xc000000
    invoke-static {v0, v3, v2, v4}, Landroid/app/PendingIntent;->getActivity(Landroid/content/Context;ILandroid/content/Intent;I)Landroid/app/PendingIntent;
    move-result-object v2
    invoke-virtual {v1, v2}, Landroid/media/session/MediaSession;->setSessionActivity(Landroid/app/PendingIntent;)V

    sput-object v1, Lcom/liquidglass/music/MediaSessionHelper;->session:Landroid/media/session/MediaSession;
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->seedInitialMetadataIfEmpty()V
    # On HyperOS 3, activating MediaSession before StatusBarNotification 1001 exists causes MiuiIslandMediaControllerImpl NPE!
    invoke-static {}, Lcom/liquidglass/music/VendorIslandHelper;->isHyperOs()Z
    move-result v2
    if-nez v2, :after_ens_active
    const/4 v2, 0x1
    invoke-virtual {v1, v2}, Landroid/media/session/MediaSession;->setActive(Z)V
    :after_ens_active

    sget-boolean v1, Lcom/liquidglass/music/MediaSessionHelper;->noisyRegistered:Z
    if-nez v1, :skip_noisy
    const/4 v1, 0x1
    sput-boolean v1, Lcom/liquidglass/music/MediaSessionHelper;->noisyRegistered:Z
    new-instance v1, Lcom/liquidglass/music/MediaActionReceiver;
    invoke-direct {v1}, Lcom/liquidglass/music/MediaActionReceiver;-><init>()V
    new-instance v2, Landroid/content/IntentFilter;
    const-string v3, "android.media.AUDIO_BECOMING_NOISY"
    invoke-direct {v2, v3}, Landroid/content/IntentFilter;-><init>(Ljava/lang/String;)V
    sget v3, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v4, 0x21
    if-lt v3, v4, :reg_noisy_legacy
    const/4 v3, 0x4
    invoke-virtual {v0, v1, v2, v3}, Landroid/content/Context;->registerReceiver(Landroid/content/BroadcastReceiver;Landroid/content/IntentFilter;I)Landroid/content/Intent;
    goto :skip_noisy
    :reg_noisy_legacy
    invoke-virtual {v0, v1, v2}, Landroid/content/Context;->registerReceiver(Landroid/content/BroadcastReceiver;Landroid/content/IntentFilter;)Landroid/content/Intent;
    :skip_noisy
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_all
    :done
    return-void
    :catch_all
    move-exception v0
    return-void
.end method

.method public static init(Landroid/content/Context;Landroid/webkit/WebView;)V
    .locals 0
    sput-object p1, Lcom/liquidglass/music/MediaSessionHelper;->webView:Landroid/webkit/WebView;
    invoke-static {p0}, Lcom/liquidglass/music/MediaSessionHelper;->ensureSession(Landroid/content/Context;)V
    return-void
.end method

.method public static detachWebView(Landroid/webkit/WebView;)V
    .locals 4
    sget-object v0, Lcom/liquidglass/music/MediaSessionHelper;->webView:Landroid/webkit/WebView;
    if-eqz p0, :clear_wv
    if-ne v0, p0, :done
    :clear_wv
    const/4 v0, 0x0
    sput-object v0, Lcom/liquidglass/music/MediaSessionHelper;->webView:Landroid/webkit/WebView;
    sput-object v0, Lcom/liquidglass/music/MediaSessionHelper;->lastNotification:Landroid/app/Notification;
    sput-object v0, Lcom/liquidglass/music/MediaSessionHelper;->lastNotifSig:Ljava/lang/String;
    const/4 v1, 0x0
    sput-boolean v1, Lcom/liquidglass/music/MediaSessionHelper;->lastPlaying:Z
    sput-boolean v1, Lcom/liquidglass/music/MediaSessionHelper;->clockAdvancing:Z

    :try_shutdown
    sget-object v2, Lcom/liquidglass/music/MediaSessionHelper;->appCtx:Landroid/content/Context;
    if-eqz v2, :deact_sess
    invoke-static {v2, v1}, Lcom/liquidglass/music/MediaSessionHelper;->syncPlaybackLocks(Landroid/content/Context;Z)V
    invoke-static {v2}, Lcom/liquidglass/music/HyperIslandLyricService;->stopCleanly(Landroid/content/Context;)V

    sget-boolean v1, Lcom/liquidglass/music/MediaPlaybackService;->isRunning:Z
    if-eqz v1, :cancel_nm
    :try_stop_mps
    new-instance v1, Landroid/content/Intent;
    const-class v3, Lcom/liquidglass/music/MediaPlaybackService;
    invoke-direct {v1, v2, v3}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V
    const-string v3, "ACTION_STOP_FG"
    invoke-virtual {v1, v3}, Landroid/content/Intent;->setAction(Ljava/lang/String;)Landroid/content/Intent;
    invoke-virtual {v2, v1}, Landroid/content/Context;->startService(Landroid/content/Intent;)Landroid/content/ComponentName;
    :try_stop_mps_end
    .catch Ljava/lang/Throwable; {:try_stop_mps .. :try_stop_mps_end} :cancel_nm

    :cancel_nm
    const-string v1, "notification"
    invoke-virtual {v2, v1}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v1
    check-cast v1, Landroid/app/NotificationManager;
    if-eqz v1, :deact_sess
    const/16 v3, 0x3e9
    invoke-virtual {v1, v3}, Landroid/app/NotificationManager;->cancel(I)V
    const/16 v3, 0x3ea
    invoke-virtual {v1, v3}, Landroid/app/NotificationManager;->cancel(I)V
    const/16 v3, 0x3eb
    invoke-virtual {v1, v3}, Landroid/app/NotificationManager;->cancel(I)V

    :deact_sess
    sget-object v1, Lcom/liquidglass/music/MediaSessionHelper;->session:Landroid/media/session/MediaSession;
    if-eqz v1, :done
    const/4 v2, 0x0
    invoke-virtual {v1, v2}, Landroid/media/session/MediaSession;->setActive(Z)V
    :try_shutdown_end
    .catch Ljava/lang/Throwable; {:try_shutdown .. :try_shutdown_end} :done
    :done
    return-void
.end method

.method public static reclaimSession()V
    .locals 5
    :try_start
    sget-object v0, Lcom/liquidglass/music/MediaSessionHelper;->appCtx:Landroid/content/Context;
    if-eqz v0, :done

    # 1. Toggle MediaSession inactive -> active WITHOUT releasing Token (keeps MediaBrowserService token valid!)
    sget-object v1, Lcom/liquidglass/music/MediaSessionHelper;->session:Landroid/media/session/MediaSession;
    if-eqz v1, :cancel_notifs
    const/4 v2, 0x0
    :try_rel
    invoke-virtual {v1, v2}, Landroid/media/session/MediaSession;->setActive(Z)V
    :try_rel_end
    .catch Ljava/lang/Throwable; {:try_rel .. :try_rel_end} :catch_rel
    goto :cancel_notifs
    :catch_rel
    move-exception v2

    # 2. Cancel stale notification records 1001 & 1002 so OriginOS NotifPipeline registers a fresh media promotion
    :cancel_notifs
    const-string v1, "notification"
    invoke-virtual {v0, v1}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v1
    check-cast v1, Landroid/app/NotificationManager;
    if-eqz v1, :recreate_it
    const/16 v2, 0x3e9
    invoke-virtual {v1, v2}, Landroid/app/NotificationManager;->cancel(I)V
    const/16 v2, 0x3ea
    invoke-virtual {v1, v2}, Landroid/app/NotificationManager;->cancel(I)V

    # 3. Reset sig caches & re-activate session so MediaSessionStack promotes us back to top immediately
    :recreate_it
    const/4 v1, 0x0
    sput-object v1, Lcom/liquidglass/music/MediaSessionHelper;->lastMetaSig:Ljava/lang/String;
    sput-object v1, Lcom/liquidglass/music/MediaSessionHelper;->lastNotifSig:Ljava/lang/String;
    sput-object v1, Lcom/liquidglass/music/MediaSessionHelper;->postBindConfirmedMediaId:Ljava/lang/String;
    const/4 v2, 0x0
    sput-boolean v2, Lcom/liquidglass/music/MediaSessionHelper;->browserBound:Z
    sput-boolean v2, Lcom/liquidglass/music/MediaSessionHelper;->postMetaSettleNeeded:Z
    const-wide/16 v3, 0x0
    sput-wide v3, Lcom/liquidglass/music/MediaSessionHelper;->browserReadyAtRealtime:J
    sput-wide v3, Lcom/liquidglass/music/MediaSessionHelper;->lastWholeLrcSentAt:J
    const/4 v2, 0x1
    sput-boolean v2, Lcom/liquidglass/music/MediaSessionHelper;->forceFreshAlert:Z
    const/4 v2, 0x0
    sput-boolean v2, Lcom/liquidglass/music/MediaPlaybackService;->isRunning:Z
    invoke-static {v0}, Lcom/liquidglass/music/MediaSessionHelper;->ensureSession(Landroid/content/Context;)V
    sget-object v1, Lcom/liquidglass/music/MediaSessionHelper;->session:Landroid/media/session/MediaSession;
    if-eqz v1, :done
    const/4 v2, 0x1
    invoke-virtual {v1, v2}, Landroid/media/session/MediaSession;->setActive(Z)V
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->onBrowserClientConnected()V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_all
    :done
    return-void
    :catch_all
    move-exception v0
    return-void
.end method

.method public static dispatchJs(Ljava/lang/String;)V
    .locals 2
    sget-object v0, Lcom/liquidglass/music/MediaSessionHelper;->webView:Landroid/webkit/WebView;
    if-eqz v0, :done
    new-instance v1, Lcom/liquidglass/music/EvalJsTask;
    invoke-direct {v1, v0, p0}, Lcom/liquidglass/music/EvalJsTask;-><init>(Landroid/webkit/WebView;Ljava/lang/String;)V
    invoke-virtual {v0, v1}, Landroid/view/View;->post(Ljava/lang/Runnable;)Z
    :done
    return-void
.end method


.method private static applyAndroid16LiveUpdate(Landroid/app/Notification$Builder;Ljava/lang/String;)V
    .locals 6
    # Reflection calls for Android 16 (API 36) / OriginOS 6 Live Updates:
    # builder.setRequestPromotedOngoing(true) + builder.setShortCriticalText(shortTitle)
    :try_start_p
    invoke-virtual {p0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;
    move-result-object v0

    const/4 v1, 0x1
    new-array v2, v1, [Ljava/lang/Class;
    const/4 v3, 0x0
    sget-object v4, Ljava/lang/Boolean;->TYPE:Ljava/lang/Class;
    aput-object v4, v2, v3
    const-string v4, "setRequestPromotedOngoing"
    invoke-virtual {v0, v4, v2}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;
    move-result-object v4
    new-array v5, v1, [Ljava/lang/Object;
    sget-object v2, Ljava/lang/Boolean;->TRUE:Ljava/lang/Boolean;
    aput-object v2, v5, v3
    invoke-virtual {v4, p0, v5}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;
    :try_end_p
    .catch Ljava/lang/Throwable; {:try_start_p .. :try_end_p} :catch_p
    goto :try_short
    :catch_p
    move-exception v0

    :try_short
    :try_start_s
    if-eqz p1, :done
    const/4 v2, 0x7
    invoke-static {p1, v2}, Lcom/liquidglass/music/VendorIslandHelper;->safePrefixChars(Ljava/lang/String;I)Ljava/lang/String;
    move-result-object p1
    invoke-virtual {p1}, Ljava/lang/String;->length()I
    move-result v1
    if-lez v1, :done
    invoke-virtual {p0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;
    move-result-object v0
    const/4 v1, 0x1
    new-array v2, v1, [Ljava/lang/Class;
    const/4 v3, 0x0
    const-class v4, Ljava/lang/String;
    aput-object v4, v2, v3
    const-string v4, "setShortCriticalText"
    invoke-virtual {v0, v4, v2}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;
    move-result-object v4
    new-array v5, v1, [Ljava/lang/Object;
    aput-object p1, v5, v3
    invoke-virtual {v4, p0, v5}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;
    :try_end_s
    .catch Ljava/lang/Throwable; {:try_start_s .. :try_end_s} :catch_s
    :done
    return-void
    :catch_s
    move-exception v0
    return-void
.end method

.method public static updateMedia(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;ZII)V
    .locals 5
    :try_start
    sget-boolean v3, Lcom/liquidglass/music/MediaSessionHelper;->pendingTrackSwitch:Z
    const/4 v0, 0x0
    sput-boolean v0, Lcom/liquidglass/music/MediaSessionHelper;->pendingTrackSwitch:Z
    if-nez v3, :save_real_artist
    sget-object v4, Lcom/liquidglass/music/MediaSessionHelper;->lastRealArtist:Ljava/lang/String;
    if-nez v4, :keep_real_artist
    :save_real_artist
    sput-object p1, Lcom/liquidglass/music/MediaSessionHelper;->lastRealArtist:Ljava/lang/String;
    :keep_real_artist
    sget-boolean v0, Lcom/liquidglass/music/MediaSessionHelper;->lastPlaying:Z
    if-nez v0, :keep_alert_flag
    if-eqz p4, :keep_alert_flag
    const/4 v0, 0x1
    sput-boolean v0, Lcom/liquidglass/music/MediaSessionHelper;->forceFreshAlert:Z
    const-wide/16 v1, 0x0
    sput-wide v1, Lcom/liquidglass/music/MediaSessionHelper;->lastWholeLrcSentAt:J
    invoke-static {}, Lcom/liquidglass/music/VendorIslandHelper;->isVivo()Z
    move-result v0
    if-eqz v0, :sched_hs_only
    sget-boolean v0, Lcom/liquidglass/music/MediaPlaybackService;->isRunning:Z
    if-eqz v0, :vivo_cold_play_reset
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->isCurrentTrackConfirmedPostBind()Z
    move-result v0
    if-nez v0, :sched_hs_only
    :vivo_cold_play_reset
    const/4 v0, 0x0
    sput-object v0, Lcom/liquidglass/music/MediaSessionHelper;->lastMetaSig:Ljava/lang/String;
    sput-object v0, Lcom/liquidglass/music/MediaSessionHelper;->postBindConfirmedMediaId:Ljava/lang/String;
    const/4 v0, 0x1
    sput-boolean v0, Lcom/liquidglass/music/MediaSessionHelper;->postMetaSettleNeeded:Z
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J
    move-result-wide v1
    const-wide/16 v3, 0x320
    add-long/2addr v1, v3
    sput-wide v1, Lcom/liquidglass/music/MediaSessionHelper;->browserReadyAtRealtime:J
    const-wide/16 v1, 0x35c
    invoke-static {v1, v2}, Lcom/liquidglass/music/MediaSessionHelper;->scheduleLrcConfirmDelayed(J)V
    :sched_hs_only
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->scheduleIslandLrcHandshake()V
    :keep_alert_flag
    sput-object p0, Lcom/liquidglass/music/MediaSessionHelper;->lastTitle:Ljava/lang/String;
    sput-object p1, Lcom/liquidglass/music/MediaSessionHelper;->lastArtist:Ljava/lang/String;
    sput-object p2, Lcom/liquidglass/music/MediaSessionHelper;->lastAlbum:Ljava/lang/String;
    sput-boolean p4, Lcom/liquidglass/music/MediaSessionHelper;->lastPlaying:Z
    sput p6, Lcom/liquidglass/music/MediaSessionHelper;->lastDurMs:I
    invoke-static {p5, p4}, Lcom/liquidglass/music/MediaSessionHelper;->applyPosAnchorFromUpdate(IZ)V

    # AudioFocus is managed natively by WebView's Chromium audio engine (prevents self-focus AUDIOFOCUS_LOSS pause)

    if-eqz p3, :clear_cover
    invoke-virtual {p3}, Ljava/lang/String;->length()I
    move-result v0
    if-lez v0, :clear_cover
    sget-object v0, Lcom/liquidglass/music/MediaSessionHelper;->lastCoverUrl:Ljava/lang/String;
    invoke-virtual {p3, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v0
    if-nez v0, :after_cover
    sput-object p3, Lcom/liquidglass/music/MediaSessionHelper;->lastCoverUrl:Ljava/lang/String;
    invoke-static {p3}, Lcom/liquidglass/music/CoverFetchTask;->getCached(Ljava/lang/String;)Landroid/graphics/Bitmap;
    move-result-object v0
    if-eqz v0, :miss_cover_cache
    sput-object v0, Lcom/liquidglass/music/MediaSessionHelper;->lastCoverBitmap:Landroid/graphics/Bitmap;
    goto :after_cover
    :miss_cover_cache
    const/4 v0, 0x0
    sput-object v0, Lcom/liquidglass/music/MediaSessionHelper;->lastCoverBitmap:Landroid/graphics/Bitmap;
    const-string v0, "http"
    invoke-virtual {p3, v0}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z
    move-result v0
    if-nez v0, :submit_cover
    const-string v0, "data:image/"
    invoke-virtual {p3, v0}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z
    move-result v0
    if-eqz v0, :after_cover
    :submit_cover
    invoke-static {p3}, Lcom/liquidglass/music/CoverFetchTask;->submit(Ljava/lang/String;)V
    goto :after_cover

    :clear_cover
    const/4 v0, 0x0
    sput-object v0, Lcom/liquidglass/music/MediaSessionHelper;->lastCoverUrl:Ljava/lang/String;
    sput-object v0, Lcom/liquidglass/music/MediaSessionHelper;->lastCoverBitmap:Landroid/graphics/Bitmap;

    :after_cover
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->refreshSessionAndNotification()V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_all
    return-void
    :catch_all
    move-exception v0
    return-void
.end method

.method private static syncPlaybackLocks(Landroid/content/Context;Z)V
    .locals 4
    if-eqz p0, :done
    :try_start
    if-eqz p1, :release_locks

    # 1. Acquire non-refcounted PARTIAL_WAKE_LOCK (with 3-hour safety timeout) while actively playing
    sget-object v0, Lcom/liquidglass/music/MediaSessionHelper;->playWakeLock:Landroid/os/PowerManager$WakeLock;
    if-nez v0, :have_wl
    const-string v1, "power"
    invoke-virtual {p0, v1}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v1
    check-cast v1, Landroid/os/PowerManager;
    if-eqz v1, :chk_wifi_acq
    const/4 v2, 0x1
    const-string v3, "LGMP::AudioPlaybackLock"
    invoke-virtual {v1, v2, v3}, Landroid/os/PowerManager;->newWakeLock(ILjava/lang/String;)Landroid/os/PowerManager$WakeLock;
    move-result-object v0
    const/4 v2, 0x0
    invoke-virtual {v0, v2}, Landroid/os/PowerManager$WakeLock;->setReferenceCounted(Z)V
    sput-object v0, Lcom/liquidglass/music/MediaSessionHelper;->playWakeLock:Landroid/os/PowerManager$WakeLock;
    :have_wl
    invoke-virtual {v0}, Landroid/os/PowerManager$WakeLock;->isHeld()Z
    move-result v1
    if-nez v1, :chk_wifi_acq
    const-wide/32 v2, 0xa4cb80
    invoke-virtual {v0, v2, v3}, Landroid/os/PowerManager$WakeLock;->acquire(J)V

    :chk_wifi_acq
    sget-object v0, Lcom/liquidglass/music/MediaSessionHelper;->playWifiLock:Landroid/net/wifi/WifiManager$WifiLock;
    if-nez v0, :have_wfl
    invoke-virtual {p0}, Landroid/content/Context;->getApplicationContext()Landroid/content/Context;
    move-result-object v1
    const-string v2, "wifi"
    invoke-virtual {v1, v2}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v1
    check-cast v1, Landroid/net/wifi/WifiManager;
    if-eqz v1, :done
    const/4 v2, 0x3
    const-string v3, "LGMP::StreamWifiLock"
    invoke-virtual {v1, v2, v3}, Landroid/net/wifi/WifiManager;->createWifiLock(ILjava/lang/String;)Landroid/net/wifi/WifiManager$WifiLock;
    move-result-object v0
    const/4 v2, 0x0
    invoke-virtual {v0, v2}, Landroid/net/wifi/WifiManager$WifiLock;->setReferenceCounted(Z)V
    sput-object v0, Lcom/liquidglass/music/MediaSessionHelper;->playWifiLock:Landroid/net/wifi/WifiManager$WifiLock;
    :have_wfl
    invoke-virtual {v0}, Landroid/net/wifi/WifiManager$WifiLock;->isHeld()Z
    move-result v1
    if-nez v1, :chk_play_prio
    invoke-virtual {v0}, Landroid/net/wifi/WifiManager$WifiLock;->acquire()V
    :chk_play_prio
    sget v1, Lcom/liquidglass/music/MediaSessionHelper;->lastRendererPrioPlaying:I
    const/4 v2, 0x1
    if-eq v1, v2, :done
    sput v2, Lcom/liquidglass/music/MediaSessionHelper;->lastRendererPrioPlaying:I
    sget-object v0, Lcom/liquidglass/music/MediaSessionHelper;->webView:Landroid/webkit/WebView;
    if-eqz v0, :done
    new-instance v1, Lcom/liquidglass/music/WebViewIdleTask;
    invoke-direct {v1}, Lcom/liquidglass/music/WebViewIdleTask;-><init>()V
    invoke-virtual {v0, v1}, Landroid/view/View;->post(Ljava/lang/Runnable;)Z
    goto :done

    :release_locks
    sget-object v0, Lcom/liquidglass/music/MediaSessionHelper;->playWakeLock:Landroid/os/PowerManager$WakeLock;
    if-eqz v0, :rel_wifi
    invoke-virtual {v0}, Landroid/os/PowerManager$WakeLock;->isHeld()Z
    move-result v1
    if-eqz v1, :rel_wifi
    invoke-virtual {v0}, Landroid/os/PowerManager$WakeLock;->release()V
    :rel_wifi
    sget-object v0, Lcom/liquidglass/music/MediaSessionHelper;->playWifiLock:Landroid/net/wifi/WifiManager$WifiLock;
    if-eqz v0, :notify_wv_idle
    invoke-virtual {v0}, Landroid/net/wifi/WifiManager$WifiLock;->isHeld()Z
    move-result v1
    if-eqz v1, :notify_wv_idle
    invoke-virtual {v0}, Landroid/net/wifi/WifiManager$WifiLock;->release()V
    :notify_wv_idle
    sget v1, Lcom/liquidglass/music/MediaSessionHelper;->lastRendererPrioPlaying:I
    const/4 v2, 0x2
    if-eq v1, v2, :done
    sput v2, Lcom/liquidglass/music/MediaSessionHelper;->lastRendererPrioPlaying:I
    sget-object v0, Lcom/liquidglass/music/MediaSessionHelper;->webView:Landroid/webkit/WebView;
    if-eqz v0, :done
    new-instance v1, Lcom/liquidglass/music/WebViewIdleTask;
    invoke-direct {v1}, Lcom/liquidglass/music/WebViewIdleTask;-><init>()V
    invoke-virtual {v0, v1}, Landroid/view/View;->post(Ljava/lang/Runnable;)Z
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_err
    goto :done
    :catch_err
    move-exception v0
    :done
    return-void
.end method

# Registers: v0=int(pos/dur), v1=int/bool, v2-v3=long(pos), v4-v5=long(now/elapsed/dur),
#            v6-v7=long(anchor/zero), v8=float(speed), v9=float(minSpd/elapsedF)
.method public static getInterpolatedPosMs()J
    .locals 10
    sget v0, Lcom/liquidglass/music/MediaSessionHelper;->lastPosMs:I
    if-gez v0, :pos_nonneg
    const/4 v0, 0x0
    :pos_nonneg
    int-to-long v2, v0

    sget-boolean v1, Lcom/liquidglass/music/MediaSessionHelper;->lastPlaying:Z
    if-eqz v1, :ret_pos
    sget-wide v6, Lcom/liquidglass/music/MediaSessionHelper;->lastPosAnchorRealtime:J
    const-wide/16 v4, 0x0
    cmp-long v1, v6, v4
    if-lez v1, :ret_pos

    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J
    move-result-wide v4
    sub-long/2addr v4, v6
    const-wide/16 v6, 0x0
    cmp-long v1, v4, v6
    if-lez v1, :ret_pos

    sget-boolean v1, Lcom/liquidglass/music/MediaSessionHelper;->clockAdvancing:Z
    if-nez v1, :interp_live
    const/16 v1, 0x12c
    if-gt v0, v1, :ret_pos
    const-wide/16 v6, 0x258
    cmp-long v1, v4, v6
    if-lez v1, :interp_live
    move-wide v4, v6
    :interp_live

    sget v8, Lcom/liquidglass/music/MediaSessionHelper;->lastPlaybackSpeed:F
    const v9, 0x3dcccccd
    cmpl-float v1, v8, v9
    if-lez v1, :def_one
    goto :mul_spd
    :def_one
    const/high16 v8, 0x3f800000
    :mul_spd
    long-to-float v9, v4
    mul-float/2addr v9, v8
    float-to-long v4, v9
    add-long/2addr v2, v4

    sget v0, Lcom/liquidglass/music/MediaSessionHelper;->lastDurMs:I
    if-lez v0, :ret_pos
    int-to-long v4, v0
    cmp-long v1, v2, v4
    if-lez v1, :ret_pos
    move-wide v2, v4

    :ret_pos
    return-wide v2
.end method

# Registers: v0-v1=long, v2=int
.method public static snapshotPosAnchorNow()V
    .locals 3
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->getInterpolatedPosMs()J
    move-result-wide v0
    long-to-int v2, v0
    sput v2, Lcom/liquidglass/music/MediaSessionHelper;->lastPosMs:I
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J
    move-result-wide v0
    sput-wide v0, Lcom/liquidglass/music/MediaSessionHelper;->lastPosAnchorRealtime:J
    return-void
.end method

# Registers: v0-v1=bool/long; p0=advancing(Z)
.method public static setClockAdvancingQuiet(Z)V
    .locals 2
    sget-boolean v0, Lcom/liquidglass/music/MediaSessionHelper;->clockAdvancing:Z
    if-eq v0, p0, :done
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->snapshotPosAnchorNow()V
    sput-boolean p0, Lcom/liquidglass/music/MediaSessionHelper;->clockAdvancing:Z
    if-eqz p0, :done
    invoke-static {}, Lcom/liquidglass/music/VendorIslandHelper;->isVivo()Z
    move-result v0
    if-eqz v0, :done
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->isCurrentTrackConfirmedPostBind()Z
    move-result v0
    if-nez v0, :done
    const-wide/16 v0, 0x0
    sput-wide v0, Lcom/liquidglass/music/MediaSessionHelper;->lastWholeLrcSentAt:J
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->scheduleCoalescedPostMetaConfirm()V
    :done
    return-void
.end method

.method public static setClockAdvancing(Z)V
    .locals 2
    sget-boolean v0, Lcom/liquidglass/music/MediaSessionHelper;->clockAdvancing:Z
    if-eq v0, p0, :done
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->snapshotPosAnchorNow()V
    sput-boolean p0, Lcom/liquidglass/music/MediaSessionHelper;->clockAdvancing:Z
    if-eqz p0, :after_vivo_clk
    invoke-static {}, Lcom/liquidglass/music/VendorIslandHelper;->isVivo()Z
    move-result v0
    if-eqz v0, :after_vivo_clk
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->isCurrentTrackConfirmedPostBind()Z
    move-result v0
    if-nez v0, :after_vivo_clk
    const-wide/16 v0, 0x0
    sput-wide v0, Lcom/liquidglass/music/MediaSessionHelper;->lastWholeLrcSentAt:J
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->scheduleCoalescedPostMetaConfirm()V
    :after_vivo_clk
    sget-boolean v0, Lcom/liquidglass/music/MediaSessionHelper;->pendingTrackSwitch:Z
    if-nez v0, :done
    sget-boolean v0, Lcom/liquidglass/music/MediaSessionHelper;->lastPlaying:Z
    if-eqz v0, :done
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->refreshSessionAndNotification()V
    :done
    return-void
.end method

.method public static setPlaybackSpeed(F)V
    .locals 2
    const v0, 0x3dcccccd
    cmpl-float v0, p0, v0
    if-lez v0, :def_spd
    const/high16 v0, 0x40400000
    cmpg-float v0, p0, v0
    if-gez v0, :def_spd
    move v0, p0
    goto :store_spd
    :def_spd
    const/high16 v0, 0x3f800000
    :store_spd
    sget v1, Lcom/liquidglass/music/MediaSessionHelper;->lastPlaybackSpeed:F
    cmpl-float v1, v0, v1
    if-eqz v1, :done
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->snapshotPosAnchorNow()V
    sput v0, Lcom/liquidglass/music/MediaSessionHelper;->lastPlaybackSpeed:F
    sget-boolean v1, Lcom/liquidglass/music/MediaSessionHelper;->lastPlaying:Z
    if-eqz v1, :done
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->refreshSessionAndNotification()V
    :done
    return-void
.end method

# Registers: v0=MediaSession/Throwable, v1=String(key), v2=MediaMetadata$Builder/MediaMetadata,
#            v3=String(val), v4-v5=long, v6=int/bool, v7=Rating, v8=PlaybackState$Builder/PlaybackState, v9=float
.method public static seedInitialMetadataIfEmpty()V
    .locals 10
    :try_start
    sget-object v0, Lcom/liquidglass/music/MediaSessionHelper;->session:Landroid/media/session/MediaSession;
    if-eqz v0, :done
    sget-object v1, Lcom/liquidglass/music/MediaSessionHelper;->lastTitle:Ljava/lang/String;
    if-nez v1, :done

    new-instance v2, Landroid/media/MediaMetadata$Builder;
    invoke-direct {v2}, Landroid/media/MediaMetadata$Builder;-><init>()V
    const-string v1, "android.media.metadata.MEDIA_ID"
    const-string v3, "lg_init"
    invoke-virtual {v2, v1, v3}, Landroid/media/MediaMetadata$Builder;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/media/MediaMetadata$Builder;
    const-string v1, "android.media.metadata.TITLE"
    const-string v3, "LGMP"
    invoke-virtual {v2, v1, v3}, Landroid/media/MediaMetadata$Builder;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/media/MediaMetadata$Builder;
    const-string v1, "android.media.metadata.DISPLAY_TITLE"
    invoke-virtual {v2, v1, v3}, Landroid/media/MediaMetadata$Builder;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/media/MediaMetadata$Builder;
    const-string v1, "android.media.metadata.ARTIST"
    invoke-virtual {v2, v1, v3}, Landroid/media/MediaMetadata$Builder;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/media/MediaMetadata$Builder;
    const-string v1, "android.media.metadata.DISPLAY_SUBTITLE"
    invoke-virtual {v2, v1, v3}, Landroid/media/MediaMetadata$Builder;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/media/MediaMetadata$Builder;
    const-string v1, "android.media.metadata.ALBUM"
    invoke-virtual {v2, v1, v3}, Landroid/media/MediaMetadata$Builder;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/media/MediaMetadata$Builder;
    const-string v1, "android.media.metadata.DISPLAY_DESCRIPTION"
    invoke-virtual {v2, v1, v3}, Landroid/media/MediaMetadata$Builder;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/media/MediaMetadata$Builder;
    const-wide/32 v4, 0x2bf20
    const-string v1, "android.media.metadata.DURATION"
    invoke-virtual {v2, v1, v4, v5}, Landroid/media/MediaMetadata$Builder;->putLong(Ljava/lang/String;J)Landroid/media/MediaMetadata$Builder;
    const-wide/16 v4, 0xfff
    const-string v1, "vivomusicmix.media.metadata.support_event"
    invoke-virtual {v2, v1, v4, v5}, Landroid/media/MediaMetadata$Builder;->putLong(Ljava/lang/String;J)Landroid/media/MediaMetadata$Builder;
    sget-boolean v6, Lcom/liquidglass/music/NotifViewsHelper;->isFav:Z
    invoke-static {v6}, Landroid/media/Rating;->newHeartRating(Z)Landroid/media/Rating;
    move-result-object v7
    const-string v1, "android.media.metadata.USER_RATING"
    invoke-virtual {v2, v1, v7}, Landroid/media/MediaMetadata$Builder;->putRating(Ljava/lang/String;Landroid/media/Rating;)Landroid/media/MediaMetadata$Builder;
    const-string v1, "android.media.metadata.RATING"
    invoke-virtual {v2, v1, v7}, Landroid/media/MediaMetadata$Builder;->putRating(Ljava/lang/String;Landroid/media/Rating;)Landroid/media/MediaMetadata$Builder;
    invoke-virtual {v2}, Landroid/media/MediaMetadata$Builder;->build()Landroid/media/MediaMetadata;
    move-result-object v2
    invoke-virtual {v0, v2}, Landroid/media/session/MediaSession;->setMetadata(Landroid/media/MediaMetadata;)V

    new-instance v8, Landroid/media/session/PlaybackState$Builder;
    invoke-direct {v8}, Landroid/media/session/PlaybackState$Builder;-><init>()V
    const-wide/16 v4, 0x3b7
    invoke-virtual {v8, v4, v5}, Landroid/media/session/PlaybackState$Builder;->setActions(J)Landroid/media/session/PlaybackState$Builder;
    const/4 v6, 0x2
    const-wide/16 v4, 0x0
    const/4 v9, 0x0
    invoke-virtual {v8, v6, v4, v5, v9}, Landroid/media/session/PlaybackState$Builder;->setState(IJF)Landroid/media/session/PlaybackState$Builder;
    invoke-static {v8}, Lcom/liquidglass/music/NotifViewsHelper;->addCustomPlaybackActions(Landroid/media/session/PlaybackState$Builder;)V
    invoke-virtual {v8}, Landroid/media/session/PlaybackState$Builder;->build()Landroid/media/session/PlaybackState;
    move-result-object v8
    invoke-virtual {v0, v8}, Landroid/media/session/MediaSession;->setPlaybackState(Landroid/media/session/PlaybackState;)V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_err
    goto :done
    :catch_err
    move-exception v0
    :done
    return-void
.end method

# Registers: v0=String/Throwable, v1=int/bool, v2-v3=long(0L); p0=mediaId, p1=wholeLrc
.method public static setTrackInfo(Ljava/lang/String;Ljava/lang/String;)V
    .locals 4
    :try_start
    if-nez p0, :id_nonnull
    const-string p0, ""
    :id_nonnull
    if-nez p1, :lrc_nonnull
    const-string p1, ""
    :lrc_nonnull

    sget-object v0, Lcom/liquidglass/music/MediaSessionHelper;->lastMediaId:Ljava/lang/String;
    invoke-virtual {p0, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v1
    if-nez v1, :same_track

    sput-object p0, Lcom/liquidglass/music/MediaSessionHelper;->lastMediaId:Ljava/lang/String;
    const/4 v1, 0x1
    sput-boolean v1, Lcom/liquidglass/music/MediaSessionHelper;->pendingTrackSwitch:Z
    const/4 v1, 0x0
    sput-boolean v1, Lcom/liquidglass/music/MediaSessionHelper;->clockAdvancing:Z
    const/4 v0, 0x0
    sput-object v0, Lcom/liquidglass/music/MediaSessionHelper;->lastMetaSig:Ljava/lang/String;
    sput-object v0, Lcom/liquidglass/music/MediaSessionHelper;->lastRealArtist:Ljava/lang/String;
    sput-object v0, Lcom/liquidglass/music/MediaSessionHelper;->postBindConfirmedMediaId:Ljava/lang/String;
    sput-object v0, Lcom/liquidglass/music/MediaSessionHelper;->lastLyric:Ljava/lang/String;
    sput-object v0, Lcom/liquidglass/music/MediaSessionHelper;->lastNextLyric:Ljava/lang/String;
    sput-object v0, Lcom/liquidglass/music/MediaSessionHelper;->lastColorOsLyricJson:Ljava/lang/String;
    const/4 v1, 0x0
    sput-boolean v1, Lcom/liquidglass/music/MediaSessionHelper;->hasColorOsTranslation:Z
    const/4 v1, 0x1
    sput-boolean v1, Lcom/liquidglass/music/MediaSessionHelper;->postMetaSettleNeeded:Z
    sput-object p1, Lcom/liquidglass/music/MediaSessionHelper;->lastWholeLrc:Ljava/lang/String;
    const-wide/16 v2, 0x0
    sput-wide v2, Lcom/liquidglass/music/MediaSessionHelper;->lastWholeLrcSentAt:J
    goto :done

    :same_track
    sget-object v0, Lcom/liquidglass/music/MediaSessionHelper;->lastWholeLrc:Ljava/lang/String;
    invoke-virtual {p1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v1
    if-nez v1, :done
    const/4 v0, 0x0
    sput-object v0, Lcom/liquidglass/music/MediaSessionHelper;->postBindConfirmedMediaId:Ljava/lang/String;
    sput-object p1, Lcom/liquidglass/music/MediaSessionHelper;->lastWholeLrc:Ljava/lang/String;
    const-wide/16 v2, 0x0
    sput-wide v2, Lcom/liquidglass/music/MediaSessionHelper;->lastWholeLrcSentAt:J
    sget-boolean v1, Lcom/liquidglass/music/MediaSessionHelper;->pendingTrackSwitch:Z
    if-nez v1, :done
    sget-object v0, Lcom/liquidglass/music/MediaSessionHelper;->lastTitle:Ljava/lang/String;
    if-eqz v0, :done
    invoke-virtual {p1}, Ljava/lang/String;->length()I
    move-result v1
    if-lez v1, :mid_song_lrc_disabled
    const/4 v1, 0x1
    invoke-static {v1}, Lcom/liquidglass/music/MediaSessionHelper;->maybePushWholeLrcExtras(Z)V
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->scheduleCoalescedPostMetaConfirm()V
    goto :done
    :mid_song_lrc_disabled
    # User toggled Atomic Island lyrics OFF mid-song: refresh MediaMetadata once to return card to Static Artist Mode without sending empty lrc_change
    const/4 v0, 0x0
    sput-object v0, Lcom/liquidglass/music/MediaSessionHelper;->lastMetaSig:Ljava/lang/String;
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->refreshSessionAndNotification()V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_err
    goto :done
    :catch_err
    move-exception v0
    :done
    return-void
.end method

# Registers: v0=MediaSession/Throwable, v1=String, v2=int/bool, v3=String(mediaId), v4-v5=long, v6-v7=long, v8=Bundle, v9=String; p0=force(Z)
.method public static maybePushWholeLrcExtras(Z)V
    .locals 10
    :try_start
    invoke-static {}, Lcom/liquidglass/music/VendorIslandHelper;->detectRomFamily()I
    move-result v2
    const/4 v0, 0x2
    if-ge v2, v0, :done
    sget-object v0, Lcom/liquidglass/music/MediaSessionHelper;->session:Landroid/media/session/MediaSession;
    if-eqz v0, :done
    # CRITICAL Rule 1: Never push lrc_change or burn lastWholeLrcSentAt while PAUSED (Atomic Island binds on STATE_PLAYING)!
    sget-boolean v2, Lcom/liquidglass/music/MediaSessionHelper;->lastPlaying:Z
    if-eqz v2, :done
    # CRITICAL Rule 2: Never push empty lrc_change(lyric="") — prevents WholeLyricManager negative-state latch!
    sget-object v1, Lcom/liquidglass/music/MediaSessionHelper;->lastWholeLrc:Ljava/lang/String;
    if-eqz v1, :done
    invoke-virtual {v1}, Ljava/lang/String;->length()I
    move-result v2
    if-lez v2, :done

    if-nez p0, :do_send
    sget-wide v6, Lcom/liquidglass/music/MediaSessionHelper;->lastWholeLrcSentAt:J
    const-wide/16 v4, 0x0
    cmp-long v2, v6, v4
    if-eqz v2, :do_send
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J
    move-result-wide v4
    sub-long/2addr v4, v6
    const-wide/16 v6, 0x4e20
    cmp-long v2, v4, v6
    if-ltz v2, :done

    :do_send
    sget-object v3, Lcom/liquidglass/music/MediaSessionHelper;->lastMediaId:Ljava/lang/String;
    if-eqz v3, :fb_title
    invoke-virtual {v3}, Ljava/lang/String;->length()I
    move-result v2
    if-lez v2, :fb_title
    goto :id_ready
    :fb_title
    sget-object v3, Lcom/liquidglass/music/MediaSessionHelper;->lastTitle:Ljava/lang/String;
    if-nez v3, :id_ready
    const-string v3, "lg_0"
    :id_ready

    new-instance v8, Landroid/os/Bundle;
    invoke-direct {v8}, Landroid/os/Bundle;-><init>()V
    const-string v9, "vivomusicmix.extra.key.lyric"
    invoke-virtual {v8, v9, v1}, Landroid/os/Bundle;->putString(Ljava/lang/String;Ljava/lang/String;)V
    const-string v9, "vivomusicmix.extra.key.meidia_id"
    invoke-virtual {v8, v9, v3}, Landroid/os/Bundle;->putString(Ljava/lang/String;Ljava/lang/String;)V
    const-string v9, "vivomusicmix.meida.extra.key.action"
    const-string v1, "vivomusicmix.extra.lrc_change"
    invoke-virtual {v8, v9, v1}, Landroid/os/Bundle;->putString(Ljava/lang/String;Ljava/lang/String;)V
    invoke-virtual {v0, v8}, Landroid/media/session/MediaSession;->setExtras(Landroid/os/Bundle;)V
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J
    move-result-wide v4
    sput-wide v4, Lcom/liquidglass/music/MediaSessionHelper;->lastWholeLrcSentAt:J
    sget-boolean v2, Lcom/liquidglass/music/MediaSessionHelper;->browserBound:Z
    if-eqz v2, :skip_mark_post_bind
    sget-boolean v2, Lcom/liquidglass/music/MediaSessionHelper;->postMetaSettleNeeded:Z
    if-nez v2, :skip_mark_post_bind
    sget-boolean v2, Lcom/liquidglass/music/MediaSessionHelper;->clockAdvancing:Z
    if-eqz v2, :skip_mark_post_bind
    sget-boolean v2, Lcom/liquidglass/music/MediaPlaybackService;->isRunning:Z
    if-eqz v2, :skip_mark_post_bind
    sget-wide v6, Lcom/liquidglass/music/MediaSessionHelper;->browserReadyAtRealtime:J
    cmp-long v2, v4, v6
    if-ltz v2, :skip_mark_post_bind
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->buildCurrentLrcConfirmSig()Ljava/lang/String;
    move-result-object v9
    sput-object v9, Lcom/liquidglass/music/MediaSessionHelper;->postBindConfirmedMediaId:Ljava/lang/String;
    :skip_mark_post_bind
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_err
    goto :done
    :catch_err
    move-exception v0
    :done
    return-void
.end method

# Registers: v0=Looper/Throwable, v1=Handler, v2=LrcConfirmTask; p0-p1=delayMs(J)
.method public static scheduleLrcConfirmDelayed(J)V
    .locals 3
    :try_start
    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;
    move-result-object v0
    if-eqz v0, :done
    new-instance v1, Landroid/os/Handler;
    invoke-direct {v1, v0}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V
    new-instance v2, Lcom/liquidglass/music/LrcConfirmTask;
    invoke-direct {v2}, Lcom/liquidglass/music/LrcConfirmTask;-><init>()V
    invoke-virtual {v1, v2, p0, p1}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_err
    goto :done
    :catch_err
    move-exception v0
    :done
    return-void
.end method

# Registers: v0=StringBuilder, v1=String, v2=int
.method private static buildCurrentLrcConfirmSig()Ljava/lang/String;
    .locals 3
    sget-object v1, Lcom/liquidglass/music/MediaSessionHelper;->lastMediaId:Ljava/lang/String;
    if-eqz v1, :fb_t
    invoke-virtual {v1}, Ljava/lang/String;->length()I
    move-result v2
    if-lez v2, :fb_t
    goto :got_id
    :fb_t
    sget-object v1, Lcom/liquidglass/music/MediaSessionHelper;->lastTitle:Ljava/lang/String;
    if-nez v1, :got_id
    const-string v1, "lg_0"
    :got_id
    new-instance v0, Ljava/lang/StringBuilder;
    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    const/16 v2, 0x7c
    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;
    sget-object v1, Lcom/liquidglass/music/MediaSessionHelper;->lastWholeLrc:Ljava/lang/String;
    if-eqz v1, :zero_h
    invoke-virtual {v1}, Ljava/lang/String;->hashCode()I
    move-result v2
    goto :put_h
    :zero_h
    const/4 v2, 0x0
    :put_h
    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v0
    return-object v0
.end method

# Registers: v0=bool/String, v1=String
.method private static isCurrentTrackConfirmedPostBind()Z
    .locals 2
    sget-boolean v0, Lcom/liquidglass/music/MediaSessionHelper;->browserBound:Z
    if-eqz v0, :not_conf
    sget-boolean v0, Lcom/liquidglass/music/MediaSessionHelper;->postMetaSettleNeeded:Z
    if-nez v0, :not_conf
    sget-object v0, Lcom/liquidglass/music/MediaSessionHelper;->postBindConfirmedMediaId:Ljava/lang/String;
    if-eqz v0, :not_conf
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->buildCurrentLrcConfirmSig()Ljava/lang/String;
    move-result-object v1
    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v0
    return v0
    :not_conf
    const/4 v0, 0x0
    return v0
.end method

# Single +95ms post-metadata settle confirm so c0.k0() finishes committing new mediaId, then locks out all duplicate resets!
.method public static scheduleCoalescedPostMetaConfirm()V
    .locals 4
    sget-boolean v0, Lcom/liquidglass/music/MediaSessionHelper;->lastPlaying:Z
    if-eqz v0, :done
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->isCurrentTrackConfirmedPostBind()Z
    move-result v0
    if-nez v0, :done
    sget-boolean v0, Lcom/liquidglass/music/MediaSessionHelper;->lrcConfirmScheduled:Z
    if-nez v0, :done
    const/4 v0, 0x1
    sput-boolean v0, Lcom/liquidglass/music/MediaSessionHelper;->lrcConfirmScheduled:Z
    const-wide/16 v2, 0x5f
    invoke-static {v2, v3}, Lcom/liquidglass/music/MediaSessionHelper;->scheduleLrcConfirmDelayed(J)V
    :done
    return-void
.end method

.method public static scheduleIslandLrcHandshake()V
    .locals 2
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->isCurrentTrackConfirmedPostBind()Z
    move-result v0
    if-nez v0, :done
    sget-boolean v0, Lcom/liquidglass/music/MediaSessionHelper;->lrcConfirmScheduled:Z
    if-nez v0, :done
    const/4 v0, 0x1
    sput-boolean v0, Lcom/liquidglass/music/MediaSessionHelper;->lrcConfirmScheduled:Z
    const-wide/16 v0, 0xdc
    invoke-static {v0, v1}, Lcom/liquidglass/music/MediaSessionHelper;->scheduleLrcConfirmDelayed(J)V
    :done
    return-void
.end method

.method public static notifyBrowserRootRequested()V
    .locals 4
    sget-boolean v0, Lcom/liquidglass/music/MediaSessionHelper;->browserBound:Z
    if-nez v0, :already_bound
    const/4 v0, 0x1
    sput-boolean v0, Lcom/liquidglass/music/MediaSessionHelper;->browserBound:Z
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J
    move-result-wide v0
    const-wide/16 v2, 0x320
    add-long/2addr v0, v2
    sput-wide v0, Lcom/liquidglass/music/MediaSessionHelper;->browserReadyAtRealtime:J
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->onBrowserClientConnected()V
    return-void
    :already_bound
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->isCurrentTrackConfirmedPostBind()Z
    move-result v0
    if-nez v0, :done
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->onBrowserClientConnected()V
    :done
    return-void
.end method

.method public static onBrowserChildrenLoaded()V
    .locals 2
    const/4 v0, 0x1
    sput-boolean v0, Lcom/liquidglass/music/MediaSessionHelper;->browserBound:Z
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->isCurrentTrackConfirmedPostBind()Z
    move-result v0
    if-nez v0, :done
    const-wide/16 v0, 0x30
    invoke-static {v0, v1}, Lcom/liquidglass/music/MediaSessionHelper;->scheduleLrcConfirmDelayed(J)V
    :done
    return-void
.end method

.method public static onLrcConfirmTick()V
    .locals 6
    const/4 v0, 0x0
    sput-boolean v0, Lcom/liquidglass/music/MediaSessionHelper;->lrcConfirmScheduled:Z
    :try_start
    sget-boolean v0, Lcom/liquidglass/music/MediaSessionHelper;->lastPlaying:Z
    if-eqz v0, :done
    sget-boolean v0, Lcom/liquidglass/music/MediaSessionHelper;->pendingTrackSwitch:Z
    if-nez v0, :done
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->isCurrentTrackConfirmedPostBind()Z
    move-result v0
    if-nez v0, :done
    const/4 v0, 0x0
    sput-boolean v0, Lcom/liquidglass/music/MediaSessionHelper;->postMetaSettleNeeded:Z
    sget-object v1, Lcom/liquidglass/music/MediaSessionHelper;->lastWholeLrc:Ljava/lang/String;
    if-eqz v1, :done
    invoke-virtual {v1}, Ljava/lang/String;->length()I
    move-result v0
    if-lez v0, :done
    const/4 v0, 0x1
    invoke-static {v0}, Lcom/liquidglass/music/MediaSessionHelper;->maybePushWholeLrcExtras(Z)V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_err
    goto :done
    :catch_err
    move-exception v1
    :done
    return-void
.end method

.method public static syncConnectedBrowserNow()V
    .locals 2
    :try_start
    sget-object v0, Lcom/liquidglass/music/MediaSessionHelper;->lastTitle:Ljava/lang/String;
    if-eqz v0, :seed_only
    sget-object v1, Lcom/liquidglass/music/MediaSessionHelper;->lastMetaSig:Ljava/lang/String;
    if-nez v1, :meta_already_published
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->refreshSessionAndNotification()V
    return-void
    :meta_already_published
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->onLrcConfirmTick()V
    return-void
    :seed_only
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->seedInitialMetadataIfEmpty()V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_err
    return-void
    :catch_err
    move-exception v0
    return-void
.end method

.method public static onBrowserClientConnected()V
    .locals 5
    :try_start
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->syncConnectedBrowserNow()V
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->scheduleIslandLrcHandshake()V
    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;
    move-result-object v0
    if-eqz v0, :done
    new-instance v1, Landroid/os/Handler;
    invoke-direct {v1, v0}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V
    new-instance v2, Lcom/liquidglass/music/BrowserSyncTask;
    invoke-direct {v2}, Lcom/liquidglass/music/BrowserSyncTask;-><init>()V
    const-wide/16 v3, 0x160
    invoke-virtual {v1, v2, v3, v4}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z
    new-instance v2, Lcom/liquidglass/music/BrowserSyncTask;
    invoke-direct {v2}, Lcom/liquidglass/music/BrowserSyncTask;-><init>()V
    const-wide/16 v3, 0x348
    invoke-virtual {v1, v2, v3, v4}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_err
    goto :done
    :catch_err
    move-exception v0
    :done
    return-void
.end method

# Registers: v0=ArrayList, v1=String, v2=int/bool, v3=MediaDescription$Builder, v4=Bitmap,
#            v5=Uri, v6=MediaDescription, v7=MediaBrowser$MediaItem, v8=String(prefix)/Throwable; p0=parentId
.method public static buildBrowseChildren(Ljava/lang/String;)Ljava/util/ArrayList;
    .locals 9
    new-instance v0, Ljava/util/ArrayList;
    invoke-direct {v0}, Ljava/util/ArrayList;-><init>()V
    if-eqz p0, :ret_list
    :try_start
    const-string v1, "vivomusicmix_current_list"
    invoke-virtual {v1, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v2
    if-nez v2, :add_cur_track

    const-string v1, "vivomusicmix_favorite_list"
    invoke-virtual {v1, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v2
    if-eqz v2, :ret_list
    sget-boolean v2, Lcom/liquidglass/music/NotifViewsHelper;->isFav:Z
    if-eqz v2, :ret_list

    :add_cur_track
    sget-object v1, Lcom/liquidglass/music/MediaSessionHelper;->lastTitle:Ljava/lang/String;
    if-eqz v1, :ret_list
    invoke-virtual {v1}, Ljava/lang/String;->length()I
    move-result v2
    if-lez v2, :ret_list

    new-instance v3, Landroid/media/MediaDescription$Builder;
    invoke-direct {v3}, Landroid/media/MediaDescription$Builder;-><init>()V
    invoke-virtual {v3, v1}, Landroid/media/MediaDescription$Builder;->setTitle(Ljava/lang/CharSequence;)Landroid/media/MediaDescription$Builder;

    sget-object v1, Lcom/liquidglass/music/MediaSessionHelper;->lastMediaId:Ljava/lang/String;
    if-eqz v1, :use_title_id
    invoke-virtual {v1}, Ljava/lang/String;->length()I
    move-result v2
    if-lez v2, :use_title_id
    goto :set_desc_id
    :use_title_id
    sget-object v1, Lcom/liquidglass/music/MediaSessionHelper;->lastTitle:Ljava/lang/String;
    :set_desc_id
    invoke-virtual {v3, v1}, Landroid/media/MediaDescription$Builder;->setMediaId(Ljava/lang/String;)Landroid/media/MediaDescription$Builder;

    sget-object v1, Lcom/liquidglass/music/MediaSessionHelper;->lastRealArtist:Ljava/lang/String;
    if-eqz v1, :fb_last_artist
    invoke-virtual {v1}, Ljava/lang/String;->length()I
    move-result v2
    if-lez v2, :fb_last_artist
    goto :set_desc_sub
    :fb_last_artist
    sget-object v1, Lcom/liquidglass/music/MediaSessionHelper;->lastArtist:Ljava/lang/String;
    if-nez v1, :set_desc_sub
    const-string v1, "LGMP"
    :set_desc_sub
    invoke-virtual {v3, v1}, Landroid/media/MediaDescription$Builder;->setSubtitle(Ljava/lang/CharSequence;)Landroid/media/MediaDescription$Builder;

    sget-object v4, Lcom/liquidglass/music/MediaSessionHelper;->lastCoverBitmap:Landroid/graphics/Bitmap;
    if-eqz v4, :chk_desc_uri
    invoke-virtual {v3, v4}, Landroid/media/MediaDescription$Builder;->setIconBitmap(Landroid/graphics/Bitmap;)Landroid/media/MediaDescription$Builder;

    :chk_desc_uri
    sget-object v1, Lcom/liquidglass/music/MediaSessionHelper;->lastCoverUrl:Ljava/lang/String;
    if-eqz v1, :finish_desc
    const-string v8, "http"
    invoke-virtual {v1, v8}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z
    move-result v2
    if-eqz v2, :finish_desc
    invoke-static {v1}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;
    move-result-object v5
    invoke-virtual {v3, v5}, Landroid/media/MediaDescription$Builder;->setIconUri(Landroid/net/Uri;)Landroid/media/MediaDescription$Builder;

    :finish_desc
    new-instance v5, Landroid/os/Bundle;
    invoke-direct {v5}, Landroid/os/Bundle;-><init>()V
    const-string v8, "vivomusicmix_key_has_more"
    const/4 v2, 0x0
    invoke-virtual {v5, v8, v2}, Landroid/os/Bundle;->putBoolean(Ljava/lang/String;Z)V
    const-string v8, "vivomusicmix_key_media_page"
    invoke-virtual {v5, v8, v2}, Landroid/os/Bundle;->putInt(Ljava/lang/String;I)V
    invoke-virtual {v3, v5}, Landroid/media/MediaDescription$Builder;->setExtras(Landroid/os/Bundle;)Landroid/media/MediaDescription$Builder;
    invoke-virtual {v3}, Landroid/media/MediaDescription$Builder;->build()Landroid/media/MediaDescription;
    move-result-object v6
    new-instance v7, Landroid/media/browse/MediaBrowser$MediaItem;
    const/4 v2, 0x2
    invoke-direct {v7, v6, v2}, Landroid/media/browse/MediaBrowser$MediaItem;-><init>(Landroid/media/MediaDescription;I)V
    invoke-virtual {v0, v7}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_browse
    goto :ret_list
    :catch_browse
    move-exception v8
    :ret_list
    return-object v0
.end method

# Registers: v0=int(pos/negMs), v1=bool/int(cmp), v2-v3=long(now/four), v4-v5=long(delay), v6=float(spd), v7=float(tmp); p0=posMs(I), p1=playing(Z)
.method private static applyPosAnchorFromUpdate(IZ)V
    .locals 8
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J
    move-result-wide v2
    if-gez p0, :non_neg_pos
    const/4 v0, 0x0
    sput v0, Lcom/liquidglass/music/MediaSessionHelper;->lastPosMs:I
    if-eqz p1, :anchor_now
    sget-boolean v1, Lcom/liquidglass/music/MediaSessionHelper;->clockAdvancing:Z
    if-eqz v1, :anchor_now
    neg-int v0, p0
    const/16 v1, 0x1c2
    if-le v0, v1, :neg_clamped
    move v0, v1
    :neg_clamped
    sget v6, Lcom/liquidglass/music/MediaSessionHelper;->lastPlaybackSpeed:F
    const v7, 0x3e4ccccd
    cmpl-float v1, v6, v7
    if-gtz v1, :spd_ok
    const/high16 v6, 0x3f800000
    :spd_ok
    int-to-float v7, v0
    div-float/2addr v7, v6
    float-to-long v4, v7
    add-long/2addr v2, v4
    sput-wide v2, Lcom/liquidglass/music/MediaSessionHelper;->lastPosAnchorRealtime:J
    const-wide/16 v2, 0x4
    add-long/2addr v4, v2
    invoke-static {v4, v5}, Lcom/liquidglass/music/MediaSessionHelper;->postDelayedRefreshOnMainLooper(J)V
    return-void
    :non_neg_pos
    sput p0, Lcom/liquidglass/music/MediaSessionHelper;->lastPosMs:I
    :anchor_now
    sput-wide v2, Lcom/liquidglass/music/MediaSessionHelper;->lastPosAnchorRealtime:J
    return-void
.end method

# Registers: v0=Looper/Throwable, v1=Handler, v2=RefreshSessionTask
.method public static postNotifOnlyRefreshOnMainLooper()V
    .locals 3
    :try_start
    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;
    move-result-object v0
    if-eqz v0, :fallback_notif
    new-instance v1, Landroid/os/Handler;
    invoke-direct {v1, v0}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V
    new-instance v2, Lcom/liquidglass/music/RefreshNotifOnlyTask;
    invoke-direct {v2}, Lcom/liquidglass/music/RefreshNotifOnlyTask;-><init>()V
    invoke-virtual {v1, v2}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
    return-void
    :fallback_notif
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->refreshNotificationOnly()V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_err
    return-void
    :catch_err
    move-exception v0
    return-void
.end method

.method public static postRefreshOnMainLooper()V
    .locals 3
    :try_start
    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;
    move-result-object v0
    if-eqz v0, :fallback_direct
    new-instance v1, Landroid/os/Handler;
    invoke-direct {v1, v0}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V
    new-instance v2, Lcom/liquidglass/music/RefreshSessionTask;
    invoke-direct {v2}, Lcom/liquidglass/music/RefreshSessionTask;-><init>()V
    invoke-virtual {v1, v2}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
    return-void
    :fallback_direct
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->refreshSessionAndNotification()V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_err
    return-void
    :catch_err
    move-exception v0
    return-void
.end method

# Registers: v0=Looper/Throwable, v1=Handler, v2=RefreshSessionTask; p0-p1=delayMs(J)
.method public static postDelayedRefreshOnMainLooper(J)V
    .locals 3
    :try_start
    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;
    move-result-object v0
    if-eqz v0, :done
    new-instance v1, Landroid/os/Handler;
    invoke-direct {v1, v0}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V
    new-instance v2, Lcom/liquidglass/music/RefreshSessionTask;
    invoke-direct {v2}, Lcom/liquidglass/music/RefreshSessionTask;-><init>()V
    invoke-virtual {v1, v2, p0, p1}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_err
    goto :done
    :catch_err
    move-exception v0
    :done
    return-void
.end method

# Registers: v0=bool, v1=Looper/Throwable, v2=Handler, v3=LrcKeepAliveTask, v4-v5=long(25000L)
.method public static ensureLrcKeepAliveScheduled()V
    .locals 6
    :try_start
    sget-boolean v0, Lcom/liquidglass/music/MediaSessionHelper;->lastPlaying:Z
    if-eqz v0, :done
    sget-boolean v0, Lcom/liquidglass/music/MediaSessionHelper;->lrcKeepAliveScheduled:Z
    if-nez v0, :done
    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;
    move-result-object v1
    if-eqz v1, :done
    const/4 v0, 0x1
    sput-boolean v0, Lcom/liquidglass/music/MediaSessionHelper;->lrcKeepAliveScheduled:Z
    new-instance v2, Landroid/os/Handler;
    invoke-direct {v2, v1}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V
    new-instance v3, Lcom/liquidglass/music/LrcKeepAliveTask;
    invoke-direct {v3}, Lcom/liquidglass/music/LrcKeepAliveTask;-><init>()V
    const-wide/16 v4, 0x61a8
    invoke-virtual {v2, v3, v4, v5}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_err
    goto :done
    :catch_err
    move-exception v1
    :done
    return-void
.end method

# Registers: v0=bool, v1=Throwable
.method public static onLrcKeepAliveTick()V
    .locals 2
    const/4 v0, 0x0
    sput-boolean v0, Lcom/liquidglass/music/MediaSessionHelper;->lrcKeepAliveScheduled:Z
    :try_start
    sget-boolean v0, Lcom/liquidglass/music/MediaSessionHelper;->lastPlaying:Z
    if-eqz v0, :done
    const/4 v0, 0x0
    invoke-static {v0}, Lcom/liquidglass/music/MediaSessionHelper;->maybePushWholeLrcExtras(Z)V
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->ensureLrcKeepAliveScheduled()V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_err
    goto :done
    :catch_err
    move-exception v1
    :done
    return-void
.end method

.method public static updateLyricPair(Ljava/lang/String;Ljava/lang/String;)V
    .locals 0
    sput-object p1, Lcom/liquidglass/music/MediaSessionHelper;->lastNextLyric:Ljava/lang/String;
    invoke-static {p0}, Lcom/liquidglass/music/MediaSessionHelper;->updateLyric(Ljava/lang/String;)V
    return-void
.end method

.method public static setVendorTrackExt(Ljava/lang/String;Z)V
    .locals 2
    :try_start
    if-nez p0, :json_ok
    const-string p0, ""
    :json_ok
    sget-object v0, Lcom/liquidglass/music/MediaSessionHelper;->lastColorOsLyricJson:Ljava/lang/String;
    invoke-virtual {p0, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v1
    if-eqz v1, :changed
    sget-boolean v0, Lcom/liquidglass/music/MediaSessionHelper;->hasColorOsTranslation:Z
    if-ne p1, v0, :changed
    return-void

    :changed
    sput-object p0, Lcom/liquidglass/music/MediaSessionHelper;->lastColorOsLyricJson:Ljava/lang/String;
    sput-boolean p1, Lcom/liquidglass/music/MediaSessionHelper;->hasColorOsTranslation:Z
    invoke-static {}, Lcom/liquidglass/music/VendorIslandHelper;->isColorOs()Z
    move-result v0
    if-eqz v0, :done
    sget-boolean v0, Lcom/liquidglass/music/MediaSessionHelper;->pendingTrackSwitch:Z
    if-nez v0, :done
    sget-object v0, Lcom/liquidglass/music/MediaSessionHelper;->lastTitle:Ljava/lang/String;
    if-eqz v0, :done
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->refreshSessionAndNotification()V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_err
    goto :done
    :catch_err
    move-exception v0
    :done
    return-void
.end method

.method public static setNativeCardLyricEnabled(Z)V
    .locals 1
    sget-boolean v0, Lcom/liquidglass/music/MediaSessionHelper;->nativeCardLyricEnabled:Z
    if-eq v0, p0, :done
    sput-boolean p0, Lcom/liquidglass/music/MediaSessionHelper;->nativeCardLyricEnabled:Z
    sget-boolean v0, Lcom/liquidglass/music/MediaSessionHelper;->pendingTrackSwitch:Z
    if-nez v0, :done
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->refreshSessionAndNotification()V
    :done
    return-void
.end method

.method public static shouldUseNativeCardLyric()Z
    .locals 3
    const/4 v0, 0x0
    sget-boolean v1, Lcom/liquidglass/music/MediaSessionHelper;->nativeCardLyricEnabled:Z
    if-eqz v1, :ret_false
    sget-boolean v1, Lcom/liquidglass/music/MediaSessionHelper;->lastPlaying:Z
    if-eqz v1, :ret_false
    invoke-static {}, Lcom/liquidglass/music/VendorIslandHelper;->isVivo()Z
    move-result v1
    if-nez v1, :ret_false
    sget-object v1, Lcom/liquidglass/music/MediaSessionHelper;->lastLyric:Ljava/lang/String;
    if-eqz v1, :ret_false
    invoke-virtual {v1}, Ljava/lang/String;->trim()Ljava/lang/String;
    move-result-object v1
    invoke-virtual {v1}, Ljava/lang/String;->length()I
    move-result v2
    if-lez v2, :ret_false
    const-string v2, "\u6682\u65e0\u6b4c\u8bcd"
    invoke-virtual {v1, v2}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v2
    if-nez v2, :ret_false
    const-string v2, "\u7eaf\u97f3\u4e50"
    invoke-virtual {v1, v2}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v2
    if-nez v2, :ret_false
    const/4 v0, 0x1
    return v0
    :ret_false
    return v0
.end method

.method public static getCardDisplayTitle(Ljava/lang/String;)Ljava/lang/String;
    .locals 1
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->shouldUseNativeCardLyric()Z
    move-result v0
    if-eqz v0, :ret_raw
    sget-object v0, Lcom/liquidglass/music/MediaSessionHelper;->lastLyric:Ljava/lang/String;
    if-eqz v0, :ret_raw
    invoke-virtual {v0}, Ljava/lang/String;->trim()Ljava/lang/String;
    move-result-object v0
    return-object v0
    :ret_raw
    return-object p0
.end method

.method public static getCardDisplayArtist(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    .locals 2
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->shouldUseNativeCardLyric()Z
    move-result v0
    if-eqz v0, :ret_raw
    if-eqz p0, :ret_raw
    invoke-virtual {p0}, Ljava/lang/String;->length()I
    move-result v0
    if-lez v0, :ret_raw
    if-eqz p1, :ret_title_only
    invoke-virtual {p1}, Ljava/lang/String;->length()I
    move-result v0
    if-lez v0, :ret_title_only
    new-instance v0, Ljava/lang/StringBuilder;
    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    const-string v1, " - "
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v0
    return-object v0
    :ret_title_only
    return-object p0
    :ret_raw
    return-object p1
.end method

.method public static updateLyric(Ljava/lang/String;)V
    .locals 1
    :try_start
    sput-object p0, Lcom/liquidglass/music/MediaSessionHelper;->lastLyric:Ljava/lang/String;
    sget-boolean v0, Lcom/liquidglass/music/MediaSessionHelper;->pendingTrackSwitch:Z
    if-nez v0, :done
    sget-boolean v0, Lcom/liquidglass/music/MediaSessionHelper;->lastPlaying:Z
    if-eqz v0, :done
    sget-boolean v0, Lcom/liquidglass/music/MediaSessionHelper;->nativeCardLyricEnabled:Z
    if-eqz v0, :notif_only_lrc
    invoke-static {}, Lcom/liquidglass/music/VendorIslandHelper;->isVivo()Z
    move-result v0
    if-nez v0, :notif_only_lrc
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->refreshSessionAndNotification()V
    goto :done
    :notif_only_lrc
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->refreshNotificationOnly()V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_all
    :done
    return-void
    :catch_all
    move-exception v0
    return-void
.end method

.method private static buildStateSig(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;IZLandroid/graphics/Bitmap;)Ljava/lang/String;
    .locals 2
    new-instance v0, Ljava/lang/StringBuilder;
    const/16 v1, 0x80
    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(I)V
    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    const/16 v1, 0x7c
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;
    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;
    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;
    invoke-virtual {v0, p3}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;
    invoke-virtual {v0, p4}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;
    if-eqz p5, :no_bmp_id
    invoke-virtual {p5}, Landroid/graphics/Bitmap;->getGenerationId()I
    move-result v1
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    goto :sig_done
    :no_bmp_id
    const/4 v1, 0x0
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    :sig_done
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v0
    return-object v0
.end method

.method public static makeActionPendingIntent(Landroid/content/Context;Ljava/lang/String;I)Landroid/app/PendingIntent;
    .locals 3
    new-instance v0, Landroid/content/Intent;
    const-class v1, Lcom/liquidglass/music/MediaActionReceiver;
    invoke-direct {v0, p0, v1}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V
    invoke-virtual {v0, p1}, Landroid/content/Intent;->setAction(Ljava/lang/String;)Landroid/content/Intent;
    const/high16 v1, 0xc000000
    invoke-static {p0, p2, v0, v1}, Landroid/app/PendingIntent;->getBroadcast(Landroid/content/Context;ILandroid/content/Intent;I)Landroid/app/PendingIntent;
    move-result-object v2
    return-object v2
.end method

.method public static refreshSessionAndNotification()V
    .locals 1
    const/4 v0, 0x1
    invoke-static {v0}, Lcom/liquidglass/music/MediaSessionHelper;->refreshInternal(Z)V
    return-void
.end method

.method public static refreshNotificationOnly()V
    .locals 1
    const/4 v0, 0x0
    invoke-static {v0}, Lcom/liquidglass/music/MediaSessionHelper;->refreshInternal(Z)V
    return-void
.end method

# META_CHANGED_FORCE_LRC: v12 is strictly boolean (metaChanged)
.method private static refreshInternal(Z)V
    .locals 13
    :try_start
    sget-object v0, Lcom/liquidglass/music/MediaSessionHelper;->appCtx:Landroid/content/Context;
    sget-object v1, Lcom/liquidglass/music/MediaSessionHelper;->session:Landroid/media/session/MediaSession;
    if-eqz v0, :ret
    if-nez v1, :has_core
    :ret
    return-void
    :has_core

    sget-object v2, Lcom/liquidglass/music/MediaSessionHelper;->lastTitle:Ljava/lang/String;
    if-nez v2, :has_title
    const-string v2, "LGMP"
    :has_title
    sget-object v3, Lcom/liquidglass/music/MediaSessionHelper;->lastArtist:Ljava/lang/String;
    if-nez v3, :has_artist
    const-string v3, "LGMP"
    :has_artist
    sget-object v4, Lcom/liquidglass/music/MediaSessionHelper;->lastAlbum:Ljava/lang/String;
    if-nez v4, :has_album
    move-object v4, v2
    :has_album
    invoke-static {v2}, Lcom/liquidglass/music/MediaSessionHelper;->getCardDisplayTitle(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v5
    invoke-static {v2, v3}, Lcom/liquidglass/music/MediaSessionHelper;->getCardDisplayArtist(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    move-result-object v3
    move-object v2, v5

    if-eqz p0, :only_notif_section
    const/4 v12, 0x0

    # 1. MediaMetadata (Delta-deduplicated; for http(s) covers, isolate sig from async LargeIcon Bitmap arrival!)
    sget v5, Lcom/liquidglass/music/MediaSessionHelper;->lastDurMs:I
    sget-boolean v6, Lcom/liquidglass/music/NotifViewsHelper;->isFav:Z
    sget-object v7, Lcom/liquidglass/music/MediaSessionHelper;->lastCoverBitmap:Landroid/graphics/Bitmap;
    sget-object v8, Lcom/liquidglass/music/MediaSessionHelper;->lastCoverUrl:Ljava/lang/String;
    invoke-static {}, Lcom/liquidglass/music/VendorIslandHelper;->isVivo()Z
    move-result v9
    if-eqz v9, :meta_sig_build
    if-eqz v8, :meta_sig_build
    const-string v9, "http"
    invoke-virtual {v8, v9}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z
    move-result v9
    if-eqz v9, :meta_sig_build
    const/4 v7, 0x0
    :meta_sig_build
    invoke-static/range {v2 .. v7}, Lcom/liquidglass/music/MediaSessionHelper;->buildStateSig(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;IZLandroid/graphics/Bitmap;)Ljava/lang/String;
    move-result-object v9
    if-eqz v8, :meta_sig_ready
    new-instance v10, Ljava/lang/StringBuilder;
    invoke-direct {v10}, Ljava/lang/StringBuilder;-><init>()V
    invoke-virtual {v10, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    const/16 v9, 0x7c
    invoke-virtual {v10, v9}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;
    invoke-virtual {v10, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v10}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v9
    :meta_sig_ready
    invoke-static {}, Lcom/liquidglass/music/VendorIslandHelper;->isColorOs()Z
    move-result v10
    if-eqz v10, :after_coloros_sig
    sget-object v8, Lcom/liquidglass/music/MediaSessionHelper;->lastColorOsLyricJson:Ljava/lang/String;
    if-eqz v8, :after_coloros_sig
    new-instance v10, Ljava/lang/StringBuilder;
    invoke-direct {v10}, Ljava/lang/StringBuilder;-><init>()V
    invoke-virtual {v10, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    const/16 v9, 0x7c
    invoke-virtual {v10, v9}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;
    invoke-virtual {v8}, Ljava/lang/String;->hashCode()I
    move-result v9
    invoke-virtual {v10, v9}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    invoke-virtual {v10}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v9
    :after_coloros_sig
    sget-object v10, Lcom/liquidglass/music/MediaSessionHelper;->lastMetaSig:Ljava/lang/String;
    invoke-virtual {v9, v10}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v10
    if-nez v10, :skip_meta_ipc
    sput-object v9, Lcom/liquidglass/music/MediaSessionHelper;->lastMetaSig:Ljava/lang/String;
    const/4 v12, 0x1
    sput-boolean v12, Lcom/liquidglass/music/MediaSessionHelper;->postMetaSettleNeeded:Z

    new-instance v5, Landroid/media/MediaMetadata$Builder;
    invoke-direct {v5}, Landroid/media/MediaMetadata$Builder;-><init>()V
    sget-object v6, Lcom/liquidglass/music/MediaSessionHelper;->lastMediaId:Ljava/lang/String;
    if-eqz v6, :use_title_as_id
    invoke-virtual {v6}, Ljava/lang/String;->length()I
    move-result v7
    if-lez v7, :use_title_as_id
    goto :put_media_id
    :use_title_as_id
    sget-object v6, Lcom/liquidglass/music/MediaSessionHelper;->lastTitle:Ljava/lang/String;
    if-nez v6, :put_media_id
    move-object v6, v2
    :put_media_id
    const-string v7, "android.media.metadata.MEDIA_ID"
    invoke-virtual {v5, v7, v6}, Landroid/media/MediaMetadata$Builder;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/media/MediaMetadata$Builder;
    const-string v6, "android.media.metadata.TITLE"
    invoke-virtual {v5, v6, v2}, Landroid/media/MediaMetadata$Builder;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/media/MediaMetadata$Builder;
    const-string v6, "android.media.metadata.DISPLAY_TITLE"
    invoke-virtual {v5, v6, v2}, Landroid/media/MediaMetadata$Builder;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/media/MediaMetadata$Builder;
    const-string v6, "android.media.metadata.ARTIST"
    invoke-virtual {v5, v6, v3}, Landroid/media/MediaMetadata$Builder;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/media/MediaMetadata$Builder;
    const-string v6, "android.media.metadata.DISPLAY_SUBTITLE"
    invoke-virtual {v5, v6, v3}, Landroid/media/MediaMetadata$Builder;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/media/MediaMetadata$Builder;
    const-string v6, "android.media.metadata.ALBUM"
    invoke-virtual {v5, v6, v4}, Landroid/media/MediaMetadata$Builder;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/media/MediaMetadata$Builder;
    const-string v6, "android.media.metadata.DISPLAY_DESCRIPTION"
    invoke-virtual {v5, v6, v4}, Landroid/media/MediaMetadata$Builder;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/media/MediaMetadata$Builder;
    sget v6, Lcom/liquidglass/music/MediaSessionHelper;->lastDurMs:I
    int-to-long v6, v6
    const-string v8, "android.media.metadata.DURATION"
    invoke-virtual {v5, v8, v6, v7}, Landroid/media/MediaMetadata$Builder;->putLong(Ljava/lang/String;J)Landroid/media/MediaMetadata$Builder;
    const-wide/16 v6, 0xfff
    const-string v8, "vivomusicmix.media.metadata.support_event"
    invoke-virtual {v5, v8, v6, v7}, Landroid/media/MediaMetadata$Builder;->putLong(Ljava/lang/String;J)Landroid/media/MediaMetadata$Builder;
    sget-object v6, Lcom/liquidglass/music/MediaSessionHelper;->lastCoverBitmap:Landroid/graphics/Bitmap;
    if-nez v6, :has_meta_bmp
    invoke-static {}, Lcom/liquidglass/music/VendorIslandHelper;->isVivo()Z
    move-result v8
    if-eqz v8, :non_vivo_fb_bmp
    sget-object v7, Lcom/liquidglass/music/MediaSessionHelper;->lastCoverUrl:Ljava/lang/String;
    if-eqz v7, :use_fb_icon
    const-string v8, "http"
    invoke-virtual {v7, v8}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z
    move-result v8
    if-nez v8, :no_meta_bmp
    goto :use_fb_icon
    :non_vivo_fb_bmp
    invoke-static {v0}, Lcom/liquidglass/music/VendorIslandHelper;->getOrCreateFallbackCoverBitmap(Landroid/content/Context;)Landroid/graphics/Bitmap;
    move-result-object v6
    if-nez v6, :has_meta_bmp
    :use_fb_icon
    sget-object v6, Lcom/liquidglass/music/MediaSessionHelper;->fallbackIconBitmap:Landroid/graphics/Bitmap;
    if-nez v6, :has_meta_bmp
    :try_fb_bmp
    invoke-virtual {v0}, Landroid/content/Context;->getApplicationInfo()Landroid/content/pm/ApplicationInfo;
    move-result-object v7
    iget v7, v7, Landroid/content/pm/ApplicationInfo;->icon:I
    if-lez v7, :no_meta_bmp
    invoke-virtual {v0}, Landroid/content/Context;->getResources()Landroid/content/res/Resources;
    move-result-object v8
    invoke-static {v8, v7}, Landroid/graphics/BitmapFactory;->decodeResource(Landroid/content/res/Resources;I)Landroid/graphics/Bitmap;
    move-result-object v6
    sput-object v6, Lcom/liquidglass/music/MediaSessionHelper;->fallbackIconBitmap:Landroid/graphics/Bitmap;
    :try_fb_bmp_end
    .catch Ljava/lang/Throwable; {:try_fb_bmp .. :try_fb_bmp_end} :catch_fb_bmp
    goto :chk_meta_bmp
    :catch_fb_bmp
    move-exception v7
    :chk_meta_bmp
    if-eqz v6, :no_meta_bmp
    :has_meta_bmp
    const-string v7, "android.media.metadata.ALBUM_ART"
    invoke-virtual {v5, v7, v6}, Landroid/media/MediaMetadata$Builder;->putBitmap(Ljava/lang/String;Landroid/graphics/Bitmap;)Landroid/media/MediaMetadata$Builder;
    :no_meta_bmp
    sget-object v6, Lcom/liquidglass/music/MediaSessionHelper;->lastCoverUrl:Ljava/lang/String;
    if-eqz v6, :no_art_uri
    const-string v7, "http"
    invoke-virtual {v6, v7}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z
    move-result v7
    if-eqz v7, :no_art_uri
    const-string v7, "android.media.metadata.ALBUM_ART_URI"
    invoke-virtual {v5, v7, v6}, Landroid/media/MediaMetadata$Builder;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/media/MediaMetadata$Builder;
    const-string v7, "android.media.metadata.ART_URI"
    invoke-virtual {v5, v7, v6}, Landroid/media/MediaMetadata$Builder;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/media/MediaMetadata$Builder;
    const-string v7, "android.media.metadata.DISPLAY_ICON_URI"
    invoke-virtual {v5, v7, v6}, Landroid/media/MediaMetadata$Builder;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/media/MediaMetadata$Builder;
    :no_art_uri
    sget-boolean v6, Lcom/liquidglass/music/NotifViewsHelper;->isFav:Z
    invoke-static {v6}, Landroid/media/Rating;->newHeartRating(Z)Landroid/media/Rating;
    move-result-object v6
    const-string v7, "android.media.metadata.USER_RATING"
    invoke-virtual {v5, v7, v6}, Landroid/media/MediaMetadata$Builder;->putRating(Ljava/lang/String;Landroid/media/Rating;)Landroid/media/MediaMetadata$Builder;
    const-string v7, "android.media.metadata.RATING"
    invoke-virtual {v5, v7, v6}, Landroid/media/MediaMetadata$Builder;->putRating(Ljava/lang/String;Landroid/media/Rating;)Landroid/media/MediaMetadata$Builder;
    invoke-static {}, Lcom/liquidglass/music/VendorIslandHelper;->isColorOs()Z
    move-result v6
    if-eqz v6, :after_coloros_meta
    sget-object v6, Lcom/liquidglass/music/MediaSessionHelper;->lastColorOsLyricJson:Ljava/lang/String;
    if-eqz v6, :after_coloros_meta
    invoke-virtual {v6}, Ljava/lang/String;->length()I
    move-result v7
    if-lez v7, :after_coloros_meta
    const-string v7, "lyricInfo"
    invoke-virtual {v5, v7, v6}, Landroid/media/MediaMetadata$Builder;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/media/MediaMetadata$Builder;
    :after_coloros_meta
    invoke-virtual {v5}, Landroid/media/MediaMetadata$Builder;->build()Landroid/media/MediaMetadata;
    move-result-object v5
    invoke-virtual {v1, v5}, Landroid/media/session/MediaSession;->setMetadata(Landroid/media/MediaMetadata;)V
    :skip_meta_ipc

    # 2. PlaybackState (monotonic interpolated position + clockAdvancing buffering speed hold)
    new-instance v5, Landroid/media/session/PlaybackState$Builder;
    invoke-direct {v5}, Landroid/media/session/PlaybackState$Builder;-><init>()V
    const-wide/16 v6, 0x3b7
    invoke-virtual {v5, v6, v7}, Landroid/media/session/PlaybackState$Builder;->setActions(J)Landroid/media/session/PlaybackState$Builder;
    sget-boolean v8, Lcom/liquidglass/music/MediaSessionHelper;->lastPlaying:Z
    if-eqz v8, :st_paused
    const/4 v9, 0x3
    sget-boolean v6, Lcom/liquidglass/music/MediaSessionHelper;->clockAdvancing:Z
    if-nez v6, :st_speed_live
    sget v6, Lcom/liquidglass/music/MediaSessionHelper;->lastPosMs:I
    const/16 v10, 0x12c
    if-le v6, v10, :st_speed_live
    goto :st_buf_hold
    :st_speed_live
    sget v10, Lcom/liquidglass/music/MediaSessionHelper;->lastPlaybackSpeed:F
    const v6, 0x3e4ccccd
    cmpl-float v6, v10, v6
    if-gtz v6, :st_apply
    const/high16 v10, 0x3f800000
    goto :st_apply
    :st_buf_hold
    const/4 v10, 0x0
    goto :st_apply
    :st_paused
    const/4 v9, 0x2
    const/4 v10, 0x0
    :st_apply
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->getInterpolatedPosMs()J
    move-result-wide v6
    invoke-virtual {v5, v9, v6, v7, v10}, Landroid/media/session/PlaybackState$Builder;->setState(IJF)Landroid/media/session/PlaybackState$Builder;
    invoke-static {v5}, Lcom/liquidglass/music/NotifViewsHelper;->addCustomPlaybackActions(Landroid/media/session/PlaybackState$Builder;)V
    invoke-virtual {v5}, Landroid/media/session/PlaybackState$Builder;->build()Landroid/media/session/PlaybackState;
    move-result-object v5
    invoke-static {}, Lcom/liquidglass/music/VendorIslandHelper;->isHyperOs()Z
    move-result v6
    if-eqz v6, :commit_pb_now
    const/16 v6, 0x3e9
    invoke-static {v0, v6}, Lcom/liquidglass/music/VendorIslandHelper;->isNotificationActive(Landroid/content/Context;I)Z
    move-result v6
    if-nez v6, :commit_pb_now
    sput-object v5, Lcom/liquidglass/music/MediaSessionHelper;->pendingHyperState:Landroid/media/session/PlaybackState;
    const/4 v6, 0x1
    sput-boolean v6, Lcom/liquidglass/music/MediaSessionHelper;->forceFreshAlert:Z
    goto :after_pb_commit
    :commit_pb_now
    const/4 v6, 0x0
    sput-object v6, Lcom/liquidglass/music/MediaSessionHelper;->pendingHyperState:Landroid/media/session/PlaybackState;
    invoke-virtual {v1, v5}, Landroid/media/session/MediaSession;->setPlaybackState(Landroid/media/session/PlaybackState;)V
    const/4 v5, 0x1
    invoke-virtual {v1, v5}, Landroid/media/session/MediaSession;->setActive(Z)V
    :after_pb_commit
    invoke-static {v12}, Lcom/liquidglass/music/MediaSessionHelper;->maybePushWholeLrcExtras(Z)V
    if-eqz v12, :after_meta_confirm_sched
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->scheduleCoalescedPostMetaConfirm()V
    :after_meta_confirm_sched
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->ensureLrcKeepAliveScheduled()V
    invoke-static {v0, v8}, Lcom/liquidglass/music/MediaSessionHelper;->syncPlaybackLocks(Landroid/content/Context;Z)V

    :only_notif_section
    sget-boolean v8, Lcom/liquidglass/music/MediaSessionHelper;->lastPlaying:Z
    # 3. Pure Native Frosted-Glass Notification.MediaStyle (Delta-deduplicated to eliminate SystemUI Binder thrashing!)
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->shouldUseNativeCardLyric()Z
    move-result v5
    if-eqz v5, :build_std_sub
    move-object v11, v3
    goto :notif_sub_ready
    :build_std_sub
    invoke-static {}, Lcom/liquidglass/music/NotifViewsHelper;->buildSubtitle()Ljava/lang/String;
    move-result-object v11
    :notif_sub_ready
    sget-boolean v5, Lcom/liquidglass/music/MediaSessionHelper;->forceFreshAlert:Z
    if-nez v5, :must_build_notif
    sget-boolean v5, Lcom/liquidglass/music/NotifViewsHelper;->isFav:Z
    if-eqz v5, :fav_zero
    const/4 v5, 0x1
    goto :fav_done
    :fav_zero
    const/4 v5, 0x0
    :fav_done
    sget-object v7, Lcom/liquidglass/music/MediaSessionHelper;->lastCoverBitmap:Landroid/graphics/Bitmap;
    move-object v4, v11
    move v6, v8
    invoke-static/range {v2 .. v7}, Lcom/liquidglass/music/MediaSessionHelper;->buildStateSig(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;IZLandroid/graphics/Bitmap;)Ljava/lang/String;
    move-result-object v9
    sget-object v10, Lcom/liquidglass/music/MediaSessionHelper;->lastNotifSig:Ljava/lang/String;
    invoke-virtual {v9, v10}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v10
    if-eqz v10, :store_notif_sig
    if-eqz v8, :skip_fg_jmp
    invoke-static {}, Lcom/liquidglass/music/VendorIslandHelper;->isHyperOs()Z
    move-result v10
    if-eqz v10, :skip_fg_jmp
    const/16 v10, 0x3e9
    invoke-static {v0, v10}, Lcom/liquidglass/music/VendorIslandHelper;->isNotificationActive(Landroid/content/Context;I)Z
    move-result v10
    if-nez v10, :skip_fg_jmp
    goto :store_notif_sig
    :skip_fg_jmp
    goto :skip_fg
    :store_notif_sig
    sput-object v9, Lcom/liquidglass/music/MediaSessionHelper;->lastNotifSig:Ljava/lang/String;
    goto :notif_sig_ready
    :must_build_notif
    sget-boolean v5, Lcom/liquidglass/music/NotifViewsHelper;->isFav:Z
    if-eqz v5, :fav_z2
    const/4 v5, 0x1
    goto :fav_d2
    :fav_z2
    const/4 v5, 0x0
    :fav_d2
    sget-object v7, Lcom/liquidglass/music/MediaSessionHelper;->lastCoverBitmap:Landroid/graphics/Bitmap;
    move-object v4, v11
    move v6, v8
    invoke-static/range {v2 .. v7}, Lcom/liquidglass/music/MediaSessionHelper;->buildStateSig(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;IZLandroid/graphics/Bitmap;)Ljava/lang/String;
    move-result-object v9
    sput-object v9, Lcom/liquidglass/music/MediaSessionHelper;->lastNotifSig:Ljava/lang/String;
    :notif_sig_ready

    sget v5, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v6, 0x1a
    if-lt v5, v6, :old_builder
    invoke-static {}, Lcom/liquidglass/music/VendorIslandHelper;->isHyperOs()Z
    move-result v5
    if-eqz v5, :std_media_ch
    const-string v6, "lgmp_hyper_media_v4"
    goto :mk_media_b
    :std_media_ch
    const-string v6, "liuli_media_silent_v3"
    :mk_media_b
    new-instance v5, Landroid/app/Notification$Builder;
    invoke-direct {v5, v0, v6}, Landroid/app/Notification$Builder;-><init>(Landroid/content/Context;Ljava/lang/String;)V
    const/4 v6, 0x0
    invoke-virtual {v5, v6}, Landroid/app/Notification$Builder;->setColorized(Z)Landroid/app/Notification$Builder;
    goto :builder_ready
    :old_builder
    new-instance v5, Landroid/app/Notification$Builder;
    invoke-direct {v5, v0}, Landroid/app/Notification$Builder;-><init>(Landroid/content/Context;)V
    :builder_ready

    invoke-virtual {v5, v2}, Landroid/app/Notification$Builder;->setContentTitle(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;
    invoke-virtual {v5, v11}, Landroid/app/Notification$Builder;->setContentText(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;

    sget v6, Lcom/liquidglass/music/NotifViewsHelper;->resSmallNote:I
    invoke-virtual {v5, v6}, Landroid/app/Notification$Builder;->setSmallIcon(I)Landroid/app/Notification$Builder;

    sget-object v6, Lcom/liquidglass/music/MediaSessionHelper;->lastCoverBitmap:Landroid/graphics/Bitmap;
    if-nez v6, :set_notif_large
    invoke-static {}, Lcom/liquidglass/music/VendorIslandHelper;->isVivo()Z
    move-result v7
    if-nez v7, :no_large_icon
    invoke-static {v0}, Lcom/liquidglass/music/VendorIslandHelper;->getOrCreateFallbackCoverBitmap(Landroid/content/Context;)Landroid/graphics/Bitmap;
    move-result-object v6
    if-eqz v6, :no_large_icon
    :set_notif_large
    invoke-virtual {v5, v6}, Landroid/app/Notification$Builder;->setLargeIcon(Landroid/graphics/Bitmap;)Landroid/app/Notification$Builder;
    :no_large_icon

    invoke-virtual {v5, v8}, Landroid/app/Notification$Builder;->setOngoing(Z)Landroid/app/Notification$Builder;
    const/4 v6, 0x0
    invoke-virtual {v5, v6}, Landroid/app/Notification$Builder;->setShowWhen(Z)Landroid/app/Notification$Builder;
    const/4 v6, 0x1
    invoke-virtual {v5, v6}, Landroid/app/Notification$Builder;->setOnlyAlertOnce(Z)Landroid/app/Notification$Builder;
    const/4 v6, 0x1
    invoke-virtual {v5, v6}, Landroid/app/Notification$Builder;->setVisibility(I)Landroid/app/Notification$Builder;
    const-string v6, "transport"
    invoke-virtual {v5, v6}, Landroid/app/Notification$Builder;->setCategory(Ljava/lang/String;)Landroid/app/Notification$Builder;

    # ID 1001 stays pure MediaStyle; dedicated Live Updates island notification is posted on ID 1002 via LiveIslandHelper

    # ContentIntent -> MainActivity
    new-instance v6, Landroid/content/Intent;
    const-class v7, Lcom/liquidglass/music/MainActivity;
    invoke-direct {v6, v0, v7}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V
    const/high16 v7, 0x20000000
    invoke-virtual {v6, v7}, Landroid/content/Intent;->setFlags(I)Landroid/content/Intent;
    const/4 v7, 0x0
    const/high16 v9, 0xc000000
    invoke-static {v0, v7, v6, v9}, Landroid/app/PendingIntent;->getActivity(Landroid/content/Context;ILandroid/content/Intent;I)Landroid/app/PendingIntent;
    move-result-object v6
    invoke-virtual {v5, v6}, Landroid/app/Notification$Builder;->setContentIntent(Landroid/app/PendingIntent;)Landroid/app/Notification$Builder;

    # Action 0: Favorite Heart (primary leftmost slot for 4/5-button cards)
    const-string v6, "com.liquidglass.music.ACTION_FAV"
    const/16 v7, 0x68
    invoke-static {v0, v6, v7}, Lcom/liquidglass/music/MediaSessionHelper;->makeActionPendingIntent(Landroid/content/Context;Ljava/lang/String;I)Landroid/app/PendingIntent;
    move-result-object v6
    sget-boolean v7, Lcom/liquidglass/music/NotifViewsHelper;->isFav:Z
    if-eqz v7, :act_fav_off
    sget v7, Lcom/liquidglass/music/NotifViewsHelper;->resFavOn:I
    goto :add_fav_act
    :act_fav_off
    sget v7, Lcom/liquidglass/music/NotifViewsHelper;->resFavOff:I
    :add_fav_act
    const-string v9, "\u559c\u6b22"
    invoke-virtual {v5, v7, v9, v6}, Landroid/app/Notification$Builder;->addAction(ILjava/lang/CharSequence;Landroid/app/PendingIntent;)Landroid/app/Notification$Builder;

    # Action 1: Prev
    const-string v6, "com.liquidglass.music.ACTION_PREV"
    const/16 v7, 0x65
    invoke-static {v0, v6, v7}, Lcom/liquidglass/music/MediaSessionHelper;->makeActionPendingIntent(Landroid/content/Context;Ljava/lang/String;I)Landroid/app/PendingIntent;
    move-result-object v6
    sget v7, Lcom/liquidglass/music/NotifViewsHelper;->resPrev:I
    const-string v9, "\u4e0a\u4e00\u9996"
    invoke-virtual {v5, v7, v9, v6}, Landroid/app/Notification$Builder;->addAction(ILjava/lang/CharSequence;Landroid/app/PendingIntent;)Landroid/app/Notification$Builder;

    # Action 2: Play/Pause (DEAD CENTER slot 3 of 5!)
    const-string v6, "com.liquidglass.music.ACTION_TOGGLE"
    const/16 v7, 0x66
    invoke-static {v0, v6, v7}, Lcom/liquidglass/music/MediaSessionHelper;->makeActionPendingIntent(Landroid/content/Context;Ljava/lang/String;I)Landroid/app/PendingIntent;
    move-result-object v6
    if-eqz v8, :act_play_lbl
    sget v7, Lcom/liquidglass/music/NotifViewsHelper;->resPause:I
    const-string v9, "\u6682\u505c"
    goto :add_toggle_act
    :act_play_lbl
    sget v7, Lcom/liquidglass/music/NotifViewsHelper;->resPlay:I
    const-string v9, "\u64ad\u653e"
    :add_toggle_act
    invoke-virtual {v5, v7, v9, v6}, Landroid/app/Notification$Builder;->addAction(ILjava/lang/CharSequence;Landroid/app/PendingIntent;)Landroid/app/Notification$Builder;

    # Action 3: Next
    const-string v6, "com.liquidglass.music.ACTION_NEXT"
    const/16 v7, 0x67
    invoke-static {v0, v6, v7}, Lcom/liquidglass/music/MediaSessionHelper;->makeActionPendingIntent(Landroid/content/Context;Ljava/lang/String;I)Landroid/app/PendingIntent;
    move-result-object v6
    sget v7, Lcom/liquidglass/music/NotifViewsHelper;->resNext:I
    const-string v9, "\u4e0b\u4e00\u9996"
    invoke-virtual {v5, v7, v9, v6}, Landroid/app/Notification$Builder;->addAction(ILjava/lang/CharSequence;Landroid/app/PendingIntent;)Landroid/app/Notification$Builder;

    # Action 4: Mode (rightmost slot)
    const-string v6, "com.liquidglass.music.ACTION_MODE"
    const/16 v7, 0x63
    invoke-static {v0, v6, v7}, Lcom/liquidglass/music/MediaSessionHelper;->makeActionPendingIntent(Landroid/content/Context;Ljava/lang/String;I)Landroid/app/PendingIntent;
    move-result-object v6
    sget v7, Lcom/liquidglass/music/NotifViewsHelper;->resMode:I
    const-string v9, "\u6a21\u5f0f"
    invoke-virtual {v5, v7, v9, v6}, Landroid/app/Notification$Builder;->addAction(ILjava/lang/CharSequence;Landroid/app/PendingIntent;)Landroid/app/Notification$Builder;

    # MediaStyle bound to MediaSession token (compact shows [1=Prev, 2=Play/Pause, 3=Next])
    new-instance v6, Landroid/app/Notification$MediaStyle;
    invoke-direct {v6}, Landroid/app/Notification$MediaStyle;-><init>()V
    invoke-virtual {v1}, Landroid/media/session/MediaSession;->getSessionToken()Landroid/media/session/MediaSession$Token;
    move-result-object v7
    invoke-virtual {v6, v7}, Landroid/app/Notification$MediaStyle;->setMediaSession(Landroid/media/session/MediaSession$Token;)Landroid/app/Notification$MediaStyle;
    const/4 v7, 0x3
    new-array v7, v7, [I
    fill-array-data v7, :compact_actions
    invoke-virtual {v6, v7}, Landroid/app/Notification$MediaStyle;->setShowActionsInCompactView([I)Landroid/app/Notification$MediaStyle;
    invoke-virtual {v5, v6}, Landroid/app/Notification$Builder;->setStyle(Landroid/app/Notification$Style;)Landroid/app/Notification$Builder;

    invoke-static {v5}, Lcom/liquidglass/music/VendorIslandHelper;->applyForegroundImmediate(Landroid/app/Notification$Builder;)V
    sget-object v2, Lcom/liquidglass/music/MediaSessionHelper;->lastTitle:Ljava/lang/String;
    if-nez v2, :raw_t_ok
    const-string v2, "LGMP"
    :raw_t_ok
    sget-object v3, Lcom/liquidglass/music/MediaSessionHelper;->lastArtist:Ljava/lang/String;
    if-nez v3, :raw_a_ok
    const-string v3, "LGMP"
    :raw_a_ok
    invoke-static {}, Lcom/liquidglass/music/VendorIslandHelper;->isHyperOs()Z
    move-result v6
    if-eqz v6, :after_hyper_media_share
    sget-object v6, Lcom/liquidglass/music/MediaSessionHelper;->lastMediaId:Ljava/lang/String;
    invoke-static {v5, v2, v3, v6}, Lcom/liquidglass/music/VendorIslandHelper;->attachHyperMediaShareToBuilder(Landroid/app/Notification$Builder;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    :after_hyper_media_share

    invoke-virtual {v5}, Landroid/app/Notification$Builder;->build()Landroid/app/Notification;
    move-result-object v6
    invoke-static {}, Lcom/liquidglass/music/VendorIslandHelper;->isHyperOs()Z
    move-result v7
    if-eqz v7, :after_post_hyper_share
    sget-object v7, Lcom/liquidglass/music/MediaSessionHelper;->lastMediaId:Ljava/lang/String;
    invoke-static {v6, v2, v3, v7}, Lcom/liquidglass/music/VendorIslandHelper;->attachHyperMediaShareToNotification(Landroid/app/Notification;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    :after_post_hyper_share
    sput-object v6, Lcom/liquidglass/music/MediaSessionHelper;->lastNotification:Landroid/app/Notification;

    const-string v7, "notification"
    invoke-virtual {v0, v7}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v7
    check-cast v7, Landroid/app/NotificationManager;
    if-eqz v7, :skip_notify
    const/16 v9, 0x3e9
    invoke-virtual {v7, v9, v6}, Landroid/app/NotificationManager;->notify(ILandroid/app/Notification;)V
    :skip_notify

    # Now that StatusBarNotification 1001 is posted in NotificationManager, commit deferred HyperOS PlaybackState + setActive(true)!
    sget-object v7, Lcom/liquidglass/music/MediaSessionHelper;->pendingHyperState:Landroid/media/session/PlaybackState;
    if-eqz v7, :after_deferred_hyper_pb
    const/4 v9, 0x0
    sput-object v9, Lcom/liquidglass/music/MediaSessionHelper;->pendingHyperState:Landroid/media/session/PlaybackState;
    invoke-virtual {v1, v7}, Landroid/media/session/MediaSession;->setPlaybackState(Landroid/media/session/PlaybackState;)V
    const/4 v7, 0x1
    invoke-virtual {v1, v7}, Landroid/media/session/MediaSession;->setActive(Z)V
    :after_deferred_hyper_pb

    if-eqz v8, :on_paused_fg
    sget-boolean v7, Lcom/liquidglass/music/MediaSessionHelper;->forceFreshAlert:Z
    if-nez v7, :do_fg_promote
    sget-boolean v7, Lcom/liquidglass/music/MediaPlaybackService;->isRunning:Z
    if-nez v7, :chk_hyper_fgs_sync
    goto :do_fg_promote
    :chk_hyper_fgs_sync
    sget-boolean v7, Lcom/liquidglass/music/MediaSessionHelper;->nativeCardLyricEnabled:Z
    if-eqz v7, :chk_hyper_is_os
    goto :skip_fg
    :chk_hyper_is_os
    invoke-static {}, Lcom/liquidglass/music/VendorIslandHelper;->isHyperOs()Z
    move-result v7
    if-eqz v7, :skip_fg
    :do_fg_promote
    const/4 v7, 0x0
    sput-boolean v7, Lcom/liquidglass/music/MediaSessionHelper;->forceFreshAlert:Z
    new-instance v7, Landroid/content/Intent;
    const-class v9, Lcom/liquidglass/music/MediaPlaybackService;
    invoke-direct {v7, v0, v9}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V
    :try_fg_start
    sget v9, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v10, 0x1a
    if-lt v9, v10, :legacy_start_svc
    sget-boolean v9, Lcom/liquidglass/music/MediaPlaybackService;->isRunning:Z
    if-nez v9, :legacy_start_svc
    const-string v9, "EXTRA_FGS"
    const/4 v10, 0x1
    invoke-virtual {v7, v9, v10}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Z)Landroid/content/Intent;
    invoke-virtual {v0, v7}, Landroid/content/Context;->startForegroundService(Landroid/content/Intent;)Landroid/content/ComponentName;
    goto :skip_fg
    :legacy_start_svc
    invoke-virtual {v0, v7}, Landroid/content/Context;->startService(Landroid/content/Intent;)Landroid/content/ComponentName;
    :try_fg_end
    .catch Ljava/lang/Throwable; {:try_fg_start .. :try_fg_end} :catch_fg
    goto :skip_fg
    :catch_fg
    move-exception v9
    :try_fgs_fallback
    sget v9, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v10, 0x1a
    if-lt v9, v10, :skip_fg
    const-string v9, "EXTRA_FGS"
    const/4 v10, 0x1
    invoke-virtual {v7, v9, v10}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Z)Landroid/content/Intent;
    invoke-virtual {v0, v7}, Landroid/content/Context;->startForegroundService(Landroid/content/Intent;)Landroid/content/ComponentName;
    :try_fgs_end
    .catch Ljava/lang/Throwable; {:try_fgs_fallback .. :try_fgs_end} :catch_fgs
    goto :skip_fg
    :catch_fgs
    move-exception v9
    goto :skip_fg

    :on_paused_fg
    invoke-static {}, Lcom/liquidglass/music/VendorIslandHelper;->isVivo()Z
    move-result v7
    if-nez v7, :skip_fg
    sget-boolean v7, Lcom/liquidglass/music/MediaPlaybackService;->isRunning:Z
    if-eqz v7, :skip_fg
    :try_stop_fg
    new-instance v7, Landroid/content/Intent;
    const-class v9, Lcom/liquidglass/music/MediaPlaybackService;
    invoke-direct {v7, v0, v9}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V
    const-string v9, "ACTION_STOP_FG"
    invoke-virtual {v7, v9}, Landroid/content/Intent;->setAction(Ljava/lang/String;)Landroid/content/Intent;
    invoke-virtual {v0, v7}, Landroid/content/Context;->startService(Landroid/content/Intent;)Landroid/content/ComponentName;
    :try_stop_fg_end
    .catch Ljava/lang/Throwable; {:try_stop_fg .. :try_stop_fg_end} :skip_fg
    :skip_fg
    # Dual-channel Android 16/17 Live Updates (OriginOS 7 Atomic Island) on ID 1002
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->getInterpolatedPosMs()J
    move-result-wide v6
    long-to-int v6, v6
    sget-object v4, Lcom/liquidglass/music/MediaSessionHelper;->lastLyric:Ljava/lang/String;
    sget-object v5, Lcom/liquidglass/music/MediaSessionHelper;->lastCoverBitmap:Landroid/graphics/Bitmap;
    sget v7, Lcom/liquidglass/music/MediaSessionHelper;->lastDurMs:I
    move-object v1, v2
    move-object v2, v3
    move-object v3, v4
    move-object v4, v5
    move v5, v8
    invoke-static/range {v0 .. v7}, Lcom/liquidglass/music/LiveIslandHelper;->updateIsland(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Landroid/graphics/Bitmap;ZII)V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_all
    return-void
    :catch_all
    move-exception v0
    return-void

    :compact_actions
    .array-data 4
        0x1
        0x2
        0x3
    .end array-data
.end method
