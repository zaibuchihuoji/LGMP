.class public Lcom/liquidglass/music/VendorIslandHelper;
.super Ljava/lang/Object;

# ROM family constants:
# 0 = AOSP / Generic Android 16 Live Updates
# 1 = vivo / iQOO OriginOS (CooperateController vivomusicmix)
# 2 = Xiaomi / Redmi / POCO HyperOS (Media Super Island + Android 16 Live Updates Super Island + Shizuku Focus V3 Split-Lyric Super Island)
# 3 = OPPO / OnePlus / realme ColorOS (Music Fluid Cloud + lyricInfo + Live Updates Fluid Cloud)

.field public static forcedRomFamily:I
.field public static hyperForceFocusMode:Z
.field private static cachedRomFamily:I
.field private static cachedCoverGenId:I
.field private static cachedScaledCoverIcon:Landroid/graphics/drawable/Icon;
.field private static cachedSmallIslandIcon:Landroid/graphics/drawable/Icon;
.field private static cachedFallbackCoverBmp:Landroid/graphics/Bitmap;
.field private static hyperChannelReady:Z
.field private static cachedRingPct:I
.field private static cachedRingIcon:Landroid/graphics/drawable/Icon;

.method static constructor <clinit>()V
    .locals 1
    const/4 v0, -0x1
    sput v0, Lcom/liquidglass/music/VendorIslandHelper;->forcedRomFamily:I
    sput v0, Lcom/liquidglass/music/VendorIslandHelper;->cachedRomFamily:I
    sput v0, Lcom/liquidglass/music/VendorIslandHelper;->cachedCoverGenId:I
    sput v0, Lcom/liquidglass/music/VendorIslandHelper;->cachedRingPct:I
    const/4 v0, 0x0
    sput-boolean v0, Lcom/liquidglass/music/VendorIslandHelper;->hyperChannelReady:Z
    sput-boolean v0, Lcom/liquidglass/music/VendorIslandHelper;->hyperForceFocusMode:Z
    return-void
.end method

.method public constructor <init>()V
    .locals 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    return-void
.end method

.method public static getSystemProp(Ljava/lang/String;)Ljava/lang/String;
    .locals 6
    const-string v0, ""
    :try_start
    const-string v1, "android.os.SystemProperties"
    invoke-static {v1}, Ljava/lang/Class;->forName(Ljava/lang/String;)Ljava/lang/Class;
    move-result-object v1
    const/4 v2, 0x2
    new-array v3, v2, [Ljava/lang/Class;
    const/4 v4, 0x0
    const-class v5, Ljava/lang/String;
    aput-object v5, v3, v4
    const/4 v4, 0x1
    aput-object v5, v3, v4
    const-string v4, "get"
    invoke-virtual {v1, v4, v3}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;
    move-result-object v1
    new-array v2, v2, [Ljava/lang/Object;
    const/4 v3, 0x0
    aput-object p0, v2, v3
    const/4 v3, 0x1
    aput-object v0, v2, v3
    const/4 v3, 0x0
    invoke-virtual {v1, v3, v2}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;
    move-result-object v1
    check-cast v1, Ljava/lang/String;
    if-eqz v1, :ret_empty
    return-object v1
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_err
    :catch_err
    move-exception v1
    :ret_empty
    return-object v0
.end method

.method public static detectRomFamily()I
    .locals 4
    sget v0, Lcom/liquidglass/music/VendorIslandHelper;->forcedRomFamily:I
    if-ltz v0, :chk_cache
    return v0

    :chk_cache
    sget v0, Lcom/liquidglass/music/VendorIslandHelper;->cachedRomFamily:I
    if-ltz v0, :do_detect
    return v0

    :do_detect
    const/4 v0, 0x0
    :try_start
    new-instance v1, Ljava/lang/StringBuilder;
    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V
    sget-object v2, Landroid/os/Build;->MANUFACTURER:Ljava/lang/String;
    if-eqz v2, :no_mfg
    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    :no_mfg
    const/16 v2, 0x7c
    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;
    sget-object v2, Landroid/os/Build;->BRAND:Ljava/lang/String;
    if-eqz v2, :no_brand
    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    :no_brand
    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v1
    sget-object v2, Ljava/util/Locale;->ROOT:Ljava/util/Locale;
    invoke-virtual {v1, v2}, Ljava/lang/String;->toLowerCase(Ljava/util/Locale;)Ljava/lang/String;
    move-result-object v1

    # 1. Check vivo / iQOO OriginOS
    const-string v2, "vivo"
    invoke-virtual {v1, v2}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v2
    if-nez v2, :is_vivo
    const-string v2, "iqoo"
    invoke-virtual {v1, v2}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v2
    if-nez v2, :is_vivo
    const-string v2, "ro.vivo.os.version"
    invoke-static {v2}, Lcom/liquidglass/music/VendorIslandHelper;->getSystemProp(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v2
    invoke-virtual {v2}, Ljava/lang/String;->length()I
    move-result v2
    if-lez v2, :chk_hyper
    :is_vivo
    const/4 v0, 0x1
    goto :save_ret

    # 2. Check Xiaomi / Redmi / POCO HyperOS
    :chk_hyper
    const-string v2, "xiaomi"
    invoke-virtual {v1, v2}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v2
    if-nez v2, :is_hyper
    const-string v2, "redmi"
    invoke-virtual {v1, v2}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v2
    if-nez v2, :is_hyper
    const-string v2, "poco"
    invoke-virtual {v1, v2}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v2
    if-nez v2, :is_hyper
    const-string v2, "blackshark"
    invoke-virtual {v1, v2}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v2
    if-nez v2, :is_hyper
    const-string v2, "ro.mi.os.version.name"
    invoke-static {v2}, Lcom/liquidglass/music/VendorIslandHelper;->getSystemProp(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v2
    invoke-virtual {v2}, Ljava/lang/String;->length()I
    move-result v2
    if-gtz v2, :is_hyper
    const-string v2, "ro.miui.ui.version.name"
    invoke-static {v2}, Lcom/liquidglass/music/VendorIslandHelper;->getSystemProp(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v2
    invoke-virtual {v2}, Ljava/lang/String;->length()I
    move-result v2
    if-lez v2, :chk_color
    :is_hyper
    const/4 v0, 0x2
    goto :save_ret

    # 3. Check OPPO / OnePlus / realme ColorOS
    :chk_color
    const-string v2, "oppo"
    invoke-virtual {v1, v2}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v2
    if-nez v2, :is_color
    const-string v2, "oneplus"
    invoke-virtual {v1, v2}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v2
    if-nez v2, :is_color
    const-string v2, "realme"
    invoke-virtual {v1, v2}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v2
    if-nez v2, :is_color
    const-string v2, "oplus"
    invoke-virtual {v1, v2}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v2
    if-nez v2, :is_color
    const-string v2, "ro.build.version.opporom"
    invoke-static {v2}, Lcom/liquidglass/music/VendorIslandHelper;->getSystemProp(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v2
    invoke-virtual {v2}, Ljava/lang/String;->length()I
    move-result v2
    if-gtz v2, :is_color
    const-string v2, "ro.build.version.oplusrom"
    invoke-static {v2}, Lcom/liquidglass/music/VendorIslandHelper;->getSystemProp(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v2
    invoke-virtual {v2}, Ljava/lang/String;->length()I
    move-result v2
    if-lez v2, :save_ret
    :is_color
    const/4 v0, 0x3
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_err
    goto :save_ret
    :catch_err
    move-exception v3

    :save_ret
    sput v0, Lcom/liquidglass/music/VendorIslandHelper;->cachedRomFamily:I
    return v0
.end method

.method public static getRomFamilyCode()Ljava/lang/String;
    .locals 2
    invoke-static {}, Lcom/liquidglass/music/VendorIslandHelper;->detectRomFamily()I
    move-result v0
    const/4 v1, 0x1
    if-ne v0, v1, :chk2
    const-string v0, "vivo"
    return-object v0
    :chk2
    const/4 v1, 0x2
    if-ne v0, v1, :chk3
    const-string v0, "hyperos"
    return-object v0
    :chk3
    const/4 v1, 0x3
    if-ne v0, v1, :ret_aosp
    const-string v0, "coloros"
    return-object v0
    :ret_aosp
    const-string v0, "aosp"
    return-object v0
.end method

.method public static isVivo()Z
    .locals 2
    invoke-static {}, Lcom/liquidglass/music/VendorIslandHelper;->detectRomFamily()I
    move-result v0
    const/4 v1, 0x1
    if-ne v0, v1, :no
    return v1
    :no
    const/4 v0, 0x0
    return v0
.end method

.method public static isHyperOs()Z
    .locals 2
    invoke-static {}, Lcom/liquidglass/music/VendorIslandHelper;->detectRomFamily()I
    move-result v0
    const/4 v1, 0x2
    if-ne v0, v1, :no
    const/4 v0, 0x1
    return v0
    :no
    const/4 v0, 0x0
    return v0
.end method

.method public static isColorOs()Z
    .locals 2
    invoke-static {}, Lcom/liquidglass/music/VendorIslandHelper;->detectRomFamily()I
    move-result v0
    const/4 v1, 0x3
    if-ne v0, v1, :no
    const/4 v0, 0x1
    return v0
    :no
    const/4 v0, 0x0
    return v0
.end method

.method public static setHyperForceFocusMode(Z)V
    .locals 0
    sput-boolean p0, Lcom/liquidglass/music/VendorIslandHelper;->hyperForceFocusMode:Z
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->postRefreshOnMainLooper()V
    return-void
.end method

# Checks whether a given notification ID is currently live in NotificationManager (API 23+)
.method public static isNotificationActive(Landroid/content/Context;I)Z
    .locals 5
    const/4 v0, 0x0
    if-eqz p0, :ret_false
    sget v1, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v2, 0x17
    if-lt v1, v2, :ret_true
    :try_start
    const-string v1, "notification"
    invoke-virtual {p0, v1}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v1
    check-cast v1, Landroid/app/NotificationManager;
    if-eqz v1, :ret_false
    invoke-virtual {v1}, Landroid/app/NotificationManager;->getActiveNotifications()[Landroid/service/notification/StatusBarNotification;
    move-result-object v1
    if-eqz v1, :ret_false
    array-length v2, v1
    const/4 v3, 0x0
    :loop
    if-ge v3, v2, :ret_false
    aget-object v4, v1, v3
    if-eqz v4, :next
    invoke-virtual {v4}, Landroid/service/notification/StatusBarNotification;->getId()I
    move-result v4
    if-ne v4, p1, :next
    const/4 v0, 0x1
    return v0
    :next
    add-int/lit8 v3, v3, 0x1
    goto :loop
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :ret_true
    :ret_true
    const/4 v0, 0x1
    return v0
    :ret_false
    const/4 v0, 0x0
    return v0
.end method

.method public static areNotificationsEnabledSafe(Landroid/content/Context;)Z
    .locals 3
    const/4 v0, 0x1
    if-eqz p0, :ret_def
    sget v1, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v2, 0x18
    if-lt v1, v2, :ret_def
    :try_start
    const-string v1, "notification"
    invoke-virtual {p0, v1}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v1
    check-cast v1, Landroid/app/NotificationManager;
    if-eqz v1, :ret_def
    invoke-virtual {v1}, Landroid/app/NotificationManager;->areNotificationsEnabled()Z
    move-result v0
    return v0
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :ret_def
    :ret_def
    return v0
.end method

# API 36+ NotificationManager.canPostPromotedNotifications() check (used by HyperOS 3 Live Updates & ColorOS 16)
.method public static canPostPromotedOngoing(Landroid/content/Context;)Z
    .locals 5
    const/4 v0, 0x0
    if-eqz p0, :ret_false
    sget v1, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v2, 0x24
    if-lt v1, v2, :ret_false
    :try_start
    const-string v1, "notification"
    invoke-virtual {p0, v1}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v1
    check-cast v1, Landroid/app/NotificationManager;
    if-eqz v1, :ret_false
    invoke-virtual {v1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;
    move-result-object v2
    new-array v3, v0, [Ljava/lang/Class;
    const-string v4, "canPostPromotedNotifications"
    invoke-virtual {v2, v4, v3}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;
    move-result-object v2
    new-array v3, v0, [Ljava/lang/Object;
    invoke-virtual {v2, v1, v3}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;
    move-result-object v1
    check-cast v1, Ljava/lang/Boolean;
    invoke-virtual {v1}, Ljava/lang/Boolean;->booleanValue()Z
    move-result v0
    return v0
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :ret_false
    :ret_false
    return v0
.end method

.method public static getHyperFocusProtocol(Landroid/content/Context;)I
    .locals 3
    const/4 v0, 0x3
    if-eqz p0, :ret_def
    :try_start
    invoke-virtual {p0}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;
    move-result-object v1
    const-string v2, "notification_focus_protocol"
    const/4 v0, 0x0
    invoke-static {v1, v2, v0}, Landroid/provider/Settings$System;->getInt(Landroid/content/ContentResolver;Ljava/lang/String;I)I
    move-result v1
    if-lez v1, :probe_prop
    return v1

    :probe_prop
    const-string v1, "ro.mi.os.version.name"
    invoke-static {v1}, Lcom/liquidglass/music/VendorIslandHelper;->getSystemProp(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v1
    const-string v2, "OS2"
    invoke-virtual {v1, v2}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z
    move-result v2
    if-eqz v2, :ret_three
    const/4 v0, 0x2
    return v0
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_err
    :catch_err
    move-exception v1
    :ret_three
    const/4 v0, 0x3
    :ret_def
    return v0
.end method

# Official Xiaomi Focus Notification permission check (dev.mi.com pId=2131):
.method public static hasHyperFocusPermission(Landroid/content/Context;)Z
    .locals 5
    const/4 v0, 0x0
    if-eqz p0, :ret_false
    :try_start
    const-string v1, "content://miui.statusbar.notification.public"
    invoke-static {v1}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;
    move-result-object v1
    new-instance v2, Landroid/os/Bundle;
    invoke-direct {v2}, Landroid/os/Bundle;-><init>()V
    const-string v3, "package"
    invoke-virtual {p0}, Landroid/content/Context;->getPackageName()Ljava/lang/String;
    move-result-object v4
    invoke-virtual {v2, v3, v4}, Landroid/os/Bundle;->putString(Ljava/lang/String;Ljava/lang/String;)V
    invoke-virtual {p0}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;
    move-result-object v3
    const-string v4, "canShowFocus"
    const/4 v0, 0x0
    invoke-virtual {v3, v1, v4, v0, v2}, Landroid/content/ContentResolver;->call(Landroid/net/Uri;Ljava/lang/String;Ljava/lang/String;Landroid/os/Bundle;)Landroid/os/Bundle;
    move-result-object v1
    const/4 v0, 0x0
    if-eqz v1, :ret_false
    const-string v2, "canShowFocus"
    invoke-virtual {v1, v2, v0}, Landroid/os/Bundle;->getBoolean(Ljava/lang/String;Z)Z
    move-result v0
    return v0
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_err
    :catch_err
    move-exception v1
    const/4 v0, 0x0
    :ret_false
    return v0
.end method

# Routing decision for HyperOS:
# - On HyperOS 3 (SDK >= 36), Xiaomi added AuthManager (com.xiaomi.xmsf) + SignatureChecker on miui.focus.param
#   even when user turns ON canShowFocus in Settings! Therefore:
#   * If Shizuku is granted -> use Focus V3 Split-Lyric (ID 1003) with 100ms XMSF firewall pulse!
#   * If hyperForceFocusMode is true (for LSPosed UnlockFocusWhitelist users) -> use Focus V3 (ID 1003)!
#   * Otherwise on SDK >= 36 -> return FALSE so LiveIslandHelper posts Pure Android 16 Live Updates ("实时通知", ID 1002)
#     with ZERO miui.focus.param keys (bypasses Xiaomi Focus whitelist completely, 0 Root / 0 Shizuku)!
# - On HyperOS 2 (SDK < 36, before AuthManager and before Android 16 Live Updates), use Focus V2/V3 if canShowFocus is true.
.method public static shouldUseHyperFocusV3(Landroid/content/Context;)Z
    .locals 3
    invoke-static {}, Lcom/liquidglass/music/VendorIslandHelper;->isHyperOs()Z
    move-result v0
    if-eqz v0, :no
    const/4 v1, 0x1
    sget-boolean v0, Lcom/liquidglass/music/VendorIslandHelper;->hyperForceFocusMode:Z
    if-nez v0, :yes
    invoke-static {}, Lcom/liquidglass/music/ShizukuHelper;->checkSelfPermission()Z
    move-result v0
    if-nez v0, :yes
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v2, 0x24
    if-ge v0, v2, :no
    invoke-static {p0}, Lcom/liquidglass/music/VendorIslandHelper;->hasHyperFocusPermission(Landroid/content/Context;)Z
    move-result v0
    return v0
    :yes
    return v1
    :no
    const/4 v0, 0x0
    return v0
.end method

.method public static canPublishHyperFocusLyric(Landroid/content/Context;)Z
    .locals 1
    invoke-static {p0}, Lcom/liquidglass/music/VendorIslandHelper;->shouldUseHyperFocusV3(Landroid/content/Context;)Z
    move-result v0
    return v0
.end method

# API 31+ Notification.Builder.setForegroundServiceBehavior(FOREGROUND_SERVICE_IMMEDIATE = 1)
.method public static applyForegroundImmediate(Landroid/app/Notification$Builder;)V
    .locals 6
    if-eqz p0, :done
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1f
    if-lt v0, v1, :done
    :try_start
    invoke-virtual {p0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;
    move-result-object v0
    const/4 v1, 0x1
    new-array v2, v1, [Ljava/lang/Class;
    const/4 v3, 0x0
    sget-object v4, Ljava/lang/Integer;->TYPE:Ljava/lang/Class;
    aput-object v4, v2, v3
    const-string v4, "setForegroundServiceBehavior"
    invoke-virtual {v0, v4, v2}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;
    move-result-object v0
    new-array v2, v1, [Ljava/lang/Object;
    invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;
    move-result-object v1
    aput-object v1, v2, v3
    invoke-virtual {v0, p0, v2}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;
    return-void
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_err
    :catch_err
    move-exception v0
    :done
    return-void
.end method

# Guaranteed non-null 256x256 cover Bitmap for HyperOS 3 / ColorOS MediaMetadata & MediaStyle LargeIcon
.method public static getOrCreateFallbackCoverBitmap(Landroid/content/Context;)Landroid/graphics/Bitmap;
    .locals 7
    sget-object v0, Lcom/liquidglass/music/VendorIslandHelper;->cachedFallbackCoverBmp:Landroid/graphics/Bitmap;
    if-eqz v0, :create_it
    invoke-virtual {v0}, Landroid/graphics/Bitmap;->isRecycled()Z
    move-result v1
    if-nez v1, :create_it
    return-object v0

    :create_it
    const/16 v1, 0x100
    if-eqz p0, :draw_synth
    :try_res
    invoke-virtual {p0}, Landroid/content/Context;->getApplicationInfo()Landroid/content/pm/ApplicationInfo;
    move-result-object v2
    iget v2, v2, Landroid/content/pm/ApplicationInfo;->icon:I
    if-lez v2, :draw_synth
    invoke-virtual {p0}, Landroid/content/Context;->getResources()Landroid/content/res/Resources;
    move-result-object v3
    invoke-static {v3, v2}, Landroid/graphics/BitmapFactory;->decodeResource(Landroid/content/res/Resources;I)Landroid/graphics/Bitmap;
    move-result-object v2
    if-eqz v2, :draw_synth
    const/4 v3, 0x1
    invoke-static {v2, v1, v1, v3}, Landroid/graphics/Bitmap;->createScaledBitmap(Landroid/graphics/Bitmap;IIZ)Landroid/graphics/Bitmap;
    move-result-object v0
    sput-object v0, Lcom/liquidglass/music/VendorIslandHelper;->cachedFallbackCoverBmp:Landroid/graphics/Bitmap;
    return-object v0
    :try_res_end
    .catch Ljava/lang/Throwable; {:try_res .. :try_res_end} :draw_synth

    :draw_synth
    sget-object v2, Landroid/graphics/Bitmap$Config;->ARGB_8888:Landroid/graphics/Bitmap$Config;
    invoke-static {v1, v1, v2}, Landroid/graphics/Bitmap;->createBitmap(IILandroid/graphics/Bitmap$Config;)Landroid/graphics/Bitmap;
    move-result-object v0
    new-instance v2, Landroid/graphics/Canvas;
    invoke-direct {v2, v0}, Landroid/graphics/Canvas;-><init>(Landroid/graphics/Bitmap;)V
    const v3, -0xe3e3e2
    invoke-virtual {v2, v3}, Landroid/graphics/Canvas;->drawColor(I)V
    new-instance v3, Landroid/graphics/Paint;
    const/4 v4, 0x1
    invoke-direct {v3, v4}, Landroid/graphics/Paint;-><init>(I)V
    const v4, -0x5dcc5
    invoke-virtual {v3, v4}, Landroid/graphics/Paint;->setColor(I)V
    const/high16 v4, 0x43000000
    const/high16 v5, 0x42b00000
    invoke-virtual {v2, v4, v4, v5, v3}, Landroid/graphics/Canvas;->drawCircle(FFFLandroid/graphics/Paint;)V
    const v5, -0xe3e3e2
    invoke-virtual {v3, v5}, Landroid/graphics/Paint;->setColor(I)V
    const/high16 v6, 0x41c00000
    invoke-virtual {v2, v4, v4, v6, v3}, Landroid/graphics/Canvas;->drawCircle(FFFLandroid/graphics/Paint;)V
    sput-object v0, Lcom/liquidglass/music/VendorIslandHelper;->cachedFallbackCoverBmp:Landroid/graphics/Bitmap;
    return-object v0
.end method

# Renders anti-aliased rounded-square Bitmap (size x size, corner radius px) using BitmapShader
.method public static createRoundedCoverBitmap(Landroid/graphics/Bitmap;IF)Landroid/graphics/Bitmap;
    .locals 6
    const/4 v0, 0x1
    invoke-static {p0, p1, p1, v0}, Landroid/graphics/Bitmap;->createScaledBitmap(Landroid/graphics/Bitmap;IIZ)Landroid/graphics/Bitmap;
    move-result-object v1
    :try_start
    sget-object v2, Landroid/graphics/Bitmap$Config;->ARGB_8888:Landroid/graphics/Bitmap$Config;
    invoke-static {p1, p1, v2}, Landroid/graphics/Bitmap;->createBitmap(IILandroid/graphics/Bitmap$Config;)Landroid/graphics/Bitmap;
    move-result-object v2
    new-instance v3, Landroid/graphics/Canvas;
    invoke-direct {v3, v2}, Landroid/graphics/Canvas;-><init>(Landroid/graphics/Bitmap;)V
    new-instance v4, Landroid/graphics/Paint;
    invoke-direct {v4, v0}, Landroid/graphics/Paint;-><init>(I)V
    new-instance v0, Landroid/graphics/BitmapShader;
    sget-object v5, Landroid/graphics/Shader$TileMode;->CLAMP:Landroid/graphics/Shader$TileMode;
    invoke-direct {v0, v1, v5, v5}, Landroid/graphics/BitmapShader;-><init>(Landroid/graphics/Bitmap;Landroid/graphics/Shader$TileMode;Landroid/graphics/Shader$TileMode;)V
    invoke-virtual {v4, v0}, Landroid/graphics/Paint;->setShader(Landroid/graphics/Shader;)Landroid/graphics/Shader;
    new-instance v0, Landroid/graphics/RectF;
    const/4 v5, 0x0
    int-to-float p1, p1
    invoke-direct {v0, v5, v5, p1, p1}, Landroid/graphics/RectF;-><init>(FFFF)V
    invoke-virtual {v3, v0, p2, p2, v4}, Landroid/graphics/Canvas;->drawRoundRect(Landroid/graphics/RectF;FFLandroid/graphics/Paint;)V
    return-object v2
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :ret_scaled
    :ret_scaled
    return-object v1
.end method

.method public static buildHyperMediaShareJson(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    .locals 5
    if-nez p0, :t_ok
    const-string p0, "LGMP"
    :t_ok
    if-nez p1, :a_ok
    const-string p1, "LGMP"
    :a_ok
    new-instance v0, Ljava/lang/StringBuilder;
    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
    const-string v1, "https://y.music.163.com/m/song?id="
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    if-eqz p2, :fb_url
    invoke-virtual {p2}, Ljava/lang/String;->length()I
    move-result v1
    if-lez v1, :fb_url
    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v1
    goto :url_ok
    :fb_url
    const-string v1, "https://music.163.com"
    :url_ok
    new-instance v2, Lorg/json/JSONObject;
    invoke-direct {v2}, Lorg/json/JSONObject;-><init>()V
    const-string v3, "title"
    invoke-virtual {v2, v3, p0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    const-string v3, "content"
    invoke-virtual {v2, v3, p1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    const-string v3, "shareContent"
    invoke-virtual {v2, v3, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    new-instance v3, Lorg/json/JSONObject;
    invoke-direct {v3}, Lorg/json/JSONObject;-><init>()V
    const-string v4, "shareData"
    invoke-virtual {v3, v4, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    new-instance v2, Lorg/json/JSONObject;
    invoke-direct {v2}, Lorg/json/JSONObject;-><init>()V
    const-string v4, "param_island"
    invoke-virtual {v2, v4, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    new-instance v3, Lorg/json/JSONObject;
    invoke-direct {v3}, Lorg/json/JSONObject;-><init>()V
    const-string v4, "param_v2"
    invoke-virtual {v3, v4, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    invoke-virtual {v3}, Lorg/json/JSONObject;->toString()Ljava/lang/String;
    move-result-object v2
    return-object v2
.end method

# Only attach miui.focus.param.media on ID 1001 when Shizuku/forced Focus bypass is active;
# otherwise keep ID 1001 100% pure MediaStyle so SignatureChecker never blocks custom-signed com.apple.android.music!
.method public static attachHyperMediaShareToBuilder(Landroid/app/Notification$Builder;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    .locals 3
    if-eqz p0, :done
    invoke-static {}, Lcom/liquidglass/music/ShizukuHelper;->checkSelfPermission()Z
    move-result v0
    if-eqz v0, :chk_forced
    goto :do_attach
    :chk_forced
    sget-boolean v0, Lcom/liquidglass/music/VendorIslandHelper;->hyperForceFocusMode:Z
    if-eqz v0, :done
    :do_attach
    :try_start
    invoke-static {p1, p2, p3}, Lcom/liquidglass/music/VendorIslandHelper;->buildHyperMediaShareJson(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    move-result-object v0
    new-instance v1, Landroid/os/Bundle;
    invoke-direct {v1}, Landroid/os/Bundle;-><init>()V
    const-string v2, "miui.focus.param.media"
    invoke-virtual {v1, v2, v0}, Landroid/os/Bundle;->putString(Ljava/lang/String;Ljava/lang/String;)V
    invoke-virtual {p0, v1}, Landroid/app/Notification$Builder;->addExtras(Landroid/os/Bundle;)Landroid/app/Notification$Builder;
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_err
    :catch_err
    :done
    return-void
.end method

.method public static attachHyperMediaShareToNotification(Landroid/app/Notification;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    .locals 3
    if-eqz p0, :done
    invoke-static {}, Lcom/liquidglass/music/ShizukuHelper;->checkSelfPermission()Z
    move-result v0
    if-eqz v0, :chk_forced
    goto :do_attach
    :chk_forced
    sget-boolean v0, Lcom/liquidglass/music/VendorIslandHelper;->hyperForceFocusMode:Z
    if-eqz v0, :done
    :do_attach
    iget-object v0, p0, Landroid/app/Notification;->extras:Landroid/os/Bundle;
    if-eqz v0, :done
    :try_start
    invoke-static {p1, p2, p3}, Lcom/liquidglass/music/VendorIslandHelper;->buildHyperMediaShareJson(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    move-result-object v1
    const-string v2, "miui.focus.param.media"
    invoke-virtual {v0, v2, v1}, Landroid/os/Bundle;->putString(Ljava/lang/String;Ljava/lang/String;)V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_err
    :catch_err
    :done
    return-void
.end method

.method public static getOrBuildScaledCoverIcon(Landroid/content/Context;Landroid/graphics/Bitmap;)Landroid/graphics/drawable/Icon;
    .locals 4
    :try_start
    if-eqz p1, :use_fb
    invoke-virtual {p1}, Landroid/graphics/Bitmap;->isRecycled()Z
    move-result v0
    if-eqz v0, :bmp_ready
    :use_fb
    invoke-static {p0}, Lcom/liquidglass/music/VendorIslandHelper;->getOrCreateFallbackCoverBitmap(Landroid/content/Context;)Landroid/graphics/Bitmap;
    move-result-object p1
    :bmp_ready
    invoke-virtual {p1}, Landroid/graphics/Bitmap;->getGenerationId()I
    move-result v0
    sget v1, Lcom/liquidglass/music/VendorIslandHelper;->cachedCoverGenId:I
    if-ne v0, v1, :scale_new
    sget-object v1, Lcom/liquidglass/music/VendorIslandHelper;->cachedScaledCoverIcon:Landroid/graphics/drawable/Icon;
    if-eqz v1, :scale_new
    return-object v1

    :scale_new
    const/16 v1, 0x78
    const/high16 v2, 0x41d00000
    invoke-static {p1, v1, v2}, Lcom/liquidglass/music/VendorIslandHelper;->createRoundedCoverBitmap(Landroid/graphics/Bitmap;IF)Landroid/graphics/Bitmap;
    move-result-object v1
    invoke-static {v1}, Landroid/graphics/drawable/Icon;->createWithBitmap(Landroid/graphics/Bitmap;)Landroid/graphics/drawable/Icon;
    move-result-object v1
    const/16 v2, 0x60
    const/high16 v3, 0x41b00000
    invoke-static {p1, v2, v3}, Lcom/liquidglass/music/VendorIslandHelper;->createRoundedCoverBitmap(Landroid/graphics/Bitmap;IF)Landroid/graphics/Bitmap;
    move-result-object v2
    invoke-static {v2}, Landroid/graphics/drawable/Icon;->createWithBitmap(Landroid/graphics/Bitmap;)Landroid/graphics/drawable/Icon;
    move-result-object v2
    sput v0, Lcom/liquidglass/music/VendorIslandHelper;->cachedCoverGenId:I
    sput-object v1, Lcom/liquidglass/music/VendorIslandHelper;->cachedScaledCoverIcon:Landroid/graphics/drawable/Icon;
    sput-object v2, Lcom/liquidglass/music/VendorIslandHelper;->cachedSmallIslandIcon:Landroid/graphics/drawable/Icon;
    return-object v1
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_err
    :catch_err
    move-exception v0
    sget v0, Lcom/liquidglass/music/NotifViewsHelper;->resSmallNote:I
    invoke-static {p0, v0}, Landroid/graphics/drawable/Icon;->createWithResource(Landroid/content/Context;I)Landroid/graphics/drawable/Icon;
    move-result-object v0
    return-object v0
.end method

.method public static buildMinimalFallbackNotification(Landroid/content/Context;Ljava/lang/String;)Landroid/app/Notification;
    .locals 3
    if-nez p0, :has_ctx
    const/4 v0, 0x0
    return-object v0
    :has_ctx
    invoke-static {p0}, Lcom/liquidglass/music/NotifViewsHelper;->initResIds(Landroid/content/Context;)V
    invoke-static {p0}, Lcom/liquidglass/music/LiveIslandHelper;->ensureChannel(Landroid/content/Context;)V
    invoke-static {p0}, Lcom/liquidglass/music/MediaSessionHelper;->ensureSession(Landroid/content/Context;)V
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1a
    if-lt v0, v1, :old_fb_b
    if-nez p1, :ch_ok
    const-string p1, "liuli_media_silent_v3"
    :ch_ok
    new-instance v0, Landroid/app/Notification$Builder;
    invoke-direct {v0, p0, p1}, Landroid/app/Notification$Builder;-><init>(Landroid/content/Context;Ljava/lang/String;)V
    goto :fb_b_ready
    :old_fb_b
    new-instance v0, Landroid/app/Notification$Builder;
    invoke-direct {v0, p0}, Landroid/app/Notification$Builder;-><init>(Landroid/content/Context;)V
    :fb_b_ready
    sget v1, Lcom/liquidglass/music/NotifViewsHelper;->resSmallNote:I
    invoke-virtual {v0, v1}, Landroid/app/Notification$Builder;->setSmallIcon(I)Landroid/app/Notification$Builder;
    const-string v1, "LGMP"
    invoke-virtual {v0, v1}, Landroid/app/Notification$Builder;->setContentTitle(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;
    const-string v1, ""
    invoke-virtual {v0, v1}, Landroid/app/Notification$Builder;->setContentText(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;
    const/4 v2, 0x1
    invoke-virtual {v0, v2}, Landroid/app/Notification$Builder;->setOnlyAlertOnce(Z)Landroid/app/Notification$Builder;
    invoke-virtual {v0}, Landroid/app/Notification$Builder;->build()Landroid/app/Notification;
    move-result-object v0
    return-object v0
.end method

.method public static safePrefixChars(Ljava/lang/String;I)Ljava/lang/String;
    .locals 3
    if-eqz p0, :ret_empty
    if-lez p1, :ret_empty
    invoke-virtual {p0}, Ljava/lang/String;->length()I
    move-result v0
    if-le v0, p1, :ret_orig
    move v1, p1
    add-int/lit8 v2, v1, -0x1
    invoke-virtual {p0, v2}, Ljava/lang/String;->charAt(I)C
    move-result v2
    invoke-static {v2}, Ljava/lang/Character;->isHighSurrogate(C)Z
    move-result v2
    if-eqz v2, :do_sub
    add-int/lit8 v1, v1, -0x1
    if-lez v1, :ret_empty
    :do_sub
    const/4 v0, 0x0
    invoke-virtual {p0, v0, v1}, Ljava/lang/String;->substring(II)Ljava/lang/String;
    move-result-object v0
    return-object v0
    :ret_orig
    return-object p0
    :ret_empty
    const-string v0, ""
    return-object v0
.end method

.method public static getOrBuildHyperLiveSmallIcon(Landroid/content/Context;Landroid/graphics/Bitmap;)Landroid/graphics/drawable/Icon;
    .locals 1
    invoke-static {p0, p1}, Lcom/liquidglass/music/VendorIslandHelper;->getOrBuildScaledCoverIcon(Landroid/content/Context;Landroid/graphics/Bitmap;)Landroid/graphics/drawable/Icon;
    move-result-object v0
    sget-object p0, Lcom/liquidglass/music/VendorIslandHelper;->cachedSmallIslandIcon:Landroid/graphics/drawable/Icon;
    if-eqz p0, :ret_big
    return-object p0
    :ret_big
    return-object v0
.end method

# ColorOS 16 Fluid Cloud status-bar circular progress ring icon (96x96 alpha-tinted arc)
.method public static buildColorOsProgressRingIcon(I)Landroid/graphics/drawable/Icon;
    .locals 9
    if-gez p0, :chk_100
    const/4 p0, 0x0
    :chk_100
    const/16 v0, 0x64
    if-le p0, v0, :pct_clamped
    move p0, v0
    :pct_clamped
    sget v0, Lcom/liquidglass/music/VendorIslandHelper;->cachedRingPct:I
    if-ne p0, v0, :draw_ring
    sget-object v0, Lcom/liquidglass/music/VendorIslandHelper;->cachedRingIcon:Landroid/graphics/drawable/Icon;
    if-eqz v0, :draw_ring
    return-object v0

    :draw_ring
    :try_start
    const/16 v0, 0x60
    sget-object v1, Landroid/graphics/Bitmap$Config;->ARGB_8888:Landroid/graphics/Bitmap$Config;
    invoke-static {v0, v0, v1}, Landroid/graphics/Bitmap;->createBitmap(IILandroid/graphics/Bitmap$Config;)Landroid/graphics/Bitmap;
    move-result-object v7
    new-instance v0, Landroid/graphics/Canvas;
    invoke-direct {v0, v7}, Landroid/graphics/Canvas;-><init>(Landroid/graphics/Bitmap;)V
    new-instance v5, Landroid/graphics/Paint;
    const/4 v1, 0x1
    invoke-direct {v5, v1}, Landroid/graphics/Paint;-><init>(I)V
    sget-object v1, Landroid/graphics/Paint$Style;->STROKE:Landroid/graphics/Paint$Style;
    invoke-virtual {v5, v1}, Landroid/graphics/Paint;->setStyle(Landroid/graphics/Paint$Style;)V
    const/high16 v1, 0x41300000
    invoke-virtual {v5, v1}, Landroid/graphics/Paint;->setStrokeWidth(F)V
    sget-object v1, Landroid/graphics/Paint$Cap;->ROUND:Landroid/graphics/Paint$Cap;
    invoke-virtual {v5, v1}, Landroid/graphics/Paint;->setStrokeCap(Landroid/graphics/Paint$Cap;)V

    new-instance v1, Landroid/graphics/RectF;
    const/high16 v2, 0x41400000
    const/high16 v3, 0x42a80000
    invoke-direct {v1, v2, v2, v3, v3}, Landroid/graphics/RectF;-><init>(FFFF)V

    const v2, 0x6effffff
    invoke-virtual {v5, v2}, Landroid/graphics/Paint;->setColor(I)V
    const/4 v2, 0x0
    const/high16 v3, 0x43b40000
    const/4 v4, 0x0
    invoke-virtual/range {v0 .. v5}, Landroid/graphics/Canvas;->drawArc(Landroid/graphics/RectF;FFZLandroid/graphics/Paint;)V

    if-lez p0, :finish_icon
    int-to-float v3, p0
    const v6, 0x40666666
    mul-float/2addr v3, v6
    const/4 v6, -0x1
    invoke-virtual {v5, v6}, Landroid/graphics/Paint;->setColor(I)V
    const/high16 v2, -0x3d4c0000
    const/4 v4, 0x0
    invoke-virtual/range {v0 .. v5}, Landroid/graphics/Canvas;->drawArc(Landroid/graphics/RectF;FFZLandroid/graphics/Paint;)V

    :finish_icon
    invoke-static {v7}, Landroid/graphics/drawable/Icon;->createWithBitmap(Landroid/graphics/Bitmap;)Landroid/graphics/drawable/Icon;
    move-result-object v8
    sput p0, Lcom/liquidglass/music/VendorIslandHelper;->cachedRingPct:I
    sput-object v8, Lcom/liquidglass/music/VendorIslandHelper;->cachedRingIcon:Landroid/graphics/drawable/Icon;
    return-object v8
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_err
    :catch_err
    move-exception v0
    const/4 v0, 0x0
    return-object v0
.end method

# Halcyon-style CJK visual-weight prefix slicer (CJK/Emoji surrogate pair = 2 units, ASCII = 1 unit)
.method private static takeByVisualWeight(Ljava/lang/String;I)Ljava/lang/String;
    .locals 7
    if-eqz p0, :empty
    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;
    move-result-object p0
    invoke-virtual {p0}, Ljava/lang/String;->length()I
    move-result v0
    if-lez v0, :empty
    const/4 v1, 0x0
    const/4 v2, 0x0
    :loop
    if-ge v2, v0, :slice
    invoke-virtual {p0, v2}, Ljava/lang/String;->charAt(I)C
    move-result v3
    invoke-static {v3}, Ljava/lang/Character;->isHighSurrogate(C)Z
    move-result v4
    if-eqz v4, :bmp_char
    add-int/lit8 v6, v2, 0x1
    if-ge v6, v0, :bmp_char
    const/4 v5, 0x2
    const/4 v6, 0x2
    goto :chk_w
    :bmp_char
    const/4 v6, 0x1
    const/16 v4, 0x20
    if-gt v3, v4, :non_ws
    const/4 v5, 0x0
    goto :chk_w
    :non_ws
    const/16 v4, 0x2e80
    if-lt v3, v4, :ascii_w
    const/4 v5, 0x2
    goto :chk_w
    :ascii_w
    const/4 v5, 0x1
    :chk_w
    add-int v4, v1, v5
    if-gt v4, p1, :slice
    move v1, v4
    add-int/2addr v2, v6
    goto :loop
    :slice
    const/4 v3, 0x0
    invoke-virtual {p0, v3, v2}, Ljava/lang/String;->substring(II)Ljava/lang/String;
    move-result-object v3
    invoke-virtual {v3}, Ljava/lang/String;->trim()Ljava/lang/String;
    move-result-object v3
    return-object v3
    :empty
    const-string v3, ""
    return-object v3
.end method

# Splits lyric for HyperOS 3 BigIslandArea [left (<=6 CJK chars with cover), right (<=7 CJK chars)]
.method public static splitHyperLyricPair(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)[Ljava/lang/String;
    .locals 6
    const/4 v0, 0x2
    new-array v0, v0, [Ljava/lang/String;
    if-nez p0, :p0_ok
    const-string p0, ""
    :p0_ok
    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;
    move-result-object p0
    invoke-virtual {p0}, Ljava/lang/String;->length()I
    move-result v1
    if-lez v1, :use_meta

    const/16 v2, 0xc
    invoke-static {p0, v2}, Lcom/liquidglass/music/VendorIslandHelper;->takeByVisualWeight(Ljava/lang/String;I)Ljava/lang/String;
    move-result-object v2
    invoke-virtual {v2}, Ljava/lang/String;->length()I
    move-result v3
    if-ge v3, v1, :short_line
    invoke-virtual {p0, v3}, Ljava/lang/String;->substring(I)Ljava/lang/String;
    move-result-object v3
    invoke-virtual {v3}, Ljava/lang/String;->trim()Ljava/lang/String;
    move-result-object v3
    const/16 v4, 0xe
    invoke-static {v3, v4}, Lcom/liquidglass/music/VendorIslandHelper;->takeByVisualWeight(Ljava/lang/String;I)Ljava/lang/String;
    move-result-object v3
    invoke-virtual {v3}, Ljava/lang/String;->length()I
    move-result v4
    if-lez v4, :short_line
    goto :fill_arr

    :short_line
    if-eqz p1, :use_song_right
    invoke-virtual {p1}, Ljava/lang/String;->trim()Ljava/lang/String;
    move-result-object v3
    invoke-virtual {v3}, Ljava/lang/String;->length()I
    move-result v4
    if-lez v4, :use_song_right
    const/16 v4, 0xe
    invoke-static {v3, v4}, Lcom/liquidglass/music/VendorIslandHelper;->takeByVisualWeight(Ljava/lang/String;I)Ljava/lang/String;
    move-result-object v3
    goto :fill_arr
    :use_song_right
    const/16 v4, 0xe
    invoke-static {p2, v4}, Lcom/liquidglass/music/VendorIslandHelper;->takeByVisualWeight(Ljava/lang/String;I)Ljava/lang/String;
    move-result-object v3
    goto :fill_arr

    :use_meta
    const/16 v2, 0xc
    invoke-static {p2, v2}, Lcom/liquidglass/music/VendorIslandHelper;->takeByVisualWeight(Ljava/lang/String;I)Ljava/lang/String;
    move-result-object v2
    const-string v3, "\u266a"

    :fill_arr
    invoke-virtual {v2}, Ljava/lang/String;->length()I
    move-result v4
    if-nez v4, :l_nonempty
    const-string v2, "\u266a"
    :l_nonempty
    invoke-virtual {v3}, Ljava/lang/String;->length()I
    move-result v4
    if-nez v4, :r_nonempty
    const-string v3, "\u266a"
    :r_nonempty
    const/4 v5, 0x0
    aput-object v2, v0, v5
    const/4 v5, 0x1
    aput-object v3, v0, v5
    return-object v0
.end method

.method public static ensureHyperFocusChannel(Landroid/content/Context;)V
    .locals 5
    sget-boolean v0, Lcom/liquidglass/music/VendorIslandHelper;->hyperChannelReady:Z
    if-nez v0, :done
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1a
    if-lt v0, v1, :mark_ok
    :try_start
    const-string v0, "notification"
    invoke-virtual {p0, v0}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v0
    check-cast v0, Landroid/app/NotificationManager;
    if-eqz v0, :done
    new-instance v1, Landroid/app/NotificationChannel;
    const-string v2, "lgmp_hyper_focus_v2"
    const-string v3, "\u5c0f\u7c73\u8d85\u7ea7\u5c9b\u6b4c\u8bcd"
    const/4 v4, 0x4
    invoke-direct {v1, v2, v3, v4}, Landroid/app/NotificationChannel;-><init>(Ljava/lang/String;Ljava/lang/CharSequence;I)V
    const/4 v2, 0x0
    invoke-virtual {v1, v2}, Landroid/app/NotificationChannel;->setShowBadge(Z)V
    invoke-virtual {v1, v2}, Landroid/app/NotificationChannel;->enableVibration(Z)V
    const/4 v2, 0x0
    invoke-virtual {v1, v2, v2}, Landroid/app/NotificationChannel;->setSound(Landroid/net/Uri;Landroid/media/AudioAttributes;)V
    const/4 v2, 0x1
    invoke-virtual {v1, v2}, Landroid/app/NotificationChannel;->setLockscreenVisibility(I)V
    invoke-virtual {v0, v1}, Landroid/app/NotificationManager;->createNotificationChannel(Landroid/app/NotificationChannel;)V

    new-instance v1, Landroid/app/NotificationChannel;
    const-string v2, "lgmp_hyper_live_v4"
    const-string v3, "\u8d85\u7ea7\u5c9b\u5b9e\u65f6\u901a\u77e5\u6b4c\u8bcd"
    const/4 v4, 0x4
    invoke-direct {v1, v2, v3, v4}, Landroid/app/NotificationChannel;-><init>(Ljava/lang/String;Ljava/lang/CharSequence;I)V
    const/4 v2, 0x0
    invoke-virtual {v1, v2}, Landroid/app/NotificationChannel;->setShowBadge(Z)V
    invoke-virtual {v1, v2}, Landroid/app/NotificationChannel;->enableVibration(Z)V
    const/4 v2, 0x0
    invoke-virtual {v1, v2, v2}, Landroid/app/NotificationChannel;->setSound(Landroid/net/Uri;Landroid/media/AudioAttributes;)V
    const/4 v2, 0x1
    invoke-virtual {v1, v2}, Landroid/app/NotificationChannel;->setLockscreenVisibility(I)V
    invoke-virtual {v0, v1}, Landroid/app/NotificationManager;->createNotificationChannel(Landroid/app/NotificationChannel;)V
    :mark_ok
    const/4 v0, 0x1
    sput-boolean v0, Lcom/liquidglass/music/VendorIslandHelper;->hyperChannelReady:Z
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :done
    :done
    return-void
.end method

# Sets full-length ShortCriticalText + android.shortCriticalText extra (NO 7-char truncation for HyperOS 3!)
.method public static applyFullShortCriticalText(Landroid/app/Notification$Builder;Ljava/lang/String;)V
    .locals 6
    if-eqz p0, :done
    if-eqz p1, :done
    invoke-virtual {p1}, Ljava/lang/String;->trim()Ljava/lang/String;
    move-result-object p1
    invoke-virtual {p1}, Ljava/lang/String;->length()I
    move-result v0
    if-lez v0, :done
    const/16 v1, 0x24
    invoke-static {p1, v1}, Lcom/liquidglass/music/VendorIslandHelper;->safePrefixChars(Ljava/lang/String;I)Ljava/lang/String;
    move-result-object p1
    :len_ok
    :try_extra
    new-instance v0, Landroid/os/Bundle;
    invoke-direct {v0}, Landroid/os/Bundle;-><init>()V
    const-string v1, "android.shortCriticalText"
    invoke-virtual {v0, v1, p1}, Landroid/os/Bundle;->putString(Ljava/lang/String;Ljava/lang/String;)V
    invoke-virtual {p0, v0}, Landroid/app/Notification$Builder;->addExtras(Landroid/os/Bundle;)Landroid/app/Notification$Builder;
    :try_extra_end
    .catch Ljava/lang/Throwable; {:try_extra .. :try_extra_end} :try_m
    :try_m
    :try_refl
    invoke-virtual {p0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;
    move-result-object v0
    const/4 v1, 0x1
    new-array v2, v1, [Ljava/lang/Class;
    const/4 v3, 0x0
    const-class v4, Ljava/lang/String;
    aput-object v4, v2, v3
    const-string v4, "setShortCriticalText"
    invoke-virtual {v0, v4, v2}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;
    move-result-object v0
    new-array v1, v1, [Ljava/lang/Object;
    aput-object p1, v1, v3
    invoke-virtual {v0, p0, v1}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;
    :try_refl_end
    .catch Ljava/lang/Throwable; {:try_refl .. :try_refl_end} :done
    :done
    return-void
.end method

# Applies Android 16 Notification.ProgressStyle with Apple Crimson Segment (#FFFA233B) + setStyledByProgress(false)
.method public static applyHyperLiveProgressStyle(Landroid/app/Notification$Builder;I)V
    .locals 10
    if-eqz p0, :done
    if-gez p1, :chk100
    const/4 p1, 0x0
    :chk100
    const/16 v0, 0x64
    if-le p1, v0, :clamped
    move p1, v0
    :clamped
    :try_ps
    const-string v0, "android.app.Notification$ProgressStyle"
    invoke-static {v0}, Ljava/lang/Class;->forName(Ljava/lang/String;)Ljava/lang/Class;
    move-result-object v0
    invoke-virtual {v0}, Ljava/lang/Class;->newInstance()Ljava/lang/Object;
    move-result-object v1

    # Build single continuous 100-unit Apple Crimson (#FFFA233B = -0x5dcc5) ProgressStyle$Segment with styledByProgress=true
    :try_seg
    const-string v2, "android.app.Notification$ProgressStyle$Segment"
    invoke-static {v2}, Ljava/lang/Class;->forName(Ljava/lang/String;)Ljava/lang/Class;
    move-result-object v2
    const/4 v3, 0x1
    new-array v4, v3, [Ljava/lang/Class;
    const/4 v5, 0x0
    sget-object v6, Ljava/lang/Integer;->TYPE:Ljava/lang/Class;
    aput-object v6, v4, v5
    invoke-virtual {v2, v4}, Ljava/lang/Class;->getConstructor([Ljava/lang/Class;)Ljava/lang/reflect/Constructor;
    move-result-object v4
    const-string v7, "setColor"
    new-array v8, v3, [Ljava/lang/Class;
    aput-object v6, v8, v5
    invoke-virtual {v2, v7, v8}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;
    move-result-object v2

    new-instance v6, Ljava/util/ArrayList;
    invoke-direct {v6, v3}, Ljava/util/ArrayList;-><init>(I)V
    new-array v7, v3, [Ljava/lang/Object;
    const/16 v8, 0x64
    invoke-static {v8}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;
    move-result-object v8
    aput-object v8, v7, v5
    invoke-virtual {v4, v7}, Ljava/lang/reflect/Constructor;->newInstance([Ljava/lang/Object;)Ljava/lang/Object;
    move-result-object v7
    new-array v8, v3, [Ljava/lang/Object;
    const v9, -0x5dcc5
    invoke-static {v9}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;
    move-result-object v9
    aput-object v9, v8, v5
    invoke-virtual {v2, v7, v8}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;
    invoke-virtual {v6, v7}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    new-array v2, v3, [Ljava/lang/Class;
    const-class v4, Ljava/util/List;
    aput-object v4, v2, v5
    const-string v4, "setProgressSegments"
    invoke-virtual {v0, v4, v2}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;
    move-result-object v2
    new-array v4, v3, [Ljava/lang/Object;
    aput-object v6, v4, v5
    invoke-virtual {v2, v1, v4}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;
    :try_seg_end
    .catch Ljava/lang/Throwable; {:try_seg .. :try_seg_end} :after_seg

    :after_seg
    const/4 v2, 0x1
    const/4 v3, 0x0
    new-array v4, v2, [Ljava/lang/Class;
    sget-object v5, Ljava/lang/Boolean;->TYPE:Ljava/lang/Class;
    aput-object v5, v4, v3
    const-string v5, "setStyledByProgress"
    invoke-virtual {v0, v5, v4}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;
    move-result-object v4
    new-array v5, v2, [Ljava/lang/Object;
    sget-object v6, Ljava/lang/Boolean;->TRUE:Ljava/lang/Boolean;
    aput-object v6, v5, v3
    invoke-virtual {v4, v1, v5}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;

    new-array v4, v2, [Ljava/lang/Class;
    sget-object v5, Ljava/lang/Integer;->TYPE:Ljava/lang/Class;
    aput-object v5, v4, v3
    const-string v5, "setProgress"
    invoke-virtual {v0, v5, v4}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;
    move-result-object v4
    new-array v2, v2, [Ljava/lang/Object;
    invoke-static {p1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;
    move-result-object v5
    aput-object v5, v2, v3
    invoke-virtual {v4, v1, v2}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;

    check-cast v1, Landroid/app/Notification$Style;
    invoke-virtual {p0, v1}, Landroid/app/Notification$Builder;->setStyle(Landroid/app/Notification$Style;)Landroid/app/Notification$Builder;
    return-void
    :try_ps_end
    .catch Ljava/lang/Throwable; {:try_ps .. :try_ps_end} :fallback_prog

    :fallback_prog
    const/16 v0, 0x64
    const/4 v1, 0x0
    invoke-virtual {p0, v0, p1, v1}, Landroid/app/Notification$Builder;->setProgress(IIZ)Landroid/app/Notification$Builder;
    :done
    return-void
.end method

# Builds Zero-Root / Zero-Shizuku / Zero-Whitelist HyperOS 3 Android 16 Live Updates ("实时通知") Notification (ID 1002)
# Exact 1-to-1 match with HyperLyrics-Enhanced NotificationBuilder.buildNormalNotification (ZERO miui.focus.param!)
# .locals 8 (v0..v7) + 7 params (p0=v8..p6=v14) => 15 registers total!
.method public static buildHyperLiveUpdateNotification(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Landroid/graphics/Bitmap;II)Landroid/app/Notification;
    .locals 8
    const/4 v0, 0x0
    if-eqz p0, :ret_null
    :try_start
    invoke-static {p0}, Lcom/liquidglass/music/VendorIslandHelper;->ensureHyperFocusChannel(Landroid/content/Context;)V
    sget v1, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v2, 0x1a
    if-lt v1, v2, :old_b
    new-instance v1, Landroid/app/Notification$Builder;
    const-string v2, "lgmp_hyper_live_v4"
    invoke-direct {v1, p0, v2}, Landroid/app/Notification$Builder;-><init>(Landroid/content/Context;Ljava/lang/String;)V
    const/4 v2, 0x0
    invoke-virtual {v1, v2}, Landroid/app/Notification$Builder;->setColorized(Z)Landroid/app/Notification$Builder;
    goto :b_ok
    :old_b
    new-instance v1, Landroid/app/Notification$Builder;
    invoke-direct {v1, p0}, Landroid/app/Notification$Builder;-><init>(Landroid/content/Context;)V
    :b_ok

    if-nez p1, :t_ok
    const-string p1, "LGMP"
    :t_ok
    if-nez p2, :a_ok
    const-string p2, "LGMP"
    :a_ok

    # songInfo v2 = "Title - Artist"
    new-instance v2, Ljava/lang/StringBuilder;
    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V
    invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    const-string v3, " - "
    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v2, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v2

    # activeHeadline v3 = non-empty lyric or song title
    move-object v3, p1
    if-eqz p3, :hl_ready
    invoke-virtual {p3}, Ljava/lang/String;->trim()Ljava/lang/String;
    move-result-object v4
    invoke-virtual {v4}, Ljava/lang/String;->length()I
    move-result v5
    if-lez v5, :hl_ready
    move-object v3, v4
    :hl_ready

    # bodyText v4 = next lyric line if present, else " " (clean HyperLyrics-Enhanced card layout)
    const-string v4, " "
    sget-object v5, Lcom/liquidglass/music/MediaSessionHelper;->lastNextLyric:Ljava/lang/String;
    if-eqz v5, :body_ready
    invoke-virtual {v5}, Ljava/lang/String;->trim()Ljava/lang/String;
    move-result-object v5
    invoke-virtual {v5}, Ljava/lang/String;->length()I
    move-result v6
    if-lez v6, :body_ready
    move-object v4, v5
    :body_ready

    # Rounded 96x96 album cover SmallIcon -> left slot of HyperOS 3 Super Island pill!
    invoke-static {p0, p4}, Lcom/liquidglass/music/VendorIslandHelper;->getOrBuildHyperLiveSmallIcon(Landroid/content/Context;Landroid/graphics/Bitmap;)Landroid/graphics/drawable/Icon;
    move-result-object v5
    invoke-virtual {v1, v5}, Landroid/app/Notification$Builder;->setSmallIcon(Landroid/graphics/drawable/Icon;)Landroid/app/Notification$Builder;

    if-nez p4, :has_large
    invoke-static {p0}, Lcom/liquidglass/music/VendorIslandHelper;->getOrCreateFallbackCoverBitmap(Landroid/content/Context;)Landroid/graphics/Bitmap;
    move-result-object p4
    :has_large
    invoke-virtual {v1, p4}, Landroid/app/Notification$Builder;->setLargeIcon(Landroid/graphics/Bitmap;)Landroid/app/Notification$Builder;

    const/4 v5, 0x1
    invoke-virtual {v1, v5}, Landroid/app/Notification$Builder;->setOngoing(Z)Landroid/app/Notification$Builder;
    invoke-virtual {v1, v5}, Landroid/app/Notification$Builder;->setOnlyAlertOnce(Z)Landroid/app/Notification$Builder;
    invoke-virtual {v1, v5}, Landroid/app/Notification$Builder;->setVisibility(I)Landroid/app/Notification$Builder;
    invoke-virtual {v1, v5}, Landroid/app/Notification$Builder;->setPriority(I)Landroid/app/Notification$Builder;
    const/4 v5, 0x0
    invoke-virtual {v1, v5}, Landroid/app/Notification$Builder;->setAutoCancel(Z)Landroid/app/Notification$Builder;
    invoke-virtual {v1, v5}, Landroid/app/Notification$Builder;->setShowWhen(Z)Landroid/app/Notification$Builder;
    invoke-virtual {v1, v5}, Landroid/app/Notification$Builder;->setGroupSummary(Z)Landroid/app/Notification$Builder;
    const-string v5, "status"
    invoke-virtual {v1, v5}, Landroid/app/Notification$Builder;->setCategory(Ljava/lang/String;)Landroid/app/Notification$Builder;

    invoke-virtual {v1, v3}, Landroid/app/Notification$Builder;->setContentTitle(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;
    invoke-virtual {v1, v2}, Landroid/app/Notification$Builder;->setSubText(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;
    invoke-virtual {v1, v4}, Landroid/app/Notification$Builder;->setContentText(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;

    # ContentIntent -> MainActivity
    new-instance v4, Landroid/content/Intent;
    const-class v5, Lcom/liquidglass/music/MainActivity;
    invoke-direct {v4, p0, v5}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V
    const/high16 v5, 0x24000000
    invoke-virtual {v4, v5}, Landroid/content/Intent;->setFlags(I)Landroid/content/Intent;
    const/16 v5, 0xe11
    const/high16 v6, 0xc000000
    invoke-static {p0, v5, v4, v6}, Landroid/app/PendingIntent;->getActivity(Landroid/content/Context;ILandroid/content/Intent;I)Landroid/app/PendingIntent;
    move-result-object v4
    invoke-virtual {v1, v4}, Landroid/app/Notification$Builder;->setContentIntent(Landroid/app/PendingIntent;)Landroid/app/Notification$Builder;

    # Playback controls on expanded HyperOS Live Updates card (Prev / Pause / Next, unique PendingIntent reqCodes)
    const-string v4, "com.liquidglass.music.ACTION_PREV"
    const/16 v5, 0x71
    invoke-static {p0, v4, v5}, Lcom/liquidglass/music/MediaSessionHelper;->makeActionPendingIntent(Landroid/content/Context;Ljava/lang/String;I)Landroid/app/PendingIntent;
    move-result-object v4
    sget v5, Lcom/liquidglass/music/NotifViewsHelper;->resPrev:I
    const-string v6, "\u4e0a\u4e00\u9996"
    invoke-virtual {v1, v5, v6, v4}, Landroid/app/Notification$Builder;->addAction(ILjava/lang/CharSequence;Landroid/app/PendingIntent;)Landroid/app/Notification$Builder;

    const-string v4, "com.liquidglass.music.ACTION_TOGGLE"
    const/16 v5, 0x72
    invoke-static {p0, v4, v5}, Lcom/liquidglass/music/MediaSessionHelper;->makeActionPendingIntent(Landroid/content/Context;Ljava/lang/String;I)Landroid/app/PendingIntent;
    move-result-object v4
    sget v5, Lcom/liquidglass/music/NotifViewsHelper;->resPause:I
    const-string v6, "\u6682\u505c"
    invoke-virtual {v1, v5, v6, v4}, Landroid/app/Notification$Builder;->addAction(ILjava/lang/CharSequence;Landroid/app/PendingIntent;)Landroid/app/Notification$Builder;

    const-string v4, "com.liquidglass.music.ACTION_NEXT"
    const/16 v5, 0x73
    invoke-static {p0, v4, v5}, Lcom/liquidglass/music/MediaSessionHelper;->makeActionPendingIntent(Landroid/content/Context;Ljava/lang/String;I)Landroid/app/PendingIntent;
    move-result-object v4
    sget v5, Lcom/liquidglass/music/NotifViewsHelper;->resNext:I
    const-string v6, "\u4e0b\u4e00\u9996"
    invoke-virtual {v1, v5, v6, v4}, Landroid/app/Notification$Builder;->addAction(ILjava/lang/CharSequence;Landroid/app/PendingIntent;)Landroid/app/Notification$Builder;

    # Full-length ShortCriticalText (no 7-char slice!)
    invoke-static {v1, v3}, Lcom/liquidglass/music/VendorIslandHelper;->applyFullShortCriticalText(Landroid/app/Notification$Builder;Ljava/lang/String;)V

    # Progress percentage pct = clamp(posMs * 100 / durMs, 0, 100)
    const/4 v4, 0x0
    if-lez p6, :pct_ready
    int-to-long v4, p5
    const-wide/16 v6, 0x64
    mul-long/2addr v4, v6
    int-to-long v6, p6
    div-long/2addr v4, v6
    long-to-int v4, v4
    if-gez v4, :chk100
    const/4 v4, 0x0
    :chk100
    const/16 v5, 0x64
    if-le v4, v5, :pct_ready
    move v4, v5
    :pct_ready
    if-lez p6, :after_ps
    invoke-static {v1, v4}, Lcom/liquidglass/music/VendorIslandHelper;->applyHyperLiveProgressStyle(Landroid/app/Notification$Builder;I)V
    :after_ps

    # Request Android 16 Promoted Ongoing (both pre-build extra, reflection API 36.1+, and post-build notif.extras!)
    new-instance v4, Landroid/os/Bundle;
    invoke-direct {v4}, Landroid/os/Bundle;-><init>()V
    const-string v5, "android.requestPromotedOngoing"
    const/4 v6, 0x1
    invoke-virtual {v4, v5, v6}, Landroid/os/Bundle;->putBoolean(Ljava/lang/String;Z)V
    invoke-virtual {v1, v4}, Landroid/app/Notification$Builder;->addExtras(Landroid/os/Bundle;)Landroid/app/Notification$Builder;

    :try_refl_p
    invoke-virtual {v1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;
    move-result-object v4
    new-array v5, v6, [Ljava/lang/Class;
    const/4 v7, 0x0
    sget-object v2, Ljava/lang/Boolean;->TYPE:Ljava/lang/Class;
    aput-object v2, v5, v7
    const-string v2, "setRequestPromotedOngoing"
    invoke-virtual {v4, v2, v5}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;
    move-result-object v2
    new-array v4, v6, [Ljava/lang/Object;
    sget-object v5, Ljava/lang/Boolean;->TRUE:Ljava/lang/Boolean;
    aput-object v5, v4, v7
    invoke-virtual {v2, v1, v4}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;
    :try_refl_p_end
    .catch Ljava/lang/Throwable; {:try_refl_p .. :try_refl_p_end} :build_now

    :build_now
    invoke-virtual {v1}, Landroid/app/Notification$Builder;->build()Landroid/app/Notification;
    move-result-object v1
    iget-object v2, v1, Landroid/app/Notification;->extras:Landroid/os/Bundle;
    if-eqz v2, :ret_notif
    const-string v4, "android.requestPromotedOngoing"
    const/4 v5, 0x1
    invoke-virtual {v2, v4, v5}, Landroid/os/Bundle;->putBoolean(Ljava/lang/String;Z)V
    const-string v4, "android.shortCriticalText"
    invoke-virtual {v2, v4, v3}, Landroid/os/Bundle;->putString(Ljava/lang/String;Ljava/lang/String;)V
    :ret_notif
    return-object v1
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_err
    :catch_err
    move-exception v1
    :ret_null
    return-object v0
.end method

# Applies pure Xiaomi Focus V3 / V2 Super Island extras (NO ProgressStyle!) onto builder
# Exact match with HyperLyrics-Enhanced FocusNotificationBuilder (mFocusNotification=true, baseInfo type=2, picInfo type=2 miui.focus.pic_album, multiProgressInfo, reopen="reopen")
# .locals 11 (v0..v10) + 4 params (p0=v11..p3=v14) => 15 registers total!
.method public static applyHyperOsSuperIsland(Landroid/content/Context;Landroid/app/Notification$Builder;II)V
    .locals 11
    if-eqz p0, :done
    if-eqz p1, :done
    :try_start
    sget-object v8, Lcom/liquidglass/music/MediaSessionHelper;->lastTitle:Ljava/lang/String;
    if-nez v8, :t_ok
    const-string v8, "LGMP"
    :t_ok
    sget-object v9, Lcom/liquidglass/music/MediaSessionHelper;->lastArtist:Ljava/lang/String;
    if-nez v9, :a_ok
    const-string v9, "LGMP"
    :a_ok

    # Progress percentage v0 = clamp(posMs * 100 / durMs, 0, 100)
    const/4 v0, 0x0
    if-lez p3, :pct_ready
    int-to-long v1, p2
    const-wide/16 v3, 0x64
    mul-long/2addr v1, v3
    int-to-long v3, p3
    div-long/2addr v1, v3
    long-to-int v0, v1
    if-gez v0, :chk_p100
    const/4 v0, 0x0
    :chk_p100
    const/16 v1, 0x64
    if-le v0, v1, :pct_ready
    move v0, v1
    :pct_ready

    # songMeta v1 = "Title - Artist"
    new-instance v1, Ljava/lang/StringBuilder;
    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V
    invoke-virtual {v1, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    const-string v2, " - "
    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v1, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v1

    # Full current lyric v2
    move-object v2, v1
    sget-object v3, Lcom/liquidglass/music/MediaSessionHelper;->lastLyric:Ljava/lang/String;
    if-eqz v3, :full_ready
    invoke-virtual {v3}, Ljava/lang/String;->trim()Ljava/lang/String;
    move-result-object v3
    invoke-virtual {v3}, Ljava/lang/String;->length()I
    move-result v4
    if-lez v4, :full_ready
    move-object v2, v3
    :full_ready

    # Split pair [left, right] -> v3=left, v4=right
    sget-object v3, Lcom/liquidglass/music/MediaSessionHelper;->lastLyric:Ljava/lang/String;
    sget-object v4, Lcom/liquidglass/music/MediaSessionHelper;->lastNextLyric:Ljava/lang/String;
    invoke-static {v3, v4, v8}, Lcom/liquidglass/music/VendorIslandHelper;->splitHyperLyricPair(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)[Ljava/lang/String;
    move-result-object v5
    const/4 v3, 0x0
    aget-object v3, v5, v3
    const/4 v4, 0x1
    aget-object v4, v5, v4

    # 1. miui.focus.pics Bundle -> v6 (uses standard miui.focus.pic_album + miui.focus.pic_cover + miui.focus.pic_ticker)
    sget-object v5, Lcom/liquidglass/music/MediaSessionHelper;->lastCoverBitmap:Landroid/graphics/Bitmap;
    invoke-static {p0, v5}, Lcom/liquidglass/music/VendorIslandHelper;->getOrBuildScaledCoverIcon(Landroid/content/Context;Landroid/graphics/Bitmap;)Landroid/graphics/drawable/Icon;
    move-result-object v5
    new-instance v6, Landroid/os/Bundle;
    invoke-direct {v6}, Landroid/os/Bundle;-><init>()V
    if-eqz v5, :pics_ready
    const-string v7, "miui.focus.pic_album"
    invoke-virtual {v6, v7, v5}, Landroid/os/Bundle;->putParcelable(Ljava/lang/String;Landroid/os/Parcelable;)V
    const-string v7, "miui.focus.pic_cover"
    invoke-virtual {v6, v7, v5}, Landroid/os/Bundle;->putParcelable(Ljava/lang/String;Landroid/os/Parcelable;)V
    sget-object v7, Lcom/liquidglass/music/VendorIslandHelper;->cachedSmallIslandIcon:Landroid/graphics/drawable/Icon;
    if-nez v7, :has_small_ic
    move-object v7, v5
    :has_small_ic
    const-string v10, "miui.focus.pic_ticker"
    invoke-virtual {v6, v10, v7}, Landroid/os/Bundle;->putParcelable(Ljava/lang/String;Landroid/os/Parcelable;)V
    :pics_ready

    # 2. miui.focus.actions Bundle -> v7
    new-instance v7, Landroid/os/Bundle;
    invoke-direct {v7}, Landroid/os/Bundle;-><init>()V
    const-string v8, "com.liquidglass.music.ACTION_TOGGLE"
    const/16 v9, 0x69
    invoke-static {p0, v8, v9}, Lcom/liquidglass/music/MediaSessionHelper;->makeActionPendingIntent(Landroid/content/Context;Ljava/lang/String;I)Landroid/app/PendingIntent;
    move-result-object v8
    new-instance v9, Landroid/app/Notification$Action$Builder;
    sget v5, Lcom/liquidglass/music/NotifViewsHelper;->resPause:I
    const-string v10, "\u6682\u505c"
    invoke-direct {v9, v5, v10, v8}, Landroid/app/Notification$Action$Builder;-><init>(ILjava/lang/CharSequence;Landroid/app/PendingIntent;)V
    invoke-virtual {v9}, Landroid/app/Notification$Action$Builder;->build()Landroid/app/Notification$Action;
    move-result-object v8
    const-string v9, "miui.focus.action_toggle"
    invoke-virtual {v7, v9, v8}, Landroid/os/Bundle;->putParcelable(Ljava/lang/String;Landroid/os/Parcelable;)V

    # 3. ParamV2 JSON -> v8 (aligned with HyperLyrics-Enhanced FocusNotificationBuilder)
    new-instance v8, Lorg/json/JSONObject;
    invoke-direct {v8}, Lorg/json/JSONObject;-><init>()V
    const-string v9, "business"
    const-string v10, "lyric_display"
    invoke-virtual {v8, v9, v10}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    const-string v9, "islandFirstFloat"
    const/4 v10, 0x0
    invoke-virtual {v8, v9, v10}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;
    const-string v9, "enableFloat"
    invoke-virtual {v8, v9, v10}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;
    const-string v9, "updatable"
    const/4 v10, 0x1
    invoke-virtual {v8, v9, v10}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;
    const-string v9, "reopen"
    const-string v10, "reopen"
    invoke-virtual {v8, v9, v10}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    const-string v9, "isShowNotification"
    const/4 v10, 0x1
    invoke-virtual {v8, v9, v10}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;
    const-string v9, "ticker"
    invoke-virtual {v8, v9, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    const-string v9, "tickerPic"
    const-string v10, "miui.focus.pic_ticker"
    invoke-virtual {v8, v9, v10}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    const/16 v9, 0x18
    invoke-static {v2, v9}, Lcom/liquidglass/music/VendorIslandHelper;->takeByVisualWeight(Ljava/lang/String;I)Ljava/lang/String;
    move-result-object v9
    const-string v10, "aodTitle"
    invoke-virtual {v8, v10, v9}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    const-string v9, "aodPic"
    const-string v10, "miui.focus.pic_album"
    invoke-virtual {v8, v9, v10}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    # baseInfo (type=2, title=fullLyric, content=songMeta) + picInfo (type=2, pic=miui.focus.pic_album, picDark=miui.focus.pic_album)
    new-instance v9, Lorg/json/JSONObject;
    invoke-direct {v9}, Lorg/json/JSONObject;-><init>()V
    const-string v10, "type"
    const/4 v5, 0x2
    invoke-virtual {v9, v10, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;
    const-string v10, "title"
    invoke-virtual {v9, v10, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    const-string v10, "content"
    invoke-virtual {v9, v10, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    const-string v10, "baseInfo"
    invoke-virtual {v8, v10, v9}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    new-instance v9, Lorg/json/JSONObject;
    invoke-direct {v9}, Lorg/json/JSONObject;-><init>()V
    const-string v10, "type"
    const/4 v5, 0x2
    invoke-virtual {v9, v10, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;
    const-string v10, "pic"
    const-string v5, "miui.focus.pic_album"
    invoke-virtual {v9, v10, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    const-string v10, "picDark"
    invoke-virtual {v9, v10, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    const-string v10, "picInfo"
    invoke-virtual {v8, v10, v9}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    # OS2 uses progressInfo; OS3 uses multiProgressInfo
    invoke-static {p0}, Lcom/liquidglass/music/VendorIslandHelper;->getHyperFocusProtocol(Landroid/content/Context;)I
    move-result v9
    const/4 v10, 0x2
    if-ne v9, v10, :os3_multi_prog
    new-instance v9, Lorg/json/JSONObject;
    invoke-direct {v9}, Lorg/json/JSONObject;-><init>()V
    const-string v10, "progress"
    invoke-virtual {v9, v10, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;
    const-string v10, "colorProgress"
    const-string v5, "#FFFA233B"
    invoke-virtual {v9, v10, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    const-string v10, "colorProgressEnd"
    const-string v5, "#FFFF375F"
    invoke-virtual {v9, v10, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    const-string v10, "progressInfo"
    invoke-virtual {v8, v10, v9}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    goto :after_focus_prog

    :os3_multi_prog
    new-instance v9, Lorg/json/JSONObject;
    invoke-direct {v9}, Lorg/json/JSONObject;-><init>()V
    const-string v10, "title"
    invoke-virtual {v9, v10, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    const-string v10, "progress"
    invoke-virtual {v9, v10, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;
    const-string v10, "color"
    const-string v5, "#FFFA233B"
    invoke-virtual {v9, v10, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    const-string v10, "multiProgressInfo"
    invoke-virtual {v8, v10, v9}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    :after_focus_prog

    # bigIslandArea (left rounded album cover + left split lyric + right split/upcoming lyric)
    new-instance v9, Lorg/json/JSONObject;
    invoke-direct {v9}, Lorg/json/JSONObject;-><init>()V
    const-string v10, "type"
    const/4 v5, 0x1
    invoke-virtual {v9, v10, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;
    const-string v10, "pic"
    const-string v5, "miui.focus.pic_album"
    invoke-virtual {v9, v10, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    new-instance v5, Lorg/json/JSONObject;
    invoke-direct {v5}, Lorg/json/JSONObject;-><init>()V
    const-string v10, "title"
    invoke-virtual {v5, v10, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    const-string v10, "showHighlightColor"
    const/4 v3, 0x0
    invoke-virtual {v5, v10, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    new-instance v3, Lorg/json/JSONObject;
    invoke-direct {v3}, Lorg/json/JSONObject;-><init>()V
    const-string v10, "type"
    const/4 v1, 0x1
    invoke-virtual {v3, v10, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;
    const-string v10, "picInfo"
    invoke-virtual {v3, v10, v9}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    const-string v10, "textInfo"
    invoke-virtual {v3, v10, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    new-instance v5, Lorg/json/JSONObject;
    invoke-direct {v5}, Lorg/json/JSONObject;-><init>()V
    const-string v10, "title"
    invoke-virtual {v5, v10, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    const-string v10, "showHighlightColor"
    const/4 v1, 0x0
    invoke-virtual {v5, v10, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    # Also apply right text as ShortCriticalText!
    invoke-static {p1, v4}, Lcom/liquidglass/music/VendorIslandHelper;->applyFullShortCriticalText(Landroid/app/Notification$Builder;Ljava/lang/String;)V

    new-instance v4, Lorg/json/JSONObject;
    invoke-direct {v4}, Lorg/json/JSONObject;-><init>()V
    const-string v10, "imageTextInfoLeft"
    invoke-virtual {v4, v10, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    const-string v10, "textInfo"
    invoke-virtual {v4, v10, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    # smallIslandArea (miui.focus.pic_album + #FFFA233B CCW circular progress)
    new-instance v3, Lorg/json/JSONObject;
    invoke-direct {v3}, Lorg/json/JSONObject;-><init>()V
    const-string v10, "type"
    const/4 v1, 0x1
    invoke-virtual {v3, v10, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;
    const-string v10, "pic"
    const-string v1, "miui.focus.pic_album"
    invoke-virtual {v3, v10, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    new-instance v5, Lorg/json/JSONObject;
    invoke-direct {v5}, Lorg/json/JSONObject;-><init>()V
    const-string v10, "progress"
    invoke-virtual {v5, v10, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;
    const-string v10, "colorReach"
    const-string v1, "#FFFA233B"
    invoke-virtual {v5, v10, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    const-string v10, "isCCW"
    const/4 v1, 0x1
    invoke-virtual {v5, v10, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    new-instance v1, Lorg/json/JSONObject;
    invoke-direct {v1}, Lorg/json/JSONObject;-><init>()V
    const-string v10, "picInfo"
    invoke-virtual {v1, v10, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    const-string v10, "progressInfo"
    invoke-virtual {v1, v10, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    new-instance v3, Lorg/json/JSONObject;
    invoke-direct {v3}, Lorg/json/JSONObject;-><init>()V
    const-string v10, "combinePicInfo"
    invoke-virtual {v3, v10, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    # param_island
    new-instance v5, Lorg/json/JSONObject;
    invoke-direct {v5}, Lorg/json/JSONObject;-><init>()V
    const-string v10, "islandProperty"
    const/4 v1, 0x1
    invoke-virtual {v5, v10, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;
    const-string v10, "highlightColor"
    const-string v1, "#FFFA233B"
    invoke-virtual {v5, v10, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    const-string v10, "bigIslandArea"
    invoke-virtual {v5, v10, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    const-string v10, "smallIslandArea"
    invoke-virtual {v5, v10, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v10, "param_island"
    invoke-virtual {v8, v10, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    new-instance v3, Lorg/json/JSONObject;
    invoke-direct {v3}, Lorg/json/JSONObject;-><init>()V
    const-string v10, "param_v2"
    invoke-virtual {v3, v10, v8}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    new-instance v4, Landroid/os/Bundle;
    invoke-direct {v4}, Landroid/os/Bundle;-><init>()V
    const-string v5, "mFocusNotification"
    const/4 v1, 0x1
    invoke-virtual {v4, v5, v1}, Landroid/os/Bundle;->putBoolean(Ljava/lang/String;Z)V
    const-string v5, "miui.focus.param"
    invoke-virtual {v3}, Lorg/json/JSONObject;->toString()Ljava/lang/String;
    move-result-object v3
    invoke-virtual {v4, v5, v3}, Landroid/os/Bundle;->putString(Ljava/lang/String;Ljava/lang/String;)V
    const-string v5, "miui.focus.ticker"
    invoke-virtual {v4, v5, v2}, Landroid/os/Bundle;->putString(Ljava/lang/String;Ljava/lang/String;)V
    const-string v5, "miui.focus.pics"
    invoke-virtual {v4, v5, v6}, Landroid/os/Bundle;->putBundle(Ljava/lang/String;Landroid/os/Bundle;)V
    const-string v5, "miui.focus.actions"
    invoke-virtual {v4, v5, v7}, Landroid/os/Bundle;->putBundle(Ljava/lang/String;Landroid/os/Bundle;)V

    invoke-virtual {p1, v2}, Landroid/app/Notification$Builder;->setTicker(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;
    invoke-virtual {p1, v4}, Landroid/app/Notification$Builder;->addExtras(Landroid/os/Bundle;)Landroid/app/Notification$Builder;
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_err
    :catch_err
    :done
    return-void
.end method

# Builds standalone Focus V3 Notification (NO ProgressStyle!) for HyperIslandLyricService (ID 1003)
.method public static buildHyperFocusNotification(Landroid/content/Context;II)Landroid/app/Notification;
    .locals 7
    const/4 v0, 0x0
    if-eqz p0, :ret_null
    :try_start
    invoke-static {p0}, Lcom/liquidglass/music/VendorIslandHelper;->ensureHyperFocusChannel(Landroid/content/Context;)V
    sget v1, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v2, 0x1a
    if-lt v1, v2, :old_b
    new-instance v1, Landroid/app/Notification$Builder;
    const-string v2, "lgmp_hyper_focus_v2"
    invoke-direct {v1, p0, v2}, Landroid/app/Notification$Builder;-><init>(Landroid/content/Context;Ljava/lang/String;)V
    const/4 v2, 0x0
    invoke-virtual {v1, v2}, Landroid/app/Notification$Builder;->setColorized(Z)Landroid/app/Notification$Builder;
    goto :b_ok
    :old_b
    new-instance v1, Landroid/app/Notification$Builder;
    invoke-direct {v1, p0}, Landroid/app/Notification$Builder;-><init>(Landroid/content/Context;)V
    :b_ok

    sget-object v2, Lcom/liquidglass/music/MediaSessionHelper;->lastTitle:Ljava/lang/String;
    if-nez v2, :t_ok
    const-string v2, "LGMP"
    :t_ok
    sget-object v3, Lcom/liquidglass/music/MediaSessionHelper;->lastArtist:Ljava/lang/String;
    if-nez v3, :a_ok
    const-string v3, "LGMP"
    :a_ok
    new-instance v4, Ljava/lang/StringBuilder;
    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V
    invoke-virtual {v4, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    const-string v5, " - "
    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v4, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v4

    move-object v5, v4
    sget-object v6, Lcom/liquidglass/music/MediaSessionHelper;->lastLyric:Ljava/lang/String;
    if-eqz v6, :hl_ok
    invoke-virtual {v6}, Ljava/lang/String;->trim()Ljava/lang/String;
    move-result-object v6
    invoke-virtual {v6}, Ljava/lang/String;->length()I
    move-result v3
    if-lez v3, :hl_ok
    move-object v5, v6
    :hl_ok

    sget v3, Lcom/liquidglass/music/NotifViewsHelper;->resSmallNote:I
    invoke-virtual {v1, v3}, Landroid/app/Notification$Builder;->setSmallIcon(I)Landroid/app/Notification$Builder;
    sget-object v3, Lcom/liquidglass/music/MediaSessionHelper;->lastCoverBitmap:Landroid/graphics/Bitmap;
    if-nez v3, :has_cov
    invoke-static {p0}, Lcom/liquidglass/music/VendorIslandHelper;->getOrCreateFallbackCoverBitmap(Landroid/content/Context;)Landroid/graphics/Bitmap;
    move-result-object v3
    :has_cov
    invoke-virtual {v1, v3}, Landroid/app/Notification$Builder;->setLargeIcon(Landroid/graphics/Bitmap;)Landroid/app/Notification$Builder;
    invoke-virtual {v1, v5}, Landroid/app/Notification$Builder;->setContentTitle(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;
    invoke-virtual {v1, v4}, Landroid/app/Notification$Builder;->setSubText(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;
    const-string v3, " "
    invoke-virtual {v1, v3}, Landroid/app/Notification$Builder;->setContentText(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;

    const/4 v3, 0x1
    invoke-virtual {v1, v3}, Landroid/app/Notification$Builder;->setOngoing(Z)Landroid/app/Notification$Builder;
    invoke-virtual {v1, v3}, Landroid/app/Notification$Builder;->setOnlyAlertOnce(Z)Landroid/app/Notification$Builder;
    invoke-virtual {v1, v3}, Landroid/app/Notification$Builder;->setVisibility(I)Landroid/app/Notification$Builder;
    invoke-virtual {v1, v3}, Landroid/app/Notification$Builder;->setPriority(I)Landroid/app/Notification$Builder;
    const/4 v3, 0x0
    invoke-virtual {v1, v3}, Landroid/app/Notification$Builder;->setAutoCancel(Z)Landroid/app/Notification$Builder;
    invoke-virtual {v1, v3}, Landroid/app/Notification$Builder;->setShowWhen(Z)Landroid/app/Notification$Builder;
    const-string v3, "status"
    invoke-virtual {v1, v3}, Landroid/app/Notification$Builder;->setCategory(Ljava/lang/String;)Landroid/app/Notification$Builder;

    new-instance v3, Landroid/content/Intent;
    const-class v4, Lcom/liquidglass/music/MainActivity;
    invoke-direct {v3, p0, v4}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V
    const/high16 v4, 0x24000000
    invoke-virtual {v3, v4}, Landroid/content/Intent;->setFlags(I)Landroid/content/Intent;
    const/16 v4, 0xe10
    const/high16 v5, 0xc000000
    invoke-static {p0, v4, v3, v5}, Landroid/app/PendingIntent;->getActivity(Landroid/content/Context;ILandroid/content/Intent;I)Landroid/app/PendingIntent;
    move-result-object v3
    invoke-virtual {v1, v3}, Landroid/app/Notification$Builder;->setContentIntent(Landroid/app/PendingIntent;)Landroid/app/Notification$Builder;

    invoke-static {v1}, Lcom/liquidglass/music/VendorIslandHelper;->applyForegroundImmediate(Landroid/app/Notification$Builder;)V
    invoke-static {p0, v1, p1, p2}, Lcom/liquidglass/music/VendorIslandHelper;->applyHyperOsSuperIsland(Landroid/content/Context;Landroid/app/Notification$Builder;II)V
    invoke-virtual {v1}, Landroid/app/Notification$Builder;->build()Landroid/app/Notification;
    move-result-object v0
    if-eqz v0, :ret_null
    iget-object v2, v0, Landroid/app/Notification;->extras:Landroid/os/Bundle;
    if-eqz v2, :ret_ok
    const-string v3, "mFocusNotification"
    const/4 v4, 0x1
    invoke-virtual {v2, v3, v4}, Landroid/os/Bundle;->putBoolean(Ljava/lang/String;Z)V
    :ret_ok
    return-object v0
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_err
    :catch_err
    move-exception v1
    :ret_null
    return-object v0
.end method

# Returns real-time JSON diagnostic snapshot for on-device inspection
.method public static getIslandDiagJson(Landroid/content/Context;)Ljava/lang/String;
    .locals 4
    :try_start
    new-instance v0, Lorg/json/JSONObject;
    invoke-direct {v0}, Lorg/json/JSONObject;-><init>()V
    const-string v1, "rom"
    invoke-static {}, Lcom/liquidglass/music/VendorIslandHelper;->getRomFamilyCode()Ljava/lang/String;
    move-result-object v2
    invoke-virtual {v0, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    const-string v1, "sdk"
    sget v2, Landroid/os/Build$VERSION;->SDK_INT:I
    invoke-virtual {v0, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;
    const-string v1, "miOs"
    const-string v2, "ro.mi.os.version.name"
    invoke-static {v2}, Lcom/liquidglass/music/VendorIslandHelper;->getSystemProp(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v2
    invoke-virtual {v0, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    const-string v1, "islandProp"
    const-string v2, "persist.sys.feature.island"
    invoke-static {v2}, Lcom/liquidglass/music/VendorIslandHelper;->getSystemProp(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v2
    invoke-virtual {v0, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    const-string v1, "focusProto"
    invoke-static {p0}, Lcom/liquidglass/music/VendorIslandHelper;->getHyperFocusProtocol(Landroid/content/Context;)I
    move-result v2
    invoke-virtual {v0, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;
    const-string v1, "notifsEnabled"
    invoke-static {p0}, Lcom/liquidglass/music/VendorIslandHelper;->areNotificationsEnabledSafe(Landroid/content/Context;)Z
    move-result v2
    invoke-virtual {v0, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;
    const-string v1, "canPostPromoted"
    invoke-static {p0}, Lcom/liquidglass/music/VendorIslandHelper;->canPostPromotedOngoing(Landroid/content/Context;)Z
    move-result v2
    invoke-virtual {v0, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;
    const-string v1, "canShowFocus"
    invoke-static {p0}, Lcom/liquidglass/music/VendorIslandHelper;->hasHyperFocusPermission(Landroid/content/Context;)Z
    move-result v2
    invoke-virtual {v0, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;
    const-string v1, "useFocusV3"
    invoke-static {p0}, Lcom/liquidglass/music/VendorIslandHelper;->shouldUseHyperFocusV3(Landroid/content/Context;)Z
    move-result v2
    invoke-virtual {v0, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;
    const-string v1, "shizukuRunning"
    invoke-static {}, Lcom/liquidglass/music/ShizukuHelper;->isRunning()Z
    move-result v2
    invoke-virtual {v0, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;
    const-string v1, "shizukuGranted"
    invoke-static {}, Lcom/liquidglass/music/ShizukuHelper;->checkSelfPermission()Z
    move-result v2
    invoke-virtual {v0, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;
    const-string v1, "lastPromotable"
    sget-boolean v2, Lcom/liquidglass/music/LiveIslandHelper;->lastPromotable:Z
    invoke-virtual {v0, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;
    const-string v1, "active1001"
    const/16 v2, 0x3e9
    invoke-static {p0, v2}, Lcom/liquidglass/music/VendorIslandHelper;->isNotificationActive(Landroid/content/Context;I)Z
    move-result v2
    invoke-virtual {v0, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;
    const-string v1, "active1002"
    const/16 v2, 0x3ea
    invoke-static {p0, v2}, Lcom/liquidglass/music/VendorIslandHelper;->isNotificationActive(Landroid/content/Context;I)Z
    move-result v2
    invoke-virtual {v0, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;
    const-string v1, "active1003"
    const/16 v2, 0x3eb
    invoke-static {p0, v2}, Lcom/liquidglass/music/VendorIslandHelper;->isNotificationActive(Landroid/content/Context;I)Z
    move-result v2
    invoke-virtual {v0, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;
    invoke-virtual {v0}, Lorg/json/JSONObject;->toString()Ljava/lang/String;
    move-result-object v0
    return-object v0
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :ret_err
    :ret_err
    const-string v0, "{}"
    return-object v0
.end method
