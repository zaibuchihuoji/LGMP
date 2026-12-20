.class public Lcom/liquidglass/music/ApiTask;
.super Ljava/lang/Object;
.implements Ljava/lang/Runnable;

.field private static final POOL:Ljava/util/concurrent/Executor;
.field private static final FAST_POOL:Ljava/util/concurrent/Executor;

.field private final cookie:Ljava/lang/String;
.field private final params:Ljava/lang/String;
.field private final path:Ljava/lang/String;
.field private final reqId:Ljava/lang/String;
.field private final webView:Landroid/webkit/WebView;

.method static constructor <clinit>()V
    .registers 1
    const/4 v0, 0x6
    invoke-static {v0}, Ljava/util/concurrent/Executors;->newFixedThreadPool(I)Ljava/util/concurrent/ExecutorService;
    move-result-object v0
    sput-object v0, Lcom/liquidglass/music/ApiTask;->POOL:Ljava/util/concurrent/Executor;
    invoke-static {}, Ljava/util/concurrent/Executors;->newCachedThreadPool()Ljava/util/concurrent/ExecutorService;
    move-result-object v0
    sput-object v0, Lcom/liquidglass/music/ApiTask;->FAST_POOL:Ljava/util/concurrent/Executor;
    return-void
.end method

.method public constructor <init>(Landroid/webkit/WebView;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    .registers 6
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/liquidglass/music/ApiTask;->webView:Landroid/webkit/WebView;
    iput-object p2, p0, Lcom/liquidglass/music/ApiTask;->reqId:Ljava/lang/String;
    iput-object p3, p0, Lcom/liquidglass/music/ApiTask;->path:Ljava/lang/String;
    iput-object p4, p0, Lcom/liquidglass/music/ApiTask;->params:Ljava/lang/String;
    iput-object p5, p0, Lcom/liquidglass/music/ApiTask;->cookie:Ljava/lang/String;
    return-void
.end method

.method public static submit(Lcom/liquidglass/music/ApiTask;)V
    .registers 4
    :try_start
    iget-object v0, p0, Lcom/liquidglass/music/ApiTask;->path:Ljava/lang/String;
    if-eqz v0, :use_bg_pool
    const-string v1, "/song/lyric"
    invoke-virtual {v0, v1}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v1
    if-nez v1, :use_fast_pool
    const-string v1, "/song/enhance/"
    invoke-virtual {v0, v1}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v1
    if-nez v1, :use_fast_pool
    const-string v1, "/song/url"
    invoke-virtual {v0, v1}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v1
    if-eqz v1, :use_bg_pool
    :use_fast_pool
    sget-object v0, Lcom/liquidglass/music/ApiTask;->FAST_POOL:Ljava/util/concurrent/Executor;
    invoke-interface {v0, p0}, Ljava/util/concurrent/Executor;->execute(Ljava/lang/Runnable;)V
    return-void
    :use_bg_pool
    sget-object v0, Lcom/liquidglass/music/ApiTask;->POOL:Ljava/util/concurrent/Executor;
    invoke-interface {v0, p0}, Ljava/util/concurrent/Executor;->execute(Ljava/lang/Runnable;)V
    return-void
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :fallback
    :fallback
    move-exception v0
    new-instance v1, Ljava/lang/Thread;
    invoke-direct {v1, p0}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;)V
    invoke-virtual {v1}, Ljava/lang/Thread;->start()V
    return-void
.end method

.method private static safeReadWebViewCookie()Ljava/lang/String;
    .registers 2
    :try_start
    invoke-static {}, Landroid/webkit/CookieManager;->getInstance()Landroid/webkit/CookieManager;
    move-result-object v0
    if-eqz v0, :ret_null
    const-string v1, "https://music.163.com"
    invoke-virtual {v0, v1}, Landroid/webkit/CookieManager;->getCookie(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v0
    return-object v0
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_err
    :catch_err
    move-exception v0
    :ret_null
    const/4 v0, 0x0
    return-object v0
.end method

.method public run()V
    .registers 9
    const-string v0, "{}"
    const/4 v7, 0x0
    :try_start
    new-instance v1, Ljava/lang/StringBuilder;
    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V
    const-string v2, "https://music.163.com"
    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    iget-object v2, p0, Lcom/liquidglass/music/ApiTask;->path:Ljava/lang/String;
    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v1
    new-instance v2, Ljava/net/URL;
    invoke-direct {v2, v1}, Ljava/net/URL;-><init>(Ljava/lang/String;)V
    invoke-virtual {v2}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;
    move-result-object v2
    check-cast v2, Ljava/net/HttpURLConnection;
    move-object v7, v2
    const/16 v3, 0x1194
    invoke-virtual {v2, v3}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V
    const/16 v3, 0x1b58
    invoke-virtual {v2, v3}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V
    const-string v3, "POST"
    invoke-virtual {v2, v3}, Ljava/net/HttpURLConnection;->setRequestMethod(Ljava/lang/String;)V
    const/4 v3, 0x1
    invoke-virtual {v2, v3}, Ljava/net/HttpURLConnection;->setDoOutput(Z)V
    const-string v3, "Connection"
    const-string v4, "keep-alive"
    invoke-virtual {v2, v3, v4}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V
    const-string v3, "Content-Type"
    const-string v4, "application/x-www-form-urlencoded; charset=UTF-8"
    invoke-virtual {v2, v3, v4}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V
    const-string v3, "Referer"
    const-string v4, "https://music.163.com/"
    invoke-virtual {v2, v3, v4}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V
    const-string v3, "Origin"
    const-string v4, "https://music.163.com"
    invoke-virtual {v2, v3, v4}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V
    const-string v3, "Accept-Encoding"
    const-string v4, "gzip"
    invoke-virtual {v2, v3, v4}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V
    const-string v3, "User-Agent"
    const-string v4, "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/124.0.0.0 Safari/537.36"
    invoke-virtual {v2, v3, v4}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    new-instance v3, Ljava/lang/StringBuilder;
    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V
    const-string v4, "os=pc; appver=2.10.13; "
    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    iget-object v4, p0, Lcom/liquidglass/music/ApiTask;->cookie:Ljava/lang/String;
    if-eqz v4, :try_cm_fallback
    invoke-virtual {v4}, Ljava/lang/String;->length()I
    move-result v5
    if-lez v5, :try_cm_fallback
    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    const-string v5, "MUSIC_U="
    invoke-virtual {v4, v5}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v5
    if-nez v5, :set_ck
    const-string v5, "; "
    invoke-virtual {v3, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    :try_cm_fallback
    invoke-static {}, Lcom/liquidglass/music/ApiTask;->safeReadWebViewCookie()Ljava/lang/String;
    move-result-object v4
    if-eqz v4, :set_ck
    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    :set_ck
    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v3
    const-string v4, "Cookie"
    invoke-virtual {v2, v4, v3}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    invoke-virtual {v2}, Ljava/net/HttpURLConnection;->getOutputStream()Ljava/io/OutputStream;
    move-result-object v3
    iget-object v4, p0, Lcom/liquidglass/music/ApiTask;->params:Ljava/lang/String;
    if-eqz v4, :write_done
    const-string v5, "UTF-8"
    invoke-virtual {v4, v5}, Ljava/lang/String;->getBytes(Ljava/lang/String;)[B
    move-result-object v4
    invoke-virtual {v3, v4}, Ljava/io/OutputStream;->write([B)V
    :write_done
    invoke-virtual {v3}, Ljava/io/OutputStream;->flush()V
    invoke-virtual {v3}, Ljava/io/OutputStream;->close()V

    :try_in_start
    invoke-virtual {v2}, Ljava/net/HttpURLConnection;->getInputStream()Ljava/io/InputStream;
    move-result-object v3
    :try_in_end
    .catch Ljava/lang/Throwable; {:try_in_start .. :try_in_end} :use_err_stream
    goto :check_stream

    :use_err_stream
    move-exception v3
    invoke-virtual {v2}, Ljava/net/HttpURLConnection;->getErrorStream()Ljava/io/InputStream;
    move-result-object v3

    :check_stream
    if-eqz v3, :disc_ok
    invoke-virtual {v2}, Ljava/net/HttpURLConnection;->getContentEncoding()Ljava/lang/String;
    move-result-object v4
    if-eqz v4, :wrap_reader
    invoke-virtual {v4}, Ljava/lang/String;->toLowerCase()Ljava/lang/String;
    move-result-object v4
    const-string v5, "gzip"
    invoke-virtual {v4, v5}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v4
    if-eqz v4, :wrap_reader
    new-instance v4, Ljava/util/zip/GZIPInputStream;
    invoke-direct {v4, v3}, Ljava/util/zip/GZIPInputStream;-><init>(Ljava/io/InputStream;)V
    move-object v3, v4
    :wrap_reader
    new-instance v4, Ljava/io/BufferedReader;
    new-instance v5, Ljava/io/InputStreamReader;
    const-string v6, "UTF-8"
    invoke-direct {v5, v3, v6}, Ljava/io/InputStreamReader;-><init>(Ljava/io/InputStream;Ljava/lang/String;)V
    const/16 v6, 0x2000
    invoke-direct {v4, v5, v6}, Ljava/io/BufferedReader;-><init>(Ljava/io/Reader;I)V
    new-instance v5, Ljava/lang/StringBuilder;
    const/16 v6, 0x1000
    invoke-direct {v5, v6}, Ljava/lang/StringBuilder;-><init>(I)V
    :read_loop
    invoke-virtual {v4}, Ljava/io/BufferedReader;->readLine()Ljava/lang/String;
    move-result-object v6
    if-eqz v6, :read_done
    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    const/16 v6, 0xa
    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;
    goto :read_loop
    :read_done
    invoke-virtual {v4}, Ljava/io/BufferedReader;->close()V
    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v0
    :disc_ok
    if-eqz v7, :deliver
    invoke-virtual {v7}, Ljava/net/HttpURLConnection;->disconnect()V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_api
    goto :deliver

    :catch_api
    move-exception v3
    if-eqz v7, :deliver
    :try_disc_api
    invoke-virtual {v7}, Ljava/net/HttpURLConnection;->disconnect()V
    :try_disc_api_end
    .catch Ljava/lang/Throwable; {:try_disc_api .. :try_disc_api_end} :deliver

    :deliver
    :try_deliver_start
    iget-object v1, p0, Lcom/liquidglass/music/ApiTask;->reqId:Ljava/lang/String;
    invoke-static {v1}, Lorg/json/JSONObject;->quote(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v1
    invoke-static {v0}, Lorg/json/JSONObject;->quote(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v2
    new-instance v3, Ljava/lang/StringBuilder;
    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V
    const-string v4, "window.onNeteaseApiResponse && window.onNeteaseApiResponse("
    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v3, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    const-string v4, ","
    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v3, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    const-string v4, ")"
    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v3

    iget-object v4, p0, Lcom/liquidglass/music/ApiTask;->webView:Landroid/webkit/WebView;
    new-instance v5, Lcom/liquidglass/music/EvalJsTask;
    invoke-direct {v5, v4, v3}, Lcom/liquidglass/music/EvalJsTask;-><init>(Landroid/webkit/WebView;Ljava/lang/String;)V
    invoke-virtual {v4, v5}, Landroid/view/View;->post(Ljava/lang/Runnable;)Z
    :try_deliver_end
    .catch Ljava/lang/Throwable; {:try_deliver_start .. :try_deliver_end} :done_end
    :done_end
    return-void
.end method
