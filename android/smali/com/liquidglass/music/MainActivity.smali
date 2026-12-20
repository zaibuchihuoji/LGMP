.class public Lcom/liquidglass/music/MainActivity;
.super Landroid/app/Activity;

.field public fileCallback:Landroid/webkit/ValueCallback;
.field private webView:Landroid/webkit/WebView;

.method public constructor <init>()V
    .registers 1
    invoke-direct {p0}, Landroid/app/Activity;-><init>()V
    return-void
.end method

.method protected onActivityResult(IILandroid/content/Intent;)V
    .registers 6
    invoke-super {p0, p1, p2, p3}, Landroid/app/Activity;->onActivityResult(IILandroid/content/Intent;)V
    const/16 v0, 0x3e9
    if-ne p1, v0, :done
    iget-object v0, p0, Lcom/liquidglass/music/MainActivity;->fileCallback:Landroid/webkit/ValueCallback;
    if-eqz v0, :done
    invoke-static {p2, p3}, Landroid/webkit/WebChromeClient$FileChooserParams;->parseResult(ILandroid/content/Intent;)[Landroid/net/Uri;
    move-result-object v1
    invoke-interface {v0, v1}, Landroid/webkit/ValueCallback;->onReceiveValue(Ljava/lang/Object;)V
    const/4 v0, 0x0
    iput-object v0, p0, Lcom/liquidglass/music/MainActivity;->fileCallback:Landroid/webkit/ValueCallback;
    :done
    return-void
.end method

.method public onBackPressed()V
    .registers 4
    iget-object v0, p0, Lcom/liquidglass/music/MainActivity;->webView:Landroid/webkit/WebView;
    if-eqz v0, :fallback
    new-instance v1, Lcom/liquidglass/music/BackCallback;
    invoke-direct {v1, p0}, Lcom/liquidglass/music/BackCallback;-><init>(Landroid/app/Activity;)V
    const-string v2, "window.handleAndroidBack ? window.handleAndroidBack() : false"
    invoke-virtual {v0, v2, v1}, Landroid/webkit/WebView;->evaluateJavascript(Ljava/lang/String;Landroid/webkit/ValueCallback;)V
    return-void
    :fallback
    invoke-super {p0}, Landroid/app/Activity;->onBackPressed()V
    return-void
.end method

.method protected onCreate(Landroid/os/Bundle;)V
    .registers 7
    invoke-super {p0, p1}, Landroid/app/Activity;->onCreate(Landroid/os/Bundle;)V
    const/4 v0, 0x1
    invoke-virtual {p0, v0}, Landroid/app/Activity;->requestWindowFeature(I)Z

    invoke-virtual {p0}, Landroid/app/Activity;->getWindow()Landroid/view/Window;
    move-result-object v2
    const/high16 v3, -0x80000000
    invoke-virtual {v2, v3}, Landroid/view/Window;->addFlags(I)V
    const/4 v3, 0x0
    invoke-virtual {v2, v3}, Landroid/view/Window;->setStatusBarColor(I)V
    invoke-virtual {v2, v3}, Landroid/view/Window;->setNavigationBarColor(I)V
    invoke-virtual {v2}, Landroid/view/Window;->getDecorView()Landroid/view/View;
    move-result-object v3
    const/16 v4, 0x2710
    invoke-virtual {v3, v4}, Landroid/view/View;->setSystemUiVisibility(I)V

    sget v3, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v4, 0x1c
    if-lt v3, v4, :skip_cutout
    invoke-virtual {v2}, Landroid/view/Window;->getAttributes()Landroid/view/WindowManager$LayoutParams;
    move-result-object v3
    const/4 v4, 0x1
    iput v4, v3, Landroid/view/WindowManager$LayoutParams;->layoutInDisplayCutoutMode:I
    invoke-virtual {v2, v3}, Landroid/view/Window;->setAttributes(Landroid/view/WindowManager$LayoutParams;)V
    :skip_cutout
    invoke-static {p0, v2}, Lcom/liquidglass/music/MainActivity;->enableHighRefreshRate(Landroid/app/Activity;Landroid/view/Window;)V

    # Android 13+ (API 33+) runtime POST_NOTIFICATIONS permission for Atomic Island / MediaStyle
    sget v3, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v4, 0x21
    if-lt v3, v4, :skip_notif_perm
    const-string v3, "android.permission.POST_NOTIFICATIONS"
    invoke-virtual {p0, v3}, Landroid/app/Activity;->checkSelfPermission(Ljava/lang/String;)I
    move-result v4
    if-eqz v4, :skip_notif_perm
    const/4 v4, 0x1
    new-array v2, v4, [Ljava/lang/String;
    const/4 v4, 0x0
    aput-object v3, v2, v4
    const/16 v4, 0x3ea
    invoke-virtual {p0, v2, v4}, Landroid/app/Activity;->requestPermissions([Ljava/lang/String;I)V
    :skip_notif_perm

    new-instance v1, Lcom/liquidglass/music/KeepAliveWebView;
    invoke-direct {v1, p0}, Lcom/liquidglass/music/KeepAliveWebView;-><init>(Landroid/content/Context;)V
    iput-object v1, p0, Lcom/liquidglass/music/MainActivity;->webView:Landroid/webkit/WebView;

    invoke-static {p0, v1}, Lcom/liquidglass/music/MediaSessionHelper;->init(Landroid/content/Context;Landroid/webkit/WebView;)V
    invoke-static {p0}, Lcom/liquidglass/music/ShizukuXmsfHelper;->healXmsfIfPermitted(Landroid/content/Context;)V

    invoke-virtual {v1}, Landroid/webkit/WebView;->getSettings()Landroid/webkit/WebSettings;
    move-result-object v2
    invoke-virtual {v2, v0}, Landroid/webkit/WebSettings;->setJavaScriptEnabled(Z)V
    invoke-virtual {v2, v0}, Landroid/webkit/WebSettings;->setDomStorageEnabled(Z)V
    invoke-virtual {v2, v0}, Landroid/webkit/WebSettings;->setDatabaseEnabled(Z)V
    invoke-virtual {v2, v0}, Landroid/webkit/WebSettings;->setAllowFileAccess(Z)V
    invoke-virtual {v2, v0}, Landroid/webkit/WebSettings;->setAllowContentAccess(Z)V
    invoke-virtual {v2, v0}, Landroid/webkit/WebSettings;->setAllowFileAccessFromFileURLs(Z)V
    invoke-virtual {v2, v0}, Landroid/webkit/WebSettings;->setAllowUniversalAccessFromFileURLs(Z)V
    const/4 v3, 0x0
    invoke-virtual {v2, v3}, Landroid/webkit/WebSettings;->setMediaPlaybackRequiresUserGesture(Z)V
    invoke-virtual {v2, v3}, Landroid/webkit/WebSettings;->setMixedContentMode(I)V

    invoke-static {}, Landroid/webkit/CookieManager;->getInstance()Landroid/webkit/CookieManager;
    move-result-object v2
    invoke-virtual {v2, v0}, Landroid/webkit/CookieManager;->setAcceptCookie(Z)V
    invoke-virtual {v2, v1, v0}, Landroid/webkit/CookieManager;->setAcceptThirdPartyCookies(Landroid/webkit/WebView;Z)V

    new-instance v2, Lcom/liquidglass/music/SafeWebViewClient;
    invoke-direct {v2, p0}, Lcom/liquidglass/music/SafeWebViewClient;-><init>(Landroid/app/Activity;)V
    invoke-virtual {v1, v2}, Landroid/webkit/WebView;->setWebViewClient(Landroid/webkit/WebViewClient;)V

    sget v2, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v3, 0x1a
    if-lt v2, v3, :after_init_prio
    invoke-virtual {v1, v0, v0}, Landroid/webkit/WebView;->setRendererPriorityPolicy(IZ)V
    :after_init_prio

    new-instance v2, Lcom/liquidglass/music/MainChromeClient;
    invoke-direct {v2, p0}, Lcom/liquidglass/music/MainChromeClient;-><init>(Lcom/liquidglass/music/MainActivity;)V
    invoke-virtual {v1, v2}, Landroid/webkit/WebView;->setWebChromeClient(Landroid/webkit/WebChromeClient;)V

    new-instance v2, Lcom/liquidglass/music/AndroidBridge;
    invoke-direct {v2, p0, v1}, Lcom/liquidglass/music/AndroidBridge;-><init>(Landroid/app/Activity;Landroid/webkit/WebView;)V
    const-string v3, "AndroidBridge"
    invoke-virtual {v1, v2, v3}, Landroid/webkit/WebView;->addJavascriptInterface(Ljava/lang/Object;Ljava/lang/String;)V

    const/4 v2, 0x2
    invoke-virtual {v1, v2}, Landroid/view/View;->setOverScrollMode(I)V
    const/4 v2, 0x0
    invoke-virtual {v1, v2}, Landroid/view/View;->setVerticalScrollBarEnabled(Z)V
    invoke-virtual {v1, v2}, Landroid/view/View;->setHorizontalScrollBarEnabled(Z)V
    invoke-virtual {v1, v2}, Landroid/view/View;->setBackgroundColor(I)V

    invoke-virtual {p0, v1}, Landroid/app/Activity;->setContentView(Landroid/view/View;)V
    const-string v2, "file:///android_asset/index.html"
    invoke-virtual {v1, v2}, Landroid/webkit/WebView;->loadUrl(Ljava/lang/String;)V
    return-void
.end method


.method private static enableHighRefreshRate(Landroid/app/Activity;Landroid/view/Window;)V
    .registers 14
    :try_start
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x17
    if-lt v0, v1, :done

    invoke-virtual {p0}, Landroid/app/Activity;->getWindowManager()Landroid/view/WindowManager;
    move-result-object v0
    if-eqz v0, :done
    invoke-interface {v0}, Landroid/view/WindowManager;->getDefaultDisplay()Landroid/view/Display;
    move-result-object v1
    if-eqz v1, :done

    invoke-virtual {v1}, Landroid/view/Display;->getMode()Landroid/view/Display$Mode;
    move-result-object v0
    if-eqz v0, :done
    invoke-virtual {v0}, Landroid/view/Display$Mode;->getPhysicalWidth()I
    move-result v2
    invoke-virtual {v0}, Landroid/view/Display$Mode;->getPhysicalHeight()I
    move-result v3
    invoke-virtual {v0}, Landroid/view/Display$Mode;->getModeId()I
    move-result v6
    invoke-virtual {v0}, Landroid/view/Display$Mode;->getRefreshRate()F
    move-result v7

    invoke-virtual {v1}, Landroid/view/Display;->getSupportedModes()[Landroid/view/Display$Mode;
    move-result-object v4
    if-eqz v4, :apply_lp
    array-length v5, v4
    const/4 v8, 0x0

    :loop_start
    if-ge v8, v5, :apply_lp
    aget-object v9, v4, v8
    invoke-virtual {v9}, Landroid/view/Display$Mode;->getPhysicalWidth()I
    move-result v10
    if-ne v10, v2, :next_i
    invoke-virtual {v9}, Landroid/view/Display$Mode;->getPhysicalHeight()I
    move-result v10
    if-ne v10, v3, :next_i
    invoke-virtual {v9}, Landroid/view/Display$Mode;->getRefreshRate()F
    move-result v10
    cmpl-float v11, v10, v7
    if-lez v11, :next_i
    move v7, v10
    invoke-virtual {v9}, Landroid/view/Display$Mode;->getModeId()I
    move-result v6

    :next_i
    add-int/lit8 v8, v8, 0x1
    goto :loop_start

    :apply_lp
    invoke-virtual {p1}, Landroid/view/Window;->getAttributes()Landroid/view/WindowManager$LayoutParams;
    move-result-object v0
    iput v6, v0, Landroid/view/WindowManager$LayoutParams;->preferredDisplayModeId:I
    iput v7, v0, Landroid/view/WindowManager$LayoutParams;->preferredRefreshRate:F
    invoke-virtual {p1, v0}, Landroid/view/Window;->setAttributes(Landroid/view/WindowManager$LayoutParams;)V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_err
    goto :done
    :catch_err
    move-exception v0
    :done
    return-void
.end method

.method public onRequestPermissionsResult(I[Ljava/lang/String;[I)V
    .registers 5
    invoke-super {p0, p1, p2, p3}, Landroid/app/Activity;->onRequestPermissionsResult(I[Ljava/lang/String;[I)V
    const/16 v0, 0x3ea
    if-ne p1, v0, :done
    if-eqz p3, :done
    array-length v0, p3
    if-lez v0, :done
    const/4 v0, 0x0
    aget v0, p3, v0
    if-nez v0, :done
    const/4 v0, 0x0
    sput-object v0, Lcom/liquidglass/music/MediaSessionHelper;->lastNotifSig:Ljava/lang/String;
    const/4 v0, 0x1
    sput-boolean v0, Lcom/liquidglass/music/MediaSessionHelper;->forceFreshAlert:Z
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->postRefreshOnMainLooper()V
    :done
    return-void
.end method

.method protected onResume()V
    .locals 3
    invoke-super {p0}, Landroid/app/Activity;->onResume()V
    iget-object v0, p0, Lcom/liquidglass/music/MainActivity;->webView:Landroid/webkit/WebView;
    if-eqz v0, :done
    :try_resume_js
    const-string v1, "window.__onAndroidAppResume&&window.__onAndroidAppResume()"
    const/4 v2, 0x0
    invoke-virtual {v0, v1, v2}, Landroid/webkit/WebView;->evaluateJavascript(Ljava/lang/String;Landroid/webkit/ValueCallback;)V
    :try_resume_js_end
    .catch Ljava/lang/Throwable; {:try_resume_js .. :try_resume_js_end} :done
    :done
    return-void
.end method

.method protected onDestroy()V
    .locals 3
    invoke-static {}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->stop()V
    invoke-static {p0}, Lcom/liquidglass/music/ShizukuXmsfHelper;->healXmsfIfPermitted(Landroid/content/Context;)V
    const/4 v0, 0x0
    iput-object v0, p0, Lcom/liquidglass/music/MainActivity;->fileCallback:Landroid/webkit/ValueCallback;
    iget-object v1, p0, Lcom/liquidglass/music/MainActivity;->webView:Landroid/webkit/WebView;
    iput-object v0, p0, Lcom/liquidglass/music/MainActivity;->webView:Landroid/webkit/WebView;
    if-eqz v1, :call_super
    invoke-static {v1}, Lcom/liquidglass/music/MediaSessionHelper;->detachWebView(Landroid/webkit/WebView;)V
    :try_wv
    invoke-virtual {v1}, Landroid/view/View;->getParent()Landroid/view/ViewParent;
    move-result-object v2
    instance-of v0, v2, Landroid/view/ViewGroup;
    if-eqz v0, :after_rm_parent
    check-cast v2, Landroid/view/ViewGroup;
    invoke-virtual {v2, v1}, Landroid/view/ViewGroup;->removeView(Landroid/view/View;)V
    :after_rm_parent
    const-string v0, "AndroidBridge"
    invoke-virtual {v1, v0}, Landroid/webkit/WebView;->removeJavascriptInterface(Ljava/lang/String;)V
    invoke-virtual {v1}, Landroid/webkit/WebView;->stopLoading()V
    const/4 v0, 0x0
    invoke-virtual {v1, v0}, Landroid/webkit/WebView;->setWebChromeClient(Landroid/webkit/WebChromeClient;)V
    invoke-virtual {v1}, Landroid/view/ViewGroup;->removeAllViews()V
    invoke-virtual {v1}, Landroid/webkit/WebView;->destroy()V
    :try_wv_end
    .catch Ljava/lang/Throwable; {:try_wv .. :try_wv_end} :call_super
    :call_super
    invoke-super {p0}, Landroid/app/Activity;->onDestroy()V
    return-void
.end method
