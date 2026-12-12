.class public Lcom/liquidglass/music/ShizukuBinderProxy;
.super Ljava/lang/Object;
.implements Landroid/os/IBinder;

.field private final original:Landroid/os/IBinder;

.method public constructor <init>(Landroid/os/IBinder;)V
    .locals 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/liquidglass/music/ShizukuBinderProxy;->original:Landroid/os/IBinder;
    return-void
.end method

.method public transact(ILandroid/os/Parcel;Landroid/os/Parcel;I)Z
    .locals 5
    sget-object v0, Lcom/liquidglass/music/ShizukuHelper;->serviceBinder:Landroid/os/IBinder;
    if-eqz v0, :ret_false
    invoke-static {}, Landroid/os/Parcel;->obtain()Landroid/os/Parcel;
    move-result-object v1
    :try_start
    const-string v2, "moe.shizuku.server.IShizukuService"
    invoke-virtual {v1, v2}, Landroid/os/Parcel;->writeInterfaceToken(Ljava/lang/String;)V
    iget-object v2, p0, Lcom/liquidglass/music/ShizukuBinderProxy;->original:Landroid/os/IBinder;
    invoke-virtual {v1, v2}, Landroid/os/Parcel;->writeStrongBinder(Landroid/os/IBinder;)V
    invoke-virtual {v1, p1}, Landroid/os/Parcel;->writeInt(I)V
    invoke-virtual {v1, p4}, Landroid/os/Parcel;->writeInt(I)V
    const/4 v2, 0x0
    invoke-virtual {p2}, Landroid/os/Parcel;->dataSize()I
    move-result v3
    invoke-virtual {v1, p2, v2, v3}, Landroid/os/Parcel;->appendFrom(Landroid/os/Parcel;II)V
    # ShizukuApiConstants.BINDER_TRANSACTION_transact = 1
    const/4 v3, 0x1
    invoke-interface {v0, v3, v1, p3, v2}, Landroid/os/IBinder;->transact(ILandroid/os/Parcel;Landroid/os/Parcel;I)Z
    move-result v4
    :try_end
    .catchall {:try_start .. :try_end} :catch_all
    invoke-virtual {v1}, Landroid/os/Parcel;->recycle()V
    return v4
    :catch_all
    move-exception v2
    invoke-virtual {v1}, Landroid/os/Parcel;->recycle()V
    throw v2
    :ret_false
    const/4 v0, 0x0
    return v0
.end method

.method public getInterfaceDescriptor()Ljava/lang/String;
    .locals 1
    iget-object v0, p0, Lcom/liquidglass/music/ShizukuBinderProxy;->original:Landroid/os/IBinder;
    invoke-interface {v0}, Landroid/os/IBinder;->getInterfaceDescriptor()Ljava/lang/String;
    move-result-object v0
    return-object v0
.end method

.method public pingBinder()Z
    .locals 1
    iget-object v0, p0, Lcom/liquidglass/music/ShizukuBinderProxy;->original:Landroid/os/IBinder;
    invoke-interface {v0}, Landroid/os/IBinder;->pingBinder()Z
    move-result v0
    return v0
.end method

.method public isBinderAlive()Z
    .locals 1
    iget-object v0, p0, Lcom/liquidglass/music/ShizukuBinderProxy;->original:Landroid/os/IBinder;
    invoke-interface {v0}, Landroid/os/IBinder;->isBinderAlive()Z
    move-result v0
    return v0
.end method

.method public queryLocalInterface(Ljava/lang/String;)Landroid/os/IInterface;
    .locals 1
    const/4 v0, 0x0
    return-object v0
.end method

.method public dump(Ljava/io/FileDescriptor;[Ljava/lang/String;)V
    .locals 1
    iget-object v0, p0, Lcom/liquidglass/music/ShizukuBinderProxy;->original:Landroid/os/IBinder;
    invoke-interface {v0, p1, p2}, Landroid/os/IBinder;->dump(Ljava/io/FileDescriptor;[Ljava/lang/String;)V
    return-void
.end method

.method public dumpAsync(Ljava/io/FileDescriptor;[Ljava/lang/String;)V
    .locals 1
    iget-object v0, p0, Lcom/liquidglass/music/ShizukuBinderProxy;->original:Landroid/os/IBinder;
    invoke-interface {v0, p1, p2}, Landroid/os/IBinder;->dumpAsync(Ljava/io/FileDescriptor;[Ljava/lang/String;)V
    return-void
.end method

.method public linkToDeath(Landroid/os/IBinder$DeathRecipient;I)V
    .locals 1
    iget-object v0, p0, Lcom/liquidglass/music/ShizukuBinderProxy;->original:Landroid/os/IBinder;
    invoke-interface {v0, p1, p2}, Landroid/os/IBinder;->linkToDeath(Landroid/os/IBinder$DeathRecipient;I)V
    return-void
.end method

.method public unlinkToDeath(Landroid/os/IBinder$DeathRecipient;I)Z
    .locals 1
    iget-object v0, p0, Lcom/liquidglass/music/ShizukuBinderProxy;->original:Landroid/os/IBinder;
    invoke-interface {v0, p1, p2}, Landroid/os/IBinder;->unlinkToDeath(Landroid/os/IBinder$DeathRecipient;I)Z
    move-result v0
    return v0
.end method
