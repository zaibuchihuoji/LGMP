.class public Lcom/liquidglass/music/WebViewIdleTask;
.super Ljava/lang/Object;
.implements Ljava/lang/Runnable;

.method public constructor <init>()V
    .registers 1
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    return-void
.end method

.method public run()V
    .registers 5
    :try_start
    sget-object v0, Lcom/liquidglass/music/MediaSessionHelper;->webView:Landroid/webkit/WebView;
    if-eqz v0, :done
    sget-boolean v1, Lcom/liquidglass/music/MediaSessionHelper;->lastPlaying:Z

    sget v2, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v3, 0x1a
    if-lt v2, v3, :sync_vis
    if-eqz v1, :prio_idle
    # Playing: RENDERER_PRIORITY_IMPORTANT (2), waivedWhenNotVisible = false (0)
    const/4 v2, 0x2
    const/4 v3, 0x0
    invoke-virtual {v0, v2, v3}, Landroid/webkit/WebView;->setRendererPriorityPolicy(IZ)V
    goto :sync_vis

    :prio_idle
    # Paused: RENDERER_PRIORITY_BOUND (1), waivedWhenNotVisible = true (1) -> zero background hold
    const/4 v2, 0x1
    const/4 v3, 0x1
    invoke-virtual {v0, v2, v3}, Landroid/webkit/WebView;->setRendererPriorityPolicy(IZ)V

    :sync_vis
    instance-of v2, v0, Lcom/liquidglass/music/KeepAliveWebView;
    if-eqz v2, :done
    check-cast v0, Lcom/liquidglass/music/KeepAliveWebView;
    invoke-virtual {v0}, Lcom/liquidglass/music/KeepAliveWebView;->syncIdleWindowVisibility()V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_err
    goto :done
    :catch_err
    move-exception v0
    :done
    return-void
.end method
