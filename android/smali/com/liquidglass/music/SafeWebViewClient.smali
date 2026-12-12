.class public Lcom/liquidglass/music/SafeWebViewClient;
.super Landroid/webkit/WebViewClient;
.implements Ljava/lang/Runnable;

.field private final act:Landroid/app/Activity;

.method public constructor <init>(Landroid/app/Activity;)V
    .registers 2
    invoke-direct {p0}, Landroid/webkit/WebViewClient;-><init>()V
    iput-object p1, p0, Lcom/liquidglass/music/SafeWebViewClient;->act:Landroid/app/Activity;
    return-void
.end method

.method public run()V
    .registers 3
    :try_start
    iget-object v0, p0, Lcom/liquidglass/music/SafeWebViewClient;->act:Landroid/app/Activity;
    if-eqz v0, :done
    invoke-virtual {v0}, Landroid/app/Activity;->isFinishing()Z
    move-result v1
    if-nez v1, :done
    invoke-virtual {v0}, Landroid/app/Activity;->recreate()V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_err
    goto :done
    :catch_err
    move-exception v0
    :done
    return-void
.end method

.method public onRenderProcessGone(Landroid/webkit/WebView;Landroid/webkit/RenderProcessGoneDetail;)Z
    .registers 5
    :try_start
    if-eqz p1, :recreate_act
    invoke-virtual {p1}, Landroid/view/View;->getParent()Landroid/view/ViewParent;
    move-result-object v0
    instance-of v1, v0, Landroid/view/ViewGroup;
    if-eqz v1, :destroy_wv
    check-cast v0, Landroid/view/ViewGroup;
    invoke-virtual {v0, p1}, Landroid/view/ViewGroup;->removeView(Landroid/view/View;)V
    :destroy_wv
    invoke-virtual {p1}, Landroid/webkit/WebView;->destroy()V
    :recreate_act
    iget-object v0, p0, Lcom/liquidglass/music/SafeWebViewClient;->act:Landroid/app/Activity;
    if-eqz v0, :ret_handled
    invoke-virtual {v0, p0}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_err
    goto :ret_handled
    :catch_err
    move-exception v0
    :ret_handled
    const/4 v0, 0x1
    return v0
.end method
