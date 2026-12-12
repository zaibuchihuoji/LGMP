.class public Lcom/liquidglass/music/CacheClearTask;
.super Ljava/lang/Object;
.implements Ljava/lang/Runnable;

.field private final webView:Landroid/webkit/WebView;

.method public constructor <init>(Landroid/webkit/WebView;)V
    .registers 2
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/liquidglass/music/CacheClearTask;->webView:Landroid/webkit/WebView;
    return-void
.end method

.method public run()V
    .registers 3
    :try_start
    iget-object v0, p0, Lcom/liquidglass/music/CacheClearTask;->webView:Landroid/webkit/WebView;
    if-eqz v0, :done
    const/4 v1, 0x1
    invoke-virtual {v0, v1}, Landroid/webkit/WebView;->clearCache(Z)V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :done
    :done
    return-void
.end method
