.class public Lcom/liquidglass/music/LoginWebClient;
.super Landroid/webkit/WebViewClient;
.implements Ljava/lang/Runnable;

.field private captured:Z
.field private final dialog:Landroid/app/AlertDialog;
.field private final initMusicU:Ljava/lang/String;
.field private final loginWeb:Landroid/webkit/WebView;
.field private final mainWeb:Landroid/webkit/WebView;

.method public constructor <init>(Landroid/webkit/WebView;Landroid/app/AlertDialog;Landroid/webkit/WebView;)V
    .registers 6
    invoke-direct {p0}, Landroid/webkit/WebViewClient;-><init>()V
    iput-object p1, p0, Lcom/liquidglass/music/LoginWebClient;->mainWeb:Landroid/webkit/WebView;
    iput-object p2, p0, Lcom/liquidglass/music/LoginWebClient;->dialog:Landroid/app/AlertDialog;
    iput-object p3, p0, Lcom/liquidglass/music/LoginWebClient;->loginWeb:Landroid/webkit/WebView;
    const/4 v0, 0x0
    iput-boolean v0, p0, Lcom/liquidglass/music/LoginWebClient;->captured:Z

    const/4 v0, 0x0
    :try_start
    invoke-static {}, Landroid/webkit/CookieManager;->getInstance()Landroid/webkit/CookieManager;
    move-result-object v1
    if-eqz v1, :extract_init
    const-string v0, "https://music.163.com"
    invoke-virtual {v1, v0}, Landroid/webkit/CookieManager;->getCookie(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v0
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_init
    goto :extract_init
    :catch_init
    move-exception v1
    const/4 v0, 0x0
    :extract_init
    invoke-static {v0}, Lcom/liquidglass/music/LoginWebClient;->extractMusicU(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v0
    iput-object v0, p0, Lcom/liquidglass/music/LoginWebClient;->initMusicU:Ljava/lang/String;

    if-eqz p3, :done_ctor
    const-wide/16 v0, 0x15e
    invoke-virtual {p3, p0, v0, v1}, Landroid/view/View;->postDelayed(Ljava/lang/Runnable;J)Z
    :done_ctor
    return-void
.end method

.method private static extractMusicU(Ljava/lang/String;)Ljava/lang/String;
    .registers 4
    if-eqz p0, :ret_empty
    const-string v0, "MUSIC_U="
    invoke-virtual {p0, v0}, Ljava/lang/String;->indexOf(Ljava/lang/String;)I
    move-result v0
    if-ltz v0, :ret_empty
    add-int/lit8 v0, v0, 0x8
    const/16 v1, 0x3b
    invoke-virtual {p0, v1, v0}, Ljava/lang/String;->indexOf(II)I
    move-result v1
    if-ltz v1, :sub_end
    invoke-virtual {p0, v0, v1}, Ljava/lang/String;->substring(II)Ljava/lang/String;
    move-result-object v0
    invoke-virtual {v0}, Ljava/lang/String;->trim()Ljava/lang/String;
    move-result-object v0
    return-object v0

    :sub_end
    invoke-virtual {p0, v0}, Ljava/lang/String;->substring(I)Ljava/lang/String;
    move-result-object v0
    invoke-virtual {v0}, Ljava/lang/String;->trim()Ljava/lang/String;
    move-result-object v0
    return-object v0

    :ret_empty
    const-string v0, ""
    return-object v0
.end method

.method private checkAndDeliverCookie()V
    .registers 6
    iget-boolean v0, p0, Lcom/liquidglass/music/LoginWebClient;->captured:Z
    if-eqz v0, :do_chk
    return-void
    :do_chk
    :try_start
    invoke-static {}, Landroid/webkit/CookieManager;->getInstance()Landroid/webkit/CookieManager;
    move-result-object v0
    if-eqz v0, :done
    const-string v1, "https://music.163.com"
    invoke-virtual {v0, v1}, Landroid/webkit/CookieManager;->getCookie(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v1
    if-eqz v1, :done
    invoke-static {v1}, Lcom/liquidglass/music/LoginWebClient;->extractMusicU(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v2
    invoke-virtual {v2}, Ljava/lang/String;->length()I
    move-result v3
    const/16 v4, 0xa
    if-le v3, v4, :done

    iget-object v3, p0, Lcom/liquidglass/music/LoginWebClient;->initMusicU:Ljava/lang/String;
    invoke-virtual {v2, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v3
    if-nez v3, :done

    const/4 v2, 0x1
    iput-boolean v2, p0, Lcom/liquidglass/music/LoginWebClient;->captured:Z
    invoke-virtual {v0}, Landroid/webkit/CookieManager;->flush()V

    invoke-static {v1}, Lorg/json/JSONObject;->quote(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v1
    new-instance v2, Ljava/lang/StringBuilder;
    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V
    const-string v3, "window.onNeteaseWebLoginSuccess && window.onNeteaseWebLoginSuccess("
    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    const-string v1, ")"
    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v1
    iget-object v2, p0, Lcom/liquidglass/music/LoginWebClient;->mainWeb:Landroid/webkit/WebView;
    const/4 v3, 0x0
    invoke-virtual {v2, v1, v3}, Landroid/webkit/WebView;->evaluateJavascript(Ljava/lang/String;Landroid/webkit/ValueCallback;)V
    iget-object v1, p0, Lcom/liquidglass/music/LoginWebClient;->dialog:Landroid/app/AlertDialog;
    invoke-virtual {v1}, Landroid/app/Dialog;->dismiss()V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_err
    goto :done
    :catch_err
    move-exception v0
    :done
    return-void
.end method

.method public onPageFinished(Landroid/webkit/WebView;Ljava/lang/String;)V
    .registers 3
    invoke-super {p0, p1, p2}, Landroid/webkit/WebViewClient;->onPageFinished(Landroid/webkit/WebView;Ljava/lang/String;)V
    invoke-direct {p0}, Lcom/liquidglass/music/LoginWebClient;->checkAndDeliverCookie()V
    return-void
.end method

.method public run()V
    .registers 4
    iget-boolean v0, p0, Lcom/liquidglass/music/LoginWebClient;->captured:Z
    if-nez v0, :stop_poll
    iget-object v0, p0, Lcom/liquidglass/music/LoginWebClient;->dialog:Landroid/app/AlertDialog;
    if-eqz v0, :stop_poll
    invoke-virtual {v0}, Landroid/app/Dialog;->isShowing()Z
    move-result v0
    if-eqz v0, :stop_poll
    invoke-direct {p0}, Lcom/liquidglass/music/LoginWebClient;->checkAndDeliverCookie()V
    iget-boolean v0, p0, Lcom/liquidglass/music/LoginWebClient;->captured:Z
    if-nez v0, :stop_poll
    iget-object v0, p0, Lcom/liquidglass/music/LoginWebClient;->loginWeb:Landroid/webkit/WebView;
    if-eqz v0, :stop_poll
    const-wide/16 v1, 0x15e
    invoke-virtual {v0, p0, v1, v2}, Landroid/view/View;->postDelayed(Ljava/lang/Runnable;J)Z
    :stop_poll
    return-void
.end method
