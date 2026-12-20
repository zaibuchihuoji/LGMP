.class public Lcom/liquidglass/music/ShizukuXmsfHelper;
.super Ljava/lang/Object;
.implements Ljava/lang/Runnable;

.field private static final EXEC:Ljava/util/concurrent/ExecutorService;
.field private static final LOCK:Ljava/lang/Object;
.field private static volatile dispatchGen:I
.field private final ctx:Landroid/content/Context;
.field private final notif:Landroid/app/Notification;
.field private final myGen:I

.method static constructor <clinit>()V
    .locals 1
    invoke-static {}, Ljava/util/concurrent/Executors;->newSingleThreadExecutor()Ljava/util/concurrent/ExecutorService;
    move-result-object v0
    sput-object v0, Lcom/liquidglass/music/ShizukuXmsfHelper;->EXEC:Ljava/util/concurrent/ExecutorService;
    new-instance v0, Ljava/lang/Object;
    invoke-direct {v0}, Ljava/lang/Object;-><init>()V
    sput-object v0, Lcom/liquidglass/music/ShizukuXmsfHelper;->LOCK:Ljava/lang/Object;
    const/4 v0, 0x0
    sput v0, Lcom/liquidglass/music/ShizukuXmsfHelper;->dispatchGen:I
    return-void
.end method

.method public constructor <init>(Landroid/content/Context;Landroid/app/Notification;I)V
    .locals 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/liquidglass/music/ShizukuXmsfHelper;->ctx:Landroid/content/Context;
    iput-object p2, p0, Lcom/liquidglass/music/ShizukuXmsfHelper;->notif:Landroid/app/Notification;
    iput p3, p0, Lcom/liquidglass/music/ShizukuXmsfHelper;->myGen:I
    return-void
.end method

.method private static getSystemServiceInterface(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/Object;
    .locals 6
    const/4 v0, 0x0
    :try_start
    const-string v1, "android.os.ServiceManager"
    invoke-static {v1}, Ljava/lang/Class;->forName(Ljava/lang/String;)Ljava/lang/Class;
    move-result-object v1
    const/4 v2, 0x1
    new-array v3, v2, [Ljava/lang/Class;
    const/4 v4, 0x0
    const-class v5, Ljava/lang/String;
    aput-object v5, v3, v4
    const-string v5, "getService"
    invoke-virtual {v1, v5, v3}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;
    move-result-object v1
    new-array v3, v2, [Ljava/lang/Object;
    aput-object p0, v3, v4
    invoke-virtual {v1, v0, v3}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;
    move-result-object v1
    check-cast v1, Landroid/os/IBinder;
    if-eqz v1, :ret_null

    new-instance v3, Lcom/liquidglass/music/ShizukuBinderProxy;
    invoke-direct {v3, v1}, Lcom/liquidglass/music/ShizukuBinderProxy;-><init>(Landroid/os/IBinder;)V
    invoke-static {p1}, Ljava/lang/Class;->forName(Ljava/lang/String;)Ljava/lang/Class;
    move-result-object v1
    new-array v5, v2, [Ljava/lang/Class;
    const-class v2, Landroid/os/IBinder;
    aput-object v2, v5, v4
    const-string v2, "asInterface"
    invoke-virtual {v1, v2, v5}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;
    move-result-object v1
    const/4 v2, 0x1
    new-array v2, v2, [Ljava/lang/Object;
    aput-object v3, v2, v4
    invoke-virtual {v1, v0, v2}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;
    move-result-object v1
    return-object v1
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_err
    :catch_err
    move-exception v1
    :ret_null
    return-object v0
.end method

.method private static applyXmsfFirewallOnTarget(Ljava/lang/Object;IZ)Z
    .locals 8
    const/4 v0, 0x0
    if-eqz p0, :ret_false
    :try_start
    invoke-virtual {p0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;
    move-result-object v1

    # If blocking (!enabled), enable OEM_DENY_CHAIN = 9 first
    if-nez p2, :set_uid_rule
    :try_chain
    const/4 v2, 0x2
    new-array v3, v2, [Ljava/lang/Class;
    sget-object v4, Ljava/lang/Integer;->TYPE:Ljava/lang/Class;
    aput-object v4, v3, v0
    sget-object v4, Ljava/lang/Boolean;->TYPE:Ljava/lang/Class;
    const/4 v5, 0x1
    aput-object v4, v3, v5
    const-string v4, "setFirewallChainEnabled"
    invoke-virtual {v1, v4, v3}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;
    move-result-object v3
    new-array v2, v2, [Ljava/lang/Object;
    const/16 v4, 0x9
    invoke-static {v4}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;
    move-result-object v4
    aput-object v4, v2, v0
    sget-object v4, Ljava/lang/Boolean;->TRUE:Ljava/lang/Boolean;
    aput-object v4, v2, v5
    invoke-virtual {v3, p0, v2}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;
    :try_chain_end
    .catch Ljava/lang/Throwable; {:try_chain .. :try_chain_end} :set_uid_rule

    :set_uid_rule
    # rule = 0 (RULE_DEFAULT) when enabled=true, else 2 (RULE_DENY)
    if-eqz p2, :rule_deny
    const/4 v2, 0x0
    goto :invoke_rule
    :rule_deny
    const/4 v2, 0x2
    :invoke_rule
    const/4 v3, 0x3
    new-array v4, v3, [Ljava/lang/Class;
    sget-object v5, Ljava/lang/Integer;->TYPE:Ljava/lang/Class;
    aput-object v5, v4, v0
    const/4 v6, 0x1
    aput-object v5, v4, v6
    const/4 v7, 0x2
    aput-object v5, v4, v7
    const-string v5, "setUidFirewallRule"
    invoke-virtual {v1, v5, v4}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;
    move-result-object v4
    new-array v3, v3, [Ljava/lang/Object;
    const/16 v5, 0x9
    invoke-static {v5}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;
    move-result-object v5
    aput-object v5, v3, v0
    invoke-static {p1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;
    move-result-object v5
    aput-object v5, v3, v6
    invoke-static {v2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;
    move-result-object v2
    aput-object v2, v3, v7
    invoke-virtual {v4, p0, v3}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;
    return v6
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_err
    :catch_err
    move-exception v1
    :ret_false
    return v0
.end method

.method public static setXmsfNetworkingEnabled(Landroid/content/Context;Z)Z
    .locals 3
    const/4 v0, 0x0
    if-eqz p0, :ret_false
    invoke-static {}, Lcom/liquidglass/music/ShizukuHelper;->checkSelfPermission()Z
    move-result v1
    if-eqz v1, :ret_false
    :try_start
    invoke-virtual {p0}, Landroid/content/Context;->getPackageManager()Landroid/content/pm/PackageManager;
    move-result-object v1
    const-string v2, "com.xiaomi.xmsf"
    invoke-virtual {v1, v2, v0}, Landroid/content/pm/PackageManager;->getPackageUid(Ljava/lang/String;I)I
    move-result v1
    if-lez v1, :ret_false

    const-string v2, "connectivity"
    const-string v0, "android.net.IConnectivityManager$Stub"
    invoke-static {v2, v0}, Lcom/liquidglass/music/ShizukuXmsfHelper;->getSystemServiceInterface(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v2
    invoke-static {v2, v1, p1}, Lcom/liquidglass/music/ShizukuXmsfHelper;->applyXmsfFirewallOnTarget(Ljava/lang/Object;IZ)Z
    move-result v2
    if-nez v2, :ret_true

    const-string v2, "network_management"
    const-string v0, "android.os.INetworkManagementService$Stub"
    invoke-static {v2, v0}, Lcom/liquidglass/music/ShizukuXmsfHelper;->getSystemServiceInterface(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v2
    invoke-static {v2, v1, p1}, Lcom/liquidglass/music/ShizukuXmsfHelper;->applyXmsfFirewallOnTarget(Ljava/lang/Object;IZ)Z
    move-result v2
    return v2
    :ret_true
    const/4 v0, 0x1
    return v0
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_err
    :catch_err
    move-exception v1
    const/4 v0, 0x0
    :ret_false
    return v0
.end method

.method public static dispatchFocusFgs(Landroid/content/Context;Landroid/app/Notification;)V
    .locals 3
    if-eqz p0, :done
    if-eqz p1, :done
    invoke-virtual {p0}, Landroid/content/Context;->getApplicationContext()Landroid/content/Context;
    move-result-object v0
    # CRITICAL HYPEROS 3 FIX: Even when canShowFocus == true, HyperOS 3 AuthManager queries com.xiaomi.xmsf!
    # Always run the 100ms XMSF OEM-chain-9 firewall pulse whenever Shizuku is granted!
    invoke-static {}, Lcom/liquidglass/music/ShizukuHelper;->checkSelfPermission()Z
    move-result v1
    if-eqz v1, :direct_fgs

    sget v1, Lcom/liquidglass/music/ShizukuXmsfHelper;->dispatchGen:I
    add-int/lit8 v1, v1, 0x1
    sput v1, Lcom/liquidglass/music/ShizukuXmsfHelper;->dispatchGen:I
    new-instance v2, Lcom/liquidglass/music/ShizukuXmsfHelper;
    invoke-direct {v2, v0, p1, v1}, Lcom/liquidglass/music/ShizukuXmsfHelper;-><init>(Landroid/content/Context;Landroid/app/Notification;I)V
    :try_exec
    sget-object v1, Lcom/liquidglass/music/ShizukuXmsfHelper;->EXEC:Ljava/util/concurrent/ExecutorService;
    invoke-interface {v1, v2}, Ljava/util/concurrent/ExecutorService;->execute(Ljava/lang/Runnable;)V
    return-void
    :try_exec_end
    .catch Ljava/lang/Throwable; {:try_exec .. :try_exec_end} :direct_fgs

    :direct_fgs
    invoke-static {v0, p1}, Lcom/liquidglass/music/HyperIslandLyricService;->startOrUpdateDirect(Landroid/content/Context;Landroid/app/Notification;)V
    :done
    return-void
.end method

.method public static healXmsfIfPermitted(Landroid/content/Context;)V
    .locals 4
    if-eqz p0, :done
    invoke-static {}, Lcom/liquidglass/music/VendorIslandHelper;->isHyperOs()Z
    move-result v0
    if-eqz v0, :done
    invoke-static {}, Lcom/liquidglass/music/ShizukuHelper;->isRunning()Z
    move-result v0
    if-eqz v0, :done
    invoke-static {}, Lcom/liquidglass/music/ShizukuHelper;->checkSelfPermission()Z
    move-result v0
    if-eqz v0, :done
    :try_heal
    invoke-virtual {p0}, Landroid/content/Context;->getApplicationContext()Landroid/content/Context;
    move-result-object v0
    if-nez v0, :ctx_ok
    move-object v0, p0
    :ctx_ok
    new-instance v1, Lcom/liquidglass/music/ShizukuXmsfHelper;
    const/4 v2, 0x0
    const/4 v3, -0x1
    invoke-direct {v1, v0, v2, v3}, Lcom/liquidglass/music/ShizukuXmsfHelper;-><init>(Landroid/content/Context;Landroid/app/Notification;I)V
    sget-object v0, Lcom/liquidglass/music/ShizukuXmsfHelper;->EXEC:Ljava/util/concurrent/ExecutorService;
    invoke-interface {v0, v1}, Ljava/util/concurrent/ExecutorService;->execute(Ljava/lang/Runnable;)V
    :try_heal_end
    .catch Ljava/lang/Throwable; {:try_heal .. :try_heal_end} :done
    :done
    return-void
.end method

.method public run()V
    .locals 5
    iget v0, p0, Lcom/liquidglass/music/ShizukuXmsfHelper;->myGen:I
    const/4 v1, -0x1
    if-ne v0, v1, :normal_pulse
    iget-object v1, p0, Lcom/liquidglass/music/ShizukuXmsfHelper;->ctx:Landroid/content/Context;
    const/4 v2, 0x1
    invoke-static {v1, v2}, Lcom/liquidglass/music/ShizukuXmsfHelper;->setXmsfNetworkingEnabled(Landroid/content/Context;Z)Z
    return-void

    :normal_pulse
    sget v1, Lcom/liquidglass/music/ShizukuXmsfHelper;->dispatchGen:I
    if-ne v0, v1, :done

    iget-object v1, p0, Lcom/liquidglass/music/ShizukuXmsfHelper;->ctx:Landroid/content/Context;
    const/4 v2, 0x0
    invoke-static {v1, v2}, Lcom/liquidglass/music/ShizukuXmsfHelper;->setXmsfNetworkingEnabled(Landroid/content/Context;Z)Z
    move-result v2

    :try_pulse
    iget-object v3, p0, Lcom/liquidglass/music/ShizukuXmsfHelper;->notif:Landroid/app/Notification;
    invoke-static {v1, v3}, Lcom/liquidglass/music/HyperIslandLyricService;->startOrUpdateDirect(Landroid/content/Context;Landroid/app/Notification;)V
    if-eqz v2, :after_sleep
    const-wide/16 v3, 0x64
    invoke-static {v3, v4}, Ljava/lang/Thread;->sleep(J)V
    :try_pulse_end
    .catch Ljava/lang/Throwable; {:try_pulse .. :try_pulse_end} :catch_pulse
    goto :after_sleep

    :catch_pulse
    move-exception v3

    :after_sleep
    if-eqz v2, :done
    const/4 v3, 0x1
    invoke-static {v1, v3}, Lcom/liquidglass/music/ShizukuXmsfHelper;->setXmsfNetworkingEnabled(Landroid/content/Context;Z)Z

    :done
    return-void
.end method
