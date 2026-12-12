.class public Lcom/liquidglass/music/KeepAliveWebView;
.super Landroid/webkit/WebView;

.field private lastSystemVis:I

.method public constructor <init>(Landroid/content/Context;)V
    .registers 3
    invoke-direct {p0, p1}, Landroid/webkit/WebView;-><init>(Landroid/content/Context;)V
    const/4 v0, 0x0
    iput v0, p0, Lcom/liquidglass/music/KeepAliveWebView;->lastSystemVis:I
    return-void
.end method

.method protected onWindowVisibilityChanged(I)V
    .registers 3
    iput p1, p0, Lcom/liquidglass/music/KeepAliveWebView;->lastSystemVis:I
    if-eqz p1, :pass_through
    sget-boolean v0, Lcom/liquidglass/music/MediaSessionHelper;->lastPlaying:Z
    if-eqz v0, :pass_through
    # Actively playing music in background/screen-off: keep Blink timer queue unthrottled & confirm Atomic Island LRC handshake!
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->scheduleIslandLrcHandshake()V
    const/4 v0, 0x0
    invoke-super {p0, v0}, Landroid/webkit/WebView;->onWindowVisibilityChanged(I)V
    return-void
    :pass_through
    invoke-super {p0, p1}, Landroid/webkit/WebView;->onWindowVisibilityChanged(I)V
    return-void
.end method

.method public syncIdleWindowVisibility()V
    .registers 2
    sget-boolean v0, Lcom/liquidglass/music/MediaSessionHelper;->lastPlaying:Z
    if-nez v0, :done
    iget v0, p0, Lcom/liquidglass/music/KeepAliveWebView;->lastSystemVis:I
    if-eqz v0, :done
    invoke-super {p0, v0}, Landroid/webkit/WebView;->onWindowVisibilityChanged(I)V
    :done
    return-void
.end method
