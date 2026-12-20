.class public Lcom/liquidglass/music/ConcurrentCmdTask;
.super Ljava/lang/Object;
.implements Ljava/lang/Runnable;

.field public cmd:I
.field public url:Ljava/lang/String;
.field public intArg:I
.field public floatArg1:F
.field public floatArg2:F
.field public boolArg:Z

.method public constructor <init>(I)V
    .locals 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput p1, p0, Lcom/liquidglass/music/ConcurrentCmdTask;->cmd:I
    return-void
.end method

.method public run()V
    .locals 0
    invoke-static {p0}, Lcom/liquidglass/music/ConcurrentAudioPlayer;->handleCommandOnMain(Lcom/liquidglass/music/ConcurrentCmdTask;)V
    return-void
.end method
