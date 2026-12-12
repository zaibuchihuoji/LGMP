.class public Lcom/liquidglass/music/MediaSessionCallback;
.super Landroid/media/session/MediaSession$Callback;

.method public constructor <init>()V
    .locals 0
    invoke-direct {p0}, Landroid/media/session/MediaSession$Callback;-><init>()V
    return-void
.end method

.method public onPlay()V
    .locals 1
    const-string v0, "window.__nativeMediaAction && window.__nativeMediaAction('play')"
    invoke-static {v0}, Lcom/liquidglass/music/MediaSessionHelper;->dispatchJs(Ljava/lang/String;)V
    return-void
.end method

.method public onPlayFromMediaId(Ljava/lang/String;Landroid/os/Bundle;)V
    .locals 1
    const-string v0, "window.__nativeMediaAction && window.__nativeMediaAction('play')"
    invoke-static {v0}, Lcom/liquidglass/music/MediaSessionHelper;->dispatchJs(Ljava/lang/String;)V
    return-void
.end method

.method public onPause()V
    .locals 1
    const-string v0, "window.__nativeMediaAction && window.__nativeMediaAction('pause')"
    invoke-static {v0}, Lcom/liquidglass/music/MediaSessionHelper;->dispatchJs(Ljava/lang/String;)V
    return-void
.end method

.method public onSkipToNext()V
    .locals 1
    const-string v0, "window.__nativeMediaAction && window.__nativeMediaAction('next')"
    invoke-static {v0}, Lcom/liquidglass/music/MediaSessionHelper;->dispatchJs(Ljava/lang/String;)V
    return-void
.end method

.method public onSkipToPrevious()V
    .locals 1
    const-string v0, "window.__nativeMediaAction && window.__nativeMediaAction('prev')"
    invoke-static {v0}, Lcom/liquidglass/music/MediaSessionHelper;->dispatchJs(Ljava/lang/String;)V
    return-void
.end method

.method public onSeekTo(J)V
    .locals 2
    new-instance v0, Ljava/lang/StringBuilder;
    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
    const-string v1, "window.__nativeMediaAction && window.__nativeMediaAction('seek',"
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0, p1, p2}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;
    const-string v1, ")"
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v0
    invoke-static {v0}, Lcom/liquidglass/music/MediaSessionHelper;->dispatchJs(Ljava/lang/String;)V
    return-void
.end method

.method public onSetRating(Landroid/media/Rating;)V
    .locals 2
    sget-boolean v0, Lcom/liquidglass/music/NotifViewsHelper;->isFav:Z
    if-eqz p1, :flip_it
    invoke-virtual {p1}, Landroid/media/Rating;->hasHeart()Z
    move-result v1
    if-ne v1, v0, :use_target
    :flip_it
    xor-int/lit8 v1, v0, 0x1
    :use_target
    invoke-static {v1}, Lcom/liquidglass/music/NotifViewsHelper;->setFav(Z)V
    if-eqz v1, :unfav_js
    const-string v0, "window.__nativeMediaAction && window.__nativeMediaAction('setFav', true)"
    invoke-static {v0}, Lcom/liquidglass/music/MediaSessionHelper;->dispatchJs(Ljava/lang/String;)V
    return-void
    :unfav_js
    const-string v0, "window.__nativeMediaAction && window.__nativeMediaAction('setFav', false)"
    invoke-static {v0}, Lcom/liquidglass/music/MediaSessionHelper;->dispatchJs(Ljava/lang/String;)V
    return-void
.end method

# Registers: v0=String/Throwable, v1=bool/int, v2=Parcelable/Rating
.method public onCustomAction(Ljava/lang/String;Landroid/os/Bundle;)V
    .locals 3
    if-nez p1, :chk_mode
    return-void

    :chk_mode
    const-string v0, "ACTION_MODE"
    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v1
    if-eqz v1, :chk_trans
    const-string v0, "window.__nativeMediaAction && window.__nativeMediaAction('mode')"
    invoke-static {v0}, Lcom/liquidglass/music/MediaSessionHelper;->dispatchJs(Ljava/lang/String;)V
    return-void

    :chk_trans
    const-string v0, "io.github.andrealtb.lockscreenlyrics.action.TOGGLE_TRANSLATION"
    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v1
    if-eqz v1, :chk_compat_rating
    const-string v0, "window.__nativeMediaAction && window.__nativeMediaAction('toggleTrans')"
    invoke-static {v0}, Lcom/liquidglass/music/MediaSessionHelper;->dispatchJs(Ljava/lang/String;)V
    return-void

    :chk_compat_rating
    const-string v0, "android.support.v4.media.session.action.SET_RATING"
    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v1
    if-eqz v1, :chk_fav1
    if-eqz p2, :do_fav
    :try_parcel
    const-string v0, "android.support.v4.media.session.action.ARGUMENT_RATING"
    invoke-virtual {p2, v0}, Landroid/os/Bundle;->getParcelable(Ljava/lang/String;)Landroid/os/Parcelable;
    move-result-object v2
    instance-of v1, v2, Landroid/media/Rating;
    if-eqz v1, :do_fav
    check-cast v2, Landroid/media/Rating;
    invoke-virtual {p0, v2}, Lcom/liquidglass/music/MediaSessionCallback;->onSetRating(Landroid/media/Rating;)V
    return-void
    :try_parcel_end
    .catch Ljava/lang/Throwable; {:try_parcel .. :try_parcel_end} :catch_parcel
    :catch_parcel
    move-exception v0
    goto :do_fav

    :chk_fav1
    const-string v0, "like"
    invoke-virtual {v0, p1}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z
    move-result v1
    if-nez v1, :do_fav
    const-string v0, "ACTION_FAV"
    invoke-virtual {v0, p1}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z
    move-result v1
    if-nez v1, :do_fav
    const-string v0, "favorite"
    invoke-virtual {v0, p1}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z
    move-result v1
    if-nez v1, :do_fav
    const-string v0, "ACTION_TOGGLE_LIKE"
    invoke-virtual {v0, p1}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z
    move-result v1
    if-nez v1, :do_fav
    const-string v0, "com.liquidglass.music.ACTION_FAV"
    invoke-virtual {v0, p1}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z
    move-result v1
    if-eqz v1, :done

    :do_fav
    sget-boolean v1, Lcom/liquidglass/music/NotifViewsHelper;->isFav:Z
    xor-int/lit8 v1, v1, 0x1
    invoke-static {v1}, Lcom/liquidglass/music/NotifViewsHelper;->setFav(Z)V
    const-string v0, "window.__nativeMediaAction && window.__nativeMediaAction('fav')"
    invoke-static {v0}, Lcom/liquidglass/music/MediaSessionHelper;->dispatchJs(Ljava/lang/String;)V
    :done
    return-void
.end method
