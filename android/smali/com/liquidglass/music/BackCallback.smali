.class public Lcom/liquidglass/music/BackCallback;
.super Ljava/lang/Object;
.implements Landroid/webkit/ValueCallback;

.field private final activity:Landroid/app/Activity;

.method public constructor <init>(Landroid/app/Activity;)V
    .registers 2
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/liquidglass/music/BackCallback;->activity:Landroid/app/Activity;
    return-void
.end method

.method public onReceiveValue(Ljava/lang/Object;)V
    .registers 3
    check-cast p1, Ljava/lang/String;
    const-string v0, "true"
    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v0
    if-nez v0, :handled
    iget-object v0, p0, Lcom/liquidglass/music/BackCallback;->activity:Landroid/app/Activity;
    invoke-virtual {v0}, Landroid/app/Activity;->finish()V
    :handled
    return-void
.end method
