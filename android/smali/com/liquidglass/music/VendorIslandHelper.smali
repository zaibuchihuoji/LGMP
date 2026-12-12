.class public Lcom/liquidglass/music/VendorIslandHelper;
.super Ljava/lang/Object;

# ROM family constants:
# 0 = AOSP / Generic Android 16 Live Updates
# 1 = vivo / iQOO OriginOS (CooperateController vivomusicmix)
# 2 = Xiaomi / Redmi / POCO HyperOS (Media Super Island + Dedicated FGS Focus V3 Super Island)
# 3 = OPPO / OnePlus / realme ColorOS (Music Fluid Cloud + lyricInfo + Live Updates Fluid Cloud)

.field public static forcedRomFamily:I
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
# MUST default to FALSE (0x0) when provider returns null or canShowFocus=false!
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

.method public static canPublishHyperFocusLyric(Landroid/content/Context;)Z
    .locals 2
    invoke-static {}, Lcom/liquidglass/music/VendorIslandHelper;->isHyperOs()Z
    move-result v0
    if-eqz v0, :no
    invoke-static {p0}, Lcom/liquidglass/music/VendorIslandHelper;->hasHyperFocusPermission(Landroid/content/Context;)Z
    move-result v0
    const/4 v1, 0x1
    if-nez v0, :yes
    invoke-static {}, Lcom/liquidglass/music/ShizukuHelper;->checkSelfPermission()Z
    move-result v0
    if-eqz v0, :no
    :yes
    return v1
    :no
    const/4 v0, 0x0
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
    const v4, -0x5dc45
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

.method public static attachHyperMediaShareToBuilder(Landroid/app/Notification$Builder;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    .locals 3
    if-eqz p0, :done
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
    const/4 v2, 0x1
    invoke-static {p1, v1, v1, v2}, Landroid/graphics/Bitmap;->createScaledBitmap(Landroid/graphics/Bitmap;IIZ)Landroid/graphics/Bitmap;
    move-result-object v1
    invoke-static {v1}, Landroid/graphics/drawable/Icon;->createWithBitmap(Landroid/graphics/Bitmap;)Landroid/graphics/drawable/Icon;
    move-result-object v1
    const/16 v3, 0x58
    invoke-static {p1, v3, v3, v2}, Landroid/graphics/Bitmap;->createScaledBitmap(Landroid/graphics/Bitmap;IIZ)Landroid/graphics/Bitmap;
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
    const v0, 0x7f020008
    invoke-static {p0, v0}, Landroid/graphics/drawable/Icon;->createWithResource(Landroid/content/Context;I)Landroid/graphics/drawable/Icon;
    move-result-object v0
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
    return v8
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_err
    :catch_err
    move-exception v0
    const/4 v0, 0x0
    return-object v0
.end method

# Halcyon-style CJK visual-weight prefix slicer (CJK char = 2 units, ASCII = 1 unit)
.method private static takeByVisualWeight(Ljava/lang/String;I)Ljava/lang/String;
    .locals 6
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
    add-int/lit8 v2, v2, 0x1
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
    # Single line exceeds left slot -> split remaining tail onto right side of camera cutout!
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
    # Line fits on left -> show upcoming line (or song title) on right!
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
    :mark_ok
    const/4 v0, 0x1
    sput-boolean v0, Lcom/liquidglass/music/VendorIslandHelper;->hyperChannelReady:Z
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :done
    :done
    return-void
.end method

# Applies pure Xiaomi Focus V3 / V2 Super Island extras (NO ProgressStyle!) onto builder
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

    # 1. miui.focus.pics Bundle -> v6
    sget-object v5, Lcom/liquidglass/music/MediaSessionHelper;->lastCoverBitmap:Landroid/graphics/Bitmap;
    invoke-static {p0, v5}, Lcom/liquidglass/music/VendorIslandHelper;->getOrBuildScaledCoverIcon(Landroid/content/Context;Landroid/graphics/Bitmap;)Landroid/graphics/drawable/Icon;
    move-result-object v5
    new-instance v6, Landroid/os/Bundle;
    invoke-direct {v6}, Landroid/os/Bundle;-><init>()V
    if-eqz v5, :pics_ready
    const-string v7, "miui.focus.pic_cover"
    invoke-virtual {v6, v7, v5}, Landroid/os/Bundle;->putParcelable(Ljava/lang/String;Landroid/os/Parcelable;)V
    const-string v7, "miui.focus.pic_ticker"
    invoke-virtual {v6, v7, v5}, Landroid/os/Bundle;->putParcelable(Ljava/lang/String;Landroid/os/Parcelable;)V
    sget-object v7, Lcom/liquidglass/music/VendorIslandHelper;->cachedSmallIslandIcon:Landroid/graphics/drawable/Icon;
    if-nez v7, :has_small_ic
    move-object v7, v5
    :has_small_ic
    const-string v10, "miui.land.pic_island"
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
    const v5, 0x7f020005
    const-string v10, "\u6682\u505c"
    invoke-direct {v9, v5, v10, v8}, Landroid/app/Notification$Action$Builder;-><init>(ILjava/lang/CharSequence;Landroid/app/PendingIntent;)V
    invoke-virtual {v9}, Landroid/app/Notification$Action$Builder;->build()Landroid/app/Notification$Action;
    move-result-object v8
    const-string v9, "miui.focus.action_toggle"
    invoke-virtual {v7, v9, v8}, Landroid/os/Bundle;->putParcelable(Ljava/lang/String;Landroid/os/Parcelable;)V

    # 3. ParamV2 JSON -> v8
    new-instance v8, Lorg/json/JSONObject;
    invoke-direct {v8}, Lorg/json/JSONObject;-><init>()V
    invoke-static {p0}, Lcom/liquidglass/music/VendorIslandHelper;->getHyperFocusProtocol(Landroid/content/Context;)I
    move-result v9
    const-string v10, "protocol"
    invoke-virtual {v8, v10, v9}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;
    const-string v9, "business"
    const-string v10, "lyric_display"
    invoke-virtual {v8, v9, v10}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    const-string v9, "updatable"
    const/4 v10, 0x1
    invoke-virtual {v8, v9, v10}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;
    const-string v9, "enableFloat"
    const/4 v10, 0x0
    invoke-virtual {v8, v9, v10}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;
    const-string v9, "islandFirstFloat"
    invoke-virtual {v8, v9, v10}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;
    const-string v9, "isShowNotification"
    const/4 v10, 0x1
    invoke-virtual {v8, v9, v10}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;
    const-string v9, "ticker"
    invoke-virtual {v8, v9, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    const-string v9, "tickerPic"
    const-string v10, "miui.focus.pic_ticker"
    invoke-virtual {v8, v9, v10}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    const/16 v9, 0x14
    invoke-static {v2, v9}, Lcom/liquidglass/music/VendorIslandHelper;->takeByVisualWeight(Ljava/lang/String;I)Ljava/lang/String;
    move-result-object v9
    const-string v10, "aodTitle"
    invoke-virtual {v8, v10, v9}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    # chatInfo (FIXED: SerialName is "picProfile" + "appIconPkg"!)
    new-instance v9, Lorg/json/JSONObject;
    invoke-direct {v9}, Lorg/json/JSONObject;-><init>()V
    const-string v10, "type"
    const/4 v5, 0x1
    invoke-virtual {v9, v10, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;
    const-string v10, "title"
    invoke-virtual {v9, v10, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    const-string v10, "content"
    invoke-virtual {v9, v10, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    const-string v10, "picProfile"
    const-string v5, "miui.focus.pic_cover"
    invoke-virtual {v9, v10, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    invoke-virtual {p0}, Landroid/content/Context;->getPackageName()Ljava/lang/String;
    move-result-object v5
    const-string v10, "appIconPkg"
    invoke-virtual {v9, v10, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    const-string v10, "chatInfo"
    invoke-virtual {v8, v10, v9}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    # progressInfo (#FFFA233B -> #FFFF375F)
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

    # bigIslandArea (left cover + left split lyric + right split/upcoming lyric)
    new-instance v9, Lorg/json/JSONObject;
    invoke-direct {v9}, Lorg/json/JSONObject;-><init>()V
    const-string v10, "type"
    const/4 v5, 0x1
    invoke-virtual {v9, v10, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;
    const-string v10, "pic"
    const-string v5, "miui.focus.pic_cover"
    invoke-virtual {v9, v10, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    new-instance v5, Lorg/json/JSONObject;
    invoke-direct {v5}, Lorg/json/JSONObject;-><init>()V
    const-string v10, "title"
    invoke-virtual {v5, v10, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    const-string v10, "showHighlightColor"
    const/4 v3, 0x0
    invoke-virtual {v5, v10, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;
    const-string v10, "narrowFont"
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
    const-string v10, "narrowFont"
    invoke-virtual {v5, v10, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    new-instance v4, Lorg/json/JSONObject;
    invoke-direct {v4}, Lorg/json/JSONObject;-><init>()V
    const-string v10, "imageTextInfoLeft"
    invoke-virtual {v4, v10, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    const-string v10, "textInfo"
    invoke-virtual {v4, v10, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    # smallIslandArea (88x88 miui.land.pic_island + #FFFA233B circular progress)
    new-instance v3, Lorg/json/JSONObject;
    invoke-direct {v3}, Lorg/json/JSONObject;-><init>()V
    const-string v10, "type"
    const/4 v1, 0x1
    invoke-virtual {v3, v10, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;
    const-string v10, "pic"
    const-string v1, "miui.land.pic_island"
    invoke-virtual {v3, v10, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    new-instance v5, Lorg/json/JSONObject;
    invoke-direct {v5}, Lorg/json/JSONObject;-><init>()V
    const-string v10, "progress"
    invoke-virtual {v5, v10, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;
    const-string v10, "colorReach"
    const-string v1, "#FFFA233B"
    invoke-virtual {v5, v10, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    const-string v10, "colorUnReach"
    const-string v1, "#333333"
    invoke-virtual {v5, v10, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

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

# Builds standalone Focus V3 Notification (NO ProgressStyle!) for HyperIslandLyricService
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

    const v3, 0x7f020008
    invoke-virtual {v1, v3}, Landroid/app/Notification$Builder;->setSmallIcon(I)Landroid/app/Notification$Builder;
    sget-object v3, Lcom/liquidglass/music/MediaSessionHelper;->lastCoverBitmap:Landroid/graphics/Bitmap;
    if-nez v3, :has_cov
    invoke-static {p0}, Lcom/liquidglass/music/VendorIslandHelper;->getOrCreateFallbackCoverBitmap(Landroid/content/Context;)Landroid/graphics/Bitmap;
    move-result-object v3
    :has_cov
    invoke-virtual {v1, v3}, Landroid/app/Notification$Builder;->setLargeIcon(Landroid/graphics/Bitmap;)Landroid/app/Notification$Builder;
    invoke-virtual {v1, v5}, Landroid/app/Notification$Builder;->setContentTitle(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;
    invoke-virtual {v1, v4}, Landroid/app/Notification$Builder;->setContentText(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;
    invoke-virtual {p0}, Landroid/content/Context;->getPackageName()Ljava/lang/String;
    move-result-object v3
    invoke-virtual {v1, v3}, Landroid/app/Notification$Builder;->setSubText(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;

    const/4 v3, 0x1
    invoke-virtual {v1, v3}, Landroid/app/Notification$Builder;->setOngoing(Z)Landroid/app/Notification$Builder;
    invoke-virtual {v1, v3}, Landroid/app/Notification$Builder;->setOnlyAlertOnce(Z)Landroid/app/Notification$Builder;
    invoke-virtual {v1, v3}, Landroid/app/Notification$Builder;->setLocalOnly(Z)Landroid/app/Notification$Builder;
    invoke-virtual {v1, v3}, Landroid/app/Notification$Builder;->setVisibility(I)Landroid/app/Notification$Builder;
    const/4 v3, 0x0
    invoke-virtual {v1, v3}, Landroid/app/Notification$Builder;->setAutoCancel(Z)Landroid/app/Notification$Builder;
    invoke-virtual {v1, v3}, Landroid/app/Notification$Builder;->setShowWhen(Z)Landroid/app/Notification$Builder;
    const-string v3, "transport"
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
    return-object v0
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_err
    :catch_err
    move-exception v1
    :ret_null
    return-object v0
.end method
