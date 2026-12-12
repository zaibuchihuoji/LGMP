.class public Lcom/liquidglass/music/AudioFocusListener;
.super Ljava/lang/Object;
.implements Landroid/media/AudioManager$OnAudioFocusChangeListener;

.field public static pausedByTransient:Z

.method public constructor <init>()V
    .locals 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    return-void
.end method

.method public onAudioFocusChange(I)V
    .locals 2
    # AUDIOFOCUS_LOSS = -1, AUDIOFOCUS_LOSS_TRANSIENT = -2, AUDIOFOCUS_GAIN = 1
    const/4 v0, -0x1
    if-eq p1, v0, :loss_perm
    const/4 v0, -0x2
    if-eq p1, v0, :loss_trans
    const/4 v0, 0x1
    if-ne p1, v0, :done

    # AUDIOFOCUS_GAIN: only resume if we paused due to transient interruption (e.g. phone call / voice note)
    sget-boolean v0, Lcom/liquidglass/music/AudioFocusListener;->pausedByTransient:Z
    if-eqz v0, :done
    const/4 v0, 0x0
    sput-boolean v0, Lcom/liquidglass/music/AudioFocusListener;->pausedByTransient:Z
    const-string v0, "window.__nativeMediaAction && window.__nativeMediaAction('play')"
    invoke-static {v0}, Lcom/liquidglass/music/MediaSessionHelper;->dispatchJs(Ljava/lang/String;)V
    return-void

    :loss_perm
    const/4 v0, 0x0
    sput-boolean v0, Lcom/liquidglass/music/AudioFocusListener;->pausedByTransient:Z
    sget-boolean v0, Lcom/liquidglass/music/MediaSessionHelper;->lastPlaying:Z
    if-eqz v0, :done
    const-string v0, "window.__nativeMediaAction && window.__nativeMediaAction('pause')"
    invoke-static {v0}, Lcom/liquidglass/music/MediaSessionHelper;->dispatchJs(Ljava/lang/String;)V
    return-void

    :loss_trans
    sget-boolean v0, Lcom/liquidglass/music/MediaSessionHelper;->lastPlaying:Z
    if-eqz v0, :done
    const/4 v1, 0x1
    sput-boolean v1, Lcom/liquidglass/music/AudioFocusListener;->pausedByTransient:Z
    const-string v0, "window.__nativeMediaAction && window.__nativeMediaAction('pause')"
    invoke-static {v0}, Lcom/liquidglass/music/MediaSessionHelper;->dispatchJs(Ljava/lang/String;)V

    :done
    return-void
.end method
