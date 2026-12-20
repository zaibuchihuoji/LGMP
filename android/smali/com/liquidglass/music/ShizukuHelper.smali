.class public Lcom/liquidglass/music/ShizukuHelper;
.super Ljava/lang/Object;
.implements Ljava/lang/Runnable;

.field public static serviceBinder:Landroid/os/IBinder;
.field public static appBinder:Lcom/liquidglass/music/ShizukuAppBinder;
.field public static permissionGranted:Z

.method static constructor <clinit>()V
    .locals 1
    new-instance v0, Lcom/liquidglass/music/ShizukuAppBinder;
    invoke-direct {v0}, Lcom/liquidglass/music/ShizukuAppBinder;-><init>()V
    sput-object v0, Lcom/liquidglass/music/ShizukuHelper;->appBinder:Lcom/liquidglass/music/ShizukuAppBinder;
    const/4 v0, 0x0
    sput-boolean v0, Lcom/liquidglass/music/ShizukuHelper;->permissionGranted:Z
    return-void
.end method

.method public constructor <init>()V
    .locals 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    return-void
.end method

.method public static onBinderReceived(Landroid/content/Context;Landroid/os/IBinder;)V
    .locals 5
    :try_start
    sput-object p1, Lcom/liquidglass/music/ShizukuHelper;->serviceBinder:Landroid/os/IBinder;
    invoke-static {}, Landroid/os/Parcel;->obtain()Landroid/os/Parcel;
    move-result-object v0
    invoke-static {}, Landroid/os/Parcel;->obtain()Landroid/os/Parcel;
    move-result-object v1
    :try_tx
    const-string v2, "moe.shizuku.server.IShizukuService"
    invoke-virtual {v0, v2}, Landroid/os/Parcel;->writeInterfaceToken(Ljava/lang/String;)V
    sget-object v2, Lcom/liquidglass/music/ShizukuHelper;->appBinder:Lcom/liquidglass/music/ShizukuAppBinder;
    invoke-virtual {v0, v2}, Landroid/os/Parcel;->writeStrongBinder(Landroid/os/IBinder;)V
    new-instance v2, Landroid/os/Bundle;
    invoke-direct {v2}, Landroid/os/Bundle;-><init>()V
    const-string v3, "shizuku:attach-package-name"
    const-string v4, "com.apple.android.music"
    if-eqz p0, :put_attach_pkg
    invoke-virtual {p0}, Landroid/content/Context;->getPackageName()Ljava/lang/String;
    move-result-object v4
    :put_attach_pkg
    invoke-virtual {v2, v3, v4}, Landroid/os/Bundle;->putString(Ljava/lang/String;Ljava/lang/String;)V
    const-string v3, "shizuku:attach-api-version"
    const/16 v4, 0xd
    invoke-virtual {v2, v3, v4}, Landroid/os/Bundle;->putInt(Ljava/lang/String;I)V
    const/4 v3, 0x1
    invoke-virtual {v0, v3}, Landroid/os/Parcel;->writeInt(I)V
    const/4 v3, 0x0
    invoke-virtual {v2, v0, v3}, Landroid/os/Bundle;->writeToParcel(Landroid/os/Parcel;I)V
    # TRANSACTION_attachApplication = 18 (0x12)
    const/16 v2, 0x12
    invoke-interface {p1, v2, v0, v1, v3}, Landroid/os/IBinder;->transact(ILandroid/os/Parcel;Landroid/os/Parcel;I)Z
    invoke-virtual {v1}, Landroid/os/Parcel;->readException()V
    :try_tx_end
    .catch Ljava/lang/Throwable; {:try_tx .. :try_tx_end} :catch_tx
    goto :recycle_tx
    :catch_tx
    move-exception v2
    :recycle_tx
    invoke-virtual {v0}, Landroid/os/Parcel;->recycle()V
    invoke-virtual {v1}, Landroid/os/Parcel;->recycle()V
    invoke-static {p0}, Lcom/liquidglass/music/ShizukuXmsfHelper;->healXmsfIfPermitted(Landroid/content/Context;)V
    const-string v0, "window.__onShizukuStateChanged && window.__onShizukuStateChanged()"
    invoke-static {v0}, Lcom/liquidglass/music/MediaSessionHelper;->dispatchJs(Ljava/lang/String;)V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_all
    :catch_all
    return-void
.end method

.method public static isRunning()Z
    .locals 2
    sget-object v0, Lcom/liquidglass/music/ShizukuHelper;->serviceBinder:Landroid/os/IBinder;
    if-eqz v0, :ret_false
    :try_start
    invoke-interface {v0}, Landroid/os/IBinder;->pingBinder()Z
    move-result v1
    return v1
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_all
    :catch_all
    :ret_false
    const/4 v0, 0x0
    return v0
.end method

.method public static checkSelfPermission()Z
    .locals 5
    sget-boolean v0, Lcom/liquidglass/music/ShizukuHelper;->permissionGranted:Z
    if-eqz v0, :query_srv
    const/4 v0, 0x1
    return v0
    :query_srv
    sget-object v0, Lcom/liquidglass/music/ShizukuHelper;->serviceBinder:Landroid/os/IBinder;
    if-nez v0, :has_b
    const/4 v0, 0x0
    return v0
    :has_b
    invoke-static {}, Landroid/os/Parcel;->obtain()Landroid/os/Parcel;
    move-result-object v1
    invoke-static {}, Landroid/os/Parcel;->obtain()Landroid/os/Parcel;
    move-result-object v2
    const/4 v3, 0x0
    :try_tx
    const-string v4, "moe.shizuku.server.IShizukuService"
    invoke-virtual {v1, v4}, Landroid/os/Parcel;->writeInterfaceToken(Ljava/lang/String;)V
    # TRANSACTION_checkSelfPermission = 16 (0x10)
    const/16 v4, 0x10
    invoke-interface {v0, v4, v1, v2, v3}, Landroid/os/IBinder;->transact(ILandroid/os/Parcel;Landroid/os/Parcel;I)Z
    invoke-virtual {v2}, Landroid/os/Parcel;->readException()V
    invoke-virtual {v2}, Landroid/os/Parcel;->readInt()I
    move-result v4
    if-eqz v4, :not_gr
    const/4 v3, 0x1
    sput-boolean v3, Lcom/liquidglass/music/ShizukuHelper;->permissionGranted:Z
    :not_gr
    :try_tx_end
    .catch Ljava/lang/Throwable; {:try_tx .. :try_tx_end} :catch_tx
    goto :done
    :catch_tx
    move-exception v4
    :done
    invoke-virtual {v1}, Landroid/os/Parcel;->recycle()V
    invoke-virtual {v2}, Landroid/os/Parcel;->recycle()V
    return v3
.end method

.method public static requestOrUnlock(Landroid/app/Activity;)Ljava/lang/String;
    .locals 5
    invoke-static {}, Lcom/liquidglass/music/ShizukuHelper;->isRunning()Z
    move-result v0
    if-nez v0, :running

    # Shizuku not running yet: try launching Shizuku app so user can tap Start directly
    :try_open
    invoke-virtual {p0}, Landroid/content/Context;->getPackageManager()Landroid/content/pm/PackageManager;
    move-result-object v0
    const-string v1, "moe.shizuku.privileged.api"
    invoke-virtual {v0, v1}, Landroid/content/pm/PackageManager;->getLaunchIntentForPackage(Ljava/lang/String;)Landroid/content/Intent;
    move-result-object v0
    if-eqz v0, :not_installed
    const/high16 v1, 0x10000000
    invoke-virtual {v0, v1}, Landroid/content/Intent;->addFlags(I)Landroid/content/Intent;
    invoke-virtual {p0, v0}, Landroid/app/Activity;->startActivity(Landroid/content/Intent;)V
    const-string v0, "launched_shizuku"
    return-object v0
    :try_open_end
    .catch Ljava/lang/Throwable; {:try_open .. :try_open_end} :catch_open
    :catch_open
    :not_installed
    const-string v0, "not_installed"
    return-object v0

    :running
    invoke-static {}, Lcom/liquidglass/music/ShizukuHelper;->checkSelfPermission()Z
    move-result v0
    if-eqz v0, :need_perm
    invoke-static {}, Lcom/liquidglass/music/ShizukuHelper;->runUnlockAsync()V
    const-string v0, "unlocking"
    return-object v0

    :need_perm
    sget-object v0, Lcom/liquidglass/music/ShizukuHelper;->serviceBinder:Landroid/os/IBinder;
    invoke-static {}, Landroid/os/Parcel;->obtain()Landroid/os/Parcel;
    move-result-object v1
    invoke-static {}, Landroid/os/Parcel;->obtain()Landroid/os/Parcel;
    move-result-object v2
    :try_req
    const-string v3, "moe.shizuku.server.IShizukuService"
    invoke-virtual {v1, v3}, Landroid/os/Parcel;->writeInterfaceToken(Ljava/lang/String;)V
    const/16 v3, 0x3e9
    invoke-virtual {v1, v3}, Landroid/os/Parcel;->writeInt(I)V
    # TRANSACTION_requestPermission = 15 (0x0f)
    const/16 v3, 0xf
    const/4 v4, 0x0
    invoke-interface {v0, v3, v1, v2, v4}, Landroid/os/IBinder;->transact(ILandroid/os/Parcel;Landroid/os/Parcel;I)Z
    invoke-virtual {v2}, Landroid/os/Parcel;->readException()V
    :try_req_end
    .catch Ljava/lang/Throwable; {:try_req .. :try_req_end} :catch_req
    goto :req_done
    :catch_req
    move-exception v3
    :req_done
    invoke-virtual {v1}, Landroid/os/Parcel;->recycle()V
    invoke-virtual {v2}, Landroid/os/Parcel;->recycle()V
    const-string v0, "requesting"
    return-object v0
.end method

.method public static runUnlockAsync()V
    .locals 2
    new-instance v0, Ljava/lang/Thread;
    new-instance v1, Lcom/liquidglass/music/ShizukuHelper;
    invoke-direct {v1}, Lcom/liquidglass/music/ShizukuHelper;-><init>()V
    invoke-direct {v0, v1}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;)V
    invoke-virtual {v0}, Ljava/lang/Thread;->start()V
    return-void
.end method

.method public run()V
    .locals 6
    sget-object v0, Lcom/liquidglass/music/ShizukuHelper;->serviceBinder:Landroid/os/IBinder;
    if-nez v0, :has_b
    const-string v0, "window.__onShizukuUnlockDone && window.__onShizukuUnlockDone('error')"
    invoke-static {v0}, Lcom/liquidglass/music/MediaSessionHelper;->dispatchJs(Ljava/lang/String;)V
    return-void

    :has_b
    invoke-static {}, Landroid/os/Parcel;->obtain()Landroid/os/Parcel;
    move-result-object v1
    invoke-static {}, Landroid/os/Parcel;->obtain()Landroid/os/Parcel;
    move-result-object v2
    :try_proc
    const-string v3, "moe.shizuku.server.IShizukuService"
    invoke-virtual {v1, v3}, Landroid/os/Parcel;->writeInterfaceToken(Ljava/lang/String;)V
    const/4 v3, 0x3
    new-array v3, v3, [Ljava/lang/String;
    const/4 v4, 0x0
    const-string v5, "sh"
    aput-object v5, v3, v4
    const/4 v4, 0x1
    const-string v5, "-c"
    aput-object v5, v3, v4
    const/4 v4, 0x2
    new-instance v5, Ljava/lang/StringBuilder;
    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V
    const-string v4, "appops set "
    invoke-virtual {v5, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    sget-object v4, Lcom/liquidglass/music/MediaSessionHelper;->appCtx:Landroid/content/Context;
    if-eqz v4, :def_unlock_pkg
    invoke-virtual {v4}, Landroid/content/Context;->getPackageName()Ljava/lang/String;
    move-result-object v4
    goto :app_unlock_pkg
    :def_unlock_pkg
    const-string v4, "com.apple.android.music"
    :app_unlock_pkg
    invoke-virtual {v5, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    const-string v4, " POST_PROMOTED_NOTIFICATIONS allow"
    invoke-virtual {v5, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v5
    const/4 v4, 0x2
    aput-object v5, v3, v4
    invoke-virtual {v1, v3}, Landroid/os/Parcel;->writeStringArray([Ljava/lang/String;)V
    const/4 v3, 0x0
    invoke-virtual {v1, v3}, Landroid/os/Parcel;->writeStringArray([Ljava/lang/String;)V
    invoke-virtual {v1, v3}, Landroid/os/Parcel;->writeString(Ljava/lang/String;)V
    # TRANSACTION_newProcess = 8
    const/16 v3, 0x8
    const/4 v4, 0x0
    invoke-interface {v0, v3, v1, v2, v4}, Landroid/os/IBinder;->transact(ILandroid/os/Parcel;Landroid/os/Parcel;I)Z
    invoke-virtual {v2}, Landroid/os/Parcel;->readException()V
    invoke-virtual {v2}, Landroid/os/Parcel;->readStrongBinder()Landroid/os/IBinder;
    move-result-object v3
    invoke-virtual {v1}, Landroid/os/Parcel;->recycle()V

    # Wait for remote process to finish via IRemoteProcess.waitFor() (transaction 4)
    if-eqz v3, :after_wait
    invoke-static {}, Landroid/os/Parcel;->obtain()Landroid/os/Parcel;
    move-result-object v4
    invoke-static {}, Landroid/os/Parcel;->obtain()Landroid/os/Parcel;
    move-result-object v5
    :try_w
    const-string v0, "moe.shizuku.server.IRemoteProcess"
    invoke-virtual {v4, v0}, Landroid/os/Parcel;->writeInterfaceToken(Ljava/lang/String;)V
    const/4 v0, 0x4
    const/4 v1, 0x0
    # note: reuse v1 carefully after wait? No, don't overwrite v1! Use v0 only:
    invoke-interface {v3, v0, v4, v5, v1}, Landroid/os/IBinder;->transact(ILandroid/os/Parcel;Landroid/os/Parcel;I)Z
    invoke-virtual {v5}, Landroid/os/Parcel;->readException()V
    :try_w_end
    .catch Ljava/lang/Throwable; {:try_w .. :try_w_end} :catch_w
    goto :rec_w
    :catch_w
    :rec_w
    invoke-virtual {v4}, Landroid/os/Parcel;->recycle()V
    invoke-virtual {v5}, Landroid/os/Parcel;->recycle()V

    :after_wait
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->postRefreshOnMainLooper()V
    const-string v0, "window.__onShizukuUnlockDone && window.__onShizukuUnlockDone('ok')"
    invoke-static {v0}, Lcom/liquidglass/music/MediaSessionHelper;->dispatchJs(Ljava/lang/String;)V
    :try_proc_end
    .catch Ljava/lang/Throwable; {:try_proc .. :try_proc_end} :catch_proc
    goto :done
    :catch_proc
    move-exception v0
    const-string v0, "window.__onShizukuUnlockDone && window.__onShizukuUnlockDone('error')"
    invoke-static {v0}, Lcom/liquidglass/music/MediaSessionHelper;->dispatchJs(Ljava/lang/String;)V

    :done
    invoke-virtual {v2}, Landroid/os/Parcel;->recycle()V
    return-void
.end method
