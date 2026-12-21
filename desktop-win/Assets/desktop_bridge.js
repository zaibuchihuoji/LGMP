(function () {
  if (window.__LGMP_DESKTOP_INIT__) return;
  window.__LGMP_DESKTOP_INIT__ = true;

  function postHost(payload) {
    try {
      if (window.chrome && window.chrome.webview && typeof window.chrome.webview.postMessage === "function") {
        window.chrome.webview.postMessage(payload);
      }
    } catch (_) {}
  }

  function toLocalImgProxy(url) {
    if (!url || typeof url !== "string") return url;
    var s = url.trim();
    if (!/^https?:\/\//i.test(s)) return url;
    if (/^https?:\/\/(127\.0\.0\.1|localhost)(:\d+)?\//i.test(s)) return url;
    return "/__win/img?u=" + encodeURIComponent(s);
  }

  // Rewrite external <img> URLs to same-origin /__win/img so WebGL2 glass & cover palette never taint canvas
  try {
    var imgSrcDesc = Object.getOwnPropertyDescriptor(HTMLImageElement.prototype, "src");
    if (imgSrcDesc && imgSrcDesc.set) {
      Object.defineProperty(HTMLImageElement.prototype, "src", {
        configurable: true,
        enumerable: true,
        get: imgSrcDesc.get,
        set: function (val) {
          return imgSrcDesc.set.call(this, toLocalImgProxy(val));
        }
      });
    }
    var origSetAttr = Element.prototype.setAttribute;
    Element.prototype.setAttribute = function (name, value) {
      if (this.tagName === "IMG" && String(name).toLowerCase() === "src") {
        value = toLocalImgProxy(value);
      }
      return origSetAttr.call(this, name, value);
    };
    var rewriteImgNode = function (node) {
      if (!node || node.nodeType !== 1) return;
      if (node.tagName === "IMG") {
        var raw = node.getAttribute("src");
        if (raw && /^https?:\/\//i.test(raw) && !/^https?:\/\/(127\.0\.0\.1|localhost)/i.test(raw)) {
          origSetAttr.call(node, "src", toLocalImgProxy(raw));
        }
      }
      if (node.style && node.style.backgroundImage && /url\(["']?https?:\/\//i.test(node.style.backgroundImage)) {
        var nextBg = node.style.backgroundImage.replace(/url\((["']?)(https?:\/\/[^"')]+)\1\)/gi, function (_m, q, u) {
          return "url(" + q + toLocalImgProxy(u) + q + ")";
        });
        if (nextBg !== node.style.backgroundImage) node.style.backgroundImage = nextBg;
      }
      if (node.querySelectorAll) {
        var imgs = node.querySelectorAll("img[src^='http']");
        for (var i = 0; i < imgs.length; i++) {
          var r = imgs[i].getAttribute("src");
          if (r && !/^https?:\/\/(127\.0\.0\.1|localhost)/i.test(r)) {
            origSetAttr.call(imgs[i], "src", toLocalImgProxy(r));
          }
        }
        var styled = node.querySelectorAll("[style*='http']");
        for (var j = 0; j < styled.length; j++) {
          var bg = styled[j].style && styled[j].style.backgroundImage;
          if (bg && /url\(["']?https?:\/\//i.test(bg)) {
            var nb = bg.replace(/url\((["']?)(https?:\/\/[^"')]+)\1\)/gi, function (_m, q, u) {
              return "url(" + q + toLocalImgProxy(u) + q + ")";
            });
            if (nb !== bg) styled[j].style.backgroundImage = nb;
          }
        }
      }
    };
    var imgMo = new MutationObserver(function (records) {
      for (var i = 0; i < records.length; i++) {
        var rec = records[i];
        if (rec.type === "childList") {
          for (var j = 0; j < rec.addedNodes.length; j++) rewriteImgNode(rec.addedNodes[j]);
        } else if (rec.type === "attributes") {
          rewriteImgNode(rec.target);
        }
      }
    });
    if (document.documentElement) {
      imgMo.observe(document.documentElement, {
        childList: true,
        subtree: true,
        attributes: true,
        attributeFilter: ["src", "style"]
      });
    }
  } catch (_) {}

  var _smtcHandlersBound = false;
  var _lastCacheBytes = 0;
  var _mediaDurMs = 0;
  var _mediaPosMs = 0;
  var _mediaPlaying = false;
  var _mediaLastTs = Date.now();
  var _isSeekingPcBar = false;
  var _lastSavedVol = 88;
  var _hostState = { maximized: false, lyricsVisible: false, miniMode: false };

  function ensureWindowsSmtcHandlers() {
    if (_smtcHandlersBound || !("mediaSession" in navigator)) return;
    _smtcHandlersBound = true;
    try {
      navigator.mediaSession.setActionHandler("play", function () {
        if (typeof window.__nativeMediaAction === "function") window.__nativeMediaAction("play");
      });
      navigator.mediaSession.setActionHandler("pause", function () {
        if (typeof window.__nativeMediaAction === "function") window.__nativeMediaAction("pause");
      });
      navigator.mediaSession.setActionHandler("nexttrack", function () {
        if (typeof window.__nativeMediaAction === "function") window.__nativeMediaAction("next");
      });
      navigator.mediaSession.setActionHandler("previoustrack", function () {
        if (typeof window.__nativeMediaAction === "function") window.__nativeMediaAction("prev");
      });
      navigator.mediaSession.setActionHandler("seekto", function (d) {
        if (d && typeof d.seekTime === "number" && typeof window.__nativeMediaAction === "function") {
          window.__nativeMediaAction("seek", Math.round(d.seekTime * 1000));
        }
      });
    } catch (_) {}
  }

  function syncWindowsSmtc(title, artist, album, coverUrl, isPlaying, posMs, durMs) {
    try {
      if (!("mediaSession" in navigator)) return;
      ensureWindowsSmtcHandlers();
      var artSrc = coverUrl ? toLocalImgProxy(coverUrl) : "";
      if (artSrc && artSrc.charAt(0) === "/") {
        artSrc = window.location.origin + artSrc;
      }
      var art = artSrc ? [{ src: artSrc, sizes: "300x300", type: "image/jpeg" }] : [];
      navigator.mediaSession.metadata = new MediaMetadata({
        title: String(title || "LGMP"),
        artist: String(artist || ""),
        album: String(album || ""),
        artwork: art
      });
      navigator.mediaSession.playbackState = isPlaying ? "playing" : "paused";
      if (typeof navigator.mediaSession.setPositionState === "function" && Number(durMs) > 0) {
        var durSec = Number(durMs) / 1000;
        var posSec = Math.min(durSec, Math.max(0, Number(posMs || 0) / 1000));
        navigator.mediaSession.setPositionState({ duration: durSec, playbackRate: 1.0, position: posSec });
      }
    } catch (_) {}
  }

  function refreshCacheBytesAsync() {
    fetch("/__win/cache_stat")
      .then(function (r) { return r.json(); })
      .then(function (d) { if (d && typeof d.bytes === "number") _lastCacheBytes = d.bytes; })
      .catch(function () {});
  }
  setTimeout(refreshCacheBytesAsync, 1200);

  function fmtMs(ms) {
    var totalSec = Math.max(0, Math.floor(Number(ms || 0) / 1000));
    var m = Math.floor(totalSec / 60);
    var s = totalSec % 60;
    return m + ":" + (s < 10 ? "0" : "") + s;
  }

  window.AndroidBridge = {
    requestNeteaseApi: function (reqId, path, formParams, cookie) {
      fetch("/__win/ncm_api", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ path: String(path || ""), params: String(formParams || ""), cookie: String(cookie || "") })
      })
        .then(function (r) { return r.text(); })
        .then(function (txt) {
          if (typeof window.onNeteaseApiResponse === "function") window.onNeteaseApiResponse(reqId, txt || "{}");
        })
        .catch(function () {
          if (typeof window.onNeteaseApiResponse === "function") window.onNeteaseApiResponse(reqId, "{}");
        });
    },

    requestHttpProxy: function (reqId, url, method, headersJson, body, followRedirects) {
      fetch("/__win/http_proxy", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          url: String(url || ""),
          method: String(method || "GET"),
          headersJson: String(headersJson || "{}"),
          body: String(body || ""),
          followRedirects: followRedirects !== false
        })
      })
        .then(function (r) { return r.text(); })
        .then(function (txt) {
          if (typeof window.onNativeHttpProxyResponse === "function") {
            window.onNativeHttpProxyResponse(reqId, txt || '{"ok":false}');
          }
        })
        .catch(function (e) {
          if (typeof window.onNativeHttpProxyResponse === "function") {
            window.onNativeHttpProxyResponse(reqId, JSON.stringify({ ok: false, error: String(e) }));
          }
        });
    },

    scanLocalMusic: function () {
      postHost({ type: "scanLocalFolder" });
    },

    getStatusBarHeightDp: function () { return 34; },
    setLightStatusBar: function (useDarkIcons) {
      try {
        if (document.body) document.body.classList.toggle("lgmp-win-dark-chrome", !useDarkIcons);
      } catch (_) {}
    },

    isInMultiWindowMode: function () { return false; },
    setLandscapeMode: function () {},
    getDeviceRomFamily: function () { return "windows-desktop"; },
    getAppPackageName: function () { return "com.liquidglass.music.desktop"; },
    getSavedNeteaseCookie: function () {
      try { return localStorage.getItem("lg_ncm_cookie") || ""; } catch (_) { return ""; }
    },
    clearNeteaseWebCookie: function () {
      try { localStorage.removeItem("lg_ncm_cookie"); } catch (_) {}
    },
    getNetworkTransportType: function () { return "wifi"; },
    isShizukuRunning: function () { return false; },
    getWebViewCacheBytes: function () {
      refreshCacheBytesAsync();
      return _lastCacheBytes;
    },
    clearWebViewCacheSafely: function () {
      var prev = _lastCacheBytes;
      _lastCacheBytes = 0;
      fetch("/__win/cache_clear", { method: "POST" }).catch(function () {});
      return prev;
    },
    getLiveUpdateStatus: function () { return "{}"; },
    getIslandDiagJson: function () { return "{}"; },

    updateMediaSession: function (title, artist, album, coverUrl, isPlaying, posMs, durMs) {
      _mediaPlaying = Boolean(isPlaying);
      _mediaPosMs = Math.max(0, Number(posMs || 0));
      _mediaDurMs = Math.max(0, Number(durMs || 0));
      _mediaLastTs = Date.now();
      syncWindowsSmtc(title, artist, album, coverUrl, _mediaPlaying, _mediaPosMs, _mediaDurMs);
      postHost({
        type: "mediaState",
        title: String(title || ""),
        artist: String(artist || ""),
        album: String(album || ""),
        isPlaying: _mediaPlaying,
        posMs: _mediaPosMs,
        durMs: _mediaDurMs
      });
      syncPcPlayerBarVisuals();
      syncSeekProgress();
    },

    updateMediaLyric: function (line) {
      postHost({ type: "lyric", current: String(line || ""), next: "" });
    },
    updateMediaLyricPair: function (cur, next) {
      postHost({ type: "lyric", current: String(cur || ""), next: String(next || "") });
    },

    reclaimMediaSession: function () {},
    setVendorIslandTrackExt: function () {},
    setMediaTrackInfo: function () {},
    setMediaClockAdvancing: function () {},
    setMediaClockAdvancingQuiet: function () {},
    prefetchMediaCover: function () {},
    updateMediaFav: function () { syncPcPlayerBarVisuals(); },
    setPlaybackSpeed: function () {},
    setAtomicIslandEnabled: function () {},
    setNativeCardLyricEnabled: function () {},
    setHyperForceFocusMode: function () {},
    setConcurrentAudioEnabled: function () {}
  };

  function getWinControlsHtml(prefix) {
    return (
      '<div class="lgmp-win-controls">' +
        '<button type="button" class="lgmp-wbtn lgmp-wbtn-pill" id="' + prefix + '-lyric" title="桌面歌词 (Ctrl+Alt+L)">词</button>' +
        '<button type="button" class="lgmp-wbtn lgmp-wbtn-pill" id="' + prefix + '-mini" title="切换迷你小窗 (M)">小窗</button>' +
        '<span class="lgmp-wbtn-sep"></span>' +
        '<button type="button" class="lgmp-wbtn" id="' + prefix + '-min" title="最小化">' +
          '<svg width="11" height="11" viewBox="0 0 12 12" fill="none" stroke="currentColor" stroke-width="1.3"><line x1="1.5" y1="6" x2="10.5" y2="6"/></svg>' +
        '</button>' +
        '<button type="button" class="lgmp-wbtn" id="' + prefix + '-max" title="最大化">' +
          '<svg width="11" height="11" viewBox="0 0 12 12" fill="none" stroke="currentColor" stroke-width="1.25"><rect x="1.5" y="1.5" width="9" height="9" rx="1.4"/></svg>' +
        '</button>' +
        '<button type="button" class="lgmp-wbtn lgmp-wbtn-close" id="' + prefix + '-close" title="关闭到托盘">' +
          '<svg width="11" height="11" viewBox="0 0 12 12" fill="none" stroke="currentColor" stroke-width="1.35" stroke-linecap="round"><line x1="2" y1="2" x2="10" y2="10"/><line x1="10" y1="2" x2="2" y2="10"/></svg>' +
        '</button>' +
      '</div>'
    );
  }

  function bindWinControlButtons(prefix) {
    var byId = function (s) { return document.getElementById(prefix + "-" + s); };
    if (byId("lyric")) byId("lyric").addEventListener("click", function () { postHost({ type: "toggleLyrics" }); });
    if (byId("mini")) byId("mini").addEventListener("click", function () { postHost({ type: "toggleMiniMode" }); });
    if (byId("min")) byId("min").addEventListener("click", function () { postHost({ type: "minimize" }); });
    if (byId("max")) byId("max").addEventListener("click", function () { postHost({ type: "toggleMaximize" }); });
    if (byId("close")) byId("close").addEventListener("click", function () { postHost({ type: "close" }); });
  }

  // Movement-threshold drag + clean dblclick maximize (never swallows double-click!)
  function bindDragElement(el) {
    if (!el) return;
    var down = false;
    var startX = 0;
    var startY = 0;
    el.addEventListener("mousedown", function (e) {
      if (e.button !== 0) return;
      if (e.target && e.target.closest && e.target.closest("button, input, a, .pc-search-box, [role='button']")) return;
      down = true;
      startX = e.clientX;
      startY = e.clientY;
    });
    window.addEventListener("mousemove", function (e) {
      if (!down) return;
      if (Math.abs(e.clientX - startX) >= 4 || Math.abs(e.clientY - startY) >= 4) {
        down = false;
        postHost({ type: "dragWindow" });
      }
    });
    window.addEventListener("mouseup", function () { down = false; });
    el.addEventListener("dblclick", function (e) {
      if (e.target && e.target.closest && e.target.closest("button, input, a, .pc-search-box, [role='button']")) return;
      down = false;
      postHost({ type: "toggleMaximize" });
    });
  }

  function applyHostStateToButtons() {
    var prefixes = ["lgmp-win-btn", "lgmp-pc-wbtn"];
    for (var i = 0; i < prefixes.length; i++) {
      var p = prefixes[i];
      var maxBtn = document.getElementById(p + "-max");
      if (maxBtn) {
        maxBtn.innerHTML = _hostState.maximized
          ? '<svg width="11" height="11" viewBox="0 0 12 12" fill="none" stroke="currentColor" stroke-width="1.25"><rect x="3" y="1" width="8" height="8" rx="1.2"/><path d="M1 4v6a1 1 0 0 0 1 1h6"/></svg>'
          : '<svg width="11" height="11" viewBox="0 0 12 12" fill="none" stroke="currentColor" stroke-width="1.25"><rect x="1.5" y="1.5" width="9" height="9" rx="1.4"/></svg>';
        maxBtn.title = _hostState.maximized ? "向下还原" : "最大化";
      }
      var lrcBtn = document.getElementById(p + "-lyric");
      if (lrcBtn) lrcBtn.classList.toggle("active", Boolean(_hostState.lyricsVisible));
      var miniBtn = document.getElementById(p + "-mini");
      if (miniBtn) {
        miniBtn.classList.toggle("active", Boolean(_hostState.miniMode));
        miniBtn.textContent = _hostState.miniMode ? "标准" : "小窗";
        miniBtn.title = _hostState.miniMode ? "恢复标准 PC 窗口 (M)" : "切换迷你小窗 (M)";
      }
    }
    var pbLrc = document.getElementById("lgmp-pc-p-lyric");
    if (pbLrc) pbLrc.classList.toggle("active", Boolean(_hostState.lyricsVisible));
  }

  window.__lgmpUpdateHostState = function (info) {
    if (!info) return;
    _hostState = info;
    applyHostStateToButtons();
    syncPcResponsiveMode();
  };

  function syncPcResponsiveMode() {
    if (!document.body) return;
    var isPc = window.innerWidth >= 700 && !_hostState.miniMode;
    document.body.classList.toggle("lgmp-pc-mode", isPc);
  }

  window.__lgmpAdjustVolume = function (delta) {
    try {
      var slider = document.getElementById("np-volume-range");
      if (!slider) return;
      var cur = parseFloat(slider.value || "88");
      var next = Math.round(Math.max(0, Math.min(100, cur + delta * 100)));
      slider.value = String(next);
      slider.dispatchEvent(new Event("input", { bubbles: true }));
      slider.dispatchEvent(new Event("change", { bubbles: true }));
      syncPcVolumeVisual(next);
    } catch (_) {}
  };

  function syncPcVolumeVisual(val) {
    var pcVol = document.getElementById("lgmp-pc-vol-slider");
    if (pcVol && Math.round(parseFloat(pcVol.value)) !== Math.round(val)) {
      pcVol.value = String(Math.round(val));
    }
    if (pcVol) {
      var pct = Math.max(0, Math.min(100, Number(val || 0)));
      pcVol.style.background = "linear-gradient(to right, #fa233b 0%, #fa233b " + pct + "%, rgba(17,18,22,0.12) " + pct + "%, rgba(17,18,22,0.12) 100%)";
    }
    var muteBtn = document.getElementById("lgmp-pc-vol-btn");
    if (muteBtn) {
      muteBtn.innerHTML = val <= 0
        ? '<svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><polygon points="11 5 6 9 2 9 2 15 6 15 11 19 11 5"/><line x1="23" y1="9" x2="17" y2="15"/><line x1="17" y1="9" x2="23" y2="15"/></svg>'
        : '<svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><polygon points="11 5 6 9 2 9 2 15 6 15 11 19 11 5"/><path d="M15.54 8.46a5 5 0 0 1 0 7.07"/><path d="M19.07 4.93a10 10 0 0 1 0 14.14"/></svg>';
    }
  }

  function closeSettingsDrawer() {
    var dr = document.getElementById("profile-tools-drawer");
    if (dr && dr.classList.contains("open")) {
      document.getElementById("profile-drawer-close-btn")?.click();
    }
  }

  function closePlaylistDetail() {
    var pld = document.getElementById("playlist-detail-page");
    if (pld && pld.classList.contains("open")) {
      document.getElementById("pld-back-btn")?.click();
    }
  }

  function closeRightSubPages() {
    closePlaylistDetail();
    closeSettingsDrawer();
  }

  function isCurrentlyPlayingLive() {
    var miniPlayBtn = document.getElementById("mini-play-btn");
    if (miniPlayBtn) {
      var lbl = miniPlayBtn.getAttribute("aria-label");
      if (lbl === "暂停") return true;
      if (lbl === "播放") return false;
    }
    return _mediaPlaying;
  }

  function syncPcPlayerBarVisuals() {
    try {
      var miniCover = document.getElementById("mini-cover-art");
      var pcCover = document.getElementById("lgmp-pc-cover-slot");
      if (miniCover && pcCover && pcCover.dataset.sig !== miniCover.innerHTML) {
        pcCover.innerHTML = miniCover.innerHTML;
        pcCover.dataset.sig = miniCover.innerHTML;
      }
      var mt = document.getElementById("mini-title");
      var ma = document.getElementById("mini-artist");
      var pt = document.getElementById("lgmp-pc-p-title");
      var pa = document.getElementById("lgmp-pc-p-artist");
      if (mt && pt && pt.textContent !== mt.textContent) pt.textContent = mt.textContent;
      if (ma && pa && pa.textContent !== ma.textContent) pa.textContent = ma.textContent;

      var playingNow = isCurrentlyPlayingLive();
      var playBtn = document.getElementById("lgmp-pc-p-play");
      if (playBtn) {
        var iconHtml = playingNow
          ? '<svg width="17" height="17" viewBox="0 0 24 24" fill="currentColor"><rect x="6" y="4" width="4.2" height="16" rx="1.4"/><rect x="13.8" y="4" width="4.2" height="16" rx="1.4"/></svg>'
          : '<svg width="17" height="17" viewBox="0 0 24 24" fill="currentColor" style="margin-left:2px;"><path d="M7.5 4.8c0-1.1 1.2-1.8 2.1-1.2l10.2 6.6c.9.6.9 1.9 0 2.4L9.6 19.2c-.9.6-2.1-.1-2.1-1.2V4.8z"/></svg>';
        if (playBtn.dataset.playing !== String(playingNow)) {
          playBtn.innerHTML = iconHtml;
          playBtn.dataset.playing = String(playingNow);
        }
      }

      var favIcon = document.getElementById("fav-icon");
      var pcFav = document.getElementById("lgmp-pc-p-fav");
      if (favIcon && pcFav) {
        var f = (favIcon.getAttribute("fill") || "").toLowerCase();
        var liked = f && f !== "none" && f !== "transparent";
        pcFav.classList.toggle("active", Boolean(liked));
        var svg = pcFav.querySelector("svg");
        if (svg) {
          svg.setAttribute("fill", liked ? "#fa233b" : "none");
          svg.setAttribute("stroke", liked ? "#fa233b" : "currentColor");
        }
      }

      var modeBtn = document.getElementById("mode-btn");
      var pcMode = document.getElementById("lgmp-pc-p-mode");
      if (modeBtn && pcMode) {
        if (pcMode.dataset.sig !== modeBtn.innerHTML) {
          pcMode.innerHTML = modeBtn.innerHTML;
          pcMode.dataset.sig = modeBtn.innerHTML;
          var msvg = pcMode.querySelector("svg");
          if (msvg) { msvg.setAttribute("width", "17"); msvg.setAttribute("height", "17"); }
        }
        pcMode.title = modeBtn.title || "切换循环模式";
      }

      // Sync active nav item & back button & Now Playing overlay state
      var npSheet = document.getElementById("now-playing-sheet");
      var npOpen = Boolean(npSheet && !npSheet.classList.contains("collapsed") && !npSheet.classList.contains("sheet-hidden"));
      document.body.classList.toggle("lgmp-pc-np-open", npOpen);

      var pldOpen = Boolean(document.getElementById("playlist-detail-page")?.classList.contains("open"));
      var drawerOpen = Boolean(document.getElementById("profile-tools-drawer")?.classList.contains("open"));
      var backBtn = document.getElementById("lgmp-pc-back-btn");
      if (backBtn) backBtn.disabled = !(pldOpen || drawerOpen);

      var activePage = document.querySelector(".main-tab-page.active");
      var activeId = activePage ? activePage.id : "view-home";
      var navItems = document.querySelectorAll("#lgmp-pc-sidebar .pc-nav-item[data-pc-tab]");
      for (var i = 0; i < navItems.length; i++) {
        var t = navItems[i].getAttribute("data-pc-tab");
        navItems[i].classList.toggle("active", !pldOpen && !drawerOpen && t === activeId);
      }

      // Sync liked count & user profile into sidebar
      var likedSub = document.getElementById("profile-liked-sub");
      var sideLikedBadge = document.getElementById("lgmp-pc-liked-badge");
      if (likedSub && sideLikedBadge) {
        var m = (likedSub.textContent || "").match(/\d+/);
        sideLikedBadge.textContent = m ? m[0] : "";
      }
      var heroName = document.getElementById("profile-hero-name");
      var sideName = document.getElementById("lgmp-pc-user-name");
      if (heroName && sideName && sideName.textContent !== heroName.textContent) {
        sideName.textContent = heroName.textContent || "琉璃听众";
      }
      var heroAv = document.getElementById("profile-hero-avatar");
      var sideAv = document.getElementById("lgmp-pc-user-avatar");
      if (heroAv && sideAv) {
        var img = heroAv.querySelector("img");
        if (img && img.getAttribute("src")) {
          var s = img.getAttribute("src");
          if (sideAv.dataset.src !== s) {
            sideAv.innerHTML = '<img src="' + s + '" />';
            sideAv.dataset.src = s;
          }
        }
      }
    } catch (_) {}
  }

  function syncSidebarPlaylists() {
    try {
      var srcList = document.getElementById("profile-playlists-list");
      var dstList = document.getElementById("lgmp-pc-pl-list");
      if (!srcList || !dstList) return;
      var rows = srcList.querySelectorAll(".profile-pl-row");
      var items = [];
      var sig = "";
      for (var i = 0; i < rows.length; i++) {
        var tEl = rows[i].querySelector(".profile-pl-title");
        var title = tEl ? (tEl.textContent || "").trim() : "";
        // "最近播放" already has its own dedicated entry under 本地与收藏
        if (!title || title === "最近播放") continue;
        items.push({ idx: i, row: rows[i], title: title });
        sig += title + "|";
      }
      if (dstList.dataset.sig === sig) return;
      dstList.dataset.sig = sig;
      dstList.innerHTML = "";

      if (items.length === 0) {
        var empty = document.createElement("div");
        empty.style.cssText = "padding:6px 10px;font-size:11.5px;color:#9a9ea9;";
        empty.textContent = "登录后自动同步歌单";
        dstList.appendChild(empty);
        return;
      }

      var maxShow = Math.min(items.length, 30);
      for (var j = 0; j < maxShow; j++) {
        (function (entry) {
          var coverEl = entry.row.querySelector(".profile-pl-cover");
          var btn = document.createElement("button");
          btn.type = "button";
          btn.className = "pc-side-pl-item";
          var thumbHtml = '<svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="#8a8e99" stroke-width="2"><path d="M9 18V5l12-2v13"/><circle cx="6" cy="18" r="3"/><circle cx="18" cy="16" r="3"/></svg>';
          if (coverEl) {
            var cImg = coverEl.querySelector("img");
            if (cImg && cImg.getAttribute("src")) {
              thumbHtml = '<img src="' + cImg.getAttribute("src") + '" />';
            }
          }
          btn.innerHTML = '<span class="pc-side-pl-thumb">' + thumbHtml + '</span><span class="pc-side-pl-name"></span>';
          btn.querySelector(".pc-side-pl-name").textContent = entry.title;
          btn.addEventListener("click", function () {
            // Always close Settings drawer first so Playlist Detail isn't buried behind it!
            closeSettingsDrawer();
            var curRows = document.querySelectorAll("#profile-playlists-list .profile-pl-row");
            if (curRows[entry.idx]) curRows[entry.idx].click();
            setTimeout(syncPcPlayerBarVisuals, 40);
          });
          dstList.appendChild(btn);
        })(items[j]);
      }
    } catch (_) {}
  }

  // Read live progress ratio directly from #mini-progress-fill's transform: scaleX(...) (always live even when sheet collapsed!)
  function readLiveMiniRatio() {
    var miniFill = document.getElementById("mini-progress-fill");
    if (miniFill && miniFill.style && miniFill.style.transform) {
      var m = miniFill.style.transform.match(/scaleX\(\s*([0-9.eE+-]+)\s*\)/);
      if (m) {
        var r = parseFloat(m[1]);
        if (isFinite(r)) return Math.max(0, Math.min(1, r));
      }
    }
    if (_mediaDurMs > 0) {
      var est = isCurrentlyPlayingLive() ? (_mediaPosMs + (Date.now() - _mediaLastTs)) : _mediaPosMs;
      return Math.max(0, Math.min(1, est / _mediaDurMs));
    }
    return 0;
  }

  function syncSeekProgress() {
    if (_isSeekingPcBar) return;
    try {
      var fillEl = document.getElementById("lgmp-pc-seek-fill");
      var timeEl = document.getElementById("lgmp-pc-p-time");
      if (!fillEl || !timeEl) return;

      var ratio = readLiveMiniRatio();
      fillEl.style.width = (ratio * 100).toFixed(2) + "%";

      // Compute accurate live current time from ratio * duration (works identically when sheet is collapsed OR expanded!)
      var durMs = _mediaDurMs;
      if (durMs <= 0) {
        var progTrack = document.getElementById("progress-track");
        if (progTrack) {
          var vmax = parseFloat(progTrack.getAttribute("aria-valuemax") || "0");
          if (vmax > 0) durMs = vmax * 1000;
        }
      }
      var curMs = durMs > 0 ? Math.round(ratio * durMs) : 0;
      timeEl.textContent = fmtMs(curMs) + " / " + fmtMs(durMs);
    } catch (_) {}
  }

  document.addEventListener("DOMContentLoaded", function () {
    syncPcResponsiveMode();
    window.addEventListener("resize", syncPcResponsiveMode);

    // 1. Compact Floating Titlebar (used in Mini Mode & Full-Screen Now Playing overlay)
    var miniBar = document.createElement("div");
    miniBar.id = "lgmp-win-titlebar";
    miniBar.innerHTML =
      '<div id="lgmp-win-drag-area">' +
        '<span class="lgmp-win-brand"><span class="lgmp-win-brand-dot"></span><span>LGMP</span></span>' +
      '</div>' +
      getWinControlsHtml("lgmp-win-btn");
    document.body.appendChild(miniBar);
    bindDragElement(document.getElementById("lgmp-win-drag-area"));
    bindWinControlButtons("lgmp-win-btn");

    // 2. PC Left Navigation Sidebar
    var sidebar = document.createElement("aside");
    sidebar.id = "lgmp-pc-sidebar";
    sidebar.innerHTML =
      '<div class="pc-side-brand" id="lgmp-pc-brand-drag">' +
        '<span class="pc-side-logo"><svg width="14" height="14" viewBox="0 0 24 24" fill="currentColor"><path d="M12 3v10.55c-.59-.34-1.27-.55-2-.55-2.21 0-4 1.79-4 4s1.79 4 4 4 4-1.79 4-4V7h4V3h-6z"/></svg></span>' +
        '<span class="pc-side-title">LGMP</span>' +
      '</div>' +
      '<div class="pc-side-scroll">' +
        '<div class="pc-side-section">发现音乐</div>' +
        '<button type="button" class="pc-nav-item active" data-pc-tab="view-home">' +
          '<svg width="16" height="16" viewBox="0 0 24 24" fill="currentColor"><path d="M12 3 2 11h3v9h5v-6h4v6h5v-9h3L12 3z"/></svg>' +
          '<span>首页推荐</span>' +
        '</button>' +
        '<button type="button" class="pc-nav-item" data-pc-tab="view-library">' +
          '<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1" stroke-linecap="round"><line x1="4" y1="6" x2="15" y2="6"/><line x1="4" y1="12" x2="15" y2="12"/><line x1="4" y1="18" x2="11" y2="18"/><path d="M18 17V7l4-1v11"/><circle cx="16" cy="17" r="2"/></svg>' +
          '<span>音乐库</span>' +
        '</button>' +
        '<button type="button" class="pc-nav-item" data-pc-tab="view-roam">' +
          '<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="12" cy="12" r="9"/><circle cx="12" cy="12" r="3"/></svg>' +
          '<span>私人漫游</span>' +
        '</button>' +
        '<button type="button" class="pc-nav-item" data-pc-tab="view-lab">' +
          '<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="12" cy="8" r="4"/><path d="M4 20c1.5-4 14.5-4 16 0"/></svg>' +
          '<span>我的主页</span>' +
        '</button>' +

        '<div class="pc-side-section">本地与收藏</div>' +
        '<button type="button" class="pc-nav-item" id="lgmp-pc-liked-nav">' +
          '<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#fa233b" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"/></svg>' +
          '<span>我喜欢的音乐</span>' +
          '<span class="pc-nav-badge" id="lgmp-pc-liked-badge"></span>' +
        '</button>' +
        '<button type="button" class="pc-nav-item" id="lgmp-pc-recent-nav">' +
          '<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="12" cy="12" r="9"/><polyline points="12 7 12 12 15 14"/></svg>' +
          '<span>最近播放</span>' +
        '</button>' +
        '<button type="button" class="pc-nav-item" id="lgmp-pc-import-files">' +
          '<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="17 8 12 3 7 8"/><line x1="12" y1="3" x2="12" y2="15"/></svg>' +
          '<span>导入本地文件</span>' +
        '</button>' +
        '<button type="button" class="pc-nav-item" id="lgmp-pc-import-folder">' +
          '<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M22 19a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h5l2 3h9a2 2 0 0 1 2 2z"/></svg>' +
          '<span>扫描本地文件夹</span>' +
        '</button>' +

        '<div class="pc-side-section">我的歌单</div>' +
        '<div class="pc-side-pl-list" id="lgmp-pc-pl-list"></div>' +
      '</div>' +
      '<div class="pc-side-footer">' +
        '<button type="button" class="pc-side-user-btn" id="lgmp-pc-settings-btn" title="账号连接与设置">' +
          '<span class="pc-side-user-avatar" id="lgmp-pc-user-avatar"><svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="8" r="4"/><path d="M4 20c1.5-4 14.5-4 16 0"/></svg></span>' +
          '<span class="pc-side-user-meta">' +
            '<div class="pc-side-user-name" id="lgmp-pc-user-name">琉璃听众</div>' +
            '<div class="pc-side-user-sub">账号连接与设置</div>' +
          '</span>' +
          '<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#8c909c" stroke-width="2" stroke-linecap="round"><circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 1 1-2.83 2.83l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 1 1-4 0v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 1 1-2.83-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 1 1 0-4h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 1 1 2.83-2.83l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 1 1 4 0v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 1 1 2.83 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9c.26.6.85 1 1.51 1H21a2 2 0 1 1 0 4h-.09a1.65 1.65 0 0 0-1.51 1z"/></svg>' +
        '</button>' +
      '</div>';
    document.body.appendChild(sidebar);
    bindDragElement(document.getElementById("lgmp-pc-brand-drag"));

    sidebar.querySelectorAll(".pc-nav-item[data-pc-tab]").forEach(function (btn) {
      btn.addEventListener("click", function () {
        var target = btn.getAttribute("data-pc-tab");
        closeRightSubPages();
        var realTab = document.querySelector('.dock-tab[data-target="' + target + '"]');
        if (realTab) realTab.click();
        setTimeout(syncPcPlayerBarVisuals, 30);
      });
    });
    document.getElementById("lgmp-pc-liked-nav").addEventListener("click", function () {
      closeSettingsDrawer();
      document.getElementById("profile-liked-row")?.click();
      setTimeout(syncPcPlayerBarVisuals, 40);
    });
    document.getElementById("lgmp-pc-recent-nav").addEventListener("click", function () {
      closeSettingsDrawer();
      document.getElementById("prof-q-recent")?.click();
      setTimeout(syncPcPlayerBarVisuals, 40);
    });
    document.getElementById("lgmp-pc-import-files").addEventListener("click", function () {
      document.getElementById("audio-file-input")?.click();
    });
    document.getElementById("lgmp-pc-import-folder").addEventListener("click", function () {
      postHost({ type: "scanLocalFolder" });
    });
    document.getElementById("lgmp-pc-settings-btn").addEventListener("click", function () {
      closePlaylistDetail();
      document.getElementById("prof-q-connect")?.click();
      setTimeout(syncPcPlayerBarVisuals, 40);
    });

    // 3. PC Top Bar (Back + Search + Drag + Window Controls)
    var topbar = document.createElement("header");
    topbar.id = "lgmp-pc-topbar";
    topbar.innerHTML =
      '<div class="pc-top-left">' +
        '<button type="button" class="pc-back-btn" id="lgmp-pc-back-btn" title="返回" disabled>' +
          '<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"><polyline points="15 18 9 12 15 6"/></svg>' +
        '</button>' +
        '<div class="pc-search-box" id="lgmp-pc-search-box">' +
          '<svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round"><circle cx="11" cy="11" r="7"/><line x1="20" y1="20" x2="16.2" y2="16.2"/></svg>' +
          '<input type="search" id="lgmp-pc-search-input" placeholder="搜索歌曲、歌手、歌单..." autocomplete="off" />' +
        '</div>' +
      '</div>' +
      '<div class="pc-top-drag-spacer" id="lgmp-pc-top-drag"></div>' +
      getWinControlsHtml("lgmp-pc-wbtn");
    document.body.appendChild(topbar);
    bindDragElement(topbar);
    bindWinControlButtons("lgmp-pc-wbtn");

    document.getElementById("lgmp-pc-back-btn").addEventListener("click", function () {
      closeRightSubPages();
      setTimeout(syncPcPlayerBarVisuals, 30);
    });

    var pcSearchBox = document.getElementById("lgmp-pc-search-box");
    var pcSearch = document.getElementById("lgmp-pc-search-input");
    pcSearchBox.addEventListener("click", function () { pcSearch.focus(); });
    pcSearch.addEventListener("keydown", function (e) {
      if (e.key !== "Enter") return;
      e.preventDefault();
      var q = (pcSearch.value || "").trim();
      if (!q) return;
      closeRightSubPages();
      var libTab = document.querySelector('.dock-tab[data-target="view-library"]');
      if (libTab) libTab.click();
      var realInput = document.getElementById("search-input");
      if (realInput) {
        realInput.value = q;
        realInput.dispatchEvent(new Event("input", { bubbles: true }));
        document.getElementById("cloud-search-go-btn")?.click();
      }
    });
    pcSearch.addEventListener("search", function () {
      if (!(pcSearch.value || "").trim()) {
        var realInput = document.getElementById("search-input");
        if (realInput && realInput.value) {
          realInput.value = "";
          realInput.dispatchEvent(new Event("input", { bubbles: true }));
        }
      }
    });

    // 4. Full-Width Classic PC Bottom Player Bar
    var playerbar = document.createElement("footer");
    playerbar.id = "lgmp-pc-playerbar";
    playerbar.innerHTML =
      '<div class="pc-seek-wrap" id="lgmp-pc-seek-wrap" title="点击或拖动调节进度">' +
        '<div class="pc-seek-track">' +
          '<div class="pc-seek-fill" id="lgmp-pc-seek-fill"><div class="pc-seek-thumb"></div></div>' +
        '</div>' +
      '</div>' +
      '<div class="pc-player-grid">' +
        '<div class="pc-p-left">' +
          '<button type="button" class="pc-p-cover-btn" id="lgmp-pc-expand-btn" title="展开沉浸播放页">' +
            '<div class="pc-p-cover-slot" id="lgmp-pc-cover-slot"></div>' +
            '<div class="pc-p-cover-hover"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><polyline points="15 3 21 3 21 9"/><polyline points="9 21 3 21 3 15"/><line x1="21" y1="3" x2="14" y2="10"/><line x1="3" y1="21" x2="10" y2="14"/></svg></div>' +
          '</button>' +
          '<div class="pc-p-meta" id="lgmp-pc-meta-expand" title="展开沉浸播放页">' +
            '<div class="pc-p-title" id="lgmp-pc-p-title">LGMP</div>' +
            '<div class="pc-p-artist" id="lgmp-pc-p-artist">准备就绪</div>' +
          '</div>' +
          '<button type="button" class="pc-icon-btn" id="lgmp-pc-p-fav" title="喜欢">' +
            '<svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"/></svg>' +
          '</button>' +
        '</div>' +

        '<div class="pc-p-center">' +
          '<button type="button" class="pc-icon-btn" id="lgmp-pc-p-mode" title="循环模式"></button>' +
          '<button type="button" class="pc-icon-btn" id="lgmp-pc-p-prev" title="上一首 (Ctrl+←)">' +
            '<svg width="20" height="20" viewBox="0 0 24 24" fill="currentColor"><polygon points="11 5 2 12 11 19 11 5"/><polygon points="21 5 12 12 21 19 21 5"/></svg>' +
          '</button>' +
          '<button type="button" class="pc-play-main-btn" id="lgmp-pc-p-play" title="播放 / 暂停 (Space)">' +
            '<svg width="17" height="17" viewBox="0 0 24 24" fill="currentColor" style="margin-left:2px;"><path d="M7.5 4.8c0-1.1 1.2-1.8 2.1-1.2l10.2 6.6c.9.6.9 1.9 0 2.4L9.6 19.2c-.9.6-2.1-.1-2.1-1.2V4.8z"/></svg>' +
          '</button>' +
          '<button type="button" class="pc-icon-btn" id="lgmp-pc-p-next" title="下一首 (Ctrl+→)">' +
            '<svg width="20" height="20" viewBox="0 0 24 24" fill="currentColor"><polygon points="3 5 12 12 3 19 3 5"/><polygon points="13 5 22 12 13 19 13 5"/></svg>' +
          '</button>' +
          '<button type="button" class="pc-icon-btn" id="lgmp-pc-p-lyric" title="桌面歌词 (Ctrl+Alt+L)" style="font-size:13px;font-weight:700;">词</button>' +
        '</div>' +

        '<div class="pc-p-right">' +
          '<span class="pc-p-time" id="lgmp-pc-p-time">0:00 / 0:00</span>' +
          '<button type="button" class="pc-icon-btn" id="lgmp-pc-p-eq" title="声学均衡器">' +
            '<svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><line x1="5" y1="20" x2="5" y2="14"/><line x1="5" y1="10" x2="5" y2="4"/><line x1="12" y1="20" x2="12" y2="12"/><line x1="12" y1="8" x2="12" y2="4"/><line x1="19" y1="20" x2="19" y2="15"/><line x1="19" y1="11" x2="19" y2="4"/><circle cx="5" cy="12" r="2"/><circle cx="12" cy="10" r="2"/><circle cx="19" cy="13" r="2"/></svg>' +
          '</button>' +
          '<div class="pc-vol-group">' +
            '<button type="button" class="pc-icon-btn" id="lgmp-pc-vol-btn" title="静音 / 恢复">' +
              '<svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><polygon points="11 5 6 9 2 9 2 15 6 15 11 19 11 5"/><path d="M15.54 8.46a5 5 0 0 1 0 7.07"/></svg>' +
            '</button>' +
            '<input type="range" id="lgmp-pc-vol-slider" min="0" max="100" value="88" title="调节音量 (↑/↓)" />' +
          '</div>' +
          '<button type="button" class="pc-icon-btn" id="lgmp-pc-p-queue" title="播放队列">' +
            '<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1" stroke-linecap="round"><line x1="4" y1="6" x2="20" y2="6"/><line x1="4" y1="12" x2="15" y2="12"/><line x1="4" y1="18" x2="12" y2="18"/><path d="M18 19v-7l3-1"/><circle cx="16.5" cy="19" r="1.5" fill="currentColor" stroke="none"/></svg>' +
          '</button>' +
        '</div>' +
      '</div>';
    document.body.appendChild(playerbar);

    var openFullNowPlaying = function () {
      document.getElementById("floating-mini-player")?.click();
      setTimeout(syncPcPlayerBarVisuals, 40);
    };
    document.getElementById("lgmp-pc-expand-btn").addEventListener("click", openFullNowPlaying);
    document.getElementById("lgmp-pc-meta-expand").addEventListener("click", openFullNowPlaying);
    document.getElementById("lgmp-pc-p-fav").addEventListener("click", function () {
      document.getElementById("fav-btn")?.click();
      setTimeout(syncPcPlayerBarVisuals, 40);
    });
    document.getElementById("lgmp-pc-p-mode").addEventListener("click", function () {
      document.getElementById("mode-btn")?.click();
      setTimeout(syncPcPlayerBarVisuals, 40);
    });
    document.getElementById("lgmp-pc-p-prev").addEventListener("click", function () {
      if (typeof window.__nativeMediaAction === "function") window.__nativeMediaAction("prev");
    });
    document.getElementById("lgmp-pc-p-play").addEventListener("click", function () {
      if (typeof window.__nativeMediaAction === "function") window.__nativeMediaAction("toggle");
      setTimeout(syncPcPlayerBarVisuals, 50);
    });
    document.getElementById("lgmp-pc-p-next").addEventListener("click", function () {
      if (typeof window.__nativeMediaAction === "function") window.__nativeMediaAction("next");
    });
    document.getElementById("lgmp-pc-p-lyric").addEventListener("click", function () {
      postHost({ type: "toggleLyrics" });
    });
    // Open 5-Band EQ Popover directly on top of current workspace (z-index: 2500!)
    document.getElementById("lgmp-pc-p-eq").addEventListener("click", function () {
      document.getElementById("sheet-toggle-eq-btn")?.click();
    });
    document.getElementById("lgmp-pc-p-queue").addEventListener("click", function () {
      var qSh = document.getElementById("np-queue-sheet");
      if (qSh && qSh.classList.contains("open")) {
        document.getElementById("queue-close-btn")?.click();
      } else {
        document.getElementById("goto-lib-btn")?.click();
      }
    });

    // Volume slider bidirectional sync with #np-volume-range
    var pcVolSlider = document.getElementById("lgmp-pc-vol-slider");
    pcVolSlider.addEventListener("input", function () {
      var v = parseInt(pcVolSlider.value || "88", 10);
      if (v > 0) _lastSavedVol = v;
      var realSlider = document.getElementById("np-volume-range");
      if (realSlider) {
        realSlider.value = String(v);
        realSlider.dispatchEvent(new Event("input", { bubbles: true }));
      }
      syncPcVolumeVisual(v);
    });
    document.getElementById("lgmp-pc-vol-btn").addEventListener("click", function () {
      var cur = parseInt(pcVolSlider.value || "88", 10);
      var next = cur > 0 ? 0 : (_lastSavedVol > 0 ? _lastSavedVol : 80);
      pcVolSlider.value = String(next);
      pcVolSlider.dispatchEvent(new Event("input", { bubbles: true }));
    });
    syncPcVolumeVisual(88);

    // Interactive full-width top-edge seek bar
    var seekWrap = document.getElementById("lgmp-pc-seek-wrap");
    var seekFill = document.getElementById("lgmp-pc-seek-fill");
    var getActiveDurMs = function () {
      if (_mediaDurMs > 0) return _mediaDurMs;
      var pt = document.getElementById("progress-track");
      var vm = pt ? parseFloat(pt.getAttribute("aria-valuemax") || "0") : 0;
      return vm > 0 ? vm * 1000 : 0;
    };
    var computeSeekRatio = function (clientX) {
      var r = seekWrap.getBoundingClientRect();
      return Math.max(0, Math.min(1, (clientX - r.left) / Math.max(1, r.width)));
    };
    seekWrap.addEventListener("pointerdown", function (e) {
      var dur = getActiveDurMs();
      if (e.button !== 0 || dur <= 0) return;
      _isSeekingPcBar = true;
      seekWrap.classList.add("dragging");
      try { seekWrap.setPointerCapture(e.pointerId); } catch (_) {}
      var ratio = computeSeekRatio(e.clientX);
      seekFill.style.width = (ratio * 100).toFixed(2) + "%";
      var timeEl = document.getElementById("lgmp-pc-p-time");
      if (timeEl) timeEl.textContent = fmtMs(ratio * dur) + " / " + fmtMs(dur);
    });
    seekWrap.addEventListener("pointermove", function (e) {
      if (!_isSeekingPcBar) return;
      var dur = getActiveDurMs();
      var ratio = computeSeekRatio(e.clientX);
      seekFill.style.width = (ratio * 100).toFixed(2) + "%";
      var timeEl = document.getElementById("lgmp-pc-p-time");
      if (timeEl && dur > 0) timeEl.textContent = fmtMs(ratio * dur) + " / " + fmtMs(dur);
    });
    var endSeek = function (e, commit) {
      if (!_isSeekingPcBar) return;
      _isSeekingPcBar = false;
      seekWrap.classList.remove("dragging");
      var dur = getActiveDurMs();
      if (commit && e && dur > 0 && typeof window.__nativeMediaAction === "function") {
        var ratio = computeSeekRatio(e.clientX);
        window.__nativeMediaAction("seek", Math.round(ratio * dur));
      }
    };
    seekWrap.addEventListener("pointerup", function (e) { endSeek(e, true); });
    seekWrap.addEventListener("pointercancel", function (e) { endSeek(e, false); });

    // 5. Drag & drop audio files onto window
    var dropEl = document.createElement("div");
    dropEl.id = "lgmp-drop-overlay";
    dropEl.innerHTML =
      '<div class="lgmp-drop-card">' +
        '<div class="lgmp-drop-title">松开即可导入本地音乐</div>' +
        '<div class="lgmp-drop-sub">支持 MP3 / FLAC / WAV / M4A / OGG / AAC 音频与 LRC 歌词</div>' +
      '</div>';
    document.body.appendChild(dropEl);

    var dragDepth = 0;
    window.addEventListener("dragenter", function (e) {
      if (e.dataTransfer && Array.from(e.dataTransfer.types || []).indexOf("Files") !== -1) {
        dragDepth++;
        dropEl.classList.add("show");
      }
    });
    window.addEventListener("dragover", function (e) {
      if (e.dataTransfer && Array.from(e.dataTransfer.types || []).indexOf("Files") !== -1) e.preventDefault();
    });
    window.addEventListener("dragleave", function () {
      dragDepth = Math.max(0, dragDepth - 1);
      if (dragDepth === 0) dropEl.classList.remove("show");
    });
    window.addEventListener("drop", function (e) {
      dragDepth = 0;
      dropEl.classList.remove("show");
      if (!e.dataTransfer || !e.dataTransfer.files || !e.dataTransfer.files.length) return;
      e.preventDefault();
      try {
        var files = e.dataTransfer.files;
        var audioInput = document.getElementById("audio-file-input");
        if (audioInput) {
          var dt = new DataTransfer();
          var lrcFile = null;
          for (var i = 0; i < files.length; i++) {
            var fn = (files[i].name || "").toLowerCase();
            if (fn.endsWith(".lrc")) lrcFile = files[i];
            else if (/\.(mp3|flac|wav|m4a|ogg|aac|opus|wma)$/i.test(fn) || (files[i].type || "").startsWith("audio/")) dt.items.add(files[i]);
          }
          if (dt.files.length > 0) {
            audioInput.files = dt.files;
            audioInput.dispatchEvent(new Event("change", { bubbles: true }));
          }
          if (lrcFile) {
            var lrcInput = document.getElementById("lrc-file-input");
            if (lrcInput) {
              var dtLrc = new DataTransfer();
              dtLrc.items.add(lrcFile);
              lrcInput.files = dtLrc.files;
              lrcInput.dispatchEvent(new Event("change", { bubbles: true }));
            }
          }
        }
      } catch (_) {}
    });

    // 6. Hide Android-only settings rows & clean up mobile copy for desktop
    setTimeout(function () {
      try {
        var hideSwitchRow = function (switchId) {
          var sw = document.getElementById(switchId);
          if (!sw) return;
          var row = sw.closest(".settings-row-item");
          if (row) {
            var next = row.nextElementSibling;
            row.style.display = "none";
            if (next && next.classList.contains("settings-row-divider")) next.style.display = "none";
          }
        };
        hideSwitchRow("concurrent-audio-switch");
        hideSwitchRow("smart-cellular-br-switch");

        var scanBtn = document.getElementById("lib-scan-device-btn");
        if (scanBtn) {
          var lbl = scanBtn.querySelector("span:last-child");
          if (lbl && lbl.textContent.indexOf("扫描") !== -1) lbl.textContent = "导入文件夹";
          // Intercept before mobile "正在扫描手机本地音频..." toast
          scanBtn.addEventListener("click", function (ev) {
            ev.stopImmediatePropagation();
            ev.preventDefault();
            postHost({ type: "scanLocalFolder" });
          }, true);
        }

        var toastEl = document.getElementById("glass-toast");
        if (toastEl) {
          new MutationObserver(function () {
            if (toastEl.textContent && toastEl.textContent.indexOf("手机本地") !== -1) {
              toastEl.textContent = toastEl.textContent.replace(/手机本地/g, "电脑本地");
            }
          }).observe(toastEl, { childList: true, characterData: true, subtree: true });
        }

        var badge = document.getElementById("ncm-live-badge");
        if (badge) {
          var fixBadge = function () {
            if (badge.textContent && badge.textContent.indexOf("APK") !== -1) {
              badge.textContent = badge.textContent.replace("APK 原生直连", "Windows 桌面直连");
            }
          };
          new MutationObserver(fixBadge).observe(badge, { childList: true, characterData: true, subtree: true });
          fixBadge();
        }

        var realVol = document.getElementById("np-volume-range");
        if (realVol) {
          syncPcVolumeVisual(parseInt(realVol.value || "88", 10));
          realVol.addEventListener("input", function () {
            syncPcVolumeVisual(parseInt(realVol.value || "88", 10));
          });
        }
      } catch (_) {}

      syncPcPlayerBarVisuals();
      syncSidebarPlaylists();
      syncSeekProgress();
      postHost({ type: "ready" });
    }, 320);

    // Smooth 150ms seek bar sync + 300ms UI/playlist sync
    setInterval(syncSeekProgress, 150);
    setInterval(function () {
      syncPcPlayerBarVisuals();
      syncSidebarPlaylists();
    }, 300);

    // 7. Desktop keyboard shortcuts
    window.addEventListener("keydown", function (e) {
      var tag = (e.target && e.target.tagName) ? e.target.tagName.toUpperCase() : "";
      if (tag === "INPUT" || tag === "TEXTAREA" || (e.target && e.target.isContentEditable)) return;

      if (e.code === "Space" && !e.ctrlKey && !e.altKey && !e.metaKey) {
        e.preventDefault();
        if (typeof window.__nativeMediaAction === "function") window.__nativeMediaAction("toggle");
        setTimeout(syncPcPlayerBarVisuals, 50);
      } else if (e.key === "ArrowRight" && e.ctrlKey) {
        e.preventDefault();
        if (typeof window.__nativeMediaAction === "function") window.__nativeMediaAction("next");
      } else if (e.key === "ArrowLeft" && e.ctrlKey) {
        e.preventDefault();
        if (typeof window.__nativeMediaAction === "function") window.__nativeMediaAction("prev");
      } else if (e.key === "ArrowUp" && !e.ctrlKey && !e.altKey) {
        e.preventDefault();
        window.__lgmpAdjustVolume(0.06);
      } else if (e.key === "ArrowDown" && !e.ctrlKey && !e.altKey) {
        e.preventDefault();
        window.__lgmpAdjustVolume(-0.06);
      } else if (e.code === "KeyM" && !e.ctrlKey && !e.altKey && !e.metaKey) {
        e.preventDefault();
        postHost({ type: "toggleMiniMode" });
      } else if (e.key === "Escape") {
        var ctx = document.getElementById("context-menu-backdrop");
        if (ctx && ctx.classList.contains("open")) return;
        var qSh = document.getElementById("np-queue-sheet");
        if (qSh && qSh.classList.contains("open")) {
          document.getElementById("queue-close-btn")?.click();
          return;
        }
        var np = document.getElementById("now-playing-sheet");
        if (np && !np.classList.contains("collapsed")) {
          document.getElementById("collapse-sheet-btn")?.click();
        }
      }
    });
  });
})();
