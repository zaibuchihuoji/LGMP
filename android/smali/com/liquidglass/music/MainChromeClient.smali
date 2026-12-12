.class public Lcom/liquidglass/music/MainChromeClient;
.super Landroid/webkit/WebChromeClient;

.field private final act:Lcom/liquidglass/music/MainActivity;

.method public constructor <init>(Lcom/liquidglass/music/MainActivity;)V
    .registers 2
    invoke-direct {p0}, Landroid/webkit/WebChromeClient;-><init>()V
    iput-object p1, p0, Lcom/liquidglass/music/MainChromeClient;->act:Lcom/liquidglass/music/MainActivity;
    return-void
.end method

.method public onShowFileChooser(Landroid/webkit/WebView;Landroid/webkit/ValueCallback;Landroid/webkit/WebChromeClient$FileChooserParams;)Z
    .registers 6
    iget-object v0, p0, Lcom/liquidglass/music/MainChromeClient;->act:Lcom/liquidglass/music/MainActivity;
    iget-object v1, v0, Lcom/liquidglass/music/MainActivity;->fileCallback:Landroid/webkit/ValueCallback;
    if-eqz v1, :no_prev
    const/4 v0, 0x0
    invoke-interface {v1, v0}, Landroid/webkit/ValueCallback;->onReceiveValue(Ljava/lang/Object;)V
    iget-object v0, p0, Lcom/liquidglass/music/MainChromeClient;->act:Lcom/liquidglass/music/MainActivity;
    :no_prev
    iput-object p2, v0, Lcom/liquidglass/music/MainActivity;->fileCallback:Landroid/webkit/ValueCallback;
    :try_start
    invoke-virtual {p3}, Landroid/webkit/WebChromeClient$FileChooserParams;->createIntent()Landroid/content/Intent;
    move-result-object v1
    const/16 p1, 0x3e9
    invoke-virtual {v0, v1, p1}, Landroid/app/Activity;->startActivityForResult(Landroid/content/Intent;I)V
    :try_end
    .catch Ljava/lang/Exception; {:try_start .. :try_end} :catch_err
    const/4 v0, 0x1
    return v0
    :catch_err
    const/4 v1, 0x0
    iput-object v1, v0, Lcom/liquidglass/music/MainActivity;->fileCallback:Landroid/webkit/ValueCallback;
    const/4 v0, 0x0
    return v0
.end method
