.class public Lcom/liquidglass/music/CoverFetchTask;
.super Ljava/lang/Object;
.implements Ljava/lang/Runnable;

.field private static final CACHE:Landroid/util/LruCache;
.field private static final IN_FLIGHT:Ljava/util/Set;
.field private static final POOL:Ljava/util/concurrent/Executor;
.field private final coverUrl:Ljava/lang/String;

.method static constructor <clinit>()V
    .locals 2
    const/4 v0, 0x3
    invoke-static {v0}, Ljava/util/concurrent/Executors;->newFixedThreadPool(I)Ljava/util/concurrent/ExecutorService;
    move-result-object v0
    sput-object v0, Lcom/liquidglass/music/CoverFetchTask;->POOL:Ljava/util/concurrent/Executor;

    new-instance v0, Landroid/util/LruCache;
    const/16 v1, 0x30
    invoke-direct {v0, v1}, Landroid/util/LruCache;-><init>(I)V
    sput-object v0, Lcom/liquidglass/music/CoverFetchTask;->CACHE:Landroid/util/LruCache;

    new-instance v0, Ljava/util/HashSet;
    invoke-direct {v0}, Ljava/util/HashSet;-><init>()V
    invoke-static {v0}, Ljava/util/Collections;->synchronizedSet(Ljava/util/Set;)Ljava/util/Set;
    move-result-object v0
    sput-object v0, Lcom/liquidglass/music/CoverFetchTask;->IN_FLIGHT:Ljava/util/Set;
    return-void
.end method

.method public constructor <init>(Ljava/lang/String;)V
    .locals 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/liquidglass/music/CoverFetchTask;->coverUrl:Ljava/lang/String;
    return-void
.end method

.method public static getCached(Ljava/lang/String;)Landroid/graphics/Bitmap;
    .locals 3
    const/4 v0, 0x0
    if-eqz p0, :ret_null
    :try_start
    sget-object v1, Lcom/liquidglass/music/CoverFetchTask;->CACHE:Landroid/util/LruCache;
    invoke-virtual {v1, p0}, Landroid/util/LruCache;->get(Ljava/lang/Object;)Ljava/lang/Object;
    move-result-object v1
    check-cast v1, Landroid/graphics/Bitmap;
    if-eqz v1, :ret_null
    invoke-virtual {v1}, Landroid/graphics/Bitmap;->isRecycled()Z
    move-result v2
    if-nez v2, :ret_null
    return-object v1
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :ret_null
    :ret_null
    return-object v0
.end method

.method public static prefetch(Ljava/lang/String;)V
    .locals 2
    if-eqz p0, :done
    invoke-virtual {p0}, Ljava/lang/String;->length()I
    move-result v0
    if-lez v0, :done
    invoke-static {p0}, Lcom/liquidglass/music/CoverFetchTask;->getCached(Ljava/lang/String;)Landroid/graphics/Bitmap;
    move-result-object v0
    if-nez v0, :done
    const-string v0, "http"
    invoke-virtual {p0, v0}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z
    move-result v0
    if-nez v0, :do_sub
    const-string v0, "data:image/"
    invoke-virtual {p0, v0}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z
    move-result v0
    if-eqz v0, :done
    :do_sub
    invoke-static {p0}, Lcom/liquidglass/music/CoverFetchTask;->submit(Ljava/lang/String;)V
    :done
    return-void
.end method

.method public static submit(Ljava/lang/String;)V
    .locals 2
    if-eqz p0, :done
    :try_dedup
    sget-object v0, Lcom/liquidglass/music/CoverFetchTask;->IN_FLIGHT:Ljava/util/Set;
    invoke-interface {v0, p0}, Ljava/util/Set;->add(Ljava/lang/Object;)Z
    move-result v0
    if-eqz v0, :done
    :try_dedup_end
    .catch Ljava/lang/Throwable; {:try_dedup .. :try_dedup_end} :after_dedup
    :after_dedup
    new-instance v0, Lcom/liquidglass/music/CoverFetchTask;
    invoke-direct {v0, p0}, Lcom/liquidglass/music/CoverFetchTask;-><init>(Ljava/lang/String;)V
    :try_start
    sget-object v1, Lcom/liquidglass/music/CoverFetchTask;->POOL:Ljava/util/concurrent/Executor;
    invoke-interface {v1, v0}, Ljava/util/concurrent/Executor;->execute(Ljava/lang/Runnable;)V
    return-void
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :fallback
    :fallback
    move-exception v1
    new-instance v1, Ljava/lang/Thread;
    invoke-direct {v1, v0}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;)V
    invoke-virtual {v1}, Ljava/lang/Thread;->start()V
    :done
    return-void
.end method

.method public run()V
    .locals 6
    iget-object v0, p0, Lcom/liquidglass/music/CoverFetchTask;->coverUrl:Ljava/lang/String;
    if-nez v0, :has_url
    return-void
    :has_url
    :try_start
    invoke-static {v0}, Lcom/liquidglass/music/CoverFetchTask;->getCached(Ljava/lang/String;)Landroid/graphics/Bitmap;
    move-result-object v5
    if-eqz v5, :decode_fresh
    goto :chk_match

    :decode_fresh
    const-string v1, "data:image/"
    invoke-virtual {v0, v1}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z
    move-result v1
    if-eqz v1, :fetch_http

    const/16 v1, 0x2c
    invoke-virtual {v0, v1}, Ljava/lang/String;->indexOf(I)I
    move-result v1
    if-lez v1, :done
    add-int/lit8 v1, v1, 0x1
    invoke-virtual {v0, v1}, Ljava/lang/String;->substring(I)Ljava/lang/String;
    move-result-object v1
    const/4 v2, 0x0
    invoke-static {v1, v2}, Landroid/util/Base64;->decode(Ljava/lang/String;I)[B
    move-result-object v1
    if-eqz v1, :done
    array-length v3, v1
    if-lez v3, :done
    invoke-static {v1, v2, v3}, Landroid/graphics/BitmapFactory;->decodeByteArray([BII)Landroid/graphics/Bitmap;
    move-result-object v4
    goto :scale_bmp

    :fetch_http
    invoke-static {v0}, Lcom/liquidglass/music/GenericHttpTask;->isSafeExternalHttpUrl(Ljava/lang/String;)Z
    move-result v1
    if-eqz v1, :done
    new-instance v1, Ljava/net/URL;
    invoke-direct {v1, v0}, Ljava/net/URL;-><init>(Ljava/lang/String;)V
    invoke-virtual {v1}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;
    move-result-object v2
    check-cast v2, Ljava/net/HttpURLConnection;
    :try_cov_http
    const/16 v3, 0xfa0
    invoke-virtual {v2, v3}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V
    invoke-virtual {v2, v3}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V
    const-string v3, "gtimg.cn"
    invoke-virtual {v0, v3}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v3
    if-nez v3, :cov_ref_qq
    const-string v3, "qq.com"
    invoke-virtual {v0, v3}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v3
    if-nez v3, :cov_ref_qq
    const-string v3, "kugou.com"
    invoke-virtual {v0, v3}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v3
    if-nez v3, :cov_ref_kg
    const-string v4, "https://music.163.com/"
    goto :set_cov_ref
    :cov_ref_qq
    const-string v4, "https://y.qq.com/"
    goto :set_cov_ref
    :cov_ref_kg
    const-string v4, "https://www.kugou.com/"
    :set_cov_ref
    const-string v3, "Referer"
    invoke-virtual {v2, v3, v4}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V
    const-string v3, "User-Agent"
    const-string v4, "Mozilla/5.0 (Linux; Android 16) AppleWebKit/537.36 Chrome/126.0.0.0 Mobile Safari/537.36"
    invoke-virtual {v2, v3, v4}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V
    invoke-virtual {v2}, Ljava/net/HttpURLConnection;->getInputStream()Ljava/io/InputStream;
    move-result-object v3
    invoke-static {v3}, Landroid/graphics/BitmapFactory;->decodeStream(Ljava/io/InputStream;)Landroid/graphics/Bitmap;
    move-result-object v4
    invoke-virtual {v3}, Ljava/io/InputStream;->close()V
    :try_cov_http_end
    .catchall {:try_cov_http .. :try_cov_http_end} :catch_cov_disc
    invoke-virtual {v2}, Ljava/net/HttpURLConnection;->disconnect()V
    goto :scale_bmp
    :catch_cov_disc
    move-exception v1
    invoke-virtual {v2}, Ljava/net/HttpURLConnection;->disconnect()V
    throw v1

    :scale_bmp
    if-eqz v4, :done
    const/16 v5, 0x100
    const/4 v3, 0x1
    invoke-static {v4, v5, v5, v3}, Landroid/graphics/Bitmap;->createScaledBitmap(Landroid/graphics/Bitmap;IIZ)Landroid/graphics/Bitmap;
    move-result-object v5
    if-eq v5, v4, :store_cache
    invoke-virtual {v4}, Landroid/graphics/Bitmap;->recycle()V

    :store_cache
    if-eqz v5, :done
    sget-object v3, Lcom/liquidglass/music/CoverFetchTask;->CACHE:Landroid/util/LruCache;
    invoke-virtual {v3, v0, v5}, Landroid/util/LruCache;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    :chk_match
    sget-object v3, Lcom/liquidglass/music/MediaSessionHelper;->lastCoverUrl:Ljava/lang/String;
    invoke-virtual {v0, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v3
    if-eqz v3, :done
    sget-object v3, Lcom/liquidglass/music/MediaSessionHelper;->lastCoverBitmap:Landroid/graphics/Bitmap;
    if-eq v5, v3, :done
    sput-object v5, Lcom/liquidglass/music/MediaSessionHelper;->lastCoverBitmap:Landroid/graphics/Bitmap;
    const-string v3, "http"
    invoke-virtual {v0, v3}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z
    move-result v3
    if-eqz v3, :full_refresh_data_uri
    invoke-static {}, Lcom/liquidglass/music/VendorIslandHelper;->isVivo()Z
    move-result v3
    if-eqz v3, :full_refresh_data_uri
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->postNotifOnlyRefreshOnMainLooper()V
    goto :done
    :full_refresh_data_uri
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->postRefreshOnMainLooper()V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_all
    goto :done
    :catch_all
    move-exception v1
    :done
    :try_rm
    sget-object v1, Lcom/liquidglass/music/CoverFetchTask;->IN_FLIGHT:Ljava/util/Set;
    invoke-interface {v1, v0}, Ljava/util/Set;->remove(Ljava/lang/Object;)Z
    :try_rm_end
    .catch Ljava/lang/Throwable; {:try_rm .. :try_rm_end} :ret_end
    :ret_end
    return-void
.end method
