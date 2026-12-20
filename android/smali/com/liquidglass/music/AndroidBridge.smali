.class public Lcom/liquidglass/music/AndroidBridge;
.super Ljava/lang/Object;

.field private final act:Landroid/app/Activity;
.field private final webView:Landroid/webkit/WebView;

.method public constructor <init>(Landroid/app/Activity;Landroid/webkit/WebView;)V
    .registers 3
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/liquidglass/music/AndroidBridge;->act:Landroid/app/Activity;
    iput-object p2, p0, Lcom/liquidglass/music/AndroidBridge;->webView:Landroid/webkit/WebView;
    return-void
.end method

.method public updateMediaSession(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;ZII)V
    .locals 0
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    invoke-static/range {p1 .. p7}, Lcom/liquidglass/music/MediaSessionHelper;->updateMedia(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;ZII)V
    return-void
.end method

.method public reclaimMediaSession()V
    .locals 0
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->reclaimSession()V
    return-void
.end method

.method public updateMediaLyric(Ljava/lang/String;)V
    .locals 0
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    invoke-static {p1}, Lcom/liquidglass/music/MediaSessionHelper;->updateLyric(Ljava/lang/String;)V
    return-void
.end method

.method public updateMediaLyricPair(Ljava/lang/String;Ljava/lang/String;)V
    .locals 0
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    invoke-static {p1, p2}, Lcom/liquidglass/music/MediaSessionHelper;->updateLyricPair(Ljava/lang/String;Ljava/lang/String;)V
    return-void
.end method

.method public setVendorIslandTrackExt(Ljava/lang/String;Z)V
    .locals 0
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    invoke-static {p1, p2}, Lcom/liquidglass/music/MediaSessionHelper;->setVendorTrackExt(Ljava/lang/String;Z)V
    return-void
.end method

.method public getDeviceRomFamily()Ljava/lang/String;
    .locals 1
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    invoke-static {}, Lcom/liquidglass/music/VendorIslandHelper;->getRomFamilyCode()Ljava/lang/String;
    move-result-object v0
    return-object v0
.end method

.method public setMediaTrackInfo(Ljava/lang/String;Ljava/lang/String;)V
    .locals 0
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    invoke-static {p1, p2}, Lcom/liquidglass/music/MediaSessionHelper;->setTrackInfo(Ljava/lang/String;Ljava/lang/String;)V
    return-void
.end method

.method public setMediaClockAdvancing(Z)V
    .locals 0
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    invoke-static {p1}, Lcom/liquidglass/music/MediaSessionHelper;->setClockAdvancing(Z)V
    return-void
.end method

.method public setMediaClockAdvancingQuiet(Z)V
    .locals 0
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    invoke-static {p1}, Lcom/liquidglass/music/MediaSessionHelper;->setClockAdvancingQuiet(Z)V
    return-void
.end method

.method public prefetchMediaCover(Ljava/lang/String;)V
    .locals 0
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    invoke-static {p1}, Lcom/liquidglass/music/CoverFetchTask;->prefetch(Ljava/lang/String;)V
    return-void
.end method

.method public getStatusBarHeightDp()I
    .registers 7
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    iget-object v0, p0, Lcom/liquidglass/music/AndroidBridge;->act:Landroid/app/Activity;
    invoke-virtual {v0}, Landroid/content/Context;->getResources()Landroid/content/res/Resources;
    move-result-object v1
    const-string v2, "status_bar_height"
    const-string v3, "dimen"
    const-string v4, "android"
    invoke-virtual {v1, v2, v3, v4}, Landroid/content/res/Resources;->getIdentifier(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)I
    move-result v2
    if-gtz v2, :has_id
    const/16 v0, 0x20
    return v0
    :has_id
    invoke-virtual {v1, v2}, Landroid/content/res/Resources;->getDimensionPixelSize(I)I
    move-result v3
    invoke-virtual {v1}, Landroid/content/res/Resources;->getDisplayMetrics()Landroid/util/DisplayMetrics;
    move-result-object v4
    iget v4, v4, Landroid/util/DisplayMetrics;->density:F
    int-to-float v3, v3
    div-float/2addr v3, v4
    const/high16 v5, 0x3f000000
    add-float/2addr v3, v5
    float-to-int v0, v3
    const/16 v5, 0x14
    if-ge v0, v5, :chk_max
    const/16 v0, 0x1c
    return v0
    :chk_max
    const/16 v5, 0x40
    if-le v0, v5, :ret_dp
    const/16 v0, 0x40
    :ret_dp
    return v0
.end method

.method public setLightStatusBar(Z)V
    .registers 4
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    iget-object v0, p0, Lcom/liquidglass/music/AndroidBridge;->act:Landroid/app/Activity;
    new-instance v1, Lcom/liquidglass/music/StatusBarTask;
    invoke-direct {v1, v0, p1}, Lcom/liquidglass/music/StatusBarTask;-><init>(Landroid/app/Activity;Z)V
    invoke-virtual {v0, v1}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V
    return-void
.end method

.method public openNeteaseWebLogin()V
    .registers 4
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    iget-object v0, p0, Lcom/liquidglass/music/AndroidBridge;->act:Landroid/app/Activity;
    new-instance v1, Lcom/liquidglass/music/LoginDialogTask;
    iget-object v2, p0, Lcom/liquidglass/music/AndroidBridge;->webView:Landroid/webkit/WebView;
    invoke-direct {v1, v0, v2}, Lcom/liquidglass/music/LoginDialogTask;-><init>(Landroid/app/Activity;Landroid/webkit/WebView;)V
    invoke-virtual {v0, v1}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V
    return-void
.end method

.method public getSavedNeteaseCookie()Ljava/lang/String;
    .registers 3
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    :try_start
    invoke-static {}, Landroid/webkit/CookieManager;->getInstance()Landroid/webkit/CookieManager;
    move-result-object v0
    const-string v1, "https://music.163.com"
    invoke-virtual {v0, v1}, Landroid/webkit/CookieManager;->getCookie(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v0
    if-eqz v0, :empty_ck
    return-object v0
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :empty_ck
    :empty_ck
    const-string v0, ""
    return-object v0
.end method

.method public clearNeteaseWebCookie()V
    .locals 3
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    :try_start
    invoke-static {}, Landroid/webkit/CookieManager;->getInstance()Landroid/webkit/CookieManager;
    move-result-object v0
    if-eqz v0, :done
    const-string v1, "https://music.163.com"
    const-string v2, "MUSIC_U=; Max-Age=0; Path=/"
    invoke-virtual {v0, v1, v2}, Landroid/webkit/CookieManager;->setCookie(Ljava/lang/String;Ljava/lang/String;)V
    const-string v2, "MUSIC_U=; Max-Age=0; Domain=.163.com; Path=/"
    invoke-virtual {v0, v1, v2}, Landroid/webkit/CookieManager;->setCookie(Ljava/lang/String;Ljava/lang/String;)V
    const-string v2, "__csrf=; Max-Age=0; Path=/"
    invoke-virtual {v0, v1, v2}, Landroid/webkit/CookieManager;->setCookie(Ljava/lang/String;Ljava/lang/String;)V
    const-string v2, "__csrf=; Max-Age=0; Domain=.163.com; Path=/"
    invoke-virtual {v0, v1, v2}, Landroid/webkit/CookieManager;->setCookie(Ljava/lang/String;Ljava/lang/String;)V
    const-string v2, "MUSIC_A_T=; Max-Age=0; Domain=.163.com; Path=/"
    invoke-virtual {v0, v1, v2}, Landroid/webkit/CookieManager;->setCookie(Ljava/lang/String;Ljava/lang/String;)V
    invoke-virtual {v0}, Landroid/webkit/CookieManager;->flush()V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :done
    :done
    return-void
.end method

.method public requestNeteaseApi(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    .registers 11
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    new-instance v0, Lcom/liquidglass/music/ApiTask;
    iget-object v1, p0, Lcom/liquidglass/music/AndroidBridge;->webView:Landroid/webkit/WebView;
    move-object v2, p1
    move-object v3, p2
    move-object v4, p3
    move-object v5, p4
    invoke-direct/range {v0 .. v5}, Lcom/liquidglass/music/ApiTask;-><init>(Landroid/webkit/WebView;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    invoke-static {v0}, Lcom/liquidglass/music/ApiTask;->submit(Lcom/liquidglass/music/ApiTask;)V
    return-void
.end method

.method public scanLocalMusic()V
    .registers 4
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    iget-object v0, p0, Lcom/liquidglass/music/AndroidBridge;->webView:Landroid/webkit/WebView;
    new-instance v1, Lcom/liquidglass/music/EvalJsTask;
    const-string v2, "document.getElementById('audio-file-input').click()"
    invoke-direct {v1, v0, v2}, Lcom/liquidglass/music/EvalJsTask;-><init>(Landroid/webkit/WebView;Ljava/lang/String;)V
    invoke-virtual {v0, v1}, Landroid/view/View;->post(Ljava/lang/Runnable;)Z
    return-void
.end method

.method public setAtomicIslandEnabled(Z)V
    .locals 0
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    invoke-static {p1}, Lcom/liquidglass/music/LiveIslandHelper;->setEnabled(Z)V
    return-void
.end method

.method public setNativeCardLyricEnabled(Z)V
    .locals 0
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    invoke-static {p1}, Lcom/liquidglass/music/MediaSessionHelper;->setNativeCardLyricEnabled(Z)V
    return-void
.end method

.method public getLiveUpdateStatus()Ljava/lang/String;
    .locals 1
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    iget-object v0, p0, Lcom/liquidglass/music/AndroidBridge;->act:Landroid/app/Activity;
    invoke-static {v0}, Lcom/liquidglass/music/LiveIslandHelper;->getStatusString(Landroid/content/Context;)Ljava/lang/String;
    move-result-object v0
    return-object v0
.end method

.method public openLiveUpdateSettings()V
    .locals 1
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    iget-object v0, p0, Lcom/liquidglass/music/AndroidBridge;->act:Landroid/app/Activity;
    invoke-static {v0}, Lcom/liquidglass/music/LiveIslandHelper;->openPromotionSettings(Landroid/app/Activity;)V
    return-void
.end method

.method public isShizukuRunning()Z
    .locals 1
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    invoke-static {}, Lcom/liquidglass/music/ShizukuHelper;->isRunning()Z
    move-result v0
    return v0
.end method

.method public unlockIslandViaShizuku()Ljava/lang/String;
    .locals 1
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    iget-object v0, p0, Lcom/liquidglass/music/AndroidBridge;->act:Landroid/app/Activity;
    invoke-static {v0}, Lcom/liquidglass/music/ShizukuHelper;->requestOrUnlock(Landroid/app/Activity;)Ljava/lang/String;
    move-result-object v0
    return-object v0
.end method

.method public getAppPackageName()Ljava/lang/String;
    .locals 1
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    iget-object v0, p0, Lcom/liquidglass/music/AndroidBridge;->act:Landroid/app/Activity;
    invoke-virtual {v0}, Landroid/content/Context;->getPackageName()Ljava/lang/String;
    move-result-object v0
    return-object v0
.end method

.method public updateMediaFav(Z)V
    .locals 0
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    invoke-static {p1}, Lcom/liquidglass/music/NotifViewsHelper;->setFav(Z)V
    return-void
.end method

.method public setLandscapeMode(Z)V
    .registers 4
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    iget-object v0, p0, Lcom/liquidglass/music/AndroidBridge;->act:Landroid/app/Activity;
    new-instance v1, Lcom/liquidglass/music/OrientationTask;
    invoke-direct {v1, v0, p1}, Lcom/liquidglass/music/OrientationTask;-><init>(Landroid/app/Activity;Z)V
    invoke-virtual {v0, v1}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V
    return-void
.end method

.method public isInMultiWindowMode()Z
    .locals 2
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    const/4 v1, 0x0
    :try_start
    iget-object v0, p0, Lcom/liquidglass/music/AndroidBridge;->act:Landroid/app/Activity;
    if-eqz v0, :ret
    invoke-virtual {v0}, Landroid/app/Activity;->isInMultiWindowMode()Z
    move-result v1
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_mw
    goto :ret
    :catch_mw
    move-exception v0
    :ret
    return v1
.end method

.method public setPlaybackSpeed(F)V
    .locals 0
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    invoke-static {p1}, Lcom/liquidglass/music/MediaSessionHelper;->setPlaybackSpeed(F)V
    return-void
.end method

.method public getNetworkTransportType()Ljava/lang/String;
    .locals 1
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    iget-object v0, p0, Lcom/liquidglass/music/AndroidBridge;->act:Landroid/app/Activity;
    invoke-static {v0}, Lcom/liquidglass/music/StorageCacheHelper;->getNetworkTransportType(Landroid/content/Context;)Ljava/lang/String;
    move-result-object v0
    return-object v0
.end method

.method public getWebViewCacheBytes()J
    .locals 2
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    iget-object v0, p0, Lcom/liquidglass/music/AndroidBridge;->act:Landroid/app/Activity;
    invoke-virtual {v0}, Landroid/content/Context;->getCacheDir()Ljava/io/File;
    move-result-object v0
    invoke-static {v0}, Lcom/liquidglass/music/StorageCacheHelper;->dirBytes(Ljava/io/File;)J
    move-result-wide v0
    return-wide v0
.end method

.method public clearWebViewCacheSafely()J
    .locals 5
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    iget-object v0, p0, Lcom/liquidglass/music/AndroidBridge;->act:Landroid/app/Activity;
    invoke-virtual {v0}, Landroid/content/Context;->getCacheDir()Ljava/io/File;
    move-result-object v1
    invoke-static {v1}, Lcom/liquidglass/music/StorageCacheHelper;->deleteChildren(Ljava/io/File;)J
    move-result-wide v2
    new-instance v1, Lcom/liquidglass/music/CacheClearTask;
    iget-object v4, p0, Lcom/liquidglass/music/AndroidBridge;->webView:Landroid/webkit/WebView;
    invoke-direct {v1, v4}, Lcom/liquidglass/music/CacheClearTask;-><init>(Landroid/webkit/WebView;)V
    invoke-virtual {v0, v1}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V
    return-wide v2
.end method

.method public getIslandDiagJson()Ljava/lang/String;
    .locals 1
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    iget-object v0, p0, Lcom/liquidglass/music/AndroidBridge;->act:Landroid/app/Activity;
    invoke-static {v0}, Lcom/liquidglass/music/VendorIslandHelper;->getIslandDiagJson(Landroid/content/Context;)Ljava/lang/String;
    move-result-object v0
    return-object v0
.end method

.method public setHyperForceFocusMode(Z)V
    .locals 0
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    invoke-static {p1}, Lcom/liquidglass/music/VendorIslandHelper;->setHyperForceFocusMode(Z)V
    return-void
.end method

.method public requestHttpProxy(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Z)V
    .locals 9
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    new-instance v0, Lcom/liquidglass/music/GenericHttpTask;
    iget-object v1, p0, Lcom/liquidglass/music/AndroidBridge;->webView:Landroid/webkit/WebView;
    move-object v2, p1
    move-object v3, p2
    move-object v4, p3
    move-object v5, p4
    move-object v6, p5
    move v7, p6
    invoke-direct/range {v0 .. v7}, Lcom/liquidglass/music/GenericHttpTask;-><init>(Landroid/webkit/WebView;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Z)V
    invoke-static {v0}, Lcom/liquidglass/music/GenericHttpTask;->submit(Lcom/liquidglass/music/GenericHttpTask;)V
    return-void
.end method

.method public setConcurrentAudioEnabled(Z)V
    .locals 0
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    invoke-static {p1}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->setEnabled(Z)V
    return-void
.end method

.method public concurrentPlayUrl(Ljava/lang/String;IFF)V
    .locals 0
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    invoke-static {p1, p2, p3, p4}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->playUrl(Ljava/lang/String;IFF)V
    return-void
.end method

.method public concurrentPause()V
    .locals 0
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    invoke-static {}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->pause()V
    return-void
.end method

.method public concurrentResume()V
    .locals 0
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    invoke-static {}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->resume()V
    return-void
.end method

.method public concurrentSeekTo(I)V
    .locals 0
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    invoke-static {p1}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->seekTo(I)V
    return-void
.end method

.method public concurrentSetVolume(F)V
    .locals 0
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    invoke-static {p1}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->setVolume(F)V
    return-void
.end method

.method public concurrentSetSpeed(F)V
    .locals 0
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    invoke-static {p1}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->setSpeed(F)V
    return-void
.end method

.method public concurrentStop()V
    .locals 0
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    invoke-static {}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->stop()V
    return-void
.end method

