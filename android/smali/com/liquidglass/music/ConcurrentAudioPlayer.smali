.class public Lcom/liquidglass/music/ConcurrentAudioPlayer;
.super Ljava/lang/Object;
.implements Landroid/media/MediaPlayer$OnPreparedListener;
.implements Landroid/media/MediaPlayer$OnCompletionListener;
.implements Landroid/media/MediaPlayer$OnErrorListener;

.field public static isEnabled:Z
.field private static instance:Lcom/liquidglass/music/ConcurrentAudioPlayer;
.field private static mainHandler:Landroid/os/Handler;
.field private static player:Landroid/media/MediaPlayer;
.field private static tickTask:Lcom/liquidglass/music/ConcurrentCmdTask;
.field private static isPrepared:Z
.field private static wantPlay:Z
.field private static pausedByCall:Z
.field private static pendingSeekMs:I
.field private static currentVol:F
.field private static currentSpeed:F

.method static constructor <clinit>()V
    .locals 1
    const/high16 v0, 0x3f800000
    sput v0, Lcom/liquidglass/music/ConcurrentAudioPlayer;->currentVol:F
    sput v0, Lcom/liquidglass/music/ConcurrentAudioPlayer;->currentSpeed:F
    return-void
.end method

.method public constructor <init>()V
    .locals 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    return-void
.end method

.method private static ensureHandler()Landroid/os/Handler;
    .locals 2
    sget-object v0, Lcom/liquidglass/music/ConcurrentAudioPlayer;->instance:Lcom/liquidglass/music/ConcurrentAudioPlayer;
    if-nez v0, :chk_tick
    new-instance v0, Lcom/liquidglass/music/ConcurrentAudioPlayer;
    invoke-direct {v0}, Lcom/liquidglass/music/ConcurrentAudioPlayer;-><init>()V
    sput-object v0, Lcom/liquidglass/music/ConcurrentAudioPlayer;->instance:Lcom/liquidglass/music/ConcurrentAudioPlayer;

    :chk_tick
    sget-object v0, Lcom/liquidglass/music/ConcurrentAudioPlayer;->tickTask:Lcom/liquidglass/music/ConcurrentCmdTask;
    if-nez v0, :chk_handler
    new-instance v0, Lcom/liquidglass/music/ConcurrentCmdTask;
    const/16 v1, 0x8
    invoke-direct {v0, v1}, Lcom/liquidglass/music/ConcurrentCmdTask;-><init>(I)V
    sput-object v0, Lcom/liquidglass/music/ConcurrentAudioPlayer;->tickTask:Lcom/liquidglass/music/ConcurrentCmdTask;

    :chk_handler
    sget-object v0, Lcom/liquidglass/music/ConcurrentAudioPlayer;->mainHandler:Landroid/os/Handler;
    if-nez v0, :ret_h
    new-instance v0, Landroid/os/Handler;
    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;
    move-result-object v1
    invoke-direct {v0, v1}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V
    sput-object v0, Lcom/liquidglass/music/ConcurrentAudioPlayer;->mainHandler:Landroid/os/Handler;

    :ret_h
    return-object v0
.end method

.method private static postCmd(Lcom/liquidglass/music/ConcurrentCmdTask;)V
    .locals 1
    invoke-static {}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->ensureHandler()Landroid/os/Handler;
    move-result-object v0
    invoke-virtual {v0, p0}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
    return-void
.end method

.method public static setEnabled(Z)V
    .locals 2
    sput-boolean p0, Lcom/liquidglass/music/ConcurrentAudioPlayer;->isEnabled:Z
    new-instance v0, Lcom/liquidglass/music/ConcurrentCmdTask;
    const/16 v1, 0x9
    invoke-direct {v0, v1}, Lcom/liquidglass/music/ConcurrentCmdTask;-><init>(I)V
    iput-boolean p0, v0, Lcom/liquidglass/music/ConcurrentCmdTask;->boolArg:Z
    invoke-static {v0}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->postCmd(Lcom/liquidglass/music/ConcurrentCmdTask;)V
    return-void
.end method

.method public static playUrl(Ljava/lang/String;IFF)V
    .locals 2
    new-instance v0, Lcom/liquidglass/music/ConcurrentCmdTask;
    const/4 v1, 0x1
    invoke-direct {v0, v1}, Lcom/liquidglass/music/ConcurrentCmdTask;-><init>(I)V
    iput-object p0, v0, Lcom/liquidglass/music/ConcurrentCmdTask;->url:Ljava/lang/String;
    iput p1, v0, Lcom/liquidglass/music/ConcurrentCmdTask;->intArg:I
    iput p2, v0, Lcom/liquidglass/music/ConcurrentCmdTask;->floatArg1:F
    iput p3, v0, Lcom/liquidglass/music/ConcurrentCmdTask;->floatArg2:F
    invoke-static {v0}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->postCmd(Lcom/liquidglass/music/ConcurrentCmdTask;)V
    return-void
.end method

.method public static pause()V
    .locals 2
    new-instance v0, Lcom/liquidglass/music/ConcurrentCmdTask;
    const/4 v1, 0x2
    invoke-direct {v0, v1}, Lcom/liquidglass/music/ConcurrentCmdTask;-><init>(I)V
    invoke-static {v0}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->postCmd(Lcom/liquidglass/music/ConcurrentCmdTask;)V
    return-void
.end method

.method public static resume()V
    .locals 2
    new-instance v0, Lcom/liquidglass/music/ConcurrentCmdTask;
    const/4 v1, 0x3
    invoke-direct {v0, v1}, Lcom/liquidglass/music/ConcurrentCmdTask;-><init>(I)V
    invoke-static {v0}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->postCmd(Lcom/liquidglass/music/ConcurrentCmdTask;)V
    return-void
.end method

.method public static seekTo(I)V
    .locals 2
    new-instance v0, Lcom/liquidglass/music/ConcurrentCmdTask;
    const/4 v1, 0x4
    invoke-direct {v0, v1}, Lcom/liquidglass/music/ConcurrentCmdTask;-><init>(I)V
    iput p0, v0, Lcom/liquidglass/music/ConcurrentCmdTask;->intArg:I
    invoke-static {v0}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->postCmd(Lcom/liquidglass/music/ConcurrentCmdTask;)V
    return-void
.end method

.method public static setVolume(F)V
    .locals 2
    new-instance v0, Lcom/liquidglass/music/ConcurrentCmdTask;
    const/4 v1, 0x5
    invoke-direct {v0, v1}, Lcom/liquidglass/music/ConcurrentCmdTask;-><init>(I)V
    iput p0, v0, Lcom/liquidglass/music/ConcurrentCmdTask;->floatArg1:F
    invoke-static {v0}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->postCmd(Lcom/liquidglass/music/ConcurrentCmdTask;)V
    return-void
.end method

.method public static setSpeed(F)V
    .locals 2
    new-instance v0, Lcom/liquidglass/music/ConcurrentCmdTask;
    const/4 v1, 0x6
    invoke-direct {v0, v1}, Lcom/liquidglass/music/ConcurrentCmdTask;-><init>(I)V
    iput p0, v0, Lcom/liquidglass/music/ConcurrentCmdTask;->floatArg1:F
    invoke-static {v0}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->postCmd(Lcom/liquidglass/music/ConcurrentCmdTask;)V
    return-void
.end method

.method public static stop()V
    .locals 2
    new-instance v0, Lcom/liquidglass/music/ConcurrentCmdTask;
    const/4 v1, 0x7
    invoke-direct {v0, v1}, Lcom/liquidglass/music/ConcurrentCmdTask;-><init>(I)V
    invoke-static {v0}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->postCmd(Lcom/liquidglass/music/ConcurrentCmdTask;)V
    return-void
.end method

.method public static handleCommandOnMain(Lcom/liquidglass/music/ConcurrentCmdTask;)V
    .locals 4
    if-eqz p0, :done
    iget v0, p0, Lcom/liquidglass/music/ConcurrentCmdTask;->cmd:I

    const/4 v1, 0x1
    if-ne v0, v1, :c2
    iget-object v0, p0, Lcom/liquidglass/music/ConcurrentCmdTask;->url:Ljava/lang/String;
    iget v1, p0, Lcom/liquidglass/music/ConcurrentCmdTask;->intArg:I
    iget v2, p0, Lcom/liquidglass/music/ConcurrentCmdTask;->floatArg1:F
    iget v3, p0, Lcom/liquidglass/music/ConcurrentCmdTask;->floatArg2:F
    invoke-static {v0, v1, v2, v3}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->playUrlOnMain(Ljava/lang/String;IFF)V
    return-void

    :c2
    const/4 v1, 0x2
    if-ne v0, v1, :c3
    invoke-static {}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->pauseOnMain()V
    return-void

    :c3
    const/4 v1, 0x3
    if-ne v0, v1, :c4
    invoke-static {}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->resumeOnMain()V
    return-void

    :c4
    const/4 v1, 0x4
    if-ne v0, v1, :c5
    iget v0, p0, Lcom/liquidglass/music/ConcurrentCmdTask;->intArg:I
    invoke-static {v0}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->seekOnMain(I)V
    return-void

    :c5
    const/4 v1, 0x5
    if-ne v0, v1, :c6
    iget v0, p0, Lcom/liquidglass/music/ConcurrentCmdTask;->floatArg1:F
    invoke-static {v0}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->setVolOnMain(F)V
    return-void

    :c6
    const/4 v1, 0x6
    if-ne v0, v1, :c7
    iget v0, p0, Lcom/liquidglass/music/ConcurrentCmdTask;->floatArg1:F
    invoke-static {v0}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->setSpeedOnMain(F)V
    return-void

    :c7
    const/4 v1, 0x7
    if-ne v0, v1, :c8
    invoke-static {}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->releasePlayerOnMain()V
    return-void

    :c8
    const/16 v1, 0x8
    if-ne v0, v1, :c9
    invoke-static {}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->tickOnMain()V
    return-void

    :c9
    const/16 v1, 0x9
    if-ne v0, v1, :done
    iget-boolean v0, p0, Lcom/liquidglass/music/ConcurrentCmdTask;->boolArg:Z
    sput-boolean v0, Lcom/liquidglass/music/ConcurrentAudioPlayer;->isEnabled:Z
    if-nez v0, :done
    invoke-static {}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->releasePlayerOnMain()V

    :done
    return-void
.end method

.method private static scheduleTickOnMain()V
    .locals 4
    invoke-static {}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->ensureHandler()Landroid/os/Handler;
    move-result-object v0
    sget-object v1, Lcom/liquidglass/music/ConcurrentAudioPlayer;->tickTask:Lcom/liquidglass/music/ConcurrentCmdTask;
    invoke-virtual {v0, v1}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V
    const-wide/16 v2, 0x1e0
    invoke-virtual {v0, v1, v2, v3}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z
    return-void
.end method

.method private static cancelTickOnMain()V
    .locals 2
    sget-object v0, Lcom/liquidglass/music/ConcurrentAudioPlayer;->mainHandler:Landroid/os/Handler;
    sget-object v1, Lcom/liquidglass/music/ConcurrentAudioPlayer;->tickTask:Lcom/liquidglass/music/ConcurrentCmdTask;
    if-eqz v0, :done
    if-eqz v1, :done
    invoke-virtual {v0, v1}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V
    :done
    return-void
.end method

.method private static releasePlayerOnMain()V
    .locals 2
    invoke-static {}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->cancelTickOnMain()V
    const/4 v0, 0x0
    sput-boolean v0, Lcom/liquidglass/music/ConcurrentAudioPlayer;->isPrepared:Z
    sput-boolean v0, Lcom/liquidglass/music/ConcurrentAudioPlayer;->wantPlay:Z
    sput-boolean v0, Lcom/liquidglass/music/ConcurrentAudioPlayer;->pausedByCall:Z
    sput v0, Lcom/liquidglass/music/ConcurrentAudioPlayer;->pendingSeekMs:I
    sget-object v0, Lcom/liquidglass/music/ConcurrentAudioPlayer;->player:Landroid/media/MediaPlayer;
    const/4 v1, 0x0
    sput-object v1, Lcom/liquidglass/music/ConcurrentAudioPlayer;->player:Landroid/media/MediaPlayer;
    if-eqz v0, :done
    :try_rel
    invoke-virtual {v0}, Landroid/media/MediaPlayer;->reset()V
    invoke-virtual {v0}, Landroid/media/MediaPlayer;->release()V
    :try_rel_end
    .catch Ljava/lang/Throwable; {:try_rel .. :try_rel_end} :catch_ignore
    goto :done
    :catch_ignore
    move-exception v0
    :done
    return-void
.end method

.method private static applySpeedAndStart(Landroid/media/MediaPlayer;F)V
    .locals 3
    if-eqz p0, :done
    const/high16 v0, 0x3f000000
    cmpg-float v1, p1, v0
    if-gez v1, :chk_hi
    move p1, v0
    :chk_hi
    const/high16 v0, 0x40000000
    cmpl-float v1, p1, v0
    if-lez v1, :try_params
    move p1, v0

    :try_params
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x17
    if-lt v0, v1, :just_start
    invoke-virtual {p0}, Landroid/media/MediaPlayer;->getPlaybackParams()Landroid/media/PlaybackParams;
    move-result-object v0
    if-nez v0, :has_pp
    new-instance v0, Landroid/media/PlaybackParams;
    invoke-direct {v0}, Landroid/media/PlaybackParams;-><init>()V
    :has_pp
    invoke-virtual {v0, p1}, Landroid/media/PlaybackParams;->setSpeed(F)Landroid/media/PlaybackParams;
    invoke-virtual {p0, v0}, Landroid/media/MediaPlayer;->setPlaybackParams(Landroid/media/PlaybackParams;)V

    :just_start
    invoke-virtual {p0}, Landroid/media/MediaPlayer;->isPlaying()Z
    move-result v0
    if-nez v0, :done
    invoke-virtual {p0}, Landroid/media/MediaPlayer;->start()V
    :try_params_end
    .catch Ljava/lang/Throwable; {:try_params .. :try_params_end} :catch_fb
    goto :done

    :catch_fb
    move-exception v0
    :try_fb
    invoke-virtual {p0}, Landroid/media/MediaPlayer;->start()V
    :try_fb_end
    .catch Ljava/lang/Throwable; {:try_fb .. :try_fb_end} :catch_ig
    goto :done
    :catch_ig
    move-exception v0

    :done
    return-void
.end method

.method private static playUrlOnMain(Ljava/lang/String;IFF)V
    .locals 6
    invoke-static {}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->releasePlayerOnMain()V
    if-eqz p0, :done
    invoke-virtual {p0}, Ljava/lang/String;->length()I
    move-result v0
    if-lez v0, :done

    # Clamp volume 0..1
    const/4 v0, 0x0
    cmpg-float v1, p2, v0
    if-gez v1, :v_hi
    move p2, v0
    :v_hi
    const/high16 v0, 0x3f800000
    cmpl-float v1, p2, v0
    if-lez v1, :v_ok
    move p2, v0
    :v_ok
    sput p2, Lcom/liquidglass/music/ConcurrentAudioPlayer;->currentVol:F
    sput p3, Lcom/liquidglass/music/ConcurrentAudioPlayer;->currentSpeed:F
    if-gez p1, :s_ok
    const/4 p1, 0x0
    :s_ok
    sput p1, Lcom/liquidglass/music/ConcurrentAudioPlayer;->pendingSeekMs:I
    const/4 v0, 0x1
    sput-boolean v0, Lcom/liquidglass/music/ConcurrentAudioPlayer;->wantPlay:Z

    :try_play
    invoke-static {}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->ensureHandler()Landroid/os/Handler;
    new-instance v0, Landroid/media/MediaPlayer;
    invoke-direct {v0}, Landroid/media/MediaPlayer;-><init>()V
    sput-object v0, Lcom/liquidglass/music/ConcurrentAudioPlayer;->player:Landroid/media/MediaPlayer;

    # AudioAttributes: USAGE_MEDIA (1) + CONTENT_TYPE_MUSIC (2) — ZERO audio-focus-steal!
    new-instance v1, Landroid/media/AudioAttributes$Builder;
    invoke-direct {v1}, Landroid/media/AudioAttributes$Builder;-><init>()V
    const/4 v2, 0x1
    invoke-virtual {v1, v2}, Landroid/media/AudioAttributes$Builder;->setUsage(I)Landroid/media/AudioAttributes$Builder;
    const/4 v2, 0x2
    invoke-virtual {v1, v2}, Landroid/media/AudioAttributes$Builder;->setContentType(I)Landroid/media/AudioAttributes$Builder;
    invoke-virtual {v1}, Landroid/media/AudioAttributes$Builder;->build()Landroid/media/AudioAttributes;
    move-result-object v1
    invoke-virtual {v0, v1}, Landroid/media/MediaPlayer;->setAudioAttributes(Landroid/media/AudioAttributes;)V

    sget-object v1, Lcom/liquidglass/music/ConcurrentAudioPlayer;->instance:Lcom/liquidglass/music/ConcurrentAudioPlayer;
    invoke-virtual {v0, v1}, Landroid/media/MediaPlayer;->setOnPreparedListener(Landroid/media/MediaPlayer$OnPreparedListener;)V
    invoke-virtual {v0, v1}, Landroid/media/MediaPlayer;->setOnCompletionListener(Landroid/media/MediaPlayer$OnCompletionListener;)V
    invoke-virtual {v0, v1}, Landroid/media/MediaPlayer;->setOnErrorListener(Landroid/media/MediaPlayer$OnErrorListener;)V
    invoke-virtual {v0, p2, p2}, Landroid/media/MediaPlayer;->setVolume(FF)V

    # Build CDN-friendly headers (Referer + User-Agent for QQ/Kugou/NetEase streams)
    sget-object v1, Lcom/liquidglass/music/MediaSessionHelper;->appCtx:Landroid/content/Context;
    if-eqz v1, :ds_plain
    new-instance v2, Ljava/util/HashMap;
    invoke-direct {v2}, Ljava/util/HashMap;-><init>()V
    const-string v3, "User-Agent"
    const-string v4, "Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Mobile Safari/537.36"
    invoke-virtual {v2, v3, v4}, Ljava/util/HashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v3, "qq.com"
    invoke-virtual {p0, v3}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v3
    if-nez v3, :ref_qq
    const-string v3, "gtimg.cn"
    invoke-virtual {p0, v3}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v3
    if-nez v3, :ref_qq
    const-string v3, "kugou.com"
    invoke-virtual {p0, v3}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v3
    if-nez v3, :ref_kg
    const-string v3, "kgimg.com"
    invoke-virtual {p0, v3}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v3
    if-nez v3, :ref_kg
    const-string v4, "https://music.163.com/"
    goto :put_ref
    :ref_qq
    const-string v4, "https://y.qq.com/"
    goto :put_ref
    :ref_kg
    const-string v4, "https://www.kugou.com/"
    :put_ref
    const-string v3, "Referer"
    invoke-virtual {v2, v3, v4}, Ljava/util/HashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    invoke-static {p0}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;
    move-result-object v3
    invoke-virtual {v0, v1, v3, v2}, Landroid/media/MediaPlayer;->setDataSource(Landroid/content/Context;Landroid/net/Uri;Ljava/util/Map;)V
    goto :after_ds

    :ds_plain
    invoke-virtual {v0, p0}, Landroid/media/MediaPlayer;->setDataSource(Ljava/lang/String;)V

    :after_ds
    invoke-virtual {v0}, Landroid/media/MediaPlayer;->prepareAsync()V
    const-string v1, "buffering"
    const/4 v2, 0x0
    invoke-static {v1, v2, v2}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->emitEvent(Ljava/lang/String;II)V
    :try_play_end
    .catch Ljava/lang/Throwable; {:try_play .. :try_play_end} :catch_err
    return-void

    :catch_err
    move-exception v0
    invoke-static {}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->releasePlayerOnMain()V
    const-string v1, "error"
    const/4 v2, -0x1
    invoke-static {v1, v2, v2}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->emitEvent(Ljava/lang/String;II)V

    :done
    return-void
.end method

.method private static pauseOnMain()V
    .locals 2
    const/4 v0, 0x0
    sput-boolean v0, Lcom/liquidglass/music/ConcurrentAudioPlayer;->wantPlay:Z
    sput-boolean v0, Lcom/liquidglass/music/ConcurrentAudioPlayer;->pausedByCall:Z
    invoke-static {}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->cancelTickOnMain()V
    sget-object v0, Lcom/liquidglass/music/ConcurrentAudioPlayer;->player:Landroid/media/MediaPlayer;
    sget-boolean v1, Lcom/liquidglass/music/ConcurrentAudioPlayer;->isPrepared:Z
    if-eqz v0, :done
    if-eqz v1, :done
    :try_p
    invoke-virtual {v0}, Landroid/media/MediaPlayer;->isPlaying()Z
    move-result v1
    if-eqz v1, :done
    invoke-virtual {v0}, Landroid/media/MediaPlayer;->pause()V
    :try_p_end
    .catch Ljava/lang/Throwable; {:try_p .. :try_p_end} :catch_ig
    goto :done
    :catch_ig
    move-exception v0
    :done
    return-void
.end method

.method private static resumeOnMain()V
    .locals 3
    const/4 v0, 0x1
    sput-boolean v0, Lcom/liquidglass/music/ConcurrentAudioPlayer;->wantPlay:Z
    const/4 v0, 0x0
    sput-boolean v0, Lcom/liquidglass/music/ConcurrentAudioPlayer;->pausedByCall:Z
    sget-object v0, Lcom/liquidglass/music/ConcurrentAudioPlayer;->player:Landroid/media/MediaPlayer;
    sget-boolean v1, Lcom/liquidglass/music/ConcurrentAudioPlayer;->isPrepared:Z
    if-eqz v0, :done
    if-eqz v1, :done
    :try_r
    sget v1, Lcom/liquidglass/music/ConcurrentAudioPlayer;->currentVol:F
    invoke-virtual {v0, v1, v1}, Landroid/media/MediaPlayer;->setVolume(FF)V
    sget v1, Lcom/liquidglass/music/ConcurrentAudioPlayer;->currentSpeed:F
    invoke-static {v0, v1}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->applySpeedAndStart(Landroid/media/MediaPlayer;F)V
    invoke-static {}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->scheduleTickOnMain()V
    invoke-virtual {v0}, Landroid/media/MediaPlayer;->getCurrentPosition()I
    move-result v1
    invoke-virtual {v0}, Landroid/media/MediaPlayer;->getDuration()I
    move-result v2
    const-string v0, "playing"
    invoke-static {v0, v1, v2}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->emitEvent(Ljava/lang/String;II)V
    :try_r_end
    .catch Ljava/lang/Throwable; {:try_r .. :try_r_end} :catch_ig
    goto :done
    :catch_ig
    move-exception v0
    :done
    return-void
.end method

.method private static seekOnMain(I)V
    .locals 2
    if-gez p0, :s_ok
    const/4 p0, 0x0
    :s_ok
    sget-object v0, Lcom/liquidglass/music/ConcurrentAudioPlayer;->player:Landroid/media/MediaPlayer;
    sget-boolean v1, Lcom/liquidglass/music/ConcurrentAudioPlayer;->isPrepared:Z
    if-eqz v0, :store_pending
    if-eqz v1, :store_pending
    :try_sk
    invoke-virtual {v0, p0}, Landroid/media/MediaPlayer;->seekTo(I)V
    invoke-virtual {v0}, Landroid/media/MediaPlayer;->getDuration()I
    move-result v1
    invoke-virtual {v0}, Landroid/media/MediaPlayer;->isPlaying()Z
    move-result v0
    invoke-static {p0, v1, v0}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->emitTick(IIZ)V
    :try_sk_end
    .catch Ljava/lang/Throwable; {:try_sk .. :try_sk_end} :catch_ig
    return-void
    :catch_ig
    move-exception v0
    return-void

    :store_pending
    sput p0, Lcom/liquidglass/music/ConcurrentAudioPlayer;->pendingSeekMs:I
    return-void
.end method

.method private static setVolOnMain(F)V
    .locals 2
    const/4 v0, 0x0
    cmpg-float v1, p0, v0
    if-gez v1, :v_hi
    move p0, v0
    :v_hi
    const/high16 v0, 0x3f800000
    cmpl-float v1, p0, v0
    if-lez v1, :v_ok
    move p0, v0
    :v_ok
    sput p0, Lcom/liquidglass/music/ConcurrentAudioPlayer;->currentVol:F
    sget-object v0, Lcom/liquidglass/music/ConcurrentAudioPlayer;->player:Landroid/media/MediaPlayer;
    if-eqz v0, :done
    :try_v
    invoke-virtual {v0, p0, p0}, Landroid/media/MediaPlayer;->setVolume(FF)V
    :try_v_end
    .catch Ljava/lang/Throwable; {:try_v .. :try_v_end} :catch_ig
    goto :done
    :catch_ig
    move-exception v0
    :done
    return-void
.end method

.method private static setSpeedOnMain(F)V
    .locals 2
    sput p0, Lcom/liquidglass/music/ConcurrentAudioPlayer;->currentSpeed:F
    sget-object v0, Lcom/liquidglass/music/ConcurrentAudioPlayer;->player:Landroid/media/MediaPlayer;
    sget-boolean v1, Lcom/liquidglass/music/ConcurrentAudioPlayer;->isPrepared:Z
    if-eqz v0, :done
    if-eqz v1, :done
    sget-boolean v1, Lcom/liquidglass/music/ConcurrentAudioPlayer;->wantPlay:Z
    if-eqz v1, :done
    invoke-static {v0, p0}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->applySpeedAndStart(Landroid/media/MediaPlayer;F)V
    :done
    return-void
.end method

.method private static isVoiceOrPhoneCallActive()Z
    .locals 3
    const/4 v0, 0x0
    sget-object v1, Lcom/liquidglass/music/MediaSessionHelper;->appCtx:Landroid/content/Context;
    if-eqz v1, :ret_false
    :try_am
    const-string v2, "audio"
    invoke-virtual {v1, v2}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v1
    check-cast v1, Landroid/media/AudioManager;
    if-eqz v1, :ret_false
    invoke-virtual {v1}, Landroid/media/AudioManager;->getMode()I
    move-result v1
    # MODE_RINGTONE = 1, MODE_IN_CALL = 2, MODE_IN_COMMUNICATION = 3
    const/4 v2, 0x1
    if-lt v1, v2, :ret_false
    const/4 v2, 0x3
    if-gt v1, v2, :ret_false
    const/4 v0, 0x1
    return v0
    :try_am_end
    .catch Ljava/lang/Throwable; {:try_am .. :try_am_end} :catch_ig
    goto :ret_false
    :catch_ig
    move-exception v1
    :ret_false
    return v0
.end method

.method private static tickOnMain()V
    .locals 4
    sget-object v0, Lcom/liquidglass/music/ConcurrentAudioPlayer;->player:Landroid/media/MediaPlayer;
    sget-boolean v1, Lcom/liquidglass/music/ConcurrentAudioPlayer;->isPrepared:Z
    if-eqz v0, :done
    if-eqz v1, :done

    :try_tk
    invoke-static {}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->isVoiceOrPhoneCallActive()Z
    move-result v1
    if-nez v1, :in_call

    # Not in call: if previously paused by call and user still wants playback, auto-resume!
    sget-boolean v1, Lcom/liquidglass/music/ConcurrentAudioPlayer;->pausedByCall:Z
    if-eqz v1, :normal_sample
    const/4 v1, 0x0
    sput-boolean v1, Lcom/liquidglass/music/ConcurrentAudioPlayer;->pausedByCall:Z
    sget-boolean v1, Lcom/liquidglass/music/ConcurrentAudioPlayer;->wantPlay:Z
    if-eqz v1, :normal_sample
    sget v1, Lcom/liquidglass/music/ConcurrentAudioPlayer;->currentSpeed:F
    invoke-static {v0, v1}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->applySpeedAndStart(Landroid/media/MediaPlayer;F)V
    goto :normal_sample

    :in_call
    invoke-virtual {v0}, Landroid/media/MediaPlayer;->isPlaying()Z
    move-result v1
    if-eqz v1, :normal_sample
    invoke-virtual {v0}, Landroid/media/MediaPlayer;->pause()V
    const/4 v1, 0x1
    sput-boolean v1, Lcom/liquidglass/music/ConcurrentAudioPlayer;->pausedByCall:Z

    :normal_sample
    invoke-virtual {v0}, Landroid/media/MediaPlayer;->getCurrentPosition()I
    move-result v1
    invoke-virtual {v0}, Landroid/media/MediaPlayer;->getDuration()I
    move-result v2
    invoke-virtual {v0}, Landroid/media/MediaPlayer;->isPlaying()Z
    move-result v3
    invoke-static {v1, v2, v3}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->emitTick(IIZ)V
    :try_tk_end
    .catch Ljava/lang/Throwable; {:try_tk .. :try_tk_end} :catch_ig
    goto :resched
    :catch_ig
    move-exception v1

    :resched
    sget-boolean v1, Lcom/liquidglass/music/ConcurrentAudioPlayer;->wantPlay:Z
    if-nez v1, :do_sched
    sget-boolean v1, Lcom/liquidglass/music/ConcurrentAudioPlayer;->pausedByCall:Z
    if-eqz v1, :done
    :do_sched
    invoke-static {}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->scheduleTickOnMain()V

    :done
    return-void
.end method

.method public onPrepared(Landroid/media/MediaPlayer;)V
    .locals 3
    sget-object v0, Lcom/liquidglass/music/ConcurrentAudioPlayer;->player:Landroid/media/MediaPlayer;
    if-ne p1, v0, :done
    if-eqz p1, :done

    const/4 v0, 0x1
    sput-boolean v0, Lcom/liquidglass/music/ConcurrentAudioPlayer;->isPrepared:Z

    :try_prep
    sget v0, Lcom/liquidglass/music/ConcurrentAudioPlayer;->currentVol:F
    invoke-virtual {p1, v0, v0}, Landroid/media/MediaPlayer;->setVolume(FF)V

    sget v0, Lcom/liquidglass/music/ConcurrentAudioPlayer;->pendingSeekMs:I
    if-lez v0, :chk_want
    const/4 v1, 0x0
    sput v1, Lcom/liquidglass/music/ConcurrentAudioPlayer;->pendingSeekMs:I
    invoke-virtual {p1, v0}, Landroid/media/MediaPlayer;->seekTo(I)V

    :chk_want
    sget-boolean v0, Lcom/liquidglass/music/ConcurrentAudioPlayer;->wantPlay:Z
    if-eqz v0, :done
    sget v0, Lcom/liquidglass/music/ConcurrentAudioPlayer;->currentSpeed:F
    invoke-static {p1, v0}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->applySpeedAndStart(Landroid/media/MediaPlayer;F)V
    invoke-static {}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->scheduleTickOnMain()V
    invoke-virtual {p1}, Landroid/media/MediaPlayer;->getCurrentPosition()I
    move-result v0
    invoke-virtual {p1}, Landroid/media/MediaPlayer;->getDuration()I
    move-result v1
    const-string v2, "playing"
    invoke-static {v2, v0, v1}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->emitEvent(Ljava/lang/String;II)V
    :try_prep_end
    .catch Ljava/lang/Throwable; {:try_prep .. :try_prep_end} :catch_ig
    goto :done
    :catch_ig
    move-exception v0

    :done
    return-void
.end method

.method public onCompletion(Landroid/media/MediaPlayer;)V
    .locals 2
    sget-object v0, Lcom/liquidglass/music/ConcurrentAudioPlayer;->player:Landroid/media/MediaPlayer;
    if-ne p1, v0, :done
    const/4 v0, 0x0
    sput-boolean v0, Lcom/liquidglass/music/ConcurrentAudioPlayer;->wantPlay:Z
    sput-boolean v0, Lcom/liquidglass/music/ConcurrentAudioPlayer;->pausedByCall:Z
    invoke-static {}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->cancelTickOnMain()V
    const/4 v0, 0x0
    if-eqz p1, :emit_end
    :try_d
    invoke-virtual {p1}, Landroid/media/MediaPlayer;->getDuration()I
    move-result v0
    :try_d_end
    .catch Ljava/lang/Throwable; {:try_d .. :try_d_end} :catch_ig
    goto :emit_end
    :catch_ig
    move-exception v1
    :emit_end
    const-string v1, "ended"
    invoke-static {v1, v0, v0}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->emitEvent(Ljava/lang/String;II)V
    :done
    return-void
.end method

.method public onError(Landroid/media/MediaPlayer;II)Z
    .locals 2
    const/4 v0, 0x1
    sget-object v1, Lcom/liquidglass/music/ConcurrentAudioPlayer;->player:Landroid/media/MediaPlayer;
    if-ne p1, v1, :ret_true
    const/4 v1, 0x0
    sput-boolean v1, Lcom/liquidglass/music/ConcurrentAudioPlayer;->isPrepared:Z
    sput-boolean v1, Lcom/liquidglass/music/ConcurrentAudioPlayer;->wantPlay:Z
    invoke-static {}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->cancelTickOnMain()V
    const-string v1, "error"
    invoke-static {v1, p2, p3}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->emitEvent(Ljava/lang/String;II)V
    :ret_true
    return v0
.end method

.method private static emitEvent(Ljava/lang/String;II)V
    .locals 2
    new-instance v0, Ljava/lang/StringBuilder;
    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
    const-string v1, "window.__onNativeConcurrentEvent&&window.__onNativeConcurrentEvent(\'"
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    const-string v1, "\',"
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    const-string v1, ","
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    const-string v1, ")"
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v0
    invoke-static {v0}, Lcom/liquidglass/music/MediaSessionHelper;->dispatchJs(Ljava/lang/String;)V
    return-void
.end method

.method private static emitTick(IIZ)V
    .locals 2
    new-instance v0, Ljava/lang/StringBuilder;
    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
    const-string v1, "window.__onNativeConcurrentTick&&window.__onNativeConcurrentTick("
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    const-string v1, ","
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    const-string v1, ","
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    if-eqz p2, :p_zero
    const/4 v1, 0x1
    goto :app_p
    :p_zero
    const/4 v1, 0x0
    :app_p
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    const-string v1, ")"
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v0
    invoke-static {v0}, Lcom/liquidglass/music/MediaSessionHelper;->dispatchJs(Ljava/lang/String;)V
    return-void
.end method
