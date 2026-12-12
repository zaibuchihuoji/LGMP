.class public Lcom/liquidglass/music/LoginDialogTask;
.super Ljava/lang/Object;
.implements Ljava/lang/Runnable;
.implements Landroid/content/DialogInterface$OnClickListener;
.implements Landroid/content/DialogInterface$OnDismissListener;

.field private final act:Landroid/app/Activity;
.field private loginFrame:Landroid/widget/FrameLayout;
.field private loginWeb:Landroid/webkit/WebView;
.field private final mainWeb:Landroid/webkit/WebView;

.method public constructor <init>(Landroid/app/Activity;Landroid/webkit/WebView;)V
    .registers 3
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/liquidglass/music/LoginDialogTask;->act:Landroid/app/Activity;
    iput-object p2, p0, Lcom/liquidglass/music/LoginDialogTask;->mainWeb:Landroid/webkit/WebView;
    return-void
.end method

.method private cleanupLoginWebView()V
    .registers 4
    :try_start
    iget-object v0, p0, Lcom/liquidglass/music/LoginDialogTask;->loginWeb:Landroid/webkit/WebView;
    const/4 v2, 0x0
    iput-object v2, p0, Lcom/liquidglass/music/LoginDialogTask;->loginWeb:Landroid/webkit/WebView;
    iget-object v1, p0, Lcom/liquidglass/music/LoginDialogTask;->loginFrame:Landroid/widget/FrameLayout;
    iput-object v2, p0, Lcom/liquidglass/music/LoginDialogTask;->loginFrame:Landroid/widget/FrameLayout;
    if-eqz v1, :chk_web
    invoke-virtual {v1}, Landroid/view/ViewGroup;->removeAllViews()V
    :chk_web
    if-eqz v0, :done
    invoke-virtual {v0}, Landroid/webkit/WebView;->stopLoading()V
    invoke-virtual {v0, v2}, Landroid/webkit/WebView;->setWebViewClient(Landroid/webkit/WebViewClient;)V
    const-string v1, "about:blank"
    invoke-virtual {v0, v1}, Landroid/webkit/WebView;->loadUrl(Ljava/lang/String;)V
    invoke-virtual {v0}, Landroid/webkit/WebView;->clearHistory()V
    invoke-virtual {v0}, Landroid/webkit/WebView;->destroy()V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_err
    goto :done
    :catch_err
    move-exception v0
    :done
    return-void
.end method

.method public onDismiss(Landroid/content/DialogInterface;)V
    .registers 2
    invoke-direct {p0}, Lcom/liquidglass/music/LoginDialogTask;->cleanupLoginWebView()V
    return-void
.end method

.method public onClick(Landroid/content/DialogInterface;I)V
    .registers 6
    invoke-static {}, Landroid/webkit/CookieManager;->getInstance()Landroid/webkit/CookieManager;
    move-result-object v0
    const-string v1, "https://music.163.com"
    invoke-virtual {v0, v1}, Landroid/webkit/CookieManager;->getCookie(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v1
    if-eqz v1, :close_only
    invoke-virtual {v0}, Landroid/webkit/CookieManager;->flush()V
    invoke-static {v1}, Lorg/json/JSONObject;->quote(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v0
    new-instance v1, Ljava/lang/StringBuilder;
    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V
    const-string v2, "window.onNeteaseWebLoginSuccess && window.onNeteaseWebLoginSuccess("
    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    const-string v2, ")"
    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v1
    iget-object v2, p0, Lcom/liquidglass/music/LoginDialogTask;->mainWeb:Landroid/webkit/WebView;
    const/4 v0, 0x0
    invoke-virtual {v2, v1, v0}, Landroid/webkit/WebView;->evaluateJavascript(Ljava/lang/String;Landroid/webkit/ValueCallback;)V
    :close_only
    invoke-interface {p1}, Landroid/content/DialogInterface;->dismiss()V
    invoke-direct {p0}, Lcom/liquidglass/music/LoginDialogTask;->cleanupLoginWebView()V
    return-void
.end method

.method public run()V
    .registers 9
    iget-object v1, p0, Lcom/liquidglass/music/LoginDialogTask;->act:Landroid/app/Activity;
    if-eqz v1, : bail_out
    invoke-virtual {v1}, Landroid/app/Activity;->isFinishing()Z
    move-result v2
    if-nez v2, :bail_out

    invoke-direct {p0}, Lcom/liquidglass/music/LoginDialogTask;->cleanupLoginWebView()V

    new-instance v0, Landroid/webkit/WebView;
    invoke-direct {v0, v1}, Landroid/webkit/WebView;-><init>(Landroid/content/Context;)V
    iput-object v0, p0, Lcom/liquidglass/music/LoginDialogTask;->loginWeb:Landroid/webkit/WebView;

    invoke-virtual {v0}, Landroid/webkit/WebView;->getSettings()Landroid/webkit/WebSettings;
    move-result-object v2
    const/4 v3, 0x1
    const/4 v4, 0x0
    invoke-virtual {v2, v3}, Landroid/webkit/WebSettings;->setJavaScriptEnabled(Z)V
    invoke-virtual {v2, v3}, Landroid/webkit/WebSettings;->setDomStorageEnabled(Z)V
    invoke-virtual {v2, v3}, Landroid/webkit/WebSettings;->setDatabaseEnabled(Z)V
    invoke-virtual {v2, v3}, Landroid/webkit/WebSettings;->setUseWideViewPort(Z)V
    invoke-virtual {v2, v3}, Landroid/webkit/WebSettings;->setLoadWithOverviewMode(Z)V
    invoke-virtual {v2, v3}, Landroid/webkit/WebSettings;->setSupportZoom(Z)V
    invoke-virtual {v2, v3}, Landroid/webkit/WebSettings;->setBuiltInZoomControls(Z)V
    invoke-virtual {v2, v4}, Landroid/webkit/WebSettings;->setDisplayZoomControls(Z)V
    const/4 v3, -0x1
    invoke-virtual {v2, v3}, Landroid/webkit/WebSettings;->setCacheMode(I)V
    const-string v3, "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/124.0.0.0 Safari/537.36"
    invoke-virtual {v2, v3}, Landroid/webkit/WebSettings;->setUserAgentString(Ljava/lang/String;)V

    const/4 v3, 0x2
    invoke-virtual {v0, v3}, Landroid/view/View;->setOverScrollMode(I)V
    const/4 v3, -0x1
    invoke-virtual {v0, v3}, Landroid/webkit/WebView;->setBackgroundColor(I)V

    invoke-virtual {v1}, Landroid/content/Context;->getResources()Landroid/content/res/Resources;
    move-result-object v3
    invoke-virtual {v3}, Landroid/content/res/Resources;->getDisplayMetrics()Landroid/util/DisplayMetrics;
    move-result-object v3
    iget v3, v3, Landroid/util/DisplayMetrics;->heightPixels:I
    mul-int/lit8 v3, v3, 0x48
    div-int/lit8 v3, v3, 0x64

    new-instance v5, Landroid/widget/FrameLayout;
    invoke-direct {v5, v1}, Landroid/widget/FrameLayout;-><init>(Landroid/content/Context;)V
    iput-object v5, p0, Lcom/liquidglass/music/LoginDialogTask;->loginFrame:Landroid/widget/FrameLayout;
    const/4 v4, -0x1
    invoke-virtual {v5, v4}, Landroid/view/View;->setBackgroundColor(I)V

    new-instance v6, Landroid/widget/FrameLayout$LayoutParams;
    invoke-direct {v6, v4, v3}, Landroid/widget/FrameLayout$LayoutParams;-><init>(II)V
    invoke-virtual {v5, v0, v6}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    new-instance v6, Landroid/app/AlertDialog$Builder;
    invoke-direct {v6, v1}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V
    const-string v3, "网易云音乐官方登录"
    invoke-virtual {v6, v3}, Landroid/app/AlertDialog$Builder;->setTitle(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;
    invoke-virtual {v6, v5}, Landroid/app/AlertDialog$Builder;->setView(Landroid/view/View;)Landroid/app/AlertDialog$Builder;
    const-string v3, "已完成登录并同步"
    invoke-virtual {v6, v3, p0}, Landroid/app/AlertDialog$Builder;->setPositiveButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;
    invoke-virtual {v6}, Landroid/app/AlertDialog$Builder;->create()Landroid/app/AlertDialog;
    move-result-object v6

    invoke-virtual {v6, p0}, Landroid/app/Dialog;->setOnDismissListener(Landroid/content/DialogInterface$OnDismissListener;)V
    invoke-virtual {v6}, Landroid/app/Dialog;->show()V
    invoke-virtual {v6}, Landroid/app/Dialog;->getWindow()Landroid/view/Window;
    move-result-object v2
    if-eqz v2, :bind_client
    const/4 v3, -0x1
    const/4 v4, -0x2
    invoke-virtual {v2, v3, v4}, Landroid/view/Window;->setLayout(II)V

    :bind_client
    iget-object v7, p0, Lcom/liquidglass/music/LoginDialogTask;->mainWeb:Landroid/webkit/WebView;
    new-instance v2, Lcom/liquidglass/music/LoginWebClient;
    invoke-direct {v2, v7, v6, v0}, Lcom/liquidglass/music/LoginWebClient;-><init>(Landroid/webkit/WebView;Landroid/app/AlertDialog;Landroid/webkit/WebView;)V
    invoke-virtual {v0, v2}, Landroid/webkit/WebView;->setWebViewClient(Landroid/webkit/WebViewClient;)V
    const-string v2, "https://music.163.com/#/login"
    invoke-virtual {v0, v2}, Landroid/webkit/WebView;->loadUrl(Ljava/lang/String;)V

    :bail_out
    return-void
.end method
