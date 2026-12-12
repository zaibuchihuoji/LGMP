.class public Lcom/liquidglass/music/ShizukuAppBinder;
.super Landroid/os/Binder;

.method public constructor <init>()V
    .locals 0
    invoke-direct {p0}, Landroid/os/Binder;-><init>()V
    return-void
.end method

.method protected onTransact(ILandroid/os/Parcel;Landroid/os/Parcel;I)Z
    .locals 3
    const-string v0, "moe.shizuku.server.IShizukuApplication"

    # TRANSACTION_bindApplication = 2
    const/4 v1, 0x2
    if-ne p1, v1, :chk_perm_res
    :try_bind
    invoke-virtual {p2, v0}, Landroid/os/Parcel;->enforceInterface(Ljava/lang/String;)V
    invoke-virtual {p2}, Landroid/os/Parcel;->readInt()I
    move-result v1
    if-eqz v1, :bind_done
    sget-object v1, Landroid/os/Bundle;->CREATOR:Landroid/os/Parcelable$Creator;
    invoke-interface {v1, p2}, Landroid/os/Parcelable$Creator;->createFromParcel(Landroid/os/Parcel;)Ljava/lang/Object;
    move-result-object v1
    check-cast v1, Landroid/os/Bundle;
    if-eqz v1, :bind_done
    const-string v2, "shizuku:attach-reply-permission-granted"
    const/4 v0, 0x0
    invoke-virtual {v1, v2, v0}, Landroid/os/Bundle;->getBoolean(Ljava/lang/String;Z)Z
    move-result v1
    sput-boolean v1, Lcom/liquidglass/music/ShizukuHelper;->permissionGranted:Z
    :bind_done
    :try_bind_end
    .catch Ljava/lang/Throwable; {:try_bind .. :try_bind_end} :catch_b
    :catch_b
    const/4 v0, 0x1
    return v0

    :chk_perm_res
    # TRANSACTION_dispatchRequestPermissionResult = 3
    const/4 v1, 0x3
    if-ne p1, v1, :super_call
    :try_perm
    invoke-virtual {p2, v0}, Landroid/os/Parcel;->enforceInterface(Ljava/lang/String;)V
    invoke-virtual {p2}, Landroid/os/Parcel;->readInt()I
    move-result v1
    invoke-virtual {p2}, Landroid/os/Parcel;->readInt()I
    move-result v1
    if-eqz v1, :perm_done
    sget-object v1, Landroid/os/Bundle;->CREATOR:Landroid/os/Parcelable$Creator;
    invoke-interface {v1, p2}, Landroid/os/Parcelable$Creator;->createFromParcel(Landroid/os/Parcel;)Ljava/lang/Object;
    move-result-object v1
    check-cast v1, Landroid/os/Bundle;
    if-eqz v1, :perm_done
    const-string v2, "shizuku:request-permission-reply-allowed"
    const/4 v0, 0x0
    invoke-virtual {v1, v2, v0}, Landroid/os/Bundle;->getBoolean(Ljava/lang/String;Z)Z
    move-result v1
    sput-boolean v1, Lcom/liquidglass/music/ShizukuHelper;->permissionGranted:Z
    if-eqz v1, :perm_denied
    invoke-static {}, Lcom/liquidglass/music/ShizukuHelper;->runUnlockAsync()V
    goto :perm_done
    :perm_denied
    const-string v0, "window.__onShizukuUnlockDone && window.__onShizukuUnlockDone('denied')"
    invoke-static {v0}, Lcom/liquidglass/music/MediaSessionHelper;->dispatchJs(Ljava/lang/String;)V
    :perm_done
    :try_perm_end
    .catch Ljava/lang/Throwable; {:try_perm .. :try_perm_end} :catch_p
    :catch_p
    const/4 v0, 0x1
    return v0

    :super_call
    invoke-super {p0, p1, p2, p3, p4}, Landroid/os/Binder;->onTransact(ILandroid/os/Parcel;Landroid/os/Parcel;I)Z
    move-result v0
    return v0
.end method
