.class public Lcom/liquidglass/music/MediaActionReceiver;
.super Landroid/content/BroadcastReceiver;

.method public constructor <init>()V
    .locals 0
    invoke-direct {p0}, Landroid/content/BroadcastReceiver;-><init>()V
    return-void
.end method

.method public onReceive(Landroid/content/Context;Landroid/content/Intent;)V
    .locals 3
    if-nez p2, :has_intent
    return-void
    :has_intent
    invoke-virtual {p2}, Landroid/content/Intent;->getAction()Ljava/lang/String;
    move-result-object v0
    if-nez v0, :has_action
    return-void
    :has_action

    const-string v1, "android.intent.action.MEDIA_BUTTON"
    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v1
    if-eqz v1, :chk_noisy
    :try_mb
    const-string v1, "android.intent.extra.KEY_EVENT"
    invoke-virtual {p2, v1}, Landroid/content/Intent;->getParcelableExtra(Ljava/lang/String;)Landroid/os/Parcelable;
    move-result-object v1
    check-cast v1, Landroid/view/KeyEvent;
    if-eqz v1, :mb_done
    invoke-virtual {v1}, Landroid/view/KeyEvent;->getAction()I
    move-result v2
    if-nez v2, :mb_done
    invoke-virtual {v1}, Landroid/view/KeyEvent;->getKeyCode()I
    move-result v1
    # KEYCODE_MEDIA_PLAY = 126 (0x7e)
    const/16 v2, 0x7e
    if-ne v1, v2, :mb_pause
    const-string v1, "window.__nativeMediaAction && window.__nativeMediaAction('play')"
    invoke-static {v1}, Lcom/liquidglass/music/MediaSessionHelper;->dispatchJs(Ljava/lang/String;)V
    return-void
    :mb_pause
    # KEYCODE_MEDIA_PAUSE = 127 (0x7f)
    const/16 v2, 0x7f
    if-ne v1, v2, :mb_next
    const-string v1, "window.__nativeMediaAction && window.__nativeMediaAction('pause')"
    invoke-static {v1}, Lcom/liquidglass/music/MediaSessionHelper;->dispatchJs(Ljava/lang/String;)V
    return-void
    :mb_next
    # KEYCODE_MEDIA_NEXT = 87 (0x57)
    const/16 v2, 0x57
    if-ne v1, v2, :mb_prev
    const-string v1, "window.__nativeMediaAction && window.__nativeMediaAction('next')"
    invoke-static {v1}, Lcom/liquidglass/music/MediaSessionHelper;->dispatchJs(Ljava/lang/String;)V
    return-void
    :mb_prev
    # KEYCODE_MEDIA_PREVIOUS = 88 (0x58)
    const/16 v2, 0x58
    if-ne v1, v2, :mb_toggle
    const-string v1, "window.__nativeMediaAction && window.__nativeMediaAction('prev')"
    invoke-static {v1}, Lcom/liquidglass/music/MediaSessionHelper;->dispatchJs(Ljava/lang/String;)V
    return-void
    :mb_toggle
    # KEYCODE_MEDIA_PLAY_PAUSE = 85 (0x55) or KEYCODE_HEADSETHOOK = 79 (0x4f)
    const/16 v2, 0x55
    if-eq v1, v2, :do_mb_tog
    const/16 v2, 0x4f
    if-ne v1, v2, :mb_done
    :do_mb_tog
    const-string v1, "window.__nativeMediaAction && window.__nativeMediaAction('toggle')"
    invoke-static {v1}, Lcom/liquidglass/music/MediaSessionHelper;->dispatchJs(Ljava/lang/String;)V
    :try_mb_end
    .catch Ljava/lang/Throwable; {:try_mb .. :try_mb_end} :catch_mb
    :catch_mb
    :mb_done
    return-void

    :chk_noisy
    const-string v1, "android.media.AUDIO_BECOMING_NOISY"
    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v1
    if-eqz v1, :chk_prev
    const/4 v1, 0x0
    sput-boolean v1, Lcom/liquidglass/music/AudioFocusListener;->pausedByTransient:Z
    const-string v1, "window.__nativeMediaAction && window.__nativeMediaAction('pause')"
    invoke-static {v1}, Lcom/liquidglass/music/MediaSessionHelper;->dispatchJs(Ljava/lang/String;)V
    return-void

    :chk_prev
    const-string v1, "com.liquidglass.music.ACTION_PREV"
    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v1
    if-eqz v1, :chk_toggle
    const-string v1, "window.__nativeMediaAction && window.__nativeMediaAction('prev')"
    invoke-static {v1}, Lcom/liquidglass/music/MediaSessionHelper;->dispatchJs(Ljava/lang/String;)V
    return-void

    :chk_toggle
    const-string v1, "com.liquidglass.music.ACTION_TOGGLE"
    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v1
    if-eqz v1, :chk_next
    const-string v1, "window.__nativeMediaAction && window.__nativeMediaAction('toggle')"
    invoke-static {v1}, Lcom/liquidglass/music/MediaSessionHelper;->dispatchJs(Ljava/lang/String;)V
    return-void

    :chk_next
    const-string v1, "com.liquidglass.music.ACTION_NEXT"
    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v1
    if-eqz v1, :chk_fav
    const-string v1, "window.__nativeMediaAction && window.__nativeMediaAction('next')"
    invoke-static {v1}, Lcom/liquidglass/music/MediaSessionHelper;->dispatchJs(Ljava/lang/String;)V
    return-void

    :chk_fav
    const-string v1, "com.liquidglass.music.ACTION_FAV"
    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v1
    if-eqz v1, :chk_mode
    sget-boolean v1, Lcom/liquidglass/music/NotifViewsHelper;->isFav:Z
    xor-int/lit8 v1, v1, 0x1
    invoke-static {v1}, Lcom/liquidglass/music/NotifViewsHelper;->setFav(Z)V
    const-string v1, "window.__nativeMediaAction && window.__nativeMediaAction('fav')"
    invoke-static {v1}, Lcom/liquidglass/music/MediaSessionHelper;->dispatchJs(Ljava/lang/String;)V
    return-void

    :chk_mode
    const-string v1, "com.liquidglass.music.ACTION_MODE"
    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v1
    if-eqz v1, :done
    const-string v1, "window.__nativeMediaAction && window.__nativeMediaAction('mode')"
    invoke-static {v1}, Lcom/liquidglass/music/MediaSessionHelper;->dispatchJs(Ljava/lang/String;)V
    :done
    return-void
.end method
