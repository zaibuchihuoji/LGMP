.class public Lcom/liquidglass/music/StatusBarTask;
.super Ljava/lang/Object;
.implements Ljava/lang/Runnable;

.field private final act:Landroid/app/Activity;
.field private final light:Z

.method public constructor <init>(Landroid/app/Activity;Z)V
    .registers 3
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/liquidglass/music/StatusBarTask;->act:Landroid/app/Activity;
    iput-boolean p2, p0, Lcom/liquidglass/music/StatusBarTask;->light:Z
    return-void
.end method

.method public run()V
    .registers 5
    iget-object v0, p0, Lcom/liquidglass/music/StatusBarTask;->act:Landroid/app/Activity;
    if-nez v0, :ok
    return-void
    :ok
    invoke-virtual {v0}, Landroid/app/Activity;->getWindow()Landroid/view/Window;
    move-result-object v1
    if-nez v1, :has_win
    return-void
    :has_win
    invoke-virtual {v1}, Landroid/view/Window;->getDecorView()Landroid/view/View;
    move-result-object v2
    invoke-virtual {v2}, Landroid/view/View;->getSystemUiVisibility()I
    move-result v3
    iget-boolean v0, p0, Lcom/liquidglass/music/StatusBarTask;->light:Z
    if-eqz v0, :dark_mode
    or-int/lit16 v3, v3, 0x2000
    goto :apply
    :dark_mode
    and-int/lit16 v3, v3, -0x2001
    :apply
    invoke-virtual {v2, v3}, Landroid/view/View;->setSystemUiVisibility(I)V
    return-void
.end method
