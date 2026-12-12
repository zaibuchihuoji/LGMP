.class public Lcom/liquidglass/music/EvalJsTask;
.super Ljava/lang/Object;
.implements Ljava/lang/Runnable;

.field private final js:Ljava/lang/String;
.field private final webView:Landroid/webkit/WebView;

.method public constructor <init>(Landroid/webkit/WebView;Ljava/lang/String;)V
    .registers 3
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/liquidglass/music/EvalJsTask;->webView:Landroid/webkit/WebView;
    iput-object p2, p0, Lcom/liquidglass/music/EvalJsTask;->js:Ljava/lang/String;
    return-void
.end method

# Registers: v0=WebView, v1=int/bool, v2=int/bool, v3=Runnable/String, v4-v5=long(2500L), v6=null ValueCallback
.method public run()V
    .locals 7
    :try_start
    iget-object v0, p0, Lcom/liquidglass/music/EvalJsTask;->webView:Landroid/webkit/WebView;
    if-eqz v0, :done

    sget-boolean v1, Lcom/liquidglass/music/MediaSessionHelper;->lastPlaying:Z
    if-nez v1, :do_eval

    sget v1, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v2, 0x1a
    if-lt v1, v2, :schedule_idle
    const/4 v1, 0x2
    const/4 v2, 0x0
    invoke-virtual {v0, v1, v2}, Landroid/webkit/WebView;->setRendererPriorityPolicy(IZ)V

    :schedule_idle
    new-instance v3, Lcom/liquidglass/music/WebViewIdleTask;
    invoke-direct {v3}, Lcom/liquidglass/music/WebViewIdleTask;-><init>()V
    const-wide/16 v4, 0x9c4
    invoke-virtual {v0, v3, v4, v5}, Landroid/view/View;->postDelayed(Ljava/lang/Runnable;J)Z

    :do_eval
    iget-object v3, p0, Lcom/liquidglass/music/EvalJsTask;->js:Ljava/lang/String;
    const/4 v6, 0x0
    invoke-virtual {v0, v3, v6}, Landroid/webkit/WebView;->evaluateJavascript(Ljava/lang/String;Landroid/webkit/ValueCallback;)V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_err
    goto :done
    :catch_err
    move-exception v0
    :done
    return-void
.end method
