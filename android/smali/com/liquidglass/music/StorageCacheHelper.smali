.class public Lcom/liquidglass/music/StorageCacheHelper;
.super Ljava/lang/Object;

.method public static dirBytes(Ljava/io/File;)J
    .registers 10
    const-wide/16 v0, 0x0
    if-nez p0, :chk_exists
    return-wide v0

    :chk_exists
    :try_start
    invoke-virtual {p0}, Ljava/io/File;->exists()Z
    move-result v2
    if-eqz v2, :ret_total

    invoke-virtual {p0}, Ljava/io/File;->isFile()Z
    move-result v2
    if-eqz v2, :chk_dir
    invoke-virtual {p0}, Ljava/io/File;->length()J
    move-result-wide v2
    return-wide v2

    :chk_dir
    invoke-virtual {p0}, Ljava/io/File;->listFiles()[Ljava/io/File;
    move-result-object v2
    if-eqz v2, :ret_total
    array-length v3, v2
    const/4 v4, 0x0

    :loop_start
    if-ge v4, v3, :ret_total
    aget-object v5, v2, v4
    if-eqz v5, :next_item
    invoke-static {v5}, Lcom/liquidglass/music/StorageCacheHelper;->dirBytes(Ljava/io/File;)J
    move-result-wide v6
    add-long/2addr v0, v6

    :next_item
    add-int/lit8 v4, v4, 0x1
    goto :loop_start
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :ret_total

    :ret_total
    return-wide v0
.end method

.method public static deleteChildren(Ljava/io/File;)J
    .registers 10
    const-wide/16 v0, 0x0
    if-nez p0, :chk_dir
    return-wide v0

    :chk_dir
    :try_start
    invoke-virtual {p0}, Ljava/io/File;->exists()Z
    move-result v2
    if-eqz v2, :ret_freed
    invoke-virtual {p0}, Ljava/io/File;->listFiles()[Ljava/io/File;
    move-result-object v2
    if-eqz v2, :ret_freed
    array-length v3, v2
    const/4 v4, 0x0

    :loop_del
    if-ge v4, v3, :ret_freed
    aget-object v5, v2, v4
    if-eqz v5, :next_del

    invoke-virtual {v5}, Ljava/io/File;->isDirectory()Z
    move-result v6
    if-eqz v6, :del_file
    invoke-static {v5}, Lcom/liquidglass/music/StorageCacheHelper;->deleteChildren(Ljava/io/File;)J
    move-result-wide v6
    add-long/2addr v0, v6
    invoke-virtual {v5}, Ljava/io/File;->delete()Z
    goto :next_del

    :del_file
    invoke-virtual {v5}, Ljava/io/File;->length()J
    move-result-wide v6
    invoke-virtual {v5}, Ljava/io/File;->delete()Z
    move-result v8
    if-eqz v8, :next_del
    add-long/2addr v0, v6

    :next_del
    add-int/lit8 v4, v4, 0x1
    goto :loop_del
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :ret_freed

    :ret_freed
    return-wide v0
.end method

.method public static getNetworkTransportType(Landroid/content/Context;)Ljava/lang/String;
    .locals 8
    if-nez p0, :try_cm
    const-string v0, "wifi"
    return-object v0

    :try_cm
    :try_start
    const-string v0, "connectivity"
    invoke-virtual {p0, v0}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v0
    check-cast v0, Landroid/net/ConnectivityManager;
    if-eqz v0, :fallback_wifi

    invoke-virtual {v0}, Landroid/net/ConnectivityManager;->getActiveNetwork()Landroid/net/Network;
    move-result-object v1
    if-nez v1, :has_net
    const-string v0, "none"
    return-object v0

    :has_net
    invoke-virtual {v0, v1}, Landroid/net/ConnectivityManager;->getNetworkCapabilities(Landroid/net/Network;)Landroid/net/NetworkCapabilities;
    move-result-object v1
    if-nez v1, :has_caps
    const-string v0, "none"
    return-object v0

    :has_caps
    # TRANSPORT_WIFI = 1
    const/4 v2, 0x1
    invoke-virtual {v1, v2}, Landroid/net/NetworkCapabilities;->hasTransport(I)Z
    move-result v2
    if-nez v2, :ret_wifi

    # TRANSPORT_ETHERNET = 3
    const/4 v2, 0x3
    invoke-virtual {v1, v2}, Landroid/net/NetworkCapabilities;->hasTransport(I)Z
    move-result v2
    if-nez v2, :ret_wifi

    # TRANSPORT_CELLULAR = 0
    const/4 v2, 0x0
    invoke-virtual {v1, v2}, Landroid/net/NetworkCapabilities;->hasTransport(I)Z
    move-result v2
    if-nez v2, :ret_cell

    # TRANSPORT_VPN = 4 -> inspect underlying physical networks via getAllNetworks()
    const/4 v2, 0x4
    invoke-virtual {v1, v2}, Landroid/net/NetworkCapabilities;->hasTransport(I)Z
    move-result v2
    if-eqz v2, :fallback_wifi

    const/4 v6, 0x0
    invoke-virtual {v0}, Landroid/net/ConnectivityManager;->getAllNetworks()[Landroid/net/Network;
    move-result-object v2
    if-eqz v2, :chk_unmetered
    array-length v3, v2
    const/4 v4, 0x0

    :vpn_loop
    if-ge v4, v3, :vpn_loop_done
    aget-object v5, v2, v4
    if-eqz v5, :vpn_next
    invoke-virtual {v0, v5}, Landroid/net/ConnectivityManager;->getNetworkCapabilities(Landroid/net/Network;)Landroid/net/NetworkCapabilities;
    move-result-object v5
    if-eqz v5, :vpn_next
    # Skip VPN virtual network itself
    const/4 v7, 0x4
    invoke-virtual {v5, v7}, Landroid/net/NetworkCapabilities;->hasTransport(I)Z
    move-result v7
    if-nez v7, :vpn_next

    const/4 v7, 0x1
    invoke-virtual {v5, v7}, Landroid/net/NetworkCapabilities;->hasTransport(I)Z
    move-result v7
    if-nez v7, :ret_wifi

    const/4 v7, 0x3
    invoke-virtual {v5, v7}, Landroid/net/NetworkCapabilities;->hasTransport(I)Z
    move-result v7
    if-nez v7, :ret_wifi

    const/4 v7, 0x0
    invoke-virtual {v5, v7}, Landroid/net/NetworkCapabilities;->hasTransport(I)Z
    move-result v7
    if-eqz v7, :vpn_next
    const/4 v6, 0x1

    :vpn_next
    add-int/lit8 v4, v4, 0x1
    goto :vpn_loop

    :vpn_loop_done
    if-nez v6, :ret_cell

    :chk_unmetered
    # NET_CAPABILITY_NOT_METERED = 11 (0xb)
    const/16 v2, 0xb
    invoke-virtual {v1, v2}, Landroid/net/NetworkCapabilities;->hasCapability(I)Z
    move-result v2
    if-nez v2, :ret_wifi

    :ret_cell
    const-string v0, "cellular"
    return-object v0

    :ret_wifi
    const-string v0, "wifi"
    return-object v0
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :fallback_wifi

    :fallback_wifi
    const-string v0, "wifi"
    return-object v0
.end method
