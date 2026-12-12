.class Lmoe/shizuku/api/BinderContainer$1;
.super Ljava/lang/Object;
.implements Landroid/os/Parcelable$Creator;

.method constructor <init>()V
    .locals 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    return-void
.end method

.method public createFromParcel(Landroid/os/Parcel;)Ljava/lang/Object;
    .locals 1
    new-instance v0, Lmoe/shizuku/api/BinderContainer;
    invoke-direct {v0, p1}, Lmoe/shizuku/api/BinderContainer;-><init>(Landroid/os/Parcel;)V
    return-object v0
.end method

.method public newArray(I)[Ljava/lang/Object;
    .locals 1
    new-array v0, p1, [Lmoe/shizuku/api/BinderContainer;
    return-object v0
.end method
