.class public Lcom/liquidglass/music/NotifViewsHelper;
.super Ljava/lang/Object;

.field public static isFav:Z

.method public constructor <init>()V
    .locals 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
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

# Registers: v0=int/bool(isFav/iconRes/compatIcon), v1=String(action/key), v2=String(label),
#            v3=CustomAction$Builder, v4=Bundle, v5=CustomAction; p0=PlaybackState$Builder
.method public static addCustomPlaybackActions(Landroid/media/session/PlaybackState$Builder;)V
    .locals 6
    :try_start
    sget-boolean v0, Lcom/liquidglass/music/NotifViewsHelper;->isFav:Z
    if-eqz v0, :fav_off_icon
    const v0, 0x7f020002
    goto :build_fav_ca
    :fav_off_icon
    const v0, 0x7f020001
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
    const v0, 0x7f020003
    invoke-virtual {p0, v1, v2, v0}, Landroid/media/session/PlaybackState$Builder;->addCustomAction(Ljava/lang/String;Ljava/lang/CharSequence;I)Landroid/media/session/PlaybackState$Builder;

    invoke-static {}, Lcom/liquidglass/music/VendorIslandHelper;->isColorOs()Z
    move-result v0
    if-eqz v0, :skip_coloros_trans
    sget-boolean v0, Lcom/liquidglass/music/MediaSessionHelper;->hasColorOsTranslation:Z
    if-eqz v0, :skip_coloros_trans
    const-string v1, "io.github.andrealtb.lockscreenlyrics.action.TOGGLE_TRANSLATION"
    const-string v2, "\u8bd1"
    const v0, 0x7f020008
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
