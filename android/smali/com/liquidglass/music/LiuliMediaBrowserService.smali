.class public Lcom/liquidglass/music/LiuliMediaBrowserService;
.super Landroid/service/media/MediaBrowserService;

.method public constructor <init>()V
    .locals 0
    invoke-direct {p0}, Landroid/service/media/MediaBrowserService;-><init>()V
    return-void
.end method

.method public onCreate()V
    .locals 2
    invoke-super {p0}, Landroid/service/media/MediaBrowserService;->onCreate()V
    :try_start
    invoke-static {p0}, Lcom/liquidglass/music/MediaSessionHelper;->ensureSession(Landroid/content/Context;)V
    sget-object v0, Lcom/liquidglass/music/MediaSessionHelper;->session:Landroid/media/session/MediaSession;
    if-eqz v0, :done
    invoke-virtual {v0}, Landroid/media/session/MediaSession;->getSessionToken()Landroid/media/session/MediaSession$Token;
    move-result-object v1
    if-eqz v1, :done
    invoke-virtual {p0, v1}, Landroid/service/media/MediaBrowserService;->setSessionToken(Landroid/media/session/MediaSession$Token;)V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_all
    :done
    return-void
    :catch_all
    move-exception v0
    return-void
.end method

# Registers: v0=String("android.media.browse.MediaBrowserService"), v1=String(action), v2=bool, v3=Intent, v4=IBinder
.method public onBind(Landroid/content/Intent;)Landroid/os/IBinder;
    .locals 5
    const-string v0, "android.media.browse.MediaBrowserService"
    if-eqz p1, :remap_action
    invoke-virtual {p1}, Landroid/content/Intent;->getAction()Ljava/lang/String;
    move-result-object v1
    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v2
    if-eqz v2, :remap_action
    invoke-super {p0, p1}, Landroid/service/media/MediaBrowserService;->onBind(Landroid/content/Intent;)Landroid/os/IBinder;
    move-result-object v4
    return-object v4

    :remap_action
    new-instance v3, Landroid/content/Intent;
    invoke-direct {v3, v0}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
    invoke-super {p0, v3}, Landroid/service/media/MediaBrowserService;->onBind(Landroid/content/Intent;)Landroid/os/IBinder;
    move-result-object v4
    return-object v4
.end method

.method public onGetRoot(Ljava/lang/String;ILandroid/os/Bundle;)Landroid/service/media/MediaBrowserService$BrowserRoot;
    .locals 3
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->notifyBrowserRootRequested()V
    new-instance v0, Landroid/service/media/MediaBrowserService$BrowserRoot;
    const-string v1, "vivomusicmix_current_list"
    const/4 v2, 0x0
    invoke-direct {v0, v1, v2}, Landroid/service/media/MediaBrowserService$BrowserRoot;-><init>(Ljava/lang/String;Landroid/os/Bundle;)V
    return-object v0
.end method

.method public onLoadChildren(Ljava/lang/String;Landroid/service/media/MediaBrowserService$Result;)V
    .locals 1
    invoke-static {p1}, Lcom/liquidglass/music/MediaSessionHelper;->buildBrowseChildren(Ljava/lang/String;)Ljava/util/ArrayList;
    move-result-object v0
    invoke-virtual {p2, v0}, Landroid/service/media/MediaBrowserService$Result;->sendResult(Ljava/lang/Object;)V
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->onBrowserChildrenLoaded()V
    return-void
.end method

.method public onLoadChildren(Ljava/lang/String;Landroid/service/media/MediaBrowserService$Result;Landroid/os/Bundle;)V
    .locals 1
    invoke-static {p1}, Lcom/liquidglass/music/MediaSessionHelper;->buildBrowseChildren(Ljava/lang/String;)Ljava/util/ArrayList;
    move-result-object v0
    invoke-virtual {p2, v0}, Landroid/service/media/MediaBrowserService$Result;->sendResult(Ljava/lang/Object;)V
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->onBrowserChildrenLoaded()V
    return-void
.end method
