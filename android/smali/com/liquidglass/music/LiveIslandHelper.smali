.class public Lcom/liquidglass/music/LiveIslandHelper;
.super Ljava/lang/Object;

.field public static atomicIslandEnabled:Z
.field public static lastPromotable:Z
.field private static channelReady:Z
.field private static isPosted:Z
.field private static lastLiveSig:Ljava/lang/String;

.method static constructor <clinit>()V
    .locals 1
    const/4 v0, 0x0
    sput-boolean v0, Lcom/liquidglass/music/LiveIslandHelper;->atomicIslandEnabled:Z
    sput-boolean v0, Lcom/liquidglass/music/LiveIslandHelper;->lastPromotable:Z
    sput-boolean v0, Lcom/liquidglass/music/LiveIslandHelper;->channelReady:Z
    sput-boolean v0, Lcom/liquidglass/music/LiveIslandHelper;->isPosted:Z
    return-void
.end method

.method public constructor <init>()V
    .locals 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    return-void
.end method

.method public static setEnabled(Z)V
    .locals 1
    sget-boolean v0, Lcom/liquidglass/music/LiveIslandHelper;->atomicIslandEnabled:Z
    if-eq v0, p0, :done
    sput-boolean p0, Lcom/liquidglass/music/LiveIslandHelper;->atomicIslandEnabled:Z
    const/4 v0, 0x0
    sput-object v0, Lcom/liquidglass/music/LiveIslandHelper;->lastLiveSig:Ljava/lang/String;
    sget-object v0, Lcom/liquidglass/music/MediaSessionHelper;->lastTitle:Ljava/lang/String;
    if-eqz v0, :done
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->refreshSessionAndNotification()V
    :done
    return-void
.end method

.method public static ensureChannel(Landroid/content/Context;)V
    .locals 5
    :try_start
    sget-boolean v0, Lcom/liquidglass/music/LiveIslandHelper;->channelReady:Z
    if-eqz v0, :do_init
    return-void
    :do_init
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1a
    if-lt v0, v1, :mark_done
    new-instance v0, Landroid/app/NotificationChannel;
    const-string v1, "liuli_live_island_v1"
    const-string v2, "\u539f\u5b50\u5c9b\u5b9e\u51b5\u64ad\u653e"
    const/4 v3, 0x3
    invoke-direct {v0, v1, v2, v3}, Landroid/app/NotificationChannel;-><init>(Ljava/lang/String;Ljava/lang/CharSequence;I)V
    const/4 v1, 0x0
    invoke-virtual {v0, v1}, Landroid/app/NotificationChannel;->setShowBadge(Z)V
    invoke-virtual {v0, v1}, Landroid/app/NotificationChannel;->enableVibration(Z)V
    const/4 v1, 0x0
    const/4 v2, 0x0
    invoke-virtual {v0, v1, v2}, Landroid/app/NotificationChannel;->setSound(Landroid/net/Uri;Landroid/media/AudioAttributes;)V
    const/4 v1, 0x1
    invoke-virtual {v0, v1}, Landroid/app/NotificationChannel;->setLockscreenVisibility(I)V
    const-string v1, "notification"
    invoke-virtual {p0, v1}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v1
    check-cast v1, Landroid/app/NotificationManager;
    if-eqz v1, :mark_done
    invoke-virtual {v1, v0}, Landroid/app/NotificationManager;->createNotificationChannel(Landroid/app/NotificationChannel;)V

    new-instance v0, Landroid/app/NotificationChannel;
    const-string v2, "lgmp_hyper_focus_v2"
    const-string v3, "\u8d85\u7ea7\u5c9b\u5b9e\u65f6\u6b4c\u8bcd"
    const/4 v4, 0x4
    invoke-direct {v0, v2, v3, v4}, Landroid/app/NotificationChannel;-><init>(Ljava/lang/String;Ljava/lang/CharSequence;I)V
    const/4 v2, 0x0
    invoke-virtual {v0, v2}, Landroid/app/NotificationChannel;->setShowBadge(Z)V
    invoke-virtual {v0, v2}, Landroid/app/NotificationChannel;->enableVibration(Z)V
    const/4 v2, 0x0
    const/4 v3, 0x0
    invoke-virtual {v0, v2, v3}, Landroid/app/NotificationChannel;->setSound(Landroid/net/Uri;Landroid/media/AudioAttributes;)V
    const/4 v2, 0x1
    invoke-virtual {v0, v2}, Landroid/app/NotificationChannel;->setLockscreenVisibility(I)V
    invoke-virtual {v1, v0}, Landroid/app/NotificationManager;->createNotificationChannel(Landroid/app/NotificationChannel;)V

    new-instance v0, Landroid/app/NotificationChannel;
    const-string v2, "lgmp_hyper_live_v4"
    const-string v3, "\u8d85\u7ea7\u5c9b\u5b9e\u65f6\u901a\u77e5\u6b4c\u8bcd"
    const/4 v4, 0x4
    invoke-direct {v0, v2, v3, v4}, Landroid/app/NotificationChannel;-><init>(Ljava/lang/String;Ljava/lang/CharSequence;I)V
    const/4 v2, 0x0
    invoke-virtual {v0, v2}, Landroid/app/NotificationChannel;->setShowBadge(Z)V
    invoke-virtual {v0, v2}, Landroid/app/NotificationChannel;->enableVibration(Z)V
    const/4 v2, 0x0
    const/4 v3, 0x0
    invoke-virtual {v0, v2, v3}, Landroid/app/NotificationChannel;->setSound(Landroid/net/Uri;Landroid/media/AudioAttributes;)V
    const/4 v2, 0x1
    invoke-virtual {v0, v2}, Landroid/app/NotificationChannel;->setLockscreenVisibility(I)V
    invoke-virtual {v1, v0}, Landroid/app/NotificationManager;->createNotificationChannel(Landroid/app/NotificationChannel;)V
    :mark_done
    const/4 v0, 0x1
    sput-boolean v0, Lcom/liquidglass/music/LiveIslandHelper;->channelReady:Z
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_all
    return-void
    :catch_all
    move-exception v0
    return-void
.end method

.method private static applyProgressAndPromotion(Landroid/app/Notification$Builder;Ljava/lang/String;II)V
    .locals 7
    :try_extra
    new-instance v0, Landroid/os/Bundle;
    invoke-direct {v0}, Landroid/os/Bundle;-><init>()V
    const-string v1, "android.requestPromotedOngoing"
    const/4 v2, 0x1
    invoke-virtual {v0, v1, v2}, Landroid/os/Bundle;->putBoolean(Ljava/lang/String;Z)V
    invoke-virtual {p0, v0}, Landroid/app/Notification$Builder;->addExtras(Landroid/os/Bundle;)Landroid/app/Notification$Builder;
    :try_extra_end
    .catch Ljava/lang/Throwable; {:try_extra .. :try_extra_end} :catch_extra
    goto :step_promoted
    :catch_extra
    move-exception v0

    :step_promoted
    :try_p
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
    sget-object v6, Ljava/lang/Boolean;->TRUE:Ljava/lang/Boolean;
    aput-object v6, v5, v3
    invoke-virtual {v4, p0, v5}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;
    :try_p_end
    .catch Ljava/lang/Throwable; {:try_p .. :try_p_end} :catch_p
    goto :step_short
    :catch_p
    move-exception v0

    :step_short
    :try_s
    if-eqz p1, :step_prog
    invoke-virtual {p1}, Ljava/lang/String;->trim()Ljava/lang/String;
    move-result-object p1
    invoke-virtual {p1}, Ljava/lang/String;->length()I
    move-result v1
    if-lez v1, :step_prog
    const/4 v2, 0x7
    invoke-static {p1, v2}, Lcom/liquidglass/music/VendorIslandHelper;->safePrefixChars(Ljava/lang/String;I)Ljava/lang/String;
    move-result-object p1
    :len_ok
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
    :try_s_end
    .catch Ljava/lang/Throwable; {:try_s .. :try_s_end} :catch_s
    goto :step_prog
    :catch_s
    move-exception v0

    :step_prog
    if-lez p3, :done
    int-to-long v0, p2
    const-wide/16 v2, 0x64
    mul-long/2addr v0, v2
    int-to-long v2, p3
    div-long/2addr v0, v2
    long-to-int v6, v0
    if-gez v6, :chk_100
    const/4 v6, 0x0
    :chk_100
    const/16 v0, 0x64
    if-le v6, v0, :pct_ok
    const/16 v6, 0x64
    :pct_ok

    :try_ps
    const-string v0, "android.app.Notification$ProgressStyle"
    invoke-static {v0}, Ljava/lang/Class;->forName(Ljava/lang/String;)Ljava/lang/Class;
    move-result-object v0
    invoke-virtual {v0}, Ljava/lang/Class;->newInstance()Ljava/lang/Object;
    move-result-object v1

    const/4 v2, 0x1
    new-array v3, v2, [Ljava/lang/Class;
    const/4 v4, 0x0
    sget-object v5, Ljava/lang/Integer;->TYPE:Ljava/lang/Class;
    aput-object v5, v3, v4
    const-string v5, "setProgress"
    invoke-virtual {v0, v5, v3}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;
    move-result-object v3
    new-array v5, v2, [Ljava/lang/Object;
    invoke-static {v6}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;
    move-result-object v2
    aput-object v2, v5, v4
    invoke-virtual {v3, v1, v5}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;

    const/4 v2, 0x1
    new-array v3, v2, [Ljava/lang/Class;
    sget-object v5, Ljava/lang/Boolean;->TYPE:Ljava/lang/Class;
    aput-object v5, v3, v4
    const-string v5, "setStyledByProgress"
    invoke-virtual {v0, v5, v3}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;
    move-result-object v3
    new-array v5, v2, [Ljava/lang/Object;
    sget-object v2, Ljava/lang/Boolean;->TRUE:Ljava/lang/Boolean;
    aput-object v2, v5, v4
    invoke-virtual {v3, v1, v5}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;

    check-cast v1, Landroid/app/Notification$Style;
    invoke-virtual {p0, v1}, Landroid/app/Notification$Builder;->setStyle(Landroid/app/Notification$Style;)Landroid/app/Notification$Builder;
    return-void
    :try_ps_end
    .catch Ljava/lang/Throwable; {:try_ps .. :try_ps_end} :catch_ps

    :catch_ps
    move-exception v0
    const/16 v1, 0x64
    const/4 v2, 0x0
    invoke-virtual {p0, v1, v6, v2}, Landroid/app/Notification$Builder;->setProgress(IIZ)Landroid/app/Notification$Builder;

    :done
    return-void
.end method

.method private static recordPromotableAndPost(Landroid/app/NotificationManager;Landroid/app/Notification;)V
    .locals 5
    if-eqz p0, :done
    if-eqz p1, :done
    :try_chk
    invoke-virtual {p1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;
    move-result-object v0
    const/4 v1, 0x0
    new-array v2, v1, [Ljava/lang/Class;
    const-string v3, "hasPromotableCharacteristics"
    invoke-virtual {v0, v3, v2}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;
    move-result-object v0
    new-array v1, v1, [Ljava/lang/Object;
    invoke-virtual {v0, p1, v1}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;
    move-result-object v0
    check-cast v0, Ljava/lang/Boolean;
    invoke-virtual {v0}, Ljava/lang/Boolean;->booleanValue()Z
    move-result v0
    sput-boolean v0, Lcom/liquidglass/music/LiveIslandHelper;->lastPromotable:Z
    :try_chk_end
    .catch Ljava/lang/Throwable; {:try_chk .. :try_chk_end} :do_post
    :do_post
    const/4 v0, 0x1
    sput-boolean v0, Lcom/liquidglass/music/LiveIslandHelper;->isPosted:Z
    const/16 v0, 0x3ea
    invoke-virtual {p0, v0, p1}, Landroid/app/NotificationManager;->notify(ILandroid/app/Notification;)V
    :done
    return-void
.end method

# .locals 7 (v0..v6) + 8 params (p0=v7..p7=v14) => 15 registers total!
.method private static calcPct(II)I
    .locals 4
    const/4 v0, 0x0
    if-lez p1, :ret
    int-to-long v0, p0
    const-wide/16 v2, 0x64
    mul-long/2addr v0, v2
    int-to-long v2, p1
    div-long/2addr v0, v2
    long-to-int v0, v0
    if-gez v0, :chk100
    const/4 v0, 0x0
    :chk100
    const/16 v1, 0x64
    if-le v0, v1, :ret
    move v0, v1
    :ret
    return v0
.end method

.method public static updateIsland(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Landroid/graphics/Bitmap;ZII)V
    .locals 7
    :try_start
    if-nez p0, :has_ctx
    return-void
    :has_ctx
    invoke-static {}, Lcom/liquidglass/music/VendorIslandHelper;->isVivo()Z
    move-result v1
    if-nez v1, :chk_cancel_needed

    invoke-static {}, Lcom/liquidglass/music/VendorIslandHelper;->isHyperOs()Z
    move-result v1
    if-eqz v1, :not_hyper

    # On Xiaomi HyperOS:
    # 1) If Shizuku XMSF bypass (or forced Focus V3 / HyperOS 2 Focus) is active -> use ID 1003 HyperIslandLyricService!
    invoke-static {p0}, Lcom/liquidglass/music/VendorIslandHelper;->shouldUseHyperFocusV3(Landroid/content/Context;)Z
    move-result v1
    if-eqz v1, :hyper_live_1002
    invoke-static {p0, p5, p6, p7}, Lcom/liquidglass/music/HyperIslandLyricService;->publishOrStop(Landroid/content/Context;ZII)V
    sget-boolean v1, Lcom/liquidglass/music/LiveIslandHelper;->isPosted:Z
    if-eqz v1, :hyper_ret_early
    const-string v0, "notification"
    invoke-virtual {p0, v0}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v0
    check-cast v0, Landroid/app/NotificationManager;
    if-eqz v0, :hyper_clr_flag
    const/16 v1, 0x3ea
    invoke-virtual {v0, v1}, Landroid/app/NotificationManager;->cancel(I)V
    :hyper_clr_flag
    const/4 v1, 0x0
    sput-boolean v1, Lcom/liquidglass/music/LiveIslandHelper;->isPosted:Z
    const/4 v1, 0x0
    sput-object v1, Lcom/liquidglass/music/LiveIslandHelper;->lastLiveSig:Ljava/lang/String;
    :hyper_ret_early
    return-void

    # 2) Stock Zero-Root / Zero-Shizuku HyperOS 3 -> Stop ID 1003 and post Pure Android 16 Live Updates ("实时通知") on ID 1002!
    :hyper_live_1002
    invoke-static {p0}, Lcom/liquidglass/music/HyperIslandLyricService;->stopCleanly(Landroid/content/Context;)V
    sget-boolean v1, Lcom/liquidglass/music/LiveIslandHelper;->atomicIslandEnabled:Z
    if-eqz v1, :hyper_cancel_1002
    if-nez p5, :hyper_post_1002
    :hyper_cancel_1002
    sget-boolean v1, Lcom/liquidglass/music/LiveIslandHelper;->isPosted:Z
    if-eqz v1, :hyper_noop_ret
    const-string v0, "notification"
    invoke-virtual {p0, v0}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v0
    check-cast v0, Landroid/app/NotificationManager;
    if-eqz v0, :hyper_clr_only
    const/16 v1, 0x3ea
    invoke-virtual {v0, v1}, Landroid/app/NotificationManager;->cancel(I)V
    :hyper_clr_only
    const/4 v1, 0x0
    sput-boolean v1, Lcom/liquidglass/music/LiveIslandHelper;->isPosted:Z
    const/4 v1, 0x0
    sput-object v1, Lcom/liquidglass/music/LiveIslandHelper;->lastLiveSig:Ljava/lang/String;
    :hyper_noop_ret
    return-void

    :hyper_post_1002
    const-string v0, "notification"
    invoke-virtual {p0, v0}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v0
    check-cast v0, Landroid/app/NotificationManager;
    if-eqz v0, :hyper_noop_ret

    # Compute dedup signature (title|artist|lyric|nextLyric|pct|coverGenId) + self-heal if 1002 not active!
    const/4 v1, 0x0
    if-lez p7, :h_pct_ok
    int-to-long v2, p6
    const-wide/16 v4, 0x64
    mul-long/2addr v2, v4
    int-to-long v4, p7
    div-long/2addr v2, v4
    long-to-int v1, v2
    :h_pct_ok
    new-instance v2, Ljava/lang/StringBuilder;
    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V
    invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    const/16 v3, 0x7c
    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;
    invoke-virtual {v2, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;
    sget-object v4, Lcom/liquidglass/music/MediaSessionHelper;->lastNextLyric:Ljava/lang/String;
    invoke-virtual {v2, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;
    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;
    if-eqz p4, :h_no_bmp_gen
    invoke-virtual {p4}, Landroid/graphics/Bitmap;->getGenerationId()I
    move-result v1
    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    :h_no_bmp_gen
    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v1
    sget-object v2, Lcom/liquidglass/music/LiveIslandHelper;->lastLiveSig:Ljava/lang/String;
    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v2
    if-eqz v2, :h_do_build
    const/16 v2, 0x3ea
    invoke-static {p0, v2}, Lcom/liquidglass/music/VendorIslandHelper;->isNotificationActive(Landroid/content/Context;I)Z
    move-result v2
    if-nez v2, :hyper_noop_ret

    :h_do_build
    sput-object v1, Lcom/liquidglass/music/LiveIslandHelper;->lastLiveSig:Ljava/lang/String;
    move-object v1, p0
    move-object v2, p1
    move-object v3, p2
    move-object v4, p3
    move-object v5, p4
    move v6, p6
    # Use invoke-static/range by moving into contiguous registers? Let's shift p0..p4,p6,p7 cleanly:
    # Wait: p0=v7, p1=v8, p2=v9, p3=v10, p4=v11, p5=v12, p6=v13, p7=v14!
    # Look: v1=p0, v2=p1, v3=p2, v4=p3, v5=p4, v6=p6 — we need 7 args (ctx, title, artist, lyric, bmp, posMs, durMs)!
    # Even simpler: put p4..p7 in v5..v7? No, we have v1..v6 + v7=p0! Wait: if v1..v6 + p0..p7:
    # Let's check: p0=v7, p1=v8, p2=v9, p3=v10, p4=v11, p5=v12(Z), p6=v13(posMs), p7=v14(durMs).
    # If we overwrite v12 (p5, no longer needed!) with p6 (v13) and v13 with p7 (v14), then v7..v13 = (p0, p1, p2, p3, p4, posMs, durMs)!!
    move v12, p6
    move v13, p7
    invoke-static/range {v7 .. v13}, Lcom/liquidglass/music/VendorIslandHelper;->buildHyperLiveUpdateNotification(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Landroid/graphics/Bitmap;II)Landroid/app/Notification;
    move-result-object v2
    if-eqz v2, :hyper_noop_ret
    invoke-static {v0, v2}, Lcom/liquidglass/music/LiveIslandHelper;->recordPromotableAndPost(Landroid/app/NotificationManager;Landroid/app/Notification;)V
    return-void

    :not_hyper
    # Fast 0-IPC exit when disabled/paused and notification 1002 is not posted!
    sget-boolean v1, Lcom/liquidglass/music/LiveIslandHelper;->atomicIslandEnabled:Z
    if-eqz v1, :chk_cancel_needed
    if-nez p5, :need_nm_for_build
    :chk_cancel_needed
    sget-boolean v1, Lcom/liquidglass/music/LiveIslandHelper;->isPosted:Z
    if-eqz v1, :noop_ret
    const-string v0, "notification"
    invoke-virtual {p0, v0}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v0
    check-cast v0, Landroid/app/NotificationManager;
    if-eqz v0, :clr_posted_only
    const/16 v1, 0x3ea
    invoke-virtual {v0, v1}, Landroid/app/NotificationManager;->cancel(I)V
    :clr_posted_only
    const/4 v1, 0x0
    sput-boolean v1, Lcom/liquidglass/music/LiveIslandHelper;->isPosted:Z
    :noop_ret
    return-void

    :need_nm_for_build
    const-string v0, "notification"
    invoke-virtual {p0, v0}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v0
    check-cast v0, Landroid/app/NotificationManager;
    if-nez v0, :build_it
    return-void

    :build_it
    invoke-static {p0}, Lcom/liquidglass/music/LiveIslandHelper;->ensureChannel(Landroid/content/Context;)V

    sget v1, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v2, 0x1a
    if-lt v1, v2, :old_b
    const-string v2, "liuli_live_island_v1"
    new-instance v1, Landroid/app/Notification$Builder;
    invoke-direct {v1, p0, v2}, Landroid/app/Notification$Builder;-><init>(Landroid/content/Context;Ljava/lang/String;)V
    goto :b_ready
    :old_b
    new-instance v1, Landroid/app/Notification$Builder;
    invoke-direct {v1, p0}, Landroid/app/Notification$Builder;-><init>(Landroid/content/Context;)V
    :b_ready

    move-object v2, p1
    move-object v3, p1
    move-object v4, p2
    if-eqz p3, :apply_titles
    invoke-virtual {p3}, Ljava/lang/String;->trim()Ljava/lang/String;
    move-result-object v5
    invoke-virtual {v5}, Ljava/lang/String;->length()I
    move-result v6
    if-lez v6, :apply_titles
    move-object v2, v5
    move-object v3, v5
    new-instance v5, Ljava/lang/StringBuilder;
    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V
    invoke-virtual {v5, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    const-string v6, " \u00b7 "
    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v5, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v4
    invoke-virtual {v1, p2}, Landroid/app/Notification$Builder;->setSubText(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;
    :apply_titles
    invoke-virtual {v1, v2}, Landroid/app/Notification$Builder;->setContentTitle(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;
    invoke-virtual {v1, v4}, Landroid/app/Notification$Builder;->setContentText(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;

    sget v2, Lcom/liquidglass/music/NotifViewsHelper;->resSmallNote:I
    invoke-virtual {v1, v2}, Landroid/app/Notification$Builder;->setSmallIcon(I)Landroid/app/Notification$Builder;

    # On ColorOS Fluid Cloud, render live 96x96 circular progress-ring SmallIcon! (Preserves v3 String!)
    invoke-static {}, Lcom/liquidglass/music/VendorIslandHelper;->isColorOs()Z
    move-result v2
    if-eqz v2, :after_coloros_ring
    if-lez p7, :after_coloros_ring
    invoke-static {p6, p7}, Lcom/liquidglass/music/LiveIslandHelper;->calcPct(II)I
    move-result v2
    invoke-static {v2}, Lcom/liquidglass/music/VendorIslandHelper;->buildColorOsProgressRingIcon(I)Landroid/graphics/drawable/Icon;
    move-result-object v2
    if-eqz v2, :after_coloros_ring
    invoke-virtual {v1, v2}, Landroid/app/Notification$Builder;->setSmallIcon(Landroid/graphics/drawable/Icon;)Landroid/app/Notification$Builder;
    :after_coloros_ring
    if-eqz p4, :no_bmp
    invoke-virtual {v1, p4}, Landroid/app/Notification$Builder;->setLargeIcon(Landroid/graphics/Bitmap;)Landroid/app/Notification$Builder;
    :no_bmp

    const/4 v2, 0x1
    invoke-virtual {v1, v2}, Landroid/app/Notification$Builder;->setOngoing(Z)Landroid/app/Notification$Builder;
    invoke-virtual {v1, v2}, Landroid/app/Notification$Builder;->setOnlyAlertOnce(Z)Landroid/app/Notification$Builder;
    invoke-virtual {v1, v2}, Landroid/app/Notification$Builder;->setVisibility(I)Landroid/app/Notification$Builder;
    const-string v2, "progress"
    invoke-virtual {v1, v2}, Landroid/app/Notification$Builder;->setCategory(Ljava/lang/String;)Landroid/app/Notification$Builder;

    new-instance v2, Landroid/content/Intent;
    const-class v4, Lcom/liquidglass/music/MainActivity;
    invoke-direct {v2, p0, v4}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V
    const/high16 v4, 0x20000000
    invoke-virtual {v2, v4}, Landroid/content/Intent;->setFlags(I)Landroid/content/Intent;
    const/4 v4, 0x1
    const/high16 v5, 0xc000000
    invoke-static {p0, v4, v2, v5}, Landroid/app/PendingIntent;->getActivity(Landroid/content/Context;ILandroid/content/Intent;I)Landroid/app/PendingIntent;
    move-result-object v2
    invoke-virtual {v1, v2}, Landroid/app/Notification$Builder;->setContentIntent(Landroid/app/PendingIntent;)Landroid/app/Notification$Builder;

    const-string v2, "com.liquidglass.music.ACTION_PREV"
    const/16 v4, 0x71
    invoke-static {p0, v2, v4}, Lcom/liquidglass/music/MediaSessionHelper;->makeActionPendingIntent(Landroid/content/Context;Ljava/lang/String;I)Landroid/app/PendingIntent;
    move-result-object v2
    const v4, 0x01080025
    const-string v5, "\u4e0a\u4e00\u9996"
    invoke-virtual {v1, v4, v5, v2}, Landroid/app/Notification$Builder;->addAction(ILjava/lang/CharSequence;Landroid/app/PendingIntent;)Landroid/app/Notification$Builder;

    const-string v2, "com.liquidglass.music.ACTION_TOGGLE"
    const/16 v4, 0x72
    invoke-static {p0, v2, v4}, Lcom/liquidglass/music/MediaSessionHelper;->makeActionPendingIntent(Landroid/content/Context;Ljava/lang/String;I)Landroid/app/PendingIntent;
    move-result-object v2
    const v4, 0x01080023
    const-string v5, "\u6682\u505c"
    invoke-virtual {v1, v4, v5, v2}, Landroid/app/Notification$Builder;->addAction(ILjava/lang/CharSequence;Landroid/app/PendingIntent;)Landroid/app/Notification$Builder;

    const-string v2, "com.liquidglass.music.ACTION_NEXT"
    const/16 v4, 0x73
    invoke-static {p0, v2, v4}, Lcom/liquidglass/music/MediaSessionHelper;->makeActionPendingIntent(Landroid/content/Context;Ljava/lang/String;I)Landroid/app/PendingIntent;
    move-result-object v2
    const v4, 0x01080022
    const-string v5, "\u4e0b\u4e00\u9996"
    invoke-virtual {v1, v4, v5, v2}, Landroid/app/Notification$Builder;->addAction(ILjava/lang/CharSequence;Landroid/app/PendingIntent;)Landroid/app/Notification$Builder;

    invoke-static {v1, v3, p6, p7}, Lcom/liquidglass/music/LiveIslandHelper;->applyProgressAndPromotion(Landroid/app/Notification$Builder;Ljava/lang/String;II)V

    invoke-virtual {v1}, Landroid/app/Notification$Builder;->build()Landroid/app/Notification;
    move-result-object v2
    invoke-static {v0, v2}, Lcom/liquidglass/music/LiveIslandHelper;->recordPromotableAndPost(Landroid/app/NotificationManager;Landroid/app/Notification;)V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_all
    return-void
    :catch_all
    move-exception v0
    return-void
.end method

.method public static getStatusString(Landroid/content/Context;)Ljava/lang/String;
    .locals 5
    :try_start
    invoke-static {}, Lcom/liquidglass/music/VendorIslandHelper;->detectRomFamily()I
    move-result v0
    const/4 v1, 0x1
    if-ne v0, v1, :chk_hyper_st
    const-string v0, "vivo_native"
    return-object v0

    :chk_hyper_st
    const/4 v1, 0x2
    if-ne v0, v1, :chk_std_st
    invoke-static {p0}, Lcom/liquidglass/music/VendorIslandHelper;->areNotificationsEnabledSafe(Landroid/content/Context;)Z
    move-result v0
    if-eqz v0, :ret_denied

    invoke-static {}, Lcom/liquidglass/music/ShizukuHelper;->checkSelfPermission()Z
    move-result v0
    if-nez v0, :hyper_shizuku_ok

    invoke-static {}, Lcom/liquidglass/music/ShizukuHelper;->isRunning()Z
    move-result v0
    if-nez v0, :hyper_need_shizuku

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x24
    if-lt v0, v1, :hyper_os2_chk
    invoke-static {p0}, Lcom/liquidglass/music/VendorIslandHelper;->canPostPromotedOngoing(Landroid/content/Context;)Z
    move-result v0
    if-eqz v0, :hyper_promo_off
    const-string v0, "hyperos3_live_ready"
    return-object v0
    :hyper_promo_off
    const-string v0, "hyperos3_promo_off"
    return-object v0

    :hyper_os2_chk
    invoke-static {p0}, Lcom/liquidglass/music/VendorIslandHelper;->hasHyperFocusPermission(Landroid/content/Context;)Z
    move-result v0
    if-nez v0, :hyper_focus_ok
    :ret_denied
    const-string v0, "denied"
    return-object v0
    :hyper_need_shizuku
    const-string v0, "shizuku_unauth"
    return-object v0
    :hyper_shizuku_ok
    const-string v0, "hyperos3_shizuku_ready"
    return-object v0
    :hyper_focus_ok
    const-string v0, "hyperos3_ready"
    return-object v0

    :chk_std_st
    const-string v0, "notification"
    invoke-virtual {p0, v0}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v0
    check-cast v0, Landroid/app/NotificationManager;
    if-nez v0, :has_nm
    const-string v0, "unsupported"
    return-object v0
    :has_nm
    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;
    move-result-object v1
    const/4 v2, 0x0
    new-array v3, v2, [Ljava/lang/Class;
    const-string v4, "canPostPromotedNotifications"
    invoke-virtual {v1, v4, v3}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;
    move-result-object v1
    new-array v2, v2, [Ljava/lang/Object;
    invoke-virtual {v1, v0, v2}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;
    move-result-object v0
    check-cast v0, Ljava/lang/Boolean;
    invoke-virtual {v0}, Ljava/lang/Boolean;->booleanValue()Z
    move-result v0
    if-eqz v0, :denied
    sget-boolean v1, Lcom/liquidglass/music/LiveIslandHelper;->lastPromotable:Z
    if-eqz v1, :granted_idle
    const-string v0, "active"
    return-object v0
    :granted_idle
    const-string v0, "granted"
    return-object v0
    :denied
    const-string v0, "denied"
    return-object v0
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_all
    :catch_all
    move-exception v0
    const-string v0, "legacy"
    return-object v0
.end method

.method public static openPromotionSettings(Landroid/app/Activity;)V
    .locals 4
    invoke-virtual {p0}, Landroid/content/Context;->getPackageName()Ljava/lang/String;
    move-result-object v0

    # 1. Android 16+ official Settings.ACTION_MANAGE_APP_PROMOTED_NOTIFICATIONS (works on HyperOS 3 & ColorOS 16!)
    sget v1, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v2, 0x24
    if-lt v1, v2, :try_dp_promo
    invoke-static {p0}, Lcom/liquidglass/music/VendorIslandHelper;->areNotificationsEnabledSafe(Landroid/content/Context;)Z
    move-result v1
    if-eqz v1, :try_app_notif
    :try_manage_promo
    new-instance v1, Landroid/content/Intent;
    const-string v2, "android.settings.MANAGE_APP_PROMOTED_NOTIFICATIONS"
    invoke-direct {v1, v2}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
    const-string v2, "android.provider.extra.APP_PACKAGE"
    invoke-virtual {v1, v2, v0}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;
    const/high16 v2, 0x10000000
    invoke-virtual {v1, v2}, Landroid/content/Intent;->addFlags(I)Landroid/content/Intent;
    invoke-virtual {p0, v1}, Landroid/app/Activity;->startActivity(Landroid/content/Intent;)V
    return-void
    :try_manage_promo_end
    .catch Ljava/lang/Throwable; {:try_manage_promo .. :try_manage_promo_end} :try_dp_promo

    # 2. Android 16 DP fallback action name
    :try_dp_promo
    :try_1
    new-instance v1, Landroid/content/Intent;
    const-string v2, "android.settings.APP_NOTIFICATION_PROMOTION_SETTINGS"
    invoke-direct {v1, v2}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
    const-string v2, "android.provider.extra.APP_PACKAGE"
    invoke-virtual {v1, v2, v0}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;
    const/high16 v2, 0x10000000
    invoke-virtual {v1, v2}, Landroid/content/Intent;->addFlags(I)Landroid/content/Intent;
    invoke-virtual {p0, v1}, Landroid/app/Activity;->startActivity(Landroid/content/Intent;)V
    return-void
    :try_1_end
    .catch Ljava/lang/Throwable; {:try_1 .. :try_1_end} :catch_1

    # 3. ColorOS 14/15 Notification & Fluid Cloud Manager fallback
    :catch_1
    move-exception v1
    invoke-static {}, Lcom/liquidglass/music/VendorIslandHelper;->isColorOs()Z
    move-result v1
    if-eqz v1, :try_app_notif
    :try_color
    new-instance v1, Landroid/content/Intent;
    const-string v2, "com.coloros.notificationmanager.action.NOTIFICATION_SETTINGS"
    invoke-direct {v1, v2}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
    const-string v2, "android.provider.extra.APP_PACKAGE"
    invoke-virtual {v1, v2, v0}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;
    const/high16 v2, 0x10000000
    invoke-virtual {v1, v2}, Landroid/content/Intent;->addFlags(I)Landroid/content/Intent;
    invoke-virtual {p0, v1}, Landroid/app/Activity;->startActivity(Landroid/content/Intent;)V
    return-void
    :try_color_end
    .catch Ljava/lang/Throwable; {:try_color .. :try_color_end} :try_app_notif

    # 4. Standard per-app Notification Settings (HyperOS Focus & Notification toggles)
    :try_app_notif
    :try_2
    new-instance v1, Landroid/content/Intent;
    const-string v2, "android.settings.APP_NOTIFICATION_SETTINGS"
    invoke-direct {v1, v2}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
    const-string v2, "android.provider.extra.APP_PACKAGE"
    invoke-virtual {v1, v2, v0}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;
    const-string v2, "app_package"
    invoke-virtual {v1, v2, v0}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;
    const/high16 v2, 0x10000000
    invoke-virtual {v1, v2}, Landroid/content/Intent;->addFlags(I)Landroid/content/Intent;
    invoke-virtual {p0, v1}, Landroid/app/Activity;->startActivity(Landroid/content/Intent;)V
    :try_2_end
    .catch Ljava/lang/Throwable; {:try_2 .. :try_2_end} :catch_2
    :catch_2
    return-void
.end method
