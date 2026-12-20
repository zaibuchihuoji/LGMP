.class public Lcom/liquidglass/music/NotifViewsHelper;
.super Ljava/lang/Object;

.field public static isFav:Z
.field public static resInitialized:Z
.field public static resFavOff:I
.field public static resFavOn:I
.field public static resMode:I
.field public static resNext:I
.field public static resPause:I
.field public static resPlay:I
.field public static resPrev:I
.field public static resSmallNote:I

.method static constructor <clinit>()V
    .locals 1
    const v0, 0x01080024
    sput v0, Lcom/liquidglass/music/NotifViewsHelper;->resPlay:I
    const v0, 0x01080023
    sput v0, Lcom/liquidglass/music/NotifViewsHelper;->resPause:I
    const v0, 0x01080022
    sput v0, Lcom/liquidglass/music/NotifViewsHelper;->resNext:I
    const v0, 0x01080025
    sput v0, Lcom/liquidglass/music/NotifViewsHelper;->resPrev:I
    const v0, 0x01080093
    sput v0, Lcom/liquidglass/music/NotifViewsHelper;->resSmallNote:I
    sput v0, Lcom/liquidglass/music/NotifViewsHelper;->resFavOff:I
    sput v0, Lcom/liquidglass/music/NotifViewsHelper;->resFavOn:I
    sput v0, Lcom/liquidglass/music/NotifViewsHelper;->resMode:I
    return-void
.end method

.method public constructor <init>()V
    .locals 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    return-void
.end method

.method private static resolveDrawable(Landroid/content/res/Resources;Ljava/lang/String;Ljava/lang/String;I)I
    .locals 1
    const-string v0, "drawable"
    invoke-virtual {p0, p1, v0, p2}, Landroid/content/res/Resources;->getIdentifier(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)I
    move-result v0
    if-lez v0, :use_fb
    return v0
    :use_fb
    return p3
.end method

.method public static initResIds(Landroid/content/Context;)V
    .locals 4
    sget-boolean v0, Lcom/liquidglass/music/NotifViewsHelper;->resInitialized:Z
    if-nez v0, :done
    if-eqz p0, :done
    :try_start
    invoke-virtual {p0}, Landroid/content/Context;->getResources()Landroid/content/res/Resources;
    move-result-object v0
    invoke-virtual {p0}, Landroid/content/Context;->getPackageName()Ljava/lang/String;
    move-result-object v1
    if-eqz v0, :done
    if-eqz v1, :done

    const-string v2, "ic_notif_fav_off"
    const v3, 0x01080093
    invoke-static {v0, v2, v1, v3}, Lcom/liquidglass/music/NotifViewsHelper;->resolveDrawable(Landroid/content/res/Resources;Ljava/lang/String;Ljava/lang/String;I)I
    move-result v2
    sput v2, Lcom/liquidglass/music/NotifViewsHelper;->resFavOff:I

    const-string v2, "ic_notif_fav_on"
    invoke-static {v0, v2, v1, v3}, Lcom/liquidglass/music/NotifViewsHelper;->resolveDrawable(Landroid/content/res/Resources;Ljava/lang/String;Ljava/lang/String;I)I
    move-result v2
    sput v2, Lcom/liquidglass/music/NotifViewsHelper;->resFavOn:I

    const-string v2, "ic_notif_mode"
    invoke-static {v0, v2, v1, v3}, Lcom/liquidglass/music/NotifViewsHelper;->resolveDrawable(Landroid/content/res/Resources;Ljava/lang/String;Ljava/lang/String;I)I
    move-result v2
    sput v2, Lcom/liquidglass/music/NotifViewsHelper;->resMode:I

    const-string v2, "ic_notif_next"
    const v3, 0x01080022
    invoke-static {v0, v2, v1, v3}, Lcom/liquidglass/music/NotifViewsHelper;->resolveDrawable(Landroid/content/res/Resources;Ljava/lang/String;Ljava/lang/String;I)I
    move-result v2
    sput v2, Lcom/liquidglass/music/NotifViewsHelper;->resNext:I

    const-string v2, "ic_notif_pause"
    const v3, 0x01080023
    invoke-static {v0, v2, v1, v3}, Lcom/liquidglass/music/NotifViewsHelper;->resolveDrawable(Landroid/content/res/Resources;Ljava/lang/String;Ljava/lang/String;I)I
    move-result v2
    sput v2, Lcom/liquidglass/music/NotifViewsHelper;->resPause:I

    const-string v2, "ic_notif_play"
    const v3, 0x01080024
    invoke-static {v0, v2, v1, v3}, Lcom/liquidglass/music/NotifViewsHelper;->resolveDrawable(Landroid/content/res/Resources;Ljava/lang/String;Ljava/lang/String;I)I
    move-result v2
    sput v2, Lcom/liquidglass/music/NotifViewsHelper;->resPlay:I

    const-string v2, "ic_notif_prev"
    const v3, 0x01080025
    invoke-static {v0, v2, v1, v3}, Lcom/liquidglass/music/NotifViewsHelper;->resolveDrawable(Landroid/content/res/Resources;Ljava/lang/String;Ljava/lang/String;I)I
    move-result v2
    sput v2, Lcom/liquidglass/music/NotifViewsHelper;->resPrev:I

    const-string v2, "ic_notif_small_note"
    const v3, 0x01080093
    invoke-static {v0, v2, v1, v3}, Lcom/liquidglass/music/NotifViewsHelper;->resolveDrawable(Landroid/content/res/Resources;Ljava/lang/String;Ljava/lang/String;I)I
    move-result v2
    sput v2, Lcom/liquidglass/music/NotifViewsHelper;->resSmallNote:I

    const/4 v2, 0x1
    sput-boolean v2, Lcom/liquidglass/music/NotifViewsHelper;->resInitialized:Z
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :done
    :done
    return-void
.end method

.method public static setFav(Z)V
    .locals 1
    sget-boolean v0, Lcom/liquidglass/music/NotifViewsHelper;->isFav:Z
    if-eq v0, p0, :done
    sput-boolean p0, Lcom/liquidglass/music/NotifViewsHelper;->isFav:Z
    sget-boolean v0, Lcom/liquidglass/music/MediaSessionHelper;->pendingTrackSwitch:Z
    if-nez v0, :done
    invoke-static {}, Lcom/liquidglass/music/MediaSessionHelper;->refreshSessionAndNotification()V
    :done
    return-void
.end method

.method public static addCustomPlaybackActions(Landroid/media/session/PlaybackState$Builder;)V
    .locals 6
    :try_start
    sget-boolean v0, Lcom/liquidglass/music/NotifViewsHelper;->isFav:Z
    if-eqz v0, :fav_off_icon
    sget v0, Lcom/liquidglass/music/NotifViewsHelper;->resFavOn:I
    goto :build_fav_ca
    :fav_off_icon
    sget v0, Lcom/liquidglass/music/NotifViewsHelper;->resFavOff:I
    :build_fav_ca
    new-instance v3, Landroid/media/session/PlaybackState$CustomAction$Builder;
    const-string v1, "like"
    const-string v2, "\u559c\u6b22"
    invoke-direct {v3, v1, v2, v0}, Landroid/media/session/PlaybackState$CustomAction$Builder;-><init>(Ljava/lang/String;Ljava/lang/CharSequence;I)V

    new-instance v4, Landroid/os/Bundle;
    invoke-direct {v4}, Landroid/os/Bundle;-><init>()V
    sget-boolean v0, Lcom/liquidglass/music/NotifViewsHelper;->isFav:Z
    if-eqz v0, :fav_off_compat
    const v0, 0xfe87d
    goto :put_compat_icon
    :fav_off_compat
    const v0, 0xe87d
    :put_compat_icon
    const-string v1, "androidx.media3.session.EXTRAS_KEY_COMMAND_BUTTON_ICON_COMPAT"
    invoke-virtual {v4, v1, v0}, Landroid/os/Bundle;->putInt(Ljava/lang/String;I)V
    invoke-virtual {v3, v4}, Landroid/media/session/PlaybackState$CustomAction$Builder;->setExtras(Landroid/os/Bundle;)Landroid/media/session/PlaybackState$CustomAction$Builder;
    invoke-virtual {v3}, Landroid/media/session/PlaybackState$CustomAction$Builder;->build()Landroid/media/session/PlaybackState$CustomAction;
    move-result-object v5
    invoke-virtual {p0, v5}, Landroid/media/session/PlaybackState$Builder;->addCustomAction(Landroid/media/session/PlaybackState$CustomAction;)Landroid/media/session/PlaybackState$Builder;

    const-string v1, "ACTION_MODE"
    const-string v2, "\u64ad\u653e\u6a21\u5f0f"
    sget v0, Lcom/liquidglass/music/NotifViewsHelper;->resMode:I
    invoke-virtual {p0, v1, v2, v0}, Landroid/media/session/PlaybackState$Builder;->addCustomAction(Ljava/lang/String;Ljava/lang/CharSequence;I)Landroid/media/session/PlaybackState$Builder;

    invoke-static {}, Lcom/liquidglass/music/VendorIslandHelper;->isColorOs()Z
    move-result v0
    if-eqz v0, :skip_coloros_trans
    sget-boolean v0, Lcom/liquidglass/music/MediaSessionHelper;->hasColorOsTranslation:Z
    if-eqz v0, :skip_coloros_trans
    const-string v1, "io.github.andrealtb.lockscreenlyrics.action.TOGGLE_TRANSLATION"
    const-string v2, "\u8bd1"
    sget v0, Lcom/liquidglass/music/NotifViewsHelper;->resSmallNote:I
    invoke-virtual {p0, v1, v2, v0}, Landroid/media/session/PlaybackState$Builder;->addCustomAction(Ljava/lang/String;Ljava/lang/CharSequence;I)Landroid/media/session/PlaybackState$Builder;
    :skip_coloros_trans
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :catch_all
    return-void
    :catch_all
    move-exception v1
    return-void
.end method

.method public static buildSubtitle()Ljava/lang/String;
    .locals 4
    sget-object v0, Lcom/liquidglass/music/MediaSessionHelper;->lastArtist:Ljava/lang/String;
    if-nez v0, :a_ok
    const-string v0, "LGMP"
    :a_ok
    invoke-static {}, Lcom/liquidglass/music/VendorIslandHelper;->detectRomFamily()I
    move-result v1
    if-nez v1, :fallback_album
    sget-boolean v1, Lcom/liquidglass/music/LiveIslandHelper;->atomicIslandEnabled:Z
    if-eqz v1, :fallback_album
    sget-object v1, Lcom/liquidglass/music/MediaSessionHelper;->lastLyric:Ljava/lang/String;
    if-eqz v1, :fallback_album
    invoke-virtual {v1}, Ljava/lang/String;->trim()Ljava/lang/String;
    move-result-object v1
    invoke-virtual {v1}, Ljava/lang/String;->length()I
    move-result v2
    if-lez v2, :fallback_album
    new-instance v2, Ljava/lang/StringBuilder;
    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V
    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    const-string v3, " \u00b7 "
    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v0
    return-object v0

    :fallback_album
    sget-object v1, Lcom/liquidglass/music/MediaSessionHelper;->lastAlbum:Ljava/lang/String;
    if-eqz v1, :ret_artist
    invoke-virtual {v1}, Ljava/lang/String;->trim()Ljava/lang/String;
    move-result-object v1
    invoke-virtual {v1}, Ljava/lang/String;->length()I
    move-result v2
    if-lez v2, :ret_artist
    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v2
    if-nez v2, :ret_artist
    new-instance v2, Ljava/lang/StringBuilder;
    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V
    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    const-string v3, " \u00b7 "
    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v0
    :ret_artist
    return-object v0
.end method
