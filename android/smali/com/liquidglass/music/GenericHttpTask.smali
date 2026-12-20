.class public Lcom/liquidglass/music/GenericHttpTask;
.super Ljava/lang/Object;
.implements Ljava/lang/Runnable;

.field private static final POOL:Ljava/util/concurrent/Executor;

.field private final bodyStr:Ljava/lang/String;
.field private final followRedirects:Z
.field private final headersJson:Ljava/lang/String;
.field private final method:Ljava/lang/String;
.field private final reqId:Ljava/lang/String;
.field private final urlStr:Ljava/lang/String;
.field private final webView:Landroid/webkit/WebView;

.method static constructor <clinit>()V
    .locals 1
    invoke-static {}, Ljava/util/concurrent/Executors;->newCachedThreadPool()Ljava/util/concurrent/ExecutorService;
    move-result-object v0
    sput-object v0, Lcom/liquidglass/music/GenericHttpTask;->POOL:Ljava/util/concurrent/Executor;
    return-void
.end method

.method public constructor <init>(Landroid/webkit/WebView;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Z)V
    .locals 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/liquidglass/music/GenericHttpTask;->webView:Landroid/webkit/WebView;
    iput-object p2, p0, Lcom/liquidglass/music/GenericHttpTask;->reqId:Ljava/lang/String;
    iput-object p3, p0, Lcom/liquidglass/music/GenericHttpTask;->urlStr:Ljava/lang/String;
    iput-object p4, p0, Lcom/liquidglass/music/GenericHttpTask;->method:Ljava/lang/String;
    iput-object p5, p0, Lcom/liquidglass/music/GenericHttpTask;->headersJson:Ljava/lang/String;
    iput-object p6, p0, Lcom/liquidglass/music/GenericHttpTask;->bodyStr:Ljava/lang/String;
    iput-boolean p7, p0, Lcom/liquidglass/music/GenericHttpTask;->followRedirects:Z
    return-void
.end method

.method public static submit(Lcom/liquidglass/music/GenericHttpTask;)V
    .locals 2
    :try_start
    sget-object v0, Lcom/liquidglass/music/GenericHttpTask;->POOL:Ljava/util/concurrent/Executor;
    invoke-interface {v0, p0}, Ljava/util/concurrent/Executor;->execute(Ljava/lang/Runnable;)V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :fallback
    return-void
    :fallback
    move-exception v0
    new-instance v1, Ljava/lang/Thread;
    invoke-direct {v1, p0}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;)V
    invoke-virtual {v1}, Ljava/lang/Thread;->start()V
    return-void
.end method

.method public static isSafeExternalHttpUrl(Ljava/lang/String;)Z
    .locals 5
    const/4 v0, 0x0
    if-eqz p0, :ret_false
    :try_start
    new-instance v1, Ljava/net/URL;
    invoke-direct {v1, p0}, Ljava/net/URL;-><init>(Ljava/lang/String;)V
    invoke-virtual {v1}, Ljava/net/URL;->getProtocol()Ljava/lang/String;
    move-result-object v2
    if-eqz v2, :ret_false
    invoke-virtual {v2}, Ljava/lang/String;->toLowerCase()Ljava/lang/String;
    move-result-object v2
    const-string v3, "https"
    invoke-virtual {v3, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v3
    if-nez v3, :proto_ok
    const-string v3, "http"
    invoke-virtual {v3, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v3
    if-eqz v3, :ret_false

    :proto_ok
    invoke-virtual {v1}, Ljava/net/URL;->getHost()Ljava/lang/String;
    move-result-object v1
    if-eqz v1, :ret_false
    invoke-virtual {v1}, Ljava/lang/String;->trim()Ljava/lang/String;
    move-result-object v1
    invoke-virtual {v1}, Ljava/lang/String;->toLowerCase()Ljava/lang/String;
    move-result-object v1
    invoke-virtual {v1}, Ljava/lang/String;->length()I
    move-result v2
    if-lez v2, :ret_false

    const-string v2, "localhost"
    invoke-virtual {v2, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v2
    if-nez v2, :ret_false
    const-string v2, "0.0.0.0"
    invoke-virtual {v2, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v2
    if-nez v2, :ret_false
    const-string v2, "::1"
    invoke-virtual {v2, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v2
    if-nez v2, :ret_false
    const-string v2, "[::1]"
    invoke-virtual {v2, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v2
    if-nez v2, :ret_false
    const-string v2, ".local"
    invoke-virtual {v1, v2}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z
    move-result v2
    if-nez v2, :ret_false

    const-string v2, "127."
    invoke-virtual {v1, v2}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z
    move-result v2
    if-nez v2, :ret_false
    const-string v2, "10."
    invoke-virtual {v1, v2}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z
    move-result v2
    if-nez v2, :ret_false
    const-string v2, "192.168."
    invoke-virtual {v1, v2}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z
    move-result v2
    if-nez v2, :ret_false
    const-string v2, "169.254."
    invoke-virtual {v1, v2}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z
    move-result v2
    if-nez v2, :ret_false
    const-string v2, "[fc"
    invoke-virtual {v1, v2}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z
    move-result v2
    if-nez v2, :ret_false
    const-string v2, "[fd"
    invoke-virtual {v1, v2}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z
    move-result v2
    if-nez v2, :ret_false
    const-string v2, "[fe80:"
    invoke-virtual {v1, v2}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z
    move-result v2
    if-nez v2, :ret_false

    # Block 172.16.0.0/12 (172.16.* .. 172.31.*)
    const-string v2, "172."
    invoke-virtual {v1, v2}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z
    move-result v2
    if-eqz v2, :ret_true
    const/16 v2, 0x2e
    const/4 v3, 0x4
    invoke-virtual {v1, v2, v3}, Ljava/lang/String;->indexOf(II)I
    move-result v2
    if-le v2, v3, :ret_true
    invoke-virtual {v1, v3, v2}, Ljava/lang/String;->substring(II)Ljava/lang/String;
    move-result-object v2
    invoke-static {v2}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I
    move-result v2
    const/16 v3, 0x10
    if-lt v2, v3, :ret_true
    const/16 v3, 0x1f
    if-le v2, v3, :ret_false

    :ret_true
    const/4 v4, 0x1
    return v4
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :ret_false
    :ret_false
    return v0
.end method

.method private static applyHeadersJson(Ljava/net/HttpURLConnection;Ljava/lang/String;)V
    .locals 5
    if-eqz p1, :done
    invoke-virtual {p1}, Ljava/lang/String;->length()I
    move-result v0
    const/4 v1, 0x2
    if-lt v0, v1, :done
    :try_start
    new-instance v0, Lorg/json/JSONObject;
    invoke-direct {v0, p1}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V
    invoke-virtual {v0}, Lorg/json/JSONObject;->keys()Ljava/util/Iterator;
    move-result-object v1
    :loop_keys
    invoke-interface {v1}, Ljava/util/Iterator;->hasNext()Z
    move-result v2
    if-eqz v2, :try_done
    invoke-interface {v1}, Ljava/util/Iterator;->next()Ljava/lang/Object;
    move-result-object v2
    check-cast v2, Ljava/lang/String;
    if-eqz v2, :loop_keys
    const-string v3, ""
    invoke-virtual {v0, v2, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    move-result-object v4
    invoke-virtual {p0, v2, v4}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V
    goto :loop_keys
    :try_done
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_ignore
    return-void
    :catch_ignore
    move-exception v0
    :done
    return-void
.end method

.method private static extractSetCookies(Ljava/net/HttpURLConnection;)Ljava/lang/String;
    .locals 7
    new-instance v0, Ljava/lang/StringBuilder;
    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
    :try_start
    const/4 v1, 0x0
    :hdr_loop
    const/16 v2, 0x80
    if-ge v1, v2, :loop_end
    invoke-virtual {p0, v1}, Ljava/net/HttpURLConnection;->getHeaderFieldKey(I)Ljava/lang/String;
    move-result-object v2
    invoke-virtual {p0, v1}, Ljava/net/HttpURLConnection;->getHeaderField(I)Ljava/lang/String;
    move-result-object v3
    if-nez v2, :check_cookie_key
    if-nez v3, :next_hdr
    if-gtz v1, :loop_end
    goto :next_hdr
    :check_cookie_key
    if-eqz v3, :next_hdr
    const-string v4, "Set-Cookie"
    invoke-virtual {v4, v2}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z
    move-result v4
    if-nez v4, :is_sc
    const-string v4, "Set-Cookie2"
    invoke-virtual {v4, v2}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z
    move-result v4
    if-eqz v4, :next_hdr
    :is_sc
    const/16 v4, 0x3b
    invoke-virtual {v3, v4}, Ljava/lang/String;->indexOf(I)I
    move-result v4
    if-lez v4, :use_full_ck
    const/4 v5, 0x0
    invoke-virtual {v3, v5, v4}, Ljava/lang/String;->substring(II)Ljava/lang/String;
    move-result-object v3
    :use_full_ck
    invoke-virtual {v3}, Ljava/lang/String;->trim()Ljava/lang/String;
    move-result-object v3
    invoke-virtual {v3}, Ljava/lang/String;->length()I
    move-result v5
    if-lez v5, :next_hdr
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->length()I
    move-result v5
    if-lez v5, :append_pair
    const-string v6, "; "
    invoke-virtual {v0, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    :append_pair
    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    :next_hdr
    add-int/lit8 v1, v1, 0x1
    goto :hdr_loop
    :loop_end
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_sc
    goto :ret_sc
    :catch_sc
    move-exception v1
    :ret_sc
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v0
    return-object v0
.end method

.method private static readAllBytes(Ljava/io/InputStream;)[B
    .locals 5
    if-nez p0, :read_start
    const/4 v0, 0x0
    new-array v0, v0, [B
    return-object v0
    :read_start
    new-instance v0, Ljava/io/ByteArrayOutputStream;
    const/16 v1, 0x1000
    invoke-direct {v0, v1}, Ljava/io/ByteArrayOutputStream;-><init>(I)V
    const/16 v1, 0x1000
    new-array v1, v1, [B
    :chunk_loop
    invoke-virtual {p0, v1}, Ljava/io/InputStream;->read([B)I
    move-result v2
    const/4 v3, -0x1
    if-eq v2, v3, :chunk_done
    const/4 v4, 0x0
    invoke-virtual {v0, v1, v4, v2}, Ljava/io/ByteArrayOutputStream;->write([BII)V
    goto :chunk_loop
    :chunk_done
    invoke-virtual {p0}, Ljava/io/InputStream;->close()V
    invoke-virtual {v0}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B
    move-result-object v0
    return-object v0
.end method

.method private static isBinaryImage([BLjava/lang/String;)Z
    .locals 5
    const/4 v0, 0x1
    if-eqz p1, :chk_magic
    invoke-virtual {p1}, Ljava/lang/String;->toLowerCase()Ljava/lang/String;
    move-result-object v1
    const-string v2, "image/"
    invoke-virtual {v1, v2}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v2
    if-nez v2, :ret_true
    const-string v2, "audio/"
    invoke-virtual {v1, v2}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v2
    if-nez v2, :ret_true
    const-string v2, "video/"
    invoke-virtual {v1, v2}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v2
    if-nez v2, :ret_true
    const-string v2, "octet-stream"
    invoke-virtual {v1, v2}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v2
    if-eqz v2, :chk_magic
    :ret_true
    return v0
    :chk_magic
    if-eqz p0, :ret_false
    array-length v4, p0
    const/4 v2, 0x4
    if-lt v4, v2, :ret_false
    const/4 v1, 0x0
    aget-byte v1, p0, v1
    and-int/lit16 v1, v1, 0xff
    const/4 v2, 0x1
    aget-byte v2, p0, v2
    and-int/lit16 v2, v2, 0xff
    const/16 v3, 0x89
    if-ne v1, v3, :chk_jpg
    const/16 v3, 0x50
    if-ne v2, v3, :chk_jpg
    return v0
    :chk_jpg
    const/16 v3, 0xff
    if-ne v1, v3, :chk_gif
    const/16 v3, 0xd8
    if-ne v2, v3, :chk_gif
    return v0
    :chk_gif
    const/16 v3, 0x47
    if-ne v1, v3, :chk_webp
    const/16 v3, 0x49
    if-ne v2, v3, :chk_webp
    return v0
    :chk_webp
    # RIFF....WEBP (bytes 0..1 == 'R','I' 0x52,0x49 and bytes 8..11 == 'W','E','B','P' 0x57,0x45,0x42,0x50)
    const/16 v3, 0xc
    if-lt v4, v3, :ret_false
    const/16 v3, 0x52
    if-ne v1, v3, :ret_false
    const/16 v3, 0x49
    if-ne v2, v3, :ret_false
    const/16 v3, 0x8
    aget-byte v3, p0, v3
    and-int/lit16 v3, v3, 0xff
    const/16 v4, 0x57
    if-ne v3, v4, :ret_false
    const/16 v3, 0x9
    aget-byte v3, p0, v3
    and-int/lit16 v3, v3, 0xff
    const/16 v4, 0x45
    if-ne v3, v4, :ret_false
    return v0
    :ret_false
    const/4 v0, 0x0
    return v0
.end method

.method public run()V
    .locals 8
    new-instance v0, Lorg/json/JSONObject;
    invoke-direct {v0}, Lorg/json/JSONObject;-><init>()V
    const/4 v1, 0x0
    :try_start
    iget-object v2, p0, Lcom/liquidglass/music/GenericHttpTask;->urlStr:Ljava/lang/String;
    invoke-static {v2}, Lcom/liquidglass/music/GenericHttpTask;->isSafeExternalHttpUrl(Ljava/lang/String;)Z
    move-result v3
    if-eqz v3, :unsafe_url

    new-instance v3, Ljava/net/URL;
    invoke-direct {v3, v2}, Ljava/net/URL;-><init>(Ljava/lang/String;)V
    invoke-virtual {v3}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;
    move-result-object v3
    check-cast v3, Ljava/net/HttpURLConnection;
    move-object v1, v3

    const/16 v2, 0x1770
    invoke-virtual {v1, v2}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V
    const/16 v2, 0x2ee0
    invoke-virtual {v1, v2}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V

    iget-boolean v2, p0, Lcom/liquidglass/music/GenericHttpTask;->followRedirects:Z
    invoke-virtual {v1, v2}, Ljava/net/HttpURLConnection;->setInstanceFollowRedirects(Z)V

    iget-object v2, p0, Lcom/liquidglass/music/GenericHttpTask;->method:Ljava/lang/String;
    if-eqz v2, :default_get
    invoke-virtual {v2}, Ljava/lang/String;->length()I
    move-result v3
    if-lez v3, :default_get
    invoke-virtual {v2}, Ljava/lang/String;->toUpperCase()Ljava/lang/String;
    move-result-object v2
    goto :set_method
    :default_get
    const-string v2, "GET"
    :set_method
    invoke-virtual {v1, v2}, Ljava/net/HttpURLConnection;->setRequestMethod(Ljava/lang/String;)V

    const-string v3, "Accept-Encoding"
    const-string v4, "gzip"
    invoke-virtual {v1, v3, v4}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V
    const-string v3, "User-Agent"
    const-string v4, "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0.0.0 Safari/537.36"
    invoke-virtual {v1, v3, v4}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    iget-object v3, p0, Lcom/liquidglass/music/GenericHttpTask;->headersJson:Ljava/lang/String;
    invoke-static {v1, v3}, Lcom/liquidglass/music/GenericHttpTask;->applyHeadersJson(Ljava/net/HttpURLConnection;Ljava/lang/String;)V

    const-string v3, "POST"
    invoke-virtual {v3, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v3
    if-eqz v3, :skip_out
    const/4 v3, 0x1
    invoke-virtual {v1, v3}, Ljava/net/HttpURLConnection;->setDoOutput(Z)V
    invoke-virtual {v1}, Ljava/net/HttpURLConnection;->getOutputStream()Ljava/io/OutputStream;
    move-result-object v3
    iget-object v4, p0, Lcom/liquidglass/music/GenericHttpTask;->bodyStr:Ljava/lang/String;
    if-eqz v4, :close_out
    invoke-virtual {v4}, Ljava/lang/String;->length()I
    move-result v5
    if-lez v5, :close_out
    const-string v5, "UTF-8"
    invoke-virtual {v4, v5}, Ljava/lang/String;->getBytes(Ljava/lang/String;)[B
    move-result-object v4
    invoke-virtual {v3, v4}, Ljava/io/OutputStream;->write([B)V
    :close_out
    invoke-virtual {v3}, Ljava/io/OutputStream;->flush()V
    invoke-virtual {v3}, Ljava/io/OutputStream;->close()V

    :skip_out
    invoke-virtual {v1}, Ljava/net/HttpURLConnection;->getResponseCode()I
    move-result v2
    const-string v3, "status"
    invoke-virtual {v0, v3, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;
    const/16 v4, 0xc8
    if-lt v2, v4, :status_not_ok
    const/16 v4, 0x190
    if-ge v2, v4, :status_not_ok
    const/4 v4, 0x1
    goto :put_ok
    :status_not_ok
    const/4 v4, 0x0
    :put_ok
    const-string v3, "ok"
    invoke-virtual {v0, v3, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    const-string v3, "Location"
    invoke-virtual {v1, v3}, Ljava/net/HttpURLConnection;->getHeaderField(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v3
    if-nez v3, :put_loc
    const-string v3, ""
    :put_loc
    const-string v4, "location"
    invoke-virtual {v0, v4, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    invoke-virtual {v1}, Ljava/net/HttpURLConnection;->getContentType()Ljava/lang/String;
    move-result-object v3
    if-nez v3, :put_ct
    const-string v3, ""
    :put_ct
    const-string v4, "contentType"
    invoke-virtual {v0, v4, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    invoke-static {v1}, Lcom/liquidglass/music/GenericHttpTask;->extractSetCookies(Ljava/net/HttpURLConnection;)Ljava/lang/String;
    move-result-object v4
    const-string v5, "setCookie"
    invoke-virtual {v0, v5, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    :try_in_s
    invoke-virtual {v1}, Ljava/net/HttpURLConnection;->getInputStream()Ljava/io/InputStream;
    move-result-object v4
    :try_in_e
    .catch Ljava/lang/Throwable; {:try_in_s .. :try_in_e} :err_stream
    goto :got_stream
    :err_stream
    move-exception v4
    invoke-virtual {v1}, Ljava/net/HttpURLConnection;->getErrorStream()Ljava/io/InputStream;
    move-result-object v4

    :got_stream
    if-eqz v4, :empty_body
    invoke-virtual {v1}, Ljava/net/HttpURLConnection;->getContentEncoding()Ljava/lang/String;
    move-result-object v5
    if-eqz v5, :read_raw
    invoke-virtual {v5}, Ljava/lang/String;->toLowerCase()Ljava/lang/String;
    move-result-object v5
    const-string v6, "gzip"
    invoke-virtual {v5, v6}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v5
    if-eqz v5, :read_raw
    new-instance v5, Ljava/util/zip/GZIPInputStream;
    invoke-direct {v5, v4}, Ljava/util/zip/GZIPInputStream;-><init>(Ljava/io/InputStream;)V
    move-object v4, v5

    :read_raw
    invoke-static {v4}, Lcom/liquidglass/music/GenericHttpTask;->readAllBytes(Ljava/io/InputStream;)[B
    move-result-object v4
    invoke-static {v4, v3}, Lcom/liquidglass/music/GenericHttpTask;->isBinaryImage([BLjava/lang/String;)Z
    move-result v5
    if-eqz v5, :decode_text
    const-string v5, "isBinary"
    const/4 v6, 0x1
    invoke-virtual {v0, v5, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;
    const/4 v5, 0x2
    invoke-static {v4, v5}, Landroid/util/Base64;->encodeToString([BI)Ljava/lang/String;
    move-result-object v5
    const-string v6, "base64"
    invoke-virtual {v0, v6, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    const-string v5, "body"
    const-string v6, ""
    invoke-virtual {v0, v5, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    goto :after_body

    :decode_text
    const-string v5, "isBinary"
    const/4 v6, 0x0
    invoke-virtual {v0, v5, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;
    new-instance v5, Ljava/lang/String;
    const-string v6, "UTF-8"
    invoke-direct {v5, v4, v6}, Ljava/lang/String;-><init>([BLjava/lang/String;)V
    const-string v6, "body"
    invoke-virtual {v0, v6, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    goto :after_body

    :empty_body
    const-string v5, "isBinary"
    const/4 v6, 0x0
    invoke-virtual {v0, v5, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;
    const-string v5, "body"
    const-string v6, ""
    invoke-virtual {v0, v5, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    goto :after_body

    :unsafe_url
    new-instance v2, Ljava/lang/IllegalArgumentException;
    const-string v3, "Blocked unsafe URL"
    invoke-direct {v2, v3}, Ljava/lang/IllegalArgumentException;-><init>(Ljava/lang/String;)V
    throw v2

    :after_body
    if-eqz v1, :deliver
    invoke-virtual {v1}, Ljava/net/HttpURLConnection;->disconnect()V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_top
    goto :deliver

    :catch_top
    move-exception v2
    if-eqz v1, :put_err_obj
    :try_disc_err
    invoke-virtual {v1}, Ljava/net/HttpURLConnection;->disconnect()V
    :try_disc_err_end
    .catch Ljava/lang/Throwable; {:try_disc_err .. :try_disc_err_end} :put_err_obj
    :put_err_obj
    :try_err_s
    const-string v3, "ok"
    const/4 v4, 0x0
    invoke-virtual {v0, v3, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;
    invoke-virtual {v2}, Ljava/lang/Throwable;->toString()Ljava/lang/String;
    move-result-object v3
    const-string v4, "error"
    invoke-virtual {v0, v4, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    :try_err_e
    .catch Ljava/lang/Throwable; {:try_err_s .. :try_err_e} :ignore_put
    goto :deliver
    :ignore_put
    move-exception v2

    :deliver
    :try_del_s
    iget-object v1, p0, Lcom/liquidglass/music/GenericHttpTask;->reqId:Ljava/lang/String;
    invoke-static {v1}, Lorg/json/JSONObject;->quote(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v1
    invoke-virtual {v0}, Lorg/json/JSONObject;->toString()Ljava/lang/String;
    move-result-object v2
    invoke-static {v2}, Lorg/json/JSONObject;->quote(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v2

    new-instance v3, Ljava/lang/StringBuilder;
    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V
    const-string v4, "window.onNativeHttpProxyResponse && window.onNativeHttpProxyResponse("
    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v3, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    const-string v4, ","
    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v3, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    const-string v4, ")"
    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v3

    iget-object v4, p0, Lcom/liquidglass/music/GenericHttpTask;->webView:Landroid/webkit/WebView;
    new-instance v5, Lcom/liquidglass/music/EvalJsTask;
    invoke-direct {v5, v4, v3}, Lcom/liquidglass/music/EvalJsTask;-><init>(Landroid/webkit/WebView;Ljava/lang/String;)V
    invoke-virtual {v4, v5}, Landroid/view/View;->post(Ljava/lang/Runnable;)Z
    :try_del_e
    .catch Ljava/lang/Throwable; {:try_del_s .. :try_del_e} :catch_del
    return-void
    :catch_del
    move-exception v1
    return-void
.end method
