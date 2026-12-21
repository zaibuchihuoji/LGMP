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

.method private static inferAudioMime(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    .locals 3
    # QQ Music CDN serves raw FLAC streams with bogus Content-Type: audio/x-ogg; check explicit .flac URL first
    if-eqz p1, :chk_hdr
    invoke-virtual {p1}, Ljava/lang/String;->toLowerCase()Ljava/lang/String;
    move-result-object v0
    const-string v1, ".flac"
    invoke-virtual {v0, v1}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v1
    if-eqz v1, :chk_hdr
    const-string v0, "audio/flac"
    return-object v0

    :chk_hdr
    if-eqz p0, :by_url
    const/16 v0, 0x3b
    invoke-virtual {p0, v0}, Ljava/lang/String;->indexOf(I)I
    move-result v0
    if-lez v0, :trim_ct
    const/4 v1, 0x0
    invoke-virtual {p0, v1, v0}, Ljava/lang/String;->substring(II)Ljava/lang/String;
    move-result-object p0
    :trim_ct
    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;
    move-result-object p0
    invoke-virtual {p0}, Ljava/lang/String;->toLowerCase()Ljava/lang/String;
    move-result-object v0
    invoke-virtual {v0}, Ljava/lang/String;->length()I
    move-result v1
    if-lez v1, :by_url
    const-string v1, "octet-stream"
    invoke-virtual {v0, v1}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v1
    if-nez v1, :by_url
    const-string v1, "text/"
    invoke-virtual {v0, v1}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z
    move-result v1
    if-nez v1, :by_url
    return-object v0

    :by_url
    if-eqz p1, :def_mp3
    invoke-virtual {p1}, Ljava/lang/String;->toLowerCase()Ljava/lang/String;
    move-result-object v0
    const-string v1, ".flac"
    invoke-virtual {v0, v1}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v1
    if-eqz v1, :chk_m4a
    const-string v0, "audio/flac"
    return-object v0
    :chk_m4a
    const-string v1, ".m4a"
    invoke-virtual {v0, v1}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v1
    if-nez v1, :ret_mp4
    const-string v1, ".mp4"
    invoke-virtual {v0, v1}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v1
    if-eqz v1, :chk_ogg
    :ret_mp4
    const-string v0, "audio/mp4"
    return-object v0
    :chk_ogg
    const-string v1, ".ogg"
    invoke-virtual {v0, v1}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v1
    if-eqz v1, :chk_wav
    const-string v0, "audio/ogg"
    return-object v0
    :chk_wav
    const-string v1, ".wav"
    invoke-virtual {v0, v1}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v1
    if-eqz v1, :def_mp3
    const-string v0, "audio/wav"
    return-object v0
    :def_mp3
    const-string v0, "audio/mpeg"
    return-object v0
.end method

.method private static buildWebResponse(Ljava/lang/String;Ljava/lang/String;ILjava/lang/String;Ljava/util/Map;Ljava/io/InputStream;)Landroid/webkit/WebResourceResponse;
    .locals 7
    new-instance v0, Landroid/webkit/WebResourceResponse;
    move-object v1, p0
    move-object v2, p1
    move v3, p2
    move-object v4, p3
    move-object v5, p4
    move-object v6, p5
    invoke-direct/range {v0 .. v6}, Landroid/webkit/WebResourceResponse;-><init>(Ljava/lang/String;Ljava/lang/String;ILjava/lang/String;Ljava/util/Map;Ljava/io/InputStream;)V
    return-object v0
.end method

.method public shouldInterceptRequest(Landroid/webkit/WebView;Landroid/webkit/WebResourceRequest;)Landroid/webkit/WebResourceResponse;
    .locals 10
    const/4 v0, 0x0
    if-eqz p2, :ret_null
    :try_start
    invoke-interface {p2}, Landroid/webkit/WebResourceRequest;->getUrl()Landroid/net/Uri;
    move-result-object v1
    if-eqz v1, :ret_null
    invoke-virtual {v1}, Landroid/net/Uri;->getHost()Ljava/lang/String;
    move-result-object v2
    const-string v3, "appassets.lgmp.local"
    invoke-virtual {v3, v2}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z
    move-result v2
    if-eqz v2, :ret_null
    invoke-virtual {v1}, Landroid/net/Uri;->getPath()Ljava/lang/String;
    move-result-object v2
    const-string v3, "/stream"
    invoke-virtual {v3, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v2
    if-eqz v2, :ret_null

    # Handle CORS OPTIONS preflight immediately
    invoke-interface {p2}, Landroid/webkit/WebResourceRequest;->getMethod()Ljava/lang/String;
    move-result-object v2
    const-string v3, "OPTIONS"
    invoke-virtual {v3, v2}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z
    move-result v2
    if-nez v2, :handle_options

    const-string v2, "u"
    invoke-virtual {v1, v2}, Landroid/net/Uri;->getQueryParameter(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v1
    invoke-static {v1}, Lcom/liquidglass/music/GenericHttpTask;->isSafeExternalHttpUrl(Ljava/lang/String;)Z
    move-result v2
    if-eqz v2, :reject_forbidden

    new-instance v2, Ljava/net/URL;
    invoke-direct {v2, v1}, Ljava/net/URL;-><init>(Ljava/lang/String;)V
    invoke-virtual {v2}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;
    move-result-object v2
    check-cast v2, Ljava/net/HttpURLConnection;

    const/16 v3, 0x1f40
    invoke-virtual {v2, v3}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V
    const/16 v3, 0x4e20
    invoke-virtual {v2, v3}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V
    const/4 v3, 0x1
    invoke-virtual {v2, v3}, Ljava/net/HttpURLConnection;->setInstanceFollowRedirects(Z)V
    const-string v3, "Accept-Encoding"
    const-string v4, "identity"
    invoke-virtual {v2, v3, v4}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V
    const-string v3, "User-Agent"
    const-string v4, "Mozilla/5.0 (Linux; Android 15) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0.0.0 Mobile Safari/537.36"
    invoke-virtual {v2, v3, v4}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    # Platform Referer injection (QQ / Kugou / NetEase)
    const-string v3, "qq.com"
    invoke-virtual {v1, v3}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v3
    if-nez v3, :ref_qq
    const-string v3, "gtimg.cn"
    invoke-virtual {v1, v3}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v3
    if-nez v3, :ref_qq
    const-string v3, "kugou.com"
    invoke-virtual {v1, v3}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v3
    if-nez v3, :ref_kg
    const-string v4, "https://music.163.com/"
    goto :set_ref
    :ref_qq
    const-string v4, "https://y.qq.com/"
    goto :set_ref
    :ref_kg
    const-string v4, "https://www.kugou.com/"
    :set_ref
    const-string v3, "Referer"
    invoke-virtual {v2, v3, v4}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    # Forward Range header for instant scrubbing / seeking!
    invoke-interface {p2}, Landroid/webkit/WebResourceRequest;->getRequestHeaders()Ljava/util/Map;
    move-result-object v3
    if-eqz v3, :after_range
    const-string v4, "Range"
    invoke-interface {v3, v4}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;
    move-result-object v4
    check-cast v4, Ljava/lang/String;
    if-nez v4, :set_range_hdr
    const-string v4, "range"
    invoke-interface {v3, v4}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;
    move-result-object v4
    check-cast v4, Ljava/lang/String;
    :set_range_hdr
    if-eqz v4, :after_range
    invoke-virtual {v4}, Ljava/lang/String;->length()I
    move-result v3
    if-lez v3, :after_range
    const-string v3, "Range"
    invoke-virtual {v2, v3, v4}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V
    :after_range

    invoke-virtual {v2}, Ljava/net/HttpURLConnection;->getResponseCode()I
    move-result v6
    const/16 v3, 0xce
    if-ne v6, v3, :reason_other
    const-string v7, "Partial Content"
    goto :reason_ok
    :reason_other
    const-string v7, "OK"
    :reason_ok

    invoke-virtual {v2}, Ljava/net/HttpURLConnection;->getContentType()Ljava/lang/String;
    move-result-object v3
    invoke-static {v3, v1}, Lcom/liquidglass/music/SafeWebViewClient;->inferAudioMime(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    move-result-object v4
    const/4 v5, 0x0

    new-instance v8, Ljava/util/HashMap;
    invoke-direct {v8}, Ljava/util/HashMap;-><init>()V
    const-string v3, "Access-Control-Allow-Origin"
    const-string v9, "*"
    invoke-virtual {v8, v3, v9}, Ljava/util/HashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;
    const-string v3, "Access-Control-Expose-Headers"
    const-string v9, "Content-Length, Content-Range, Accept-Ranges"
    invoke-virtual {v8, v3, v9}, Ljava/util/HashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v3, "Accept-Ranges"
    invoke-virtual {v2, v3}, Ljava/net/HttpURLConnection;->getHeaderField(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v9
    if-nez v9, :put_ar
    const-string v9, "bytes"
    :put_ar
    invoke-virtual {v8, v3, v9}, Ljava/util/HashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v3, "Content-Range"
    invoke-virtual {v2, v3}, Ljava/net/HttpURLConnection;->getHeaderField(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v9
    if-eqz v9, :chk_cl
    invoke-virtual {v8, v3, v9}, Ljava/util/HashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    :chk_cl
    const-string v3, "Content-Length"
    invoke-virtual {v2, v3}, Ljava/net/HttpURLConnection;->getHeaderField(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v9
    if-eqz v9, :open_body_stream
    invoke-virtual {v8, v3, v9}, Ljava/util/HashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    :open_body_stream
    const/16 v3, 0x190
    if-lt v6, v3, :get_in_stream
    invoke-virtual {v2}, Ljava/net/HttpURLConnection;->getErrorStream()Ljava/io/InputStream;
    move-result-object v9
    goto :ensure_nonnull_stream
    :get_in_stream
    invoke-virtual {v2}, Ljava/net/HttpURLConnection;->getInputStream()Ljava/io/InputStream;
    move-result-object v9
    :ensure_nonnull_stream
    if-nez v9, :build_stream_resp
    new-instance v9, Ljava/io/ByteArrayInputStream;
    const/4 v3, 0x0
    new-array v3, v3, [B
    invoke-direct {v9, v3}, Ljava/io/ByteArrayInputStream;-><init>([B)V
    :build_stream_resp
    invoke-static/range {v4 .. v9}, Lcom/liquidglass/music/SafeWebViewClient;->buildWebResponse(Ljava/lang/String;Ljava/lang/String;ILjava/lang/String;Ljava/util/Map;Ljava/io/InputStream;)Landroid/webkit/WebResourceResponse;
    move-result-object v1
    return-object v1

    :handle_options
    const/16 v4, 0xcc
    const-string v5, "No Content"
    goto :build_empty_cors

    :reject_forbidden
    const/16 v4, 0x193
    const-string v5, "Forbidden"

    :build_empty_cors
    new-instance v6, Ljava/util/HashMap;
    invoke-direct {v6}, Ljava/util/HashMap;-><init>()V
    const-string v1, "Access-Control-Allow-Origin"
    const-string v2, "*"
    invoke-virtual {v6, v1, v2}, Ljava/util/HashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;
    const-string v1, "Access-Control-Allow-Methods"
    const-string v2, "GET, HEAD, OPTIONS"
    invoke-virtual {v6, v1, v2}, Ljava/util/HashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;
    const-string v1, "Access-Control-Allow-Headers"
    const-string v2, "Range, Accept, Content-Type"
    invoke-virtual {v6, v1, v2}, Ljava/util/HashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;
    new-instance v7, Ljava/io/ByteArrayInputStream;
    const/4 v1, 0x0
    new-array v1, v1, [B
    invoke-direct {v7, v1}, Ljava/io/ByteArrayInputStream;-><init>([B)V
    const-string v2, "text/plain"
    const-string v3, "UTF-8"
    invoke-static/range {v2 .. v7}, Lcom/liquidglass/music/SafeWebViewClient;->buildWebResponse(Ljava/lang/String;Ljava/lang/String;ILjava/lang/String;Ljava/util/Map;Ljava/io/InputStream;)Landroid/webkit/WebResourceResponse;
    move-result-object v1
    return-object v1
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_proxy
    :catch_proxy
    move-exception v1
    const/16 v4, 0x1f6
    const-string v5, "Bad Gateway"
    new-instance v6, Ljava/util/HashMap;
    invoke-direct {v6}, Ljava/util/HashMap;-><init>()V
    const-string v1, "Access-Control-Allow-Origin"
    const-string v2, "*"
    invoke-virtual {v6, v1, v2}, Ljava/util/HashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;
    new-instance v7, Ljava/io/ByteArrayInputStream;
    const/4 v1, 0x0
    new-array v1, v1, [B
    invoke-direct {v7, v1}, Ljava/io/ByteArrayInputStream;-><init>([B)V
    const-string v2, "text/plain"
    const-string v3, "UTF-8"
    invoke-static/range {v2 .. v7}, Lcom/liquidglass/music/SafeWebViewClient;->buildWebResponse(Ljava/lang/String;Ljava/lang/String;ILjava/lang/String;Ljava/util/Map;Ljava/io/InputStream;)Landroid/webkit/WebResourceResponse;
    move-result-object v1
    return-object v1

    :ret_null
    return-object v0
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
