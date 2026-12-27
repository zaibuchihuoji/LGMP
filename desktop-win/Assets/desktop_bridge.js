(function () {
  if (window.__LGMP_DESKTOP_INIT__) return;
  window.__LGMP_DESKTOP_INIT__ = true;

  function hasWebViewHost() {
    return Boolean(window.chrome && window.chrome.webview && typeof window.chrome.webview.postMessage === "function");
  }

  function postHost(payload) {
    try {
      if (hasWebViewHost()) {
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
        attributeFilter: ["src"]
      });
    }
  } catch (_) {}

  var _smtcHandlersBound = false;
  var _lastCacheBytes = 0;
  var _mediaDurMs = 0;
  var _mediaPosMs = 0;
  var _mediaPlaying = false;
  var _mediaLastTs = Date.now();
  var _mediaTitle = "";
  var _mediaArtist = "";
  var _mediaAlbum = "";
  var _isSeekingPcBar = false;
  var _lastSavedVol = 88;
  var _lastUseDarkIcons = true;
  var _lastSyncedTheme = "";
  var _lastSyncedDarkChrome = null;
  var _lastSyncedImmHost = null;
  var _hostState = { maximized: false, fullscreen: false, lyricsVisible: false, miniMode: false };
  var _navHistStack = [];
  var _navHistIdx = -1;
  var _navRestoring = false;
  var _lastOpenedPldRowIdx = -1;
  var _toggleShortcutsModalFn = null;
  var _bindSeekTooltipFn = null;
  var _bindVolumeWheelFn = null;
  var _immersiveActive = false;
  var _immPureVisual = false;
  var _immMotionPaused = false;
  var _isSeekingImmBar = false;
  var _immRafId = 0;
  var _immIdleTimer = null;
  var _immHudHover = false;
  var _immLastMouseX = -1;
  var _immLastMouseY = -1;
  var _immSyncUiHook = null;
  var _immSetActiveFn = null;
  var _immTogglePureFn = null;
  var _immAdjustOffsetFn = null;
  var _immCycleStyleFn = null;
  var _immToggleTransFn = null;
  var _immShowOsdFn = null;
  var _pcActiveLibFilter = "all";

  function openExternalPlaylistImportModal() {
    try {
      if (typeof window.__lgmpOpenImportPlaylistUrlModal === "function") {
        window.__lgmpOpenImportPlaylistUrlModal();
        return;
      }
      var hooks = window.__lgmpPcBridgeHooks;
      if (hooks && typeof hooks.openImportPlaylistModal === "function") {
        hooks.openImportPlaylistModal();
      }
    } catch (_) {}
  }

  window.__lgmpApplyDroppedLrcText = function (lrcText, fileName) {
    try {
      var txt = String(lrcText || "");
      if (!txt.trim()) return false;
      var lrcInput = document.getElementById("lrc-file-input");
      if (lrcInput && typeof DataTransfer === "function" && typeof File === "function") {
        var dt = new DataTransfer();
        dt.items.add(new File([txt], String(fileName || "dropped.lrc"), { type: "text/plain;charset=utf-8" }));
        lrcInput.files = dt.files;
        lrcInput.dispatchEvent(new Event("change", { bubbles: true }));
        if (_immersiveActive && typeof _immSyncUiHook === "function") {
          setTimeout(_immSyncUiHook, 60);
        }
        return true;
      }
    } catch (_) {}
    return false;
  };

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

  function getActiveThemeName() {
    try {
      if (window.__lgmpTheme && typeof window.__lgmpTheme.get === "function") {
        var t = window.__lgmpTheme.get();
        if (t === "navy" || t === "dark") return "navy";
        if (t === "light") return "light";
      }
      var bt = (document.body && document.body.getAttribute("data-theme")) ||
               (document.documentElement && document.documentElement.getAttribute("data-theme")) || "";
      return (bt === "navy" || bt === "dark") ? "navy" : "light";
    } catch (_) {
      return "light";
    }
  }

  function syncPcThemeChrome(forceNotifyHost) {
    try {
      if (!document.body) return;
      var curTheme = getActiveThemeName();
      var isNavy = (curTheme === "navy");
      var isPcMode = document.body.classList.contains("lgmp-pc-mode");
      var isNpOpen = document.body.classList.contains("lgmp-pc-np-open");
      var wantDarkChrome = _immersiveActive ? true : (isPcMode ? (isNavy || isNpOpen) : (isNavy || !_lastUseDarkIcons));
      document.body.classList.toggle("lgmp-win-dark-chrome", wantDarkChrome);

      var themeBtn = document.getElementById("lgmp-pc-theme-btn");
      if (themeBtn && themeBtn.dataset.theme !== curTheme) {
        themeBtn.dataset.theme = curTheme;
        themeBtn.classList.toggle("is-navy", isNavy);
        themeBtn.classList.toggle("active", isNavy);
        themeBtn.title = isNavy ? "切换为琉璃浅色主题" : "切换为深海流光暗色主题";
        themeBtn.innerHTML = isNavy
          ? '<svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="4.5"/><line x1="12" y1="2" x2="12" y2="4.2"/><line x1="12" y1="19.8" x2="12" y2="22"/><line x1="4.93" y1="4.93" x2="6.49" y2="6.49"/><line x1="17.51" y1="17.51" x2="19.07" y2="19.07"/><line x1="2" y1="12" x2="4.2" y2="12"/><line x1="19.8" y1="12" x2="22" y2="12"/><line x1="4.93" y1="19.07" x2="6.49" y2="17.51"/><line x1="17.51" y1="6.49" x2="19.07" y2="4.93"/></svg>'
          : '<svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round"><path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z"/></svg>';
      }

      var immNow = Boolean(_immersiveActive);
      if (forceNotifyHost || curTheme !== _lastSyncedTheme || wantDarkChrome !== _lastSyncedDarkChrome || immNow !== _lastSyncedImmHost) {
        _lastSyncedTheme = curTheme;
        _lastSyncedDarkChrome = wantDarkChrome;
        _lastSyncedImmHost = immNow;
        postHost({ type: "themeChanged", theme: curTheme, dark: wantDarkChrome, immersive: immNow });
        var pcVol = document.getElementById("lgmp-pc-vol-slider");
        if (pcVol) syncPcVolumeVisual(parseFloat(pcVol.value || "88"));
      }
    } catch (_) {}
  }

  window.AndroidBridge = {
    requestNeteaseApi: function (reqId, path, formParams, cookie) {
      var ac = typeof AbortController === "function" ? new AbortController() : null;
      var timer = setTimeout(function () {
        try { if (ac) ac.abort(); } catch (_) {}
      }, 9500);
      fetch("/__win/ncm_api", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ path: String(path || ""), params: String(formParams || ""), cookie: String(cookie || "") }),
        signal: ac ? ac.signal : undefined
      })
        .then(function (r) {
          if (!r.ok) return "null";
          return r.text();
        })
        .then(function (txt) {
          clearTimeout(timer);
          if (typeof window.onNeteaseApiResponse === "function") window.onNeteaseApiResponse(reqId, txt || "null");
        })
        .catch(function () {
          clearTimeout(timer);
          if (typeof window.onNeteaseApiResponse === "function") window.onNeteaseApiResponse(reqId, "null");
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
      _lastUseDarkIcons = Boolean(useDarkIcons);
      syncPcThemeChrome(false);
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
      if (title && String(title).trim()) _mediaTitle = String(title).trim();
      if (typeof artist === "string") _mediaArtist = artist.trim();
      if (typeof album === "string") _mediaAlbum = album.trim();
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
    var immFsBtn = document.getElementById("lgmp-imm-fs-btn");
    if (immFsBtn) {
      var isFs = Boolean(_hostState.fullscreen);
      immFsBtn.classList.toggle("active", isFs);
      immFsBtn.title = isFs ? "退出全屏 (F11)" : "真全屏显示 (F11)";
      immFsBtn.innerHTML = isFs
        ? '<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round"><polyline points="4 14 10 14 10 20"/><polyline points="20 10 14 10 14 4"/><line x1="14" y1="10" x2="21" y2="3"/><line x1="3" y1="21" x2="10" y2="14"/></svg><span>退出全屏</span>'
        : '<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round"><polyline points="15 3 21 3 21 9"/><polyline points="9 21 3 21 3 15"/><line x1="21" y1="3" x2="14" y2="10"/><line x1="3" y1="21" x2="10" y2="14"/></svg><span>全屏</span>';
    }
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
    if (!isPc && _immersiveActive && typeof _immSetActiveFn === "function") {
      _immSetActiveFn(false, false);
    }
    syncPcThemeChrome(false);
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
      if (_immersiveActive && typeof _immShowOsdFn === "function") {
        _immShowOsdFn(next <= 0 ? "音量 · 已静音" : ("音量 · " + next + "%"));
      }
    } catch (_) {}
  };

  function syncPcVolumeVisual(val) {
    var pcVol = document.getElementById("lgmp-pc-vol-slider");
    if (pcVol && Math.round(parseFloat(pcVol.value)) !== Math.round(val)) {
      pcVol.value = String(Math.round(val));
    }
    if (pcVol) {
      var pct = Math.max(0, Math.min(100, Number(val || 0)));
      var railCol = getActiveThemeName() === "navy" ? "rgba(148,197,255,0.20)" : "rgba(17,18,22,0.12)";
      pcVol.style.background = "linear-gradient(to right, #fa233b 0%, #fa233b " + pct + "%, " + railCol + " " + pct + "%, " + railCol + " 100%)";
    }
    var muteBtn = document.getElementById("lgmp-pc-vol-btn");
    if (muteBtn) {
      muteBtn.innerHTML = val <= 0
        ? '<svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><polygon points="11 5 6 9 2 9 2 15 6 15 11 19 11 5"/><line x1="23" y1="9" x2="17" y2="15"/><line x1="17" y1="9" x2="23" y2="15"/></svg>'
        : '<svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><polygon points="11 5 6 9 2 9 2 15 6 15 11 19 11 5"/><path d="M15.54 8.46a5 5 0 0 1 0 7.07"/><path d="M19.07 4.93a10 10 0 0 1 0 14.14"/></svg>';
    }
    var immVol = document.getElementById("lgmp-imm-vol-slider");
    if (immVol) {
      if (Math.round(parseFloat(immVol.value)) !== Math.round(val)) immVol.value = String(Math.round(val));
      var ipct = Math.max(0, Math.min(100, Number(val || 0)));
      immVol.style.background = "linear-gradient(to right, rgba(255,255,255,0.92) 0%, rgba(255,255,255,0.92) " + ipct + "%, rgba(255,255,255,0.20) " + ipct + "%, rgba(255,255,255,0.20) 100%)";
    }
    var immMuteBtn = document.getElementById("lgmp-imm-vol-btn");
    if (immMuteBtn) {
      immMuteBtn.innerHTML = val <= 0
        ? '<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><polygon points="11 5 6 9 2 9 2 15 6 15 11 19 11 5"/><line x1="23" y1="9" x2="17" y2="15"/><line x1="17" y1="9" x2="23" y2="15"/></svg>'
        : '<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><polygon points="11 5 6 9 2 9 2 15 6 15 11 19 11 5"/><path d="M15.54 8.46a5 5 0 0 1 0 7.07"/></svg>';
    }
  }

  function capturePcNavSnapshot() {
    var activePage = document.querySelector(".main-tab-page.active");
    var tabId = activePage ? activePage.id : "view-home";
    var pldEl = document.getElementById("playlist-detail-page");
    var drEl = document.getElementById("profile-tools-drawer");
    var pldOpen = Boolean(pldEl && pldEl.classList.contains("open"));
    var drOpen = Boolean(drEl && drEl.classList.contains("open"));
    var sub = drOpen ? "drawer" : (pldOpen ? "pld" : "");
    var pldTitleEl = pldOpen ? document.getElementById("pld-hero-title") : null;
    var pldTitle = pldTitleEl ? String(pldTitleEl.textContent || "").trim() : "";
    return {
      tab: tabId,
      sub: sub,
      pldTitle: pldTitle,
      pldRowIdx: _lastOpenedPldRowIdx,
      key: tabId + "|" + sub + "|" + (sub === "pld" ? pldTitle : "")
    };
  }

  function syncPcNavHistoryButtons(pldOpen, drawerOpen) {
    var backBtn = document.getElementById("lgmp-pc-back-btn");
    var fwdBtn = document.getElementById("lgmp-pc-fwd-btn");
    if (backBtn) {
      backBtn.disabled = !(_navHistIdx > 0 || pldOpen || drawerOpen);
    }
    if (fwdBtn) {
      fwdBtn.disabled = !(_navHistIdx >= 0 && _navHistIdx < _navHistStack.length - 1);
    }
  }

  function recordPcNavHistoryIfChanged() {
    if (_navRestoring) return;
    var snap = capturePcNavSnapshot();
    if (_navHistIdx >= 0 && _navHistStack[_navHistIdx] && _navHistStack[_navHistIdx].key === snap.key) {
      return;
    }
    if (_navHistIdx < _navHistStack.length - 1) {
      _navHistStack = _navHistStack.slice(0, _navHistIdx + 1);
    }
    _navHistStack.push(snap);
    if (_navHistStack.length > 40) {
      _navHistStack.shift();
    }
    _navHistIdx = _navHistStack.length - 1;
  }

  function navigatePcHistory(delta) {
    var pldOpen = Boolean(document.getElementById("playlist-detail-page")?.classList.contains("open"));
    var drawerOpen = Boolean(document.getElementById("profile-tools-drawer")?.classList.contains("open"));
    recordPcNavHistoryIfChanged();

    var targetIdx = _navHistIdx + delta;
    if (delta < 0 && targetIdx < 0) {
      if (pldOpen || drawerOpen) {
        closeRightSubPages();
        setTimeout(syncPcPlayerBarVisuals, 35);
      }
      return;
    }
    if (targetIdx < 0 || targetIdx >= _navHistStack.length) return;

    var target = _navHistStack[targetIdx];
    _navHistIdx = targetIdx;
    _navRestoring = true;
    try {
      var curTabEl = document.querySelector(".main-tab-page.active");
      var curTabId = curTabEl ? curTabEl.id : "view-home";
      if (target.tab && target.tab !== curTabId) {
        var realTab = document.querySelector('.dock-tab[data-target="' + target.tab + '"]');
        if (realTab) realTab.click();
      }
      if (target.sub === "") {
        closeRightSubPages();
      } else if (target.sub === "drawer") {
        closePlaylistDetail();
        var dr = document.getElementById("profile-tools-drawer");
        if (dr && !dr.classList.contains("open")) {
          document.getElementById("prof-q-connect")?.click();
        }
      } else if (target.sub === "pld") {
        closeSettingsDrawer();
        var pld = document.getElementById("playlist-detail-page");
        if (pld && !pld.classList.contains("open")) {
          var curTitle = String(document.getElementById("pld-hero-title")?.textContent || "").trim();
          if (curTitle && (!target.pldTitle || curTitle === target.pldTitle)) {
            pld.classList.add("open");
          } else if (target.pldRowIdx >= 0) {
            var rows = document.querySelectorAll("#profile-playlists-list .profile-pl-row");
            if (rows[target.pldRowIdx]) rows[target.pldRowIdx].click();
            else pld.classList.add("open");
          } else {
            pld.classList.add("open");
          }
        }
      }
    } catch (_) {}
    setTimeout(function () {
      _navRestoring = false;
      syncPcPlayerBarVisuals();
    }, 60);
  }

  function positionContextPopoverSmart(clientX, clientY, anchorEl) {
    var pop = document.getElementById("liquid-context-popover") || document.getElementById("ctx-menu-popover");
    if (!pop) return;
    pop.classList.remove("pc-eq-anchored");
    pop.style.right = "";
    pop.style.bottom = "";
    pop.style.transformOrigin = "";
    pop.setAttribute("data-pc-pos", "1");
    requestAnimationFrame(function () {
      var rect = pop.getBoundingClientRect();
      var pw = Math.max(220, rect.width || 272);
      var ph = Math.max(120, rect.height || 310);
      var vw = Math.max(360, window.innerWidth || 1280);
      var vh = Math.max(320, window.innerHeight || 800);
      var x = clientX;
      var y = clientY;
      if (anchorEl && anchorEl.getBoundingClientRect) {
        var ar = anchorEl.getBoundingClientRect();
        x = Math.round(ar.left + ar.width * 0.5 - pw * 0.5);
        y = Math.round(ar.top - ph - 10);
        if (y < 52) y = Math.round(ar.bottom + 10);
      }
      x = Math.max(12, Math.min(x, vw - pw - 12));
      y = Math.max(50, Math.min(y, vh - ph - 14));
      pop.style.left = x + "px";
      pop.style.top = y + "px";
    });
  }

  function openPcBottomRightEqPopover() {
    document.getElementById("sheet-toggle-eq-btn")?.click();
    var anchorEqPopover = function () {
      if (!document.body || !document.body.classList.contains("lgmp-pc-mode") || _immersiveActive) return;
      var pop = document.getElementById("liquid-context-popover") || document.getElementById("ctx-menu-popover");
      if (!pop) return;
      var eqBtn = document.getElementById("lgmp-pc-p-eq");
      var vw = Math.max(700, window.innerWidth || 1440);
      var rightPx = 20;
      if (eqBtn && eqBtn.getBoundingClientRect) {
        var er = eqBtn.getBoundingClientRect();
        if (er.width > 0) {
          rightPx = Math.max(18, Math.min(vw - 304, Math.round(vw - er.right - 4)));
        }
      }
      pop.classList.add("pc-eq-anchored");
      pop.setAttribute("data-pc-pos", "eq");
      pop.style.left = "auto";
      pop.style.top = "auto";
      pop.style.right = rightPx + "px";
      pop.style.bottom = "86px";
      pop.style.transformOrigin = "bottom right";
    };
    anchorEqPopover();
    requestAnimationFrame(anchorEqPopover);
    setTimeout(anchorEqPopover, 28);
  }

  function syncPcQualityAndTimerPills() {
    var hooks = window.__lgmpPcBridgeHooks;
    var qBtn = document.getElementById("lgmp-pc-p-quality");
    if (qBtn) {
      var qLabel = "";
      if (hooks && typeof hooks.getQualityLabel === "function") {
        try { qLabel = String(hooks.getQualityLabel() || "").trim(); } catch (_) {}
      }
      if (!qLabel) {
        var actQ = document.querySelector("#ncm-quality-pills .active");
        qLabel = actQ ? String(actQ.textContent || "").trim() : "极高";
      }
      if (!qLabel) qLabel = "极高";
      if (qBtn.textContent !== qLabel) qBtn.textContent = qLabel;
      var isLossless = /无损|FLAC|Hi-Res/i.test(qLabel);
      qBtn.classList.toggle("is-lossless", isLossless);
    }

    var tBtn = document.getElementById("lgmp-pc-p-timer");
    if (tBtn) {
      var tLabel = "";
      if (hooks && typeof hooks.getSpeedSleepLabel === "function") {
        try { tLabel = String(hooks.getSpeedSleepLabel() || "").trim(); } catch (_) {}
      }
      if (!tLabel) {
        var spTag = document.getElementById("np-more-speed-tag");
        var spTxt = spTag ? String(spTag.textContent || "").trim() : "";
        var slBtn = document.getElementById("np-sleep-timer-btn");
        var slActive = Boolean(slBtn && slBtn.classList.contains("active"));
        if (spTxt && spTxt !== "1.0x" && spTxt !== "1x") {
          tLabel = spTxt;
        } else if (slActive && slBtn.title && /\d+/.test(slBtn.title)) {
          var mm = slBtn.title.match(/\d+\s*(分钟|min|m|:)/i);
          tLabel = mm ? mm[0] : "定时中";
        } else {
          tLabel = "1.0x";
        }
      }
      if (tBtn.textContent !== tLabel) tBtn.textContent = tLabel;
      var isCustomTimer = Boolean(tLabel && tLabel !== "1.0x" && tLabel !== "倍速/定时");
      tBtn.classList.toggle("active", isCustomTimer);
    }

    syncPcSpatialDspVisuals();
  }

  function syncPcSpatialDspVisuals() {
    try {
      var spMode = "clean";
      var dspApi = window.__lgmpSpatialDsp;
      if (dspApi && typeof dspApi.getMode === "function") {
        spMode = String(dspApi.getMode() || "clean").trim() || "clean";
      } else {
        try { spMode = String(localStorage.getItem("lg_spatial_dsp_v1") || "clean").trim() || "clean"; } catch (_) {}
      }
      var modeLabels = {
        clean: "",
        studio: "录音棚",
        vinyl: "黑胶",
        hall: "音乐厅",
        vocal: "深夜人声"
      };
      var spLabel = modeLabels[spMode] !== undefined ? modeLabels[spMode] : "";
      if (!spLabel && spMode !== "clean" && dspApi && typeof dspApi.getModes === "function") {
        var mList = dspApi.getModes();
        if (Array.isArray(mList)) {
          for (var i = 0; i < mList.length; i++) {
            if (mList[i] && (mList[i].id === spMode || mList[i].key === spMode)) {
              spLabel = String(mList[i].shortLabel || mList[i].label || mList[i].name || spMode);
              break;
            }
          }
        }
      }
      var isSpatialActive = Boolean(spMode && spMode !== "clean" && spLabel);
      var eqBtn = document.getElementById("lgmp-pc-p-eq");
      if (eqBtn) {
        eqBtn.classList.toggle("active", isSpatialActive);
        eqBtn.classList.toggle("has-spatial", isSpatialActive);
        if (isSpatialActive) eqBtn.setAttribute("data-spatial-mode", spMode);
        else eqBtn.removeAttribute("data-spatial-mode");
        eqBtn.title = isSpatialActive
          ? ("声学空间：" + spLabel + "（点击调节声场与均衡器）")
          : "声学均衡器与声学空间";
      }
      var immEqBtn = document.getElementById("lgmp-imm-eq-btn");
      if (immEqBtn) {
        immEqBtn.classList.toggle("active", isSpatialActive);
        immEqBtn.classList.toggle("has-spatial", isSpatialActive);
        immEqBtn.title = isSpatialActive ? ("声学空间：" + spLabel) : "声学均衡器与声学空间";
      }
      var spBadge = document.getElementById("lgmp-pc-spatial-badge");
      if (spBadge) {
        if (isSpatialActive) {
          if (spBadge.textContent !== spLabel) spBadge.textContent = spLabel;
          spBadge.style.display = "inline-flex";
          spBadge.title = "声学空间：" + spLabel + "（点击切换）";
        } else {
          spBadge.style.display = "none";
        }
      }
    } catch (_) {}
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
      if (!npOpen && _immersiveActive && typeof _immSetActiveFn === "function") {
        _immSetActiveFn(false, false);
      }
      if (_immersiveActive && typeof _immSyncUiHook === "function") {
        _immSyncUiHook();
      }

      var pldOpen = Boolean(document.getElementById("playlist-detail-page")?.classList.contains("open"));
      var drawerOpen = Boolean(document.getElementById("profile-tools-drawer")?.classList.contains("open"));
      recordPcNavHistoryIfChanged();
      syncPcNavHistoryButtons(pldOpen, drawerOpen);
      syncPcThemeChrome(false);
      syncPcQualityAndTimerPills();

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
          btn.dataset.plIdx = String(entry.idx);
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
            _lastOpenedPldRowIdx = entry.idx;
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

      if (_immersiveActive && !_isSeekingImmBar) {
        var iFill = document.getElementById("lgmp-imm-seek-fill");
        var iCur = document.getElementById("lgmp-imm-cur-time");
        var iDur = document.getElementById("lgmp-imm-dur-time");
        if (iFill) iFill.style.width = (ratio * 100).toFixed(2) + "%";
        if (iCur) iCur.textContent = fmtMs(curMs);
        if (iDur) iDur.textContent = fmtMs(durMs);
      }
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

        '<div class="pc-side-section pc-side-section-row">' +
          '<span>我的歌单</span>' +
          '<button type="button" class="pc-side-add-btn pc-side-import-pl-btn" id="lgmp-pc-import-pl-btn" title="通过分享链接一键导入网易云 / QQ / 酷狗歌单">+ 导入歌单</button>' +
        '</div>' +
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
      if (hasWebViewHost()) {
        postHost({ type: "pickLocalFiles" });
      } else {
        document.getElementById("audio-file-input")?.click();
      }
    });
    document.getElementById("lgmp-pc-import-folder").addEventListener("click", function () {
      postHost({ type: "scanLocalFolder" });
    });
    document.getElementById("lgmp-pc-import-pl-btn").addEventListener("click", function (ev) {
      ev.stopPropagation();
      openExternalPlaylistImportModal();
    });
    document.getElementById("lgmp-pc-settings-btn").addEventListener("click", function () {
      closePlaylistDetail();
      document.getElementById("prof-q-connect")?.click();
      setTimeout(syncPcPlayerBarVisuals, 40);
    });

    // Immediately intercept mobile local-file & scan buttons on DOMContentLoaded (0ms flash, native C# persistent paths!)
    var interceptLocalFilePick = function (btnId) {
      var b = document.getElementById(btnId);
      if (!b) return;
      b.addEventListener("click", function (ev) {
        if (!hasWebViewHost()) return;
        ev.stopImmediatePropagation();
        ev.preventDefault();
        postHost({ type: "pickLocalFiles" });
      }, true);
    };
    interceptLocalFilePick("quick-import-btn");
    interceptLocalFilePick("lib-import-local-btn");

    var scanBtnNow = document.getElementById("lib-scan-device-btn");
    if (scanBtnNow) {
      var scanLblNow = scanBtnNow.querySelector(".quick-tile-label, span:last-child");
      if (scanLblNow) scanLblNow.textContent = "导入文件夹";
      scanBtnNow.addEventListener("click", function (ev) {
        ev.stopImmediatePropagation();
        ev.preventDefault();
        postHost({ type: "scanLocalFolder" });
      }, true);
    }

    // Inject 3rd Quick Action Card (#lgmp-pc-url-pl-card: One-Click External Playlist URL Import) in Library
    var quickTilesRow = document.querySelector("#view-library .quick-tiles-row");
    if (quickTilesRow && !document.getElementById("lgmp-pc-url-pl-card")) {
      var urlPlCard = document.createElement("div");
      urlPlCard.className = "quick-tile-box glass-surface-card";
      urlPlCard.id = "lgmp-pc-url-pl-card";
      urlPlCard.title = "支持网易云 / QQ音乐 / 酷狗公开歌单分享链接或 ID 一键导入";
      urlPlCard.innerHTML =
        '<div class="quick-tile-icon">' +
          '<svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M10 13a5 5 0 0 0 7.54.54l3-3a5 5 0 0 0-7.07-7.07l-1.72 1.71"/><path d="M14 11a5 5 0 0 0-7.54-.54l-3 3a5 5 0 0 0 7.07 7.07l1.71-1.71"/></svg>' +
        '</div>' +
        '<span class="quick-tile-label">链接导入歌单</span>';
      urlPlCard.addEventListener("click", function (ev) {
        ev.stopPropagation();
        openExternalPlaylistImportModal();
      });
      quickTilesRow.appendChild(urlPlCard);
    }

    // Inject PC Library Platform Filter & Batch Play Bar (#lgmp-pc-lib-filterbar) right above #track-list-container
    var trackListContainerEl = document.getElementById("track-list-container");
    if (trackListContainerEl && trackListContainerEl.parentNode && !document.getElementById("lgmp-pc-lib-filterbar")) {
      var libFilterBar = document.createElement("div");
      libFilterBar.id = "lgmp-pc-lib-filterbar";
      libFilterBar.className = "pc-lib-filterbar";
      libFilterBar.innerHTML =
        '<button type="button" class="pc-lib-playall pc-lib-playall-btn" id="lgmp-pc-lib-playall" title="播放当前筛选列表全部歌曲">' +
          '<svg width="11" height="11" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><polygon points="6 4 20 12 6 20 6 4"/></svg>' +
          '<span>播放全部</span>' +
        '</button>' +
        '<div class="pc-lib-chips" role="tablist" aria-label="音源平台筛选">' +
          '<button type="button" class="pc-lib-chip active" data-plat="all">全部</button>' +
          '<button type="button" class="pc-lib-chip" data-plat="local">本地音乐</button>' +
          '<button type="button" class="pc-lib-chip" data-plat="netease">网易云</button>' +
          '<button type="button" class="pc-lib-chip" data-plat="qq">QQ</button>' +
          '<button type="button" class="pc-lib-chip" data-plat="kugou">酷狗</button>' +
        '</div>';
      trackListContainerEl.parentNode.insertBefore(libFilterBar, trackListContainerEl);

      var detectTrackItemPlatform = function (rowEl) {
        var idx = parseInt(rowEl.getAttribute("data-track-idx") || "-1", 10);
        var list = Array.isArray(window._lastRenderedLibrarySongs) ? window._lastRenderedLibrarySongs : null;
        var tr = (list && idx >= 0 && idx < list.length) ? list[idx] : null;
        if (tr) {
          if (tr.platform === "qq") return "qq";
          if (tr.platform === "kugou") return "kugou";
          if (tr.platform === "netease" || tr.ncmId) return "netease";
          return "local";
        }
        if (rowEl.querySelector(".plat-qq")) return "qq";
        if (rowEl.querySelector(".plat-kugou")) return "kugou";
        if (rowEl.querySelector(".plat-netease")) return "netease";
        return "local";
      };

      var applyPcLibPlatformFilter = function () {
        var isTrackTabHidden = (trackListContainerEl.style && trackListContainerEl.style.display === "none");
        var rows = trackListContainerEl.querySelectorAll(".track-item");
        if (isTrackTabHidden || rows.length === 0) {
          libFilterBar.style.display = "none";
          return;
        }
        libFilterBar.style.display = "";
        for (var ri = 0; ri < rows.length; ri++) {
          var row = rows[ri];
          if (_pcActiveLibFilter === "all") {
            if (row.style.display !== "") row.style.display = "";
          } else {
            var rPlat = detectTrackItemPlatform(row);
            var wantShow = (rPlat === _pcActiveLibFilter);
            var targetDisp = wantShow ? "" : "none";
            if (row.style.display !== targetDisp) row.style.display = targetDisp;
          }
        }
      };

      libFilterBar.querySelectorAll(".pc-lib-chip").forEach(function (chip) {
        chip.addEventListener("click", function () {
          _pcActiveLibFilter = chip.getAttribute("data-plat") || "all";
          libFilterBar.querySelectorAll(".pc-lib-chip").forEach(function (c) {
            c.classList.toggle("active", c === chip);
          });
          applyPcLibPlatformFilter();
        });
      });

      document.getElementById("lgmp-pc-lib-playall").addEventListener("click", function () {
        var rows = trackListContainerEl.querySelectorAll(".track-item");
        for (var i = 0; i < rows.length; i++) {
          if (rows[i].style.display !== "none") {
            if (rows[i].classList.contains("current")) {
              if (!isCurrentlyPlayingLive() && typeof window.__nativeMediaAction === "function") {
                window.__nativeMediaAction("play");
              }
            } else {
              rows[i].click();
            }
            return;
          }
        }
        var hb = document.getElementById("heartbeat-mode-btn");
        if (hb) hb.click();
        else if (typeof window.__nativeMediaAction === "function") window.__nativeMediaAction("play");
      });

      try {
        new MutationObserver(function () {
          applyPcLibPlatformFilter();
        }).observe(trackListContainerEl, { childList: true, attributes: true, attributeFilter: ["style"] });
      } catch (_) {}
      applyPcLibPlatformFilter();
    }

    // 3. PC Top Bar (Back + Forward + Search + Theme Toggle + Shortcuts ? + Drag + Window Controls)
    var topbar = document.createElement("header");
    topbar.id = "lgmp-pc-topbar";
    topbar.innerHTML =
      '<div class="pc-top-left">' +
        '<button type="button" class="pc-back-btn" id="lgmp-pc-back-btn" title="后退 (鼠标侧键)" disabled>' +
          '<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"><polyline points="15 18 9 12 15 6"/></svg>' +
        '</button>' +
        '<button type="button" class="pc-back-btn pc-fwd-btn" id="lgmp-pc-fwd-btn" title="前进 (鼠标侧键)" disabled>' +
          '<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"><polyline points="9 18 15 12 9 6"/></svg>' +
        '</button>' +
        '<div class="pc-search-box" id="lgmp-pc-search-box">' +
          '<svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round"><circle cx="11" cy="11" r="7"/><line x1="20" y1="20" x2="16.2" y2="16.2"/></svg>' +
          '<input type="search" id="lgmp-pc-search-input" placeholder="搜索歌曲、歌手、歌单... (Ctrl+F)" autocomplete="off" />' +
        '</div>' +
        '<button type="button" class="pc-back-btn pc-top-tool-btn" id="lgmp-pc-theme-btn" title="切换浅色 / 深海暗色主题">' +
          '<svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round"><path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z"/></svg>' +
        '</button>' +
        '<button type="button" class="pc-back-btn pc-top-tool-btn" id="lgmp-pc-shortcuts-btn" title="键盘快捷键速查 (?)">' +
          '<svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="9.5"/><path d="M9.3 9.2a2.7 2.7 0 0 1 5.2.9c0 1.8-2.5 2.3-2.5 3.8"/><circle cx="12" cy="17.2" r="0.9" fill="currentColor" stroke="none"/></svg>' +
        '</button>' +
      '</div>' +
      '<div class="pc-top-drag-spacer" id="lgmp-pc-top-drag"></div>' +
      getWinControlsHtml("lgmp-pc-wbtn");
    document.body.appendChild(topbar);
    bindDragElement(topbar);
    bindWinControlButtons("lgmp-pc-wbtn");

    document.getElementById("lgmp-pc-back-btn").addEventListener("click", function () {
      navigatePcHistory(-1);
    });
    document.getElementById("lgmp-pc-fwd-btn").addEventListener("click", function () {
      navigatePcHistory(1);
    });
    document.getElementById("lgmp-pc-theme-btn").addEventListener("click", function () {
      if (window.__lgmpTheme && typeof window.__lgmpTheme.toggle === "function") {
        window.__lgmpTheme.toggle();
      } else {
        var nextT = getActiveThemeName() === "navy" ? "light" : "navy";
        if (nextT === "navy") {
          document.documentElement.setAttribute("data-theme", "navy");
          document.body.setAttribute("data-theme", "navy");
        } else {
          document.documentElement.removeAttribute("data-theme");
          document.body.removeAttribute("data-theme");
        }
        try { localStorage.setItem("lg_theme_v1", nextT); } catch (_) {}
      }
      syncPcThemeChrome(true);
    });
    document.getElementById("lgmp-pc-shortcuts-btn").addEventListener("click", function () {
      if (typeof _toggleShortcutsModalFn === "function") _toggleShortcutsModalFn();
    });

    // Observe data-theme changes triggered anywhere in web core so host chrome & theme icon stay 100% synced
    try {
      var themeMo = new MutationObserver(function () { syncPcThemeChrome(false); });
      if (document.documentElement) themeMo.observe(document.documentElement, { attributes: true, attributeFilter: ["data-theme"] });
      if (document.body) themeMo.observe(document.body, { attributes: true, attributeFilter: ["data-theme"] });
    } catch (_) {}

    // Support mouse XButton1 (3 = Back) & XButton2 (4 = Forward) view navigation
    window.addEventListener("mouseup", function (e) {
      if (e.button === 3) {
        e.preventDefault();
        navigatePcHistory(-1);
      } else if (e.button === 4) {
        e.preventDefault();
        navigatePcHistory(1);
      }
    }, true);
    window.addEventListener("auxclick", function (e) {
      if (e.button === 3 || e.button === 4) e.preventDefault();
    }, true);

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
            '<div class="pc-p-title-row">' +
              '<div class="pc-p-title" id="lgmp-pc-p-title">LGMP</div>' +
              '<span class="pc-spatial-badge" id="lgmp-pc-spatial-badge" style="display:none;cursor:pointer;"></span>' +
            '</div>' +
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
          '<button type="button" class="pc-quality-pill" id="lgmp-pc-p-quality" title="切换在线播放音质">极高</button>' +
          '<button type="button" class="pc-timer-pill" id="lgmp-pc-p-timer" title="播放倍速与睡眠定时">1.0x</button>' +
          '<button type="button" class="pc-icon-btn" id="lgmp-pc-p-immersive" title="沉浸播放模式 (I)">' +
            '<svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 3l1.9 4.6L18.5 9.5l-4.6 1.9L12 16l-1.9-4.6L5.5 9.5l4.6-1.9L12 3z"/><path d="M19 15l.9 2.1L22 18l-2.1.9L19 21l-.9-2.1L16 18l2.1-.9L19 15z"/></svg>' +
          '</button>' +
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
    document.getElementById("lgmp-pc-spatial-badge").addEventListener("click", function (ev) {
      ev.stopPropagation();
      openPcBottomRightEqPopover();
    });
    window.addEventListener("lgmp:spatial-dsp-change", syncPcSpatialDspVisuals);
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
    document.getElementById("lgmp-pc-p-quality").addEventListener("click", function (ev) {
      ev.stopPropagation();
      var qBtn = document.getElementById("lgmp-pc-p-quality");
      var hooks = window.__lgmpPcBridgeHooks;
      if (hooks && typeof hooks.openQualityMenu === "function") {
        hooks.openQualityMenu(qBtn);
        setTimeout(syncPcQualityAndTimerPills, 60);
      } else {
        document.getElementById("np-more-btn")?.click();
        positionContextPopoverSmart(ev.clientX, ev.clientY, qBtn);
      }
    });
    document.getElementById("lgmp-pc-p-timer").addEventListener("click", function (ev) {
      ev.stopPropagation();
      var tBtn = document.getElementById("lgmp-pc-p-timer");
      var hooks = window.__lgmpPcBridgeHooks;
      if (hooks && typeof hooks.openSpeedSleepMenu === "function") {
        hooks.openSpeedSleepMenu(tBtn);
        setTimeout(syncPcQualityAndTimerPills, 60);
      } else {
        document.getElementById("np-sleep-timer-btn")?.click();
      }
    });
    // Open 5-Band EQ Popover anchored cleanly above bottom-right #lgmp-pc-p-eq (never covering bottom-left track title!)
    document.getElementById("lgmp-pc-p-eq").addEventListener("click", function (ev) {
      ev.stopPropagation();
      openPcBottomRightEqPopover();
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

    // Shared Seek Hover Time + Lyric Preview Tooltip (.pc-seek-tooltip) & Volume Wheel Micro-Adjust
    var seekTooltipEl = document.createElement("div");
    seekTooltipEl.id = "lgmp-pc-seek-tooltip";
    seekTooltipEl.className = "pc-seek-tooltip";
    seekTooltipEl.setAttribute("aria-hidden", "true");
    document.body.appendChild(seekTooltipEl);
    var _volHintTimer = null;

    function showPcFloatingTooltip(text, clientX, topY) {
      if (!seekTooltipEl || !text) return;
      if (seekTooltipEl.textContent !== text) seekTooltipEl.textContent = text;
      var vw = Math.max(360, window.innerWidth || 1280);
      var clampedX = Math.max(58, Math.min(vw - 58, Math.round(clientX)));
      var clampedY = Math.max(18, Math.round(topY));
      seekTooltipEl.style.left = clampedX + "px";
      seekTooltipEl.style.top = clampedY + "px";
      seekTooltipEl.classList.add("show", "visible", "active");
    }

    function hidePcFloatingTooltip() {
      if (!seekTooltipEl) return;
      seekTooltipEl.classList.remove("show", "visible", "active");
    }

    function peekLyricSnippetForHover(sec) {
      try {
        var hooks = window.__lgmpPcBridgeHooks;
        if (hooks && typeof hooks.peekLyricAtSec === "function") {
          var hTxt = String(hooks.peekLyricAtSec(sec) || "").trim();
          if (hTxt) return hTxt.length > 22 ? (hTxt.slice(0, 21) + "…") : hTxt;
        }
        var tel = window.__lgmpAudioTelemetry;
        var p = tel && typeof tel.getActiveLyricsPayload === "function" ? tel.getActiveLyricsPayload() : null;
        var arr = p && !p.isUnsynced && Array.isArray(p.lyrics) ? p.lyrics : null;
        if (arr && arr.length > 0) {
          var hit = "";
          for (var i = 0; i < arr.length; i++) {
            var lt = Number(arr[i] && arr[i].time);
            if (isFinite(lt) && lt <= sec + 0.05) {
              var tx = String(arr[i].text || "").trim();
              if (tx) hit = tx;
            } else if (isFinite(lt) && lt > sec + 0.05) {
              break;
            }
          }
          if (hit) return hit.length > 22 ? (hit.slice(0, 21) + "…") : hit;
        }
      } catch (_) {}
      return "";
    }

    function bindPcSeekTooltip(barEl, getDurFn) {
      if (!barEl) return;
      var updateHoverTip = function (e) {
        var dur = getDurFn();
        if (dur <= 0) {
          hidePcFloatingTooltip();
          return;
        }
        if (_volHintTimer) { clearTimeout(_volHintTimer); _volHintTimer = null; }
        var r = barEl.getBoundingClientRect();
        var ratio = Math.max(0, Math.min(1, (e.clientX - r.left) / Math.max(1, r.width)));
        var targetMs = ratio * dur;
        var tStr = fmtMs(targetMs);
        var lyr = peekLyricSnippetForHover(targetMs * 0.001);
        var label = lyr ? (tStr + " · " + lyr) : tStr;
        showPcFloatingTooltip(label, e.clientX, r.top - 10);
      };
      barEl.addEventListener("pointermove", updateHoverTip);
      barEl.addEventListener("pointerenter", updateHoverTip);
      barEl.addEventListener("pointerleave", function () {
        if (!_volHintTimer) hidePcFloatingTooltip();
      });
    }
    _bindSeekTooltipFn = bindPcSeekTooltip;
    bindPcSeekTooltip(seekWrap, getActiveDurMs);

    function bindPcVolumeWheel(groupEl) {
      if (!groupEl) return;
      groupEl.addEventListener("wheel", function (e) {
        e.preventDefault();
        e.stopPropagation();
        var delta = e.deltaY < 0 ? 0.05 : -0.05;
        window.__lgmpAdjustVolume(delta);
        var curVal = Math.round(parseFloat(document.getElementById("np-volume-range")?.value || pcVolSlider.value || "88"));
        var r = groupEl.getBoundingClientRect();
        showPcFloatingTooltip("音量 " + curVal + "%", r.left + r.width * 0.5, r.top - 10);
        if (_volHintTimer) clearTimeout(_volHintTimer);
        _volHintTimer = setTimeout(function () {
          _volHintTimer = null;
          hidePcFloatingTooltip();
        }, 850);
      }, { passive: false });
    }
    _bindVolumeWheelFn = bindPcVolumeWheel;
    bindPcVolumeWheel(playerbar.querySelector(".pc-vol-group"));

    // PC Native Right-Click Context Menu Delegation (songs, queue, roam history, profile & sidebar playlists)
    document.addEventListener("contextmenu", function (e) {
      if (!document.body || !document.body.classList.contains("lgmp-pc-mode")) return;
      var tgt = e.target;
      if (!tgt || !tgt.closest) return;
      if (tgt.closest("input, textarea, [contenteditable='true']")) return;

      var sidePlBtn = tgt.closest(".pc-side-pl-item");
      if (sidePlBtn) {
        e.preventDefault();
        var plIdx = parseInt(sidePlBtn.dataset.plIdx || "-1", 10);
        var allPlRows = document.querySelectorAll("#profile-playlists-list .profile-pl-row");
        var mappedRow = (plIdx >= 0 && allPlRows[plIdx]) ? allPlRows[plIdx] : null;
        if (mappedRow) {
          var hooksSide = window.__lgmpPcBridgeHooks;
          if (hooksSide && typeof hooksSide.openContextForDomNode === "function" && hooksSide.openContextForDomNode(mappedRow, e.clientX, e.clientY)) {
            return;
          }
          var morePl = mappedRow.querySelector("button, [class*='more']");
          if (morePl) {
            morePl.click();
            positionContextPopoverSmart(e.clientX, e.clientY, null);
          }
        }
        return;
      }

      var row = tgt.closest(".track-item, .pld-track-row, .queue-row, .roam-hist-item, .profile-pl-row, .playlist-search-row");
      if (!row) return;
      e.preventDefault();
      var hooks = window.__lgmpPcBridgeHooks;
      if (hooks && typeof hooks.openContextForDomNode === "function") {
        if (hooks.openContextForDomNode(row, e.clientX, e.clientY)) return;
      }
      var moreBtn = row.querySelector(".track-more-btn, .pld-row-more, .queue-more-btn, .profile-pl-more-btn, [class*='more-btn'], button[aria-label*='更多'], button[title*='更多']");
      if (moreBtn) {
        moreBtn.click();
        positionContextPopoverSmart(e.clientX, e.clientY, null);
      }
    });

    // Shift-free Horizontal Mouse Wheel Scrolling (#lib-artists-scroll, #hot-search-tags-row, .album-square-scroll)
    document.addEventListener("wheel", function (e) {
      if (e.shiftKey || e.ctrlKey || Math.abs(e.deltaY) <= Math.abs(e.deltaX)) return;
      var t = e.target;
      if (!t || !t.closest) return;
      var hScroll = t.closest("#lib-artists-scroll, #hot-search-tags-row, .album-square-scroll");
      if (!hScroll) return;
      if (hScroll.scrollWidth > hScroll.clientWidth + 4) {
        e.preventDefault();
        hScroll.scrollLeft += e.deltaY;
      }
    }, { passive: false });

    // Coverflow Hover Left / Right Flip Arrows (.pc-cf-arrow)
    var cfStage = document.querySelector(".coverflow-stage");
    if (cfStage && !document.getElementById("lgmp-pc-cf-prev")) {
      var stepCoverFlowBy = function (dir) {
        var cfTrack = document.getElementById("coverflow-track");
        if (!cfTrack) return;
        var item = cfTrack.querySelector(".cf-item");
        if (item) {
          item.dispatchEvent(new KeyboardEvent("keydown", {
            key: dir < 0 ? "ArrowLeft" : "ArrowRight",
            bubbles: true,
            cancelable: true
          }));
        } else {
          cfTrack.dispatchEvent(new WheelEvent("wheel", {
            deltaX: dir * 260,
            bubbles: true,
            cancelable: true
          }));
        }
      };
      var cfPrev = document.createElement("button");
      cfPrev.type = "button";
      cfPrev.id = "lgmp-pc-cf-prev";
      cfPrev.className = "pc-cf-arrow prev pc-cf-prev";
      cfPrev.setAttribute("data-dir", "prev");
      cfPrev.title = "上一张推荐歌单";
      cfPrev.setAttribute("aria-label", "上一张推荐歌单");
      cfPrev.innerHTML = '<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"><polyline points="15 18 9 12 15 6"/></svg>';
      cfPrev.addEventListener("click", function (ev) { ev.stopPropagation(); stepCoverFlowBy(-1); });

      var cfNext = document.createElement("button");
      cfNext.type = "button";
      cfNext.id = "lgmp-pc-cf-next";
      cfNext.className = "pc-cf-arrow next pc-cf-next";
      cfNext.setAttribute("data-dir", "next");
      cfNext.title = "下一张推荐歌单";
      cfNext.setAttribute("aria-label", "下一张推荐歌单");
      cfNext.innerHTML = '<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"><polyline points="9 18 15 12 9 6"/></svg>';
      cfNext.addEventListener("click", function (ev) { ev.stopPropagation(); stepCoverFlowBy(1); });

      cfStage.appendChild(cfPrev);
      cfStage.appendChild(cfNext);
    }

    // 5. Drag & drop audio files onto window
    var dropEl = document.createElement("div");
    dropEl.id = "lgmp-drop-overlay";
    dropEl.innerHTML =
      '<div class="lgmp-drop-card">' +
        '<div class="lgmp-drop-title">松开即可导入本地音乐或文件夹</div>' +
        '<div class="lgmp-drop-sub">支持直接拖入音乐文件夹、MP3 / FLAC / WAV / M4A / OGG / AAC 音频与 LRC 歌词</div>' +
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
        if (window.chrome && window.chrome.webview && typeof window.chrome.webview.postMessageWithAdditionalObjects === "function") {
          window.chrome.webview.postMessageWithAdditionalObjects({ type: "droppedFiles" }, Array.from(e.dataTransfer.files));
          return;
        }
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

      syncPcThemeChrome(true);
      syncPcPlayerBarVisuals();
      syncSidebarPlaylists();
      syncSeekProgress();
      postHost({ type: "ready" });

      // Hydrate persistent local library tracks & embedded artwork from C# LocalServer (/__win/local_library)
      var hydrateDesktopLocalLibrary = function (attempt) {
        fetch("/__win/local_library")
          .then(function (r) { return r.ok ? r.json() : null; })
          .then(function (data) {
            if (!data || !Array.isArray(data.tracks) || !data.tracks.length) return;
            if (typeof window.__lgmpHydrateDesktopLocalTracks === "function") {
              window.__lgmpHydrateDesktopLocalTracks(data.tracks);
            } else if (attempt < 3) {
              setTimeout(function () { hydrateDesktopLocalLibrary(attempt + 1); }, 450);
            } else if (typeof window.onAndroidLocalTracksScanned === "function") {
              window.onAndroidLocalTracksScanned(JSON.stringify(data.tracks));
            }
          })
          .catch(function () {});
      };
      hydrateDesktopLocalLibrary(0);
    }, 320);

    // Smooth 150ms seek bar sync + 300ms UI/playlist sync (zero background CPU spin when window is hidden/minimized!)
    setInterval(function () {
      if (document.hidden) return;
      syncSeekProgress();
    }, 150);
    setInterval(function () {
      if (document.hidden) return;
      syncPcPlayerBarVisuals();
      syncSidebarPlaylists();
    }, 300);
    document.addEventListener("visibilitychange", function () {
      if (!document.hidden) {
        syncSeekProgress();
        syncPcPlayerBarVisuals();
        syncSidebarPlaylists();
      }
    });

    // 7. PC Now Playing Immersive Stage Mode (Hardware-Accelerated WebGL2 4-World GPU Engine + AMLL DOF Lyrics)
    (function initPcImmersiveMode() {
      var npSheet = document.getElementById("now-playing-sheet");
      if (!npSheet) return;

      // Inject "沉浸" entry pill button right into Now Playing top actions bar
      var npTopActions = npSheet.querySelector(".np-top-actions");
      if (npTopActions && !document.getElementById("lgmp-np-immersive-btn")) {
        var entryBtn = document.createElement("button");
        entryBtn.type = "button";
        entryBtn.id = "lgmp-np-immersive-btn";
        entryBtn.className = "lgmp-np-imm-entry-btn";
        entryBtn.title = "开启 WebGL2 沉浸舞台 (I)";
        entryBtn.innerHTML =
          '<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round"><path d="M12 3l1.9 4.6L18.5 9.5l-4.6 1.9L12 16l-1.9-4.6L5.5 9.5l4.6-1.9L12 3z"/><path d="M19 15l.9 2.1L22 18l-2.1.9L19 21l-.9-2.1L16 18l2.1-.9L19 15z"/></svg>' +
          '<span>沉浸</span>';
        npTopActions.insertBefore(entryBtn, npTopActions.firstChild);
        entryBtn.addEventListener("click", function (ev) {
          ev.stopPropagation();
          setImmersiveActive(true);
        });
      }

      // Mount full-viewport WebGL2 canvas + 2.39:1 optical vignette + 3D Kinetic Lyric MV Stage inside #now-playing-sheet
      var immCanvas = document.createElement("canvas");
      immCanvas.id = "lgmp-imm-canvas";
      immCanvas.setAttribute("aria-hidden", "true");
      npSheet.insertBefore(immCanvas, npSheet.firstChild);

      var immVig = document.createElement("div");
      immVig.id = "lgmp-imm-vignette";
      immVig.setAttribute("aria-hidden", "true");
      npSheet.insertBefore(immVig, immCanvas.nextSibling);

      var mvStage = document.createElement("div");
      mvStage.id = "lgmp-mv-stage";
      mvStage.innerHTML =
        '<div class="mv-lyric-layer" id="lgmp-mv-lyric-layer">' +
          '<div class="mv-echo-backdrop" id="lgmp-mv-echo" aria-hidden="true"></div>' +
          '<div class="mv-memory-layer" id="lgmp-mv-memory" aria-hidden="true"></div>' +
          '<div class="mv-outgoing-ghost" id="lgmp-mv-outgoing" aria-hidden="true"></div>' +
          '<div class="mv-focal-shot" id="lgmp-mv-shot"></div>' +
          '<div class="mv-next-preview mv-next-horizon" id="lgmp-mv-next" aria-hidden="true"></div>' +
        '</div>' +
        '<div class="mv-interlude-dots" id="lgmp-mv-interlude-dots" aria-hidden="true"><i></i><i></i><i></i></div>' +
        '<svg id="lgmp-imm-acoustic-silk" class="imm-acoustic-silk" viewBox="0 0 600 40" preserveAspectRatio="none" aria-hidden="true">' +
          '<path class="imm-silk-sub" d="M 0 20 L 600 20" fill="none" stroke="rgba(255,255,255,0.18)" stroke-width="1" stroke-linecap="round"/>' +
          '<path class="imm-silk-main" d="M 0 20 L 600 20" fill="none" stroke="var(--imm-wave-crest, rgba(240,248,255,0.56))" stroke-width="1.35" stroke-linecap="round"/>' +
        '</svg>' +
        '<div class="imm-letterbox-frame" id="lgmp-imm-letterbox-frame" aria-hidden="true">' +
          '<div class="imm-scope-bar imm-scope-top">' +
            '<span class="imm-scope-meta">ANAMORPHIC 2.39:1 · 24FPS</span>' +
            '<span class="imm-scope-meta" id="lgmp-imm-scope-scene">SCENE 01</span>' +
          '</div>' +
          '<div class="imm-scope-bar imm-scope-bot">' +
            '<span class="imm-scope-meta">CHIAROSCURO CINEMA</span>' +
            '<span class="imm-scope-meta" id="lgmp-imm-scope-tc">00:00:00</span>' +
          '</div>' +
        '</div>' +
        '<div class="mv-cinema-trans" id="lgmp-mv-cinema-trans"></div>' +
        '<div class="mv-pure-emblem" id="lgmp-mv-pure-emblem">' +
          '<div class="mv-credits-kicker" id="lgmp-mv-pure-kicker">OFFICIAL LYRIC THEATRE</div>' +
          '<div class="mv-credits-title" id="lgmp-mv-pure-title">LGMP</div>' +
          '<div class="mv-credits-rule"></div>' +
          '<svg class="mv-orn-wave mv-credits-wave" width="168" height="24" viewBox="0 0 168 32" aria-hidden="true"><path d="M 0 16 L 168 16"/></svg>' +
          '<div class="mv-credits-sub" id="lgmp-mv-pure-sub">准备就绪</div>' +
        '</div>';
      npSheet.insertBefore(mvStage, immVig.nextSibling);

      // Minimalist 1.4s Translucent Stage Micro-OSD Pill (#lgmp-imm-osd-pill)
      var immOsdPill = document.createElement("div");
      immOsdPill.id = "lgmp-imm-osd-pill";
      immOsdPill.className = "imm-osd-pill";
      immOsdPill.setAttribute("aria-live", "polite");
      npSheet.appendChild(immOsdPill);
      var _immOsdTimer = null;
      function showImmOsdPill(text) {
        if (!immOsdPill || !text || !_immersiveActive) return;
        immOsdPill.textContent = text;
        immOsdPill.classList.add("show", "visible", "active");
        if (_immOsdTimer) clearTimeout(_immOsdTimer);
        _immOsdTimer = setTimeout(function () {
          _immOsdTimer = null;
          immOsdPill.classList.remove("show", "visible", "active");
        }, 1400);
      }
      _immShowOsdFn = showImmOsdPill;

      // Mount Persistent Minimalist Cinema Top-Left Track Signature (surfaces gracefully when top HUD auto-hides in lgmp-imm-idle!)
      var cornerMeta = document.createElement("div");
      cornerMeta.id = "lgmp-imm-corner-meta";
      cornerMeta.setAttribute("data-credits-active", "0");
      cornerMeta.innerHTML =
        '<div class="imm-corner-title" id="lgmp-imm-corner-title"></div>' +
        '<div class="imm-corner-artist" id="lgmp-imm-corner-artist"></div>';
      npSheet.appendChild(cornerMeta);

      var DIRECTOR_STYLE_ITEMS = [
        { id: "auto", label: "✦ 智能导演", shortLabel: "✦ 智能导演" },
        { id: "imax-monolith", label: "巨幕蒙太奇", shortLabel: "巨幕蒙太奇" },
        { id: "cinemascope-239", label: "宽银幕画幅", shortLabel: "宽银幕画幅" },
        { id: "split-horizon", label: "天际水影", shortLabel: "天际水影" },
        { id: "constellation-drift", label: "星图轨迹", shortLabel: "星图轨迹" },
        { id: "staircase-cascade", label: "阶梯画报", shortLabel: "阶梯画报" },
        { id: "pendulum-verse", label: "钟摆诗章", shortLabel: "钟摆诗章" },
        { id: "celestial-arc", label: "星环弧字", shortLabel: "星环弧字" },
        { id: "poetry-scroll", label: "东方诗卷", shortLabel: "东方诗卷" },
        { id: "diagonal-dialogue", label: "对角呼应", shortLabel: "对角呼应" },
        { id: "manuscript-caret", label: "凝墨手稿", shortLabel: "凝墨手稿" },
        { id: "ae-pivot-90", label: "空间折角", shortLabel: "空间折角" },
        { id: "chorus-symphony", label: "副歌交响", shortLabel: "副歌交响" }
      ];
      var styleMenuOptsHtml = DIRECTOR_STYLE_ITEMS.map(function (it) {
        return (
          '<button type="button" class="imm-style-opt' + (it.id === "auto" ? " active" : "") + '" data-style="' + it.id + '">' +
            '<span class="imm-style-name">' + it.label + '</span>' +
          '</button>'
        );
      }).join("");

      // Mount Top Floating Cinema HUD (Exit + Compact Track Pill on Left; Director Style Switcher, Pure Visual, Motion Pause, Fullscreen & Window Controls on Right)
      var topHud = document.createElement("header");
      topHud.id = "lgmp-imm-top-hud";
      topHud.innerHTML =
        '<div class="imm-hud-left">' +
          '<button type="button" class="imm-glass-pill-btn" id="lgmp-imm-exit-btn" title="退出沉浸剧场 (Esc)">' +
            '<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><polyline points="15 18 9 12 15 6"/></svg>' +
            '<span>返回</span>' +
          '</button>' +
          '<div class="imm-hud-track-pill" id="lgmp-imm-hud-track" title="点击播放 / 暂停 (Space)">' +
            '<span class="imm-hud-live-bars" aria-hidden="true"><i></i><i></i><i></i></span>' +
            '<span class="imm-hud-track-text" id="lgmp-imm-hud-track-text">LGMP</span>' +
          '</div>' +
        '</div>' +
        '<div class="imm-hud-right">' +
          '<div class="imm-style-wrap" id="lgmp-imm-style-wrap">' +
            '<button type="button" class="imm-glass-pill-btn" id="lgmp-imm-style-btn" title="切换沉浸剧场导演风格 (C)" aria-haspopup="listbox" aria-expanded="false">' +
              '<span id="lgmp-imm-style-label">✦ 智能导演</span>' +
              '<svg width="11" height="11" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" style="opacity:0.74;"><polyline points="6 9 12 15 18 9"/></svg>' +
            '</button>' +
            '<div class="imm-style-menu" id="lgmp-imm-style-menu" role="listbox" aria-label="十二大导演剧场风格">' +
              styleMenuOptsHtml +
            '</div>' +
          '</div>' +
          '<button type="button" class="imm-glass-pill-btn" id="lgmp-imm-pure-btn" title="纯享光影画布 / 隐藏动态歌词 (V)">' +
            '<svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round"><path d="M1 12s4-7 11-7 11 7 11 7-4 7-11 7S1 12 1 12z"/><circle cx="12" cy="12" r="3"/></svg>' +
            '<span>纯享</span>' +
          '</button>' +
          '<button type="button" class="imm-glass-icon-btn" id="lgmp-imm-motion-btn" title="暂停 / 恢复镜头与粒子动效">' +
            '<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M2 12c2-4 4-4 6 0s4 4 6 0 4-4 6 0"/></svg>' +
          '</button>' +
          '<button type="button" class="imm-glass-pill-btn" id="lgmp-imm-fs-btn" title="真全屏影院显示 (F11)">' +
            '<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round"><polyline points="15 3 21 3 21 9"/><polyline points="9 21 3 21 3 15"/><line x1="21" y1="3" x2="14" y2="10"/><line x1="3" y1="21" x2="10" y2="14"/></svg>' +
            '<span>全屏</span>' +
          '</button>' +
          '<span class="imm-hud-sep"></span>' +
          '<button type="button" class="imm-glass-icon-btn" id="lgmp-imm-min-btn" title="最小化">' +
            '<svg width="11" height="11" viewBox="0 0 12 12" fill="none" stroke="currentColor" stroke-width="1.4"><line x1="1.5" y1="6" x2="10.5" y2="6"/></svg>' +
          '</button>' +
          '<button type="button" class="imm-glass-icon-btn imm-close-btn" id="lgmp-imm-close-btn" title="关闭到托盘">' +
            '<svg width="11" height="11" viewBox="0 0 12 12" fill="none" stroke="currentColor" stroke-width="1.4" stroke-linecap="round"><line x1="2" y1="2" x2="10" y2="10"/><line x1="10" y1="2" x2="2" y2="10"/></svg>' +
          '</button>' +
        '</div>';
      npSheet.appendChild(topHud);
      bindDragElement(topHud);

      // Mount Bottom Auto-Hide Floating Dark-Glass Control Dock
      var bottomDock = document.createElement("div");
      bottomDock.id = "lgmp-imm-bottom-dock";
      bottomDock.innerHTML =
        '<div class="imm-seek-row">' +
          '<span class="imm-time" id="lgmp-imm-cur-time">0:00</span>' +
          '<div class="imm-seek-bar" id="lgmp-imm-seek-bar" title="点击或拖动调节进度">' +
            '<div class="imm-seek-rail"><div class="imm-seek-fill" id="lgmp-imm-seek-fill"><div class="imm-seek-knob"></div></div></div>' +
          '</div>' +
          '<span class="imm-time right" id="lgmp-imm-dur-time">0:00</span>' +
        '</div>' +
        '<div class="imm-controls-row">' +
          '<div class="imm-ctrl-left">' +
            '<button type="button" class="imm-dock-btn" id="lgmp-imm-fav-btn" title="喜欢">' +
              '<svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"/></svg>' +
            '</button>' +
            '<button type="button" class="imm-dock-btn" id="lgmp-imm-mode-btn" title="循环模式"></button>' +
            '<div class="imm-sync-pill" id="lgmp-imm-sync-pill" title="微调当前歌曲歌词同步 ([ 延后 / ] 提前 / 点击数字重置)">' +
              '<button type="button" class="imm-sync-step" id="lgmp-imm-sync-minus" title="歌词延后 0.1s ([)">−</button>' +
              '<button type="button" class="imm-sync-val" id="lgmp-imm-sync-val" title="点击重置为 0.0s">0.0s</button>' +
              '<button type="button" class="imm-sync-step" id="lgmp-imm-sync-plus" title="歌词提前 0.1s (])">+</button>' +
            '</div>' +
            '<button type="button" class="imm-dock-chip" id="lgmp-imm-roma-btn" title="切换音译歌词" style="display:none;">音</button>' +
            '<button type="button" class="imm-dock-chip" id="lgmp-imm-trans-btn" title="切换双语翻译" style="display:none;">译</button>' +
          '</div>' +
          '<div class="imm-ctrl-center">' +
            '<button type="button" class="imm-dock-btn" id="lgmp-imm-prev-btn" title="上一首 (Ctrl+←)">' +
              '<svg width="20" height="20" viewBox="0 0 24 24" fill="currentColor"><polygon points="11 5 2 12 11 19 11 5"/><polygon points="21 5 12 12 21 19 21 5"/></svg>' +
            '</button>' +
            '<button type="button" class="imm-play-main" id="lgmp-imm-play-btn" title="播放 / 暂停 (Space)">' +
              '<svg width="17" height="17" viewBox="0 0 24 24" fill="currentColor" style="margin-left:2px;"><path d="M7.5 4.8c0-1.1 1.2-1.8 2.1-1.2l10.2 6.6c.9.6.9 1.9 0 2.4L9.6 19.2c-.9.6-2.1-.1-2.1-1.2V4.8z"/></svg>' +
            '</button>' +
            '<button type="button" class="imm-dock-btn" id="lgmp-imm-next-btn" title="下一首 (Ctrl+→)">' +
              '<svg width="20" height="20" viewBox="0 0 24 24" fill="currentColor"><polygon points="3 5 12 12 3 19 3 5"/><polygon points="13 5 22 12 13 19 13 5"/></svg>' +
            '</button>' +
          '</div>' +
          '<div class="imm-ctrl-right">' +
            '<div class="imm-vol-wrap">' +
              '<button type="button" class="imm-dock-btn" id="lgmp-imm-vol-btn" title="静音 / 恢复">' +
                '<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><polygon points="11 5 6 9 2 9 2 15 6 15 11 19 11 5"/><path d="M15.54 8.46a5 5 0 0 1 0 7.07"/></svg>' +
              '</button>' +
              '<input type="range" id="lgmp-imm-vol-slider" min="0" max="100" value="88" title="调节音量" />' +
            '</div>' +
            '<button type="button" class="imm-dock-btn" id="lgmp-imm-eq-btn" title="声学均衡器">' +
              '<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><line x1="5" y1="20" x2="5" y2="14"/><line x1="5" y1="10" x2="5" y2="4"/><line x1="12" y1="20" x2="12" y2="12"/><line x1="12" y1="8" x2="12" y2="4"/><line x1="19" y1="20" x2="19" y2="15"/><line x1="19" y1="11" x2="19" y2="4"/><circle cx="5" cy="12" r="2"/><circle cx="12" cy="10" r="2"/><circle cx="19" cy="13" r="2"/></svg>' +
            '</button>' +
            '<button type="button" class="imm-dock-btn" id="lgmp-imm-queue-btn" title="播放队列">' +
              '<svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1" stroke-linecap="round"><line x1="4" y1="6" x2="20" y2="6"/><line x1="4" y1="12" x2="15" y2="12"/><line x1="4" y1="18" x2="12" y2="18"/><path d="M18 19v-7l3-1"/><circle cx="16.5" cy="19" r="1.5" fill="currentColor" stroke="none"/></svg>' +
            '</button>' +
          '</div>' +
        '</div>';
      npSheet.appendChild(bottomDock);

      // Guard pointerdown on HUD / Dock so mobile swipe-to-dismiss never interferes
      topHud.addEventListener("pointerdown", function (e) { e.stopPropagation(); });
      bottomDock.addEventListener("pointerdown", function (e) { e.stopPropagation(); });

      var onHudEnter = function () { _immHudHover = true; wakeImmHud(); };
      var onHudLeave = function () { _immHudHover = false; scheduleImmIdle(); };
      topHud.addEventListener("mouseenter", onHudEnter);
      topHud.addEventListener("mouseleave", onHudLeave);
      bottomDock.addEventListener("mouseenter", onHudEnter);
      bottomDock.addEventListener("mouseleave", onHudLeave);

      // Smooth 3D cinema camera rig, cursor vortex & MV Director state
      var mouseTargetX = 0, mouseTargetY = 0;
      var mouseX = 0, mouseY = 0;
      var cursorUvX = 0.5, cursorUvY = 0.5;
      var cursorActiveUntil = 0;
      var cursorSmoothStr = 0;
      var focusUvX = 0.5, focusUvY = 0.56;
      var focusTargetUvX = 0.5, focusTargetUvY = 0.56;
      var camZ = 0;
      var camImpulseZ = 0;
      var lineFlash = 0;
      var rippleX = 0.5, rippleY = 0.5, rippleAge = 2.0, rippleStr = 0.0, lastBeatRippleMs = 0;
      var vocalBrushWx = 0, vocalBrushWy = 0, vocalBrushInit = false;
      var swirlStrSmooth = 0;
      // 120fps 3D Spring-Physics Cinema Steadicam Rig
      var rigX = 0, rigY = -10, rigZ = 0, rigRx = 0, rigRy = 0, rigRz = 0;
      var rigVx = 0, rigVy = 0, rigVz = 0, rigVrx = 0, rigVry = 0, rigVrz = 0;
      var rngSeed = 0x51f15e;

      // Local anamorphic flash / particle spray disabled in Round 6 for pure, noise-free liquid-silk & 3D prism typography
      function triggerGlRipple() {
        rippleAge = 2.0;
        rippleStr = 0.0;
      }

      function nextMvRand() {
        rngSeed = (rngSeed * 1664525 + 1013904223) >>> 0;
        return rngSeed / 4294967296;
      }

      function scheduleImmIdle() {
        if (_immIdleTimer) { clearTimeout(_immIdleTimer); _immIdleTimer = null; }
        if (!_immersiveActive) return;
        _immIdleTimer = setTimeout(function () {
          if (!_immersiveActive || _immHudHover || _isSeekingImmBar) return;
          if (!isCurrentlyPlayingLive()) return;
          var qSh = document.getElementById("np-queue-sheet");
          var ctxEl = document.getElementById("context-menu-backdrop");
          if ((qSh && qSh.classList.contains("open")) || (ctxEl && ctxEl.classList.contains("open"))) return;
          document.body.classList.add("lgmp-imm-idle");
          mouseTargetX = 0;
          mouseTargetY = 0;
        }, 3000);
      }

      function wakeImmHud() {
        if (!_immersiveActive) return;
        document.body.classList.remove("lgmp-imm-idle");
        scheduleImmIdle();
      }

      npSheet.addEventListener("mousemove", function (e) {
        if (!_immersiveActive) return;
        if (Math.abs(e.clientX - _immLastMouseX) >= 3 || Math.abs(e.clientY - _immLastMouseY) >= 3) {
          _immLastMouseX = e.clientX;
          _immLastMouseY = e.clientY;
          wakeImmHud();
        }
        var sr = npSheet.getBoundingClientRect();
        var w = Math.max(1, sr.width || window.innerWidth);
        var h = Math.max(1, sr.height || window.innerHeight);
        var ux = (e.clientX - sr.left) / w;
        var uy = 1.0 - (e.clientY - sr.top) / h;
        cursorUvX = Math.max(0, Math.min(1, ux));
        cursorUvY = Math.max(0, Math.min(1, uy));
        cursorActiveUntil = performance.now() + 900;

        var nx = (ux - 0.5) * 2;
        var ny = (0.5 - uy) * 2;
        mouseTargetX = Math.max(-1, Math.min(1, nx));
        mouseTargetY = Math.max(-1, Math.min(1, ny));
      });

      npSheet.addEventListener("pointerdown", function (e) {
        if (!_immersiveActive || _immMotionPaused || e.button !== 0) return;
        if (e.target && e.target.closest && e.target.closest("button, input, #lgmp-imm-top-hud, #lgmp-imm-bottom-dock, #lgmp-mv-next, .mv-next-cue, .mv-vert-next")) {
          return;
        }
        // Subtle 3D camera dolly breath on empty stage click (zero particle spray, zero white flash!)
        camImpulseZ = Math.min(1.2, camImpulseZ + 0.36);
        rigVz += 48;
      });

      // ==================== Round 3: Apple "Don't Blink" 3D Camera-Tracked Live Beat Materialization Engine ====================
      var _mvActiveRowIdx = -999;
      var _mvActiveRowEl = null;
      var _mvActiveLyricsRef = null;
      var _mvActiveLineRef = null;
      var _mvActiveLineWordsRef = null;
      var _mvActiveLineWordsLen = 0;
      var _mvActiveLineTrans = "";
      var _mvActiveTrackSig = "";
      var _mvShowingCredits = false;
      var _mvTrackSwitchPerfMs = 0;
      var _mvCreditsHoldExitSec = NaN;
      var _mvCreditsHoldExitPerfMs = 0;
      var _mvVocalSceneNum = 0;
      var _mvBlueprintMode = 0;
      var _mvLastBlueprintMode = -1;
      var _mvLineStartSec = 0;
      var _mvLineEndSec = 4;
      var _mvIsYrcLine = false;
      var _mvBeats = [];
      var _mvFocusedBeatIdx = -1;
      var _mvSculptFullZoom = 1.0;
      var _mvRigZoom = 1.0;
      var _mvRigVzoom = 0.0;
      var _mvCharCenterTimer = null;
      var _mvCharCenterTimer2 = null;
      var _mvLastStrokeEmitMs = 0;
      var _mvLastHeldEmitMs = 0;
      var _mvLastChorusKickSwarmMs = 0;
      var _mvMemActive = false;
      var _mvMemBirthMs = 0;
      var _mvMemDurSec = 3.2;
      var _mvMemBaseX = 0;
      var _mvMemBaseY = 0;
      var _mvMemDriftSign = 1;
      var _mvNextTargetRow = null;
      var _mvNextRowStartSec = NaN;
      var _mvIsClimaxActive = false;
      var _mvVocalEnergySmooth = 0;
      var _mvCurrentHoldEnv = 0;
      var _mvLastCssVocalE = -1;
      var _mvLastCssClimaxL = -1;
      var _mvLastCssDepthMul = -1;
      var _mvLastCssAuroraShift = "";
      var _mvLastRuleProg = -1;
      var _lastSyncPillTenths = -9999;
      // 3-Plane 3D Z-Corridor (#lgmp-mv-shot -> #lgmp-mv-outgoing -> #lgmp-mv-memory) + Ink-Smoke Wind Dissipation State
      var _mvCorridorOut = null;
      var _mvCorridorMem = null;
      var _mvCorridorSidePolarity = 1;
      // Round 15: 6 Macro Theatrical Archetypes, Calm Cinema Tempo, Musical Micro-Ornaments & Zero-Overlap SVG Hollow World Trail State
      var _mvLivePhraseEl = null;
      var _mvMeasureRuleEl = null;
      var _mvSoloCutMode = false;
      var _mvLastLineWasSoloCut = false;
      var _mvForcedSoloCut = false;
      var _mvArchetype = "manuscript-caret";
      var _mvLastArchetype = "";
      var _mvForcedArchetype = null;
      var _mvLinesSincePoetry = 3;
      var _mvLinesSinceArc = 2;
      var _mvArcPolarity = 1;
      var _mvOrnWaveEl = null;
      var _mvOrnWavePathEl = null;
      var _mvOrnWaveWidth = 184;
      var _mvOrnCaretEl = null;
      var _mvOrnSparkEl = null;
      var _mvOrnArcEl = null;
      var _mvOrnArcBaseTransform = "";
      var _mvOrnHorizonEl = null;
      var _mvWaterReflectEl = null;
      var _mvStageWaterMirrorEl = null;
      var _mvMirrorBeatEls = [];
      var _mvOrnMeasureBarEl = null;
      var _mvOrnMeasureTagEl = null;
      var _mvOrnConstellationEl = null;
      var _mvOrnConstLivePathEl = null;
      var _mvOrnConstCometEl = null;
      var _mvOrnConstNodeEls = [];
      var _mvConstTotalLen = 0;
      var _mvConstNodeCumLens = [];
      var _mvStepTickEls = [];
      var _mvBgMonolithCvsEl = null;
      var _mvBgMonolithCssW = 0;
      var _mvBgMonolithCssH = 0;
      var _immLetterboxEl = document.getElementById("lgmp-imm-letterbox-frame");
      var _immScopeSceneEl = document.getElementById("lgmp-imm-scope-scene");
      var _immScopeTcEl = document.getElementById("lgmp-imm-scope-tc");
      var _immAcousticSilkEl = document.getElementById("lgmp-imm-acoustic-silk");
      var _immSilkMainPathEl = _immAcousticSilkEl ? _immAcousticSilkEl.querySelector(".imm-silk-main") : null;
      var _immSilkSubPathEl = _immAcousticSilkEl ? _immAcousticSilkEl.querySelector(".imm-silk-sub") : null;
      var _immSilkAmpSmooth = 0;
      var _mvCaretX = 0;
      var _mvCaretY = 0;
      var _mvCaretH = 48;
      var _mvCaretInit = false;
      var _mvCaretPaused = true;
      var _mvSparkLastTriggerMs = -9999;
      var _mvSparkHeroTriggered = false;
      var _mvSparkActiveCharKey = "";
      var _mvInterludeActive = false;
      var _mvInterludeLitMask = 0;
      var _mvLinesSinceStamp = 2;
      var _mvHeroPullbackPerfMs = 0;
      var _mvTrailHistory = [];
      var _mvWorldCamBaseX = 0;
      var _mvWorldCamBaseY = 0;
      var _mvWorldCamBaseZ = 0;
      var _mvWorldCamBaseRz = 0;
      var _mvPivotPolarity = 1;
      var _mvLastCutWasPivot90 = false;
      var _mvLastCutType = "init";
      var _mvCutTransPerfMs = 0;
      var _mvRoamStepIdx = 0;
      var _mvPrevLineWasClimax = false;
      var _mvSceneMode = 0;
      var _mvLastSceneMode = -1;
      var _mvScenesSincePortal = 2;
      var _mvForcedSceneMode = null;
      var _mvSceneEnterPerfMs = 0;
      var _mvNextCutSec = NaN;
      var _mvSceneW0 = 1.0, _mvSceneW1 = 0.0, _mvSceneW2 = 0.0, _mvSceneW3 = 0.0;
      var _mvPortalZoom = 1.0;
      var _mvShutterPoseIdx = 0;
      var _mvShutterDir = -0.78, _mvShutterDirTarget = -0.78;
      var _mvShutterBaseOpen = 0.52, _mvShutterOpenSmooth = 0.52;
      var _mvLightUvX = 0.36, _mvLightUvY = 0.62;
      var _occluderActiveNow = false;
      var _occluderWasUploadedActive = true;
      var _mvPortalLayoutCache = null;
      var _glSceneWeightsParam = [1, 0, 0, 0];
      _glSceneWeightsParam.x = 1; _glSceneWeightsParam.y = 0; _glSceneWeightsParam.z = 0; _glSceneWeightsParam.w = 0;
      var _glLightPosParam = [0.5, 0.56];
      _glLightPosParam.x = 0.5; _glLightPosParam.y = 0.56;
      var _glShutterPoseParam = [-0.78, 0.52];
      _glShutterPoseParam.x = -0.78; _glShutterPoseParam.y = 0.52;
      var _mvSeenLinesMap = Object.create(null);
      var _mvLineIsRepeatHook = false;
      var _mvCurrentHeadlineStr = "";
      var _mvCurrentTransStr = "";
      var _lyrMvObserver = null;
      var _mvClockAnchorSec = 0;
      var _mvClockAnchorPerf = 0;
      var _mvClockLastRawSec = -1;
      var _mvClockMonoSec = 0;
      var _lastImmGlowSig = "";

      var mvLyricLayerEl = document.getElementById("lgmp-mv-lyric-layer");
      var mvEchoEl = document.getElementById("lgmp-mv-echo");
      var mvMemoryEl = document.getElementById("lgmp-mv-memory");
      var mvOutgoingEl = document.getElementById("lgmp-mv-outgoing");
      var mvShotEl = document.getElementById("lgmp-mv-shot");
      var mvNextEl = document.getElementById("lgmp-mv-next");
      var mvInterludeDotsEl = document.getElementById("lgmp-mv-interlude-dots");
      var mvInterludeDotNodes = mvInterludeDotsEl ? mvInterludeDotsEl.querySelectorAll("i") : [];
      var mvCinemaTransEl = document.getElementById("lgmp-mv-cinema-trans");
      var mvCornerMetaEl = document.getElementById("lgmp-imm-corner-meta");
      var mvCornerTitleEl = document.getElementById("lgmp-imm-corner-title");
      var mvCornerArtistEl = document.getElementById("lgmp-imm-corner-artist");
      if (!mvMemoryEl && mvLyricLayerEl) {
        mvMemoryEl = document.createElement("div");
        mvMemoryEl.className = "mv-memory-layer";
        mvMemoryEl.id = "lgmp-mv-memory";
        mvMemoryEl.setAttribute("aria-hidden", "true");
        mvLyricLayerEl.insertBefore(mvMemoryEl, mvOutgoingEl || mvShotEl);
      }
      if (!mvCinemaTransEl && mvStage) {
        mvCinemaTransEl = document.createElement("div");
        mvCinemaTransEl.className = "mv-cinema-trans";
        mvCinemaTransEl.id = "lgmp-mv-cinema-trans";
        mvStage.appendChild(mvCinemaTransEl);
      }

      function syncCinemaTransDisplay() {
        if (!mvCinemaTransEl) return;
        var showT = Boolean(!_mvShowingCredits && !_immPureVisual && _mvCurrentTransStr);
        var targetTxt = showT ? _mvCurrentTransStr : "";
        if (mvCinemaTransEl.textContent !== targetTxt) {
          mvCinemaTransEl.textContent = targetTxt;
        }
      }

      function syncMvShotEnergyVars(vocalE, climaxL, depthM, forceSync) {
        if (!mvShotEl) return;
        var vClamped = Math.max(0, Math.min(1, isFinite(vocalE) ? vocalE : 0));
        var cClamped = Math.max(0, Math.min(1, isFinite(climaxL) ? climaxL : 0));
        var dClamped = Math.max(1.0, Math.min(1.95, isFinite(depthM) ? depthM : 1.0));
        if (forceSync || Math.abs(vClamped - _mvLastCssVocalE) >= 0.01) {
          _mvLastCssVocalE = vClamped;
          mvShotEl.style.setProperty("--mv-vocal-energy", vClamped.toFixed(3));
        }
        if (forceSync || Math.abs(cClamped - _mvLastCssClimaxL) >= 0.01) {
          _mvLastCssClimaxL = cClamped;
          mvShotEl.style.setProperty("--mv-climax-level", cClamped.toFixed(3));
        }
        if (forceSync || Math.abs(dClamped - _mvLastCssDepthMul) >= 0.003) {
          _mvLastCssDepthMul = dClamped;
          mvShotEl.style.setProperty("--mv-depth-mul", dClamped.toFixed(3));
        }
      }

      function syncMvMeasureRuleProg(prog, forceSync) {
        if (!mvShotEl) return;
        var pClamped = Math.max(0, Math.min(1, isFinite(prog) ? prog : 0));
        if (forceSync || Math.abs(pClamped - _mvLastRuleProg) >= 0.005 || ((pClamped === 0 || pClamped === 1) && pClamped !== _mvLastRuleProg)) {
          _mvLastRuleProg = pClamped;
          var pStr = pClamped.toFixed(3);
          mvShotEl.style.setProperty("--rule-prog", pStr);
          if (_mvMeasureRuleEl) {
            _mvMeasureRuleEl.style.setProperty("--rule-prog", pStr);
          }
        }
      }

      function readLiveLyricsPayload() {
        var tel = window.__lgmpAudioTelemetry;
        if (tel && typeof tel.getActiveLyricsPayload === "function") {
          try {
            var p = tel.getActiveLyricsPayload();
            if (p && typeof p === "object") return p;
          } catch (_) {}
        }
        return null;
      }

      function syncImmOffsetPillUi(optOffsetSec) {
        var offSec = optOffsetSec;
        if (typeof offSec !== "number" || !isFinite(offSec)) {
          var p = readLiveLyricsPayload();
          if (p && typeof p.offsetSec === "number" && isFinite(p.offsetSec)) {
            offSec = p.offsetSec;
          } else {
            var badgeEl = document.getElementById("lyric-offset-badge");
            offSec = badgeEl ? (parseFloat(badgeEl.textContent) || 0) : 0;
          }
        }
        var tenths = Math.round((Number(offSec) || 0) * 10);
        if (tenths === _lastSyncPillTenths) return;
        _lastSyncPillTenths = tenths;
        var val = tenths / 10;
        var pillEl = document.getElementById("lgmp-imm-sync-pill");
        var valEl = document.getElementById("lgmp-imm-sync-val");
        if (valEl) {
          valEl.textContent = (val > 0 ? "+" : "") + val.toFixed(1) + "s";
        }
        if (pillEl) {
          pillEl.classList.toggle("has-offset", tenths !== 0);
        }
      }

      function escapeMvHtml(s) {
        return String(s || "")
          .replace(/&/g, "&amp;")
          .replace(/</g, "&lt;")
          .replace(/>/g, "&gt;")
          .replace(/"/g, "&quot;");
      }

      function isPlaceholderTitleStr(s) {
        if (!s) return true;
        return /^(LGMP|准备就绪|未在播放|未知歌曲|暂无歌曲|加载中\.{0,3}|Untitled|Unknown(\s+Track|\s+Title)?)$/i.test(String(s).trim());
      }

      function isPlaceholderArtistStr(s) {
        if (!s) return true;
        return /^(LGMP|准备就绪|未在播放|未知歌手|未知艺术家|暂无歌手|Unknown(\s+Artist)?)$/i.test(String(s).trim());
      }

      // Multi-source reliable track metadata extractor: never misses song title or artist during instant track transitions!
      function readReliableTrackMeta(optPayload) {
        var domTxt = function (id) {
          var n = document.getElementById(id);
          return n ? String(n.textContent || "").trim() : "";
        };

        var pTitle = (optPayload && optPayload.title) ? String(optPayload.title).trim() : "";
        var pArtist = (optPayload && optPayload.artist) ? String(optPayload.artist).trim() : "";
        var pAlbum = (optPayload && optPayload.album) ? String(optPayload.album).trim() : "";

        var title = "";
        var titleCands = [
          pTitle,
          domTxt("now-title"),
          domTxt("lgmp-pc-p-title"),
          domTxt("mini-title"),
          _mediaTitle
        ];
        for (var ti = 0; ti < titleCands.length; ti++) {
          if (titleCands[ti] && !isPlaceholderTitleStr(titleCands[ti])) {
            title = titleCands[ti];
            break;
          }
        }

        var artist = "";
        var artistCands = [
          pArtist,
          domTxt("now-artist"),
          domTxt("lgmp-pc-p-artist"),
          domTxt("mini-artist"),
          _mediaArtist
        ];
        for (var ai = 0; ai < artistCands.length; ai++) {
          if (artistCands[ai] && !isPlaceholderArtistStr(artistCands[ai])) {
            artist = artistCands[ai];
            break;
          }
        }

        if (!title || !artist) {
          var qAct = document.querySelector(
            "#np-queue-sheet .active, #np-queue-sheet .playing, #np-queue-sheet [aria-current='true'], " +
            ".queue-item.active, .queue-row.active, .song-item.active, .song-item.playing, .track-row.active"
          );
          if (qAct) {
            if (!title) {
              var qt = qAct.querySelector(".queue-item-title, .song-title, .track-title, [class*='title']");
              var qTitleStr = qt ? String(qt.textContent || "").trim() : "";
              if (qTitleStr && !isPlaceholderTitleStr(qTitleStr)) title = qTitleStr;
            }
            if (!artist) {
              var qa = qAct.querySelector(".queue-item-artist, .queue-item-sub, .song-artist, .track-artist, [class*='artist'], [class*='sub']");
              var qArtStr = qa ? String(qa.textContent || "").trim() : "";
              if (qArtStr && !isPlaceholderArtistStr(qArtStr)) artist = qArtStr;
            }
          }
        }

        try {
          var msMeta = ("mediaSession" in navigator) && navigator.mediaSession ? navigator.mediaSession.metadata : null;
          if (msMeta) {
            if (!title && msMeta.title && !isPlaceholderTitleStr(msMeta.title)) {
              title = String(msMeta.title).trim();
            }
            if (!artist && msMeta.artist && !isPlaceholderArtistStr(msMeta.artist)) {
              artist = String(msMeta.artist).trim();
            }
          }
        } catch (_) {}

        var album = pAlbum || domTxt("now-album") || _mediaAlbum || "";
        if (isPlaceholderTitleStr(album) || isPlaceholderArtistStr(album) || album === title) {
          album = "";
        }
        if (!title) {
          title = titleCands[0] || titleCands[1] || titleCands[2] || titleCands[3] || "LGMP";
        }
        return {
          title: title,
          artist: artist,
          album: album
        };
      }

      function syncCornerMetaDisplay(meta, creditsActive) {
        if (!mvCornerMetaEl) return;
        var m = meta || readReliableTrackMeta();
        var flag = creditsActive ? "1" : "0";
        if (mvCornerMetaEl.getAttribute("data-credits-active") !== flag) {
          mvCornerMetaEl.setAttribute("data-credits-active", flag);
        }
        if (mvCornerTitleEl && mvCornerTitleEl.textContent !== m.title) {
          mvCornerTitleEl.textContent = m.title;
        }
        var subTxt = m.artist || m.album || "";
        if (mvCornerArtistEl && mvCornerArtistEl.textContent !== subTxt) {
          mvCornerArtistEl.textContent = subTxt;
        }
      }

      function normMetaCompareKey(str) {
        return String(str || "")
          .toLowerCase()
          .replace(/\([^)]*\)|（[^）]*）|\[[^\]]*\]|【[^】]*】|《[^》]*》/g, "")
          .replace(/[\s\-—–·\/｜|:：,，.。!！?？'"“”‘’~…]+/g, "");
      }

      function isTitleArtistHeaderLine(text, rowIdx, titleText, artistText) {
        if (rowIdx > 3) return false;
        var s = String(text || "").trim();
        if (!s) return false;
        var nTitle = isPlaceholderTitleStr(titleText) ? "" : normMetaCompareKey(titleText);
        var nArtist = isPlaceholderArtistStr(artistText) ? "" : normMetaCompareKey(artistText);
        if (!nTitle && !nArtist) return false;

        var nFull = normMetaCompareKey(s);
        if (rowIdx === 0 && nTitle.length >= 2 && nFull === nTitle) return true;

        if (rowIdx <= 2 && /(?:\s+[-—–\/｜|]\s+|[-—–·])/.test(s)) {
          var parts = s.split(/\s*[-—–·\/｜|]\s*/);
          if (parts.length >= 2) {
            var hitTitle = false;
            var hitArtist = false;
            for (var pi = 0; pi < parts.length; pi++) {
              var np = normMetaCompareKey(parts[pi]);
              if (np.length < 2) continue;
              if (nTitle.length >= 2 && (np.indexOf(nTitle) !== -1 || nTitle.indexOf(np) !== -1)) hitTitle = true;
              if (nArtist.length >= 2 && (np.indexOf(nArtist) !== -1 || nArtist.indexOf(np) !== -1)) hitArtist = true;
            }
            if ((hitTitle && hitArtist) || (hitTitle && /\s+[-—–]\s+/.test(s)) || (hitArtist && /\s+[-—–]\s+/.test(s))) {
              return true;
            }
          }
        }
        return false;
      }

      function isCreditOrMetaLine(text, rowIdx, titleText, artistText) {
        var s = String(text || "").trim();
        if (!s) return true;
        if (/^(纯音乐|Instrumental|请欣赏|暂无歌词)/i.test(s)) return true;
        if (/^\s*(合声|和声|和音|配唱|伴唱|伴奏|混缩|混音|母带|录音|制作人?|编曲|作词|作曲|词|曲|监制|统筹|出品|企划|文案|封面|设计|鸣谢|吉他|贝斯|弦乐|鼓|钢琴|键盘|笛|箫|二胡|古筝|演唱|原唱|OP|SP|Arranger|Lyricist|Composer|Producer|Mixed|Mastered|Recorded|Vocal|Backing|Chorus)[^:：\/]{0,6}\s*[:：\/]/i.test(s)) {
          return true;
        }
        if (rowIdx <= 10 && /^[\u4e00-\u9fa5A-Za-z\s\/]{1,8}\s*[:：]/.test(s)) {
          return true;
        }
        if (rowIdx <= 10 && /[:：]/.test(s) && /(合声|和声|和音|配唱|伴唱|伴奏|混缩|混音|母带|录音|制作|编曲|作词|作曲|词|曲|监制|统筹|出品|企划|文案|封面|设计|鸣谢|吉他|弦乐|OP|SP|Studio|Music)/i.test(s)) {
          return true;
        }
        if (isTitleArtistHeaderLine(s, rowIdx, titleText, artistText)) {
          return true;
        }
        return false;
      }

      function computeVisualTextLen(str) {
        var total = 0;
        for (var i = 0; i < str.length; i++) {
          total += str.charCodeAt(i) > 255 ? 1.0 : 0.55;
        }
        return total;
      }

      function computeUnitSingWeight(coreStr, hasSpaceAfter) {
        var w = 0;
        for (var i = 0; i < coreStr.length; i++) {
          var ch = coreStr.charAt(i);
          var code = coreStr.charCodeAt(i);
          if (/[，。！？、；：,.;!?\-~…()（）《》「」『』"“”'’]/.test(ch)) {
            w += 0.30;
          } else if (code > 255) {
            w += 1.0;
          } else {
            w += 0.42;
          }
        }
        var coreW = Math.max(0.32, w);
        return {
          core: coreW,
          total: coreW + (hasSpaceAfter ? 0.30 : 0)
        };
      }

      function isHangulOrLatinChar(ch) {
        if (!ch) return false;
        var code = ch.charCodeAt(0);
        if (code <= 255 && /[A-Za-z0-9'’\-]/.test(ch)) return true;
        if ((code >= 0xAC00 && code <= 0xD7AF) || (code >= 0x1100 && code <= 0x11FF) || (code >= 0x3130 && code <= 0x318F)) return true;
        return false;
      }

      function isPureShortCjkSpineBeat(beat) {
        if (!beat || !beat.text) return false;
        var trimmed = String(beat.text).trim().replace(/[，、,]+$/, "");
        if (/[A-Za-z0-9]/.test(trimmed)) return false;
        return /^[\u4e00-\u9fff]{2,3}$/.test(trimmed);
      }

      // Protected High-Frequency Chinese Disyllabic Words (never sliced down the middle!)
      var CJK_PROTECTED_BIGRAMS = (function () {
        var words = (
          "电影 流光 整个 整片 整座 整夜 整条 极光 苍穹 天际 天空 天涯 天堂 天亮 世界 温柔 星辰 星空 星河 星海 星球 星光 " +
          "夜幕 夜色 夜空 夜晚 心跳 心动 心底 心事 心情 呼吸 重逢 相逢 相遇 相拥 诗篇 诗意 深海 深渊 深处 深夜 边界 边缘 " +
          "时光 时间 时刻 时钟 晚风 微风 海风 长风 春风 秋风 人间 人群 人海 人生 岁月 银河 回响 回忆 回答 回头 孤岛 孤独 孤单 " +
          "黎明 黄昏 故事 青春 思念 想念 怀念 纪念 眼泪 眼神 眼睛 眼眶 拥抱 定格 照亮 漫入 坠入 穿过 穿越 跨越 奔赴 凝望 守候 " +
          "遗憾 璀璨 浪漫 永恒 永远 自由 未来 过去 远方 彼岸 潮汐 涟漪 倒影 光影 光芒 霓虹 烟火 烟花 尘埃 宿命 轮廓 沉默 彷徨 " +
          "流浪 飞翔 绽放 陨落 梦境 幻境 奇迹 秘密 记忆 痕迹 距离 模样 方向 锋芒 信仰 渴望 滚烫 荒凉 漫长 宇宙 繁星 日落 晚霞 " +
          "海岸 尽头 刹那 瞬间 眷恋 执念 告别 离开 归来 醒来 沉溺 沦陷 救赎 羁绊 偏爱 风景 季节 四季 风雨 云海 山海 旷野 城市 " +
          "街角 琴弦 旋律 副歌 序章 终章 落幕 散场 身影 背影 笑容 温暖 炽热 清澈 透明 模糊 清晰 悄然 忽然 依然 终于 原来 其实 " +
          "如果 仿佛 好像 也许 或者 只是 还是 已经 曾经 从未 不再 一起 一直 独自 我们 你们 他们 自己 什么 怎么 哪里 多少"
        ).split(/\s+/);
        var map = Object.create(null);
        for (var i = 0; i < words.length; i++) {
          if (words[i] && words[i].length === 2) map[words[i]] = true;
        }
        return map;
      })();

      var CJK_ENCLITIC_PARTICLES_RE = /^[的了着过般里中地得吗呢吧啊呀啦哦嘛]$/;

      function stripCjkCoreChar(rawTxt) {
        return String(rawTxt || "").replace(/[，。！？、；：,.;!?\-~…()（）《》「」『』"“”'’\s]+/g, "");
      }

      function isProtectedCjkBigramPair(leftRaw, rightRaw) {
        var lCore = stripCjkCoreChar(leftRaw);
        var rCore = stripCjkCoreChar(rightRaw);
        if (!lCore || !rCore) return false;
        var chL = lCore.charAt(lCore.length - 1);
        var chR = rCore.charAt(0);
        return Boolean(CJK_PROTECTED_BIGRAMS[chL + chR]);
      }

      function findSmartTwoWayCharSplitIdx(charsArr) {
        var n = charsArr ? charsArr.length : 0;
        if (n < 4) return Math.ceil(n * 0.5);
        var mid = Math.floor(n * 0.5);
        var bestIdx = mid;
        var bestPenalty = 1e9;
        var minCut = 2;
        var maxCut = n - 2;
        for (var cut = minCut; cut <= maxCut; cut++) {
          var pen = Math.abs(cut - mid) * 1.1;
          var rFirst = stripCjkCoreChar(charsArr[cut].text).charAt(0);
          if (CJK_ENCLITIC_PARTICLES_RE.test(rFirst)) pen += 40.0;
          if (isProtectedCjkBigramPair(charsArr[cut - 1].text, charsArr[cut].text)) pen += 34.0;
          var lLast = stripCjkCoreChar(charsArr[cut - 1].text);
          var lLastCh = lLast.charAt(lLast.length - 1);
          if (CJK_ENCLITIC_PARTICLES_RE.test(lLastCh)) pen -= 2.4;
          if (pen < bestPenalty) {
            bestPenalty = pen;
            bestIdx = cut;
          }
        }
        return bestIdx;
      }

      // Optimal CJK Prosodic DP Splitter 2.0: natural Chinese poetic meter (2..4 char sense-groups, protected disyllabic words & enclitics, max 4 beats!)
      function splitCjkClauseIntoBeatRanges(atoms, startI, endI, maxBeatsAllowed) {
        var len = endI - startI;
        if (len <= 0) return [];
        var cappedMaxBeats = Math.min(4, maxBeatsAllowed);
        if (len <= 4 || cappedMaxBeats <= 1) {
          return [[startI, endI]];
        }
        var maxB = Math.min(cappedMaxBeats, Math.max(1, Math.floor(len / 2)));
        var INF = 1e9;
        var dp = new Array(len + 1);
        var prev = new Array(len + 1);
        for (var r = 0; r <= len; r++) {
          dp[r] = new Float64Array(maxB + 1);
          prev[r] = new Int16Array(maxB + 1);
          for (var c = 0; c <= maxB; c++) {
            dp[r][c] = INF;
            prev[r][c] = -1;
          }
        }
        dp[0][0] = 0;

        var aspectEncliticParticles = /^[的了着过般里中]$/;
        var suffixParticles = CJK_ENCLITIC_PARTICLES_RE;
        var nonStarterConn = /^[而之与]$/;
        var trailingProcliticAdvPrep = /[不没无未非休别莫勿再又还更最太很挺真好把被给向往在从当比连]$/;
        var pivotStarters = /^[我你他她它请别不没无未非休却又再该只想还要在把被让就都也若像当]$/;
        var leadActionVerbBigrams = /^(照亮|定格|漫入|坠入|穿过|穿越|跨越|奔赴|凝望|守候|拥抱|走过|路过|看过|听见|想起|忘记|推开|握紧|越过|拂过|划过|掠过|唤醒|点燃|融化|吹散|越过|留住|抱紧)$/;

        for (var i = 2; i <= len; i++) {
          for (var b = 1; b <= maxB; b++) {
            var minSeg = 2;
            var maxSeg = Math.min(5, i);
            for (var seg = minSeg; seg <= maxSeg; seg++) {
              var p = i - seg;
              if (p === 1) continue;
              if (dp[p][b - 1] >= INF * 0.5) continue;

              var cost = dp[p][b - 1];
              // Favor 2-char disyllabic words & 4-char double-bigram idioms over arbitrary 3-char slicing!
              if (seg === 2) cost += 0.92;
              else if (seg === 4) cost += 1.04;
              else if (seg === 3) cost += 1.34;
              else if (seg === 5) cost += 2.85;

              var firstCore = stripCjkCoreChar(atoms[startI + p].coreText);
              var firstTxt = firstCore.charAt(0);
              var lastAtom = atoms[startI + i - 1];
              var lastCore = stripCjkCoreChar(lastAtom.coreText);
              var lastCh = lastCore.charAt(lastCore.length - 1);

              // 1) Never split a protected 2-char Chinese word across a beat boundary!
              if (i < len && isProtectedCjkBigramPair(lastAtom.coreText, atoms[startI + i].coreText)) {
                cost += 30.0;
              }
              if (p > 0 && isProtectedCjkBigramPair(atoms[startI + p - 1].coreText, atoms[startI + p].coreText)) {
                cost += 30.0;
              }

              // 2) Reward segments that ARE intact protected bigrams or 2+2 double-bigram 4-char idioms!
              if (seg === 2 && isProtectedCjkBigramPair(atoms[startI + p].coreText, atoms[startI + p + 1].coreText)) {
                cost -= 0.72;
                var pairStr = stripCjkCoreChar(atoms[startI + p].coreText).slice(-1) + stripCjkCoreChar(atoms[startI + p + 1].coreText).charAt(0);
                if (p === 0 && leadActionVerbBigrams.test(pairStr)) {
                  cost -= 0.48;
                }
              } else if (
                seg === 4 &&
                isProtectedCjkBigramPair(atoms[startI + p].coreText, atoms[startI + p + 1].coreText) &&
                isProtectedCjkBigramPair(atoms[startI + p + 2].coreText, atoms[startI + p + 3].coreText) &&
                !isProtectedCjkBigramPair(atoms[startI + p + 1].coreText, atoms[startI + p + 2].coreText)
              ) {
                cost -= (p > 0 ? 1.08 : 0.82);
              }

              // 3) Enclitic particles (的/了/着/过/般/里/中) strictly attach to preceding word, never start a beat!
              if (p > 0 && (suffixParticles.test(firstTxt) || nonStarterConn.test(firstTxt))) {
                cost += 34.0;
              }
              if (i < len && trailingProcliticAdvPrep.test(lastCh) && !(seg === 2 && isProtectedCjkBigramPair(atoms[startI + p].coreText, lastAtom.coreText))) {
                cost += 9.5;
              }
              if (aspectEncliticParticles.test(lastCh)) {
                cost -= 2.85;
              } else if (suffixParticles.test(lastCh)) {
                cost -= 1.65;
              }
              if (p > 0 && pivotStarters.test(firstTxt)) {
                cost -= 0.55;
              }
              if (i < len && lastAtom.insideMultiToken) {
                cost += 2.2;
              } else if (i < len && lastAtom.timing && atoms[startI + i].timing) {
                var vocalGap = atoms[startI + i].timing.start - (lastAtom.timing.start + lastAtom.timing.dur);
                if (vocalGap >= 0.08) cost -= Math.min(2.0, vocalGap * 7.5);
                if (lastAtom.timing.dur >= 0.36) cost -= 0.95;
              }
              if (i === len && (seg === 2 || seg === 4)) {
                cost -= 0.38;
              } else if (i === len && seg === 3) {
                cost -= 0.28;
              }

              if (cost < dp[i][b]) {
                dp[i][b] = cost;
                prev[i][b] = p;
              }
            }
          }
        }

        var bestB = -1;
        var bestScore = INF;
        var idealBeats = len <= 5 ? 2 : (len <= 8 ? 3 : (len <= 10 ? 3 : 4));
        idealBeats = Math.min(maxB, idealBeats);
        for (var kb = 1; kb <= maxB; kb++) {
          if (dp[len][kb] < INF * 0.5) {
            var sc = dp[len][kb] + Math.abs(kb - idealBeats) * 0.48;
            if (sc < bestScore) {
              bestScore = sc;
              bestB = kb;
            }
          }
        }

        if (bestB <= 0) {
          var fallback = [];
          var step = Math.ceil(len / cappedMaxBeats);
          for (var f = startI; f < endI; f += step) {
            var fe = Math.min(endI, f + step);
            if (endI - fe === 1) fe = endI;
            fallback.push([f, fe]);
            if (fe === endI) break;
          }
          return fallback;
        }

        var outRanges = new Array(bestB);
        var cur = len;
        for (var stepB = bestB; stepB >= 1; stepB--) {
          var prv = prev[cur][stepB];
          outRanges[stepB - 1] = [startI + prv, startI + cur];
          cur = prv;
        }
        return outRanges;
      }

      function splitCjkTokenIntoCharUnits(rawStr) {
        var out = [];
        var s = String(rawStr || "");
        var idx = 0;
        var leadOpen = "";
        while (idx < s.length) {
          var c = s.charAt(idx);
          if (c === " " || c === "　" || c === "\t") {
            if (out.length > 0) out[out.length - 1].spaceAfter = true;
            idx++;
            continue;
          }
          if (/^[“‘《（「『(\[{]$/.test(c) && idx + 1 < s.length) {
            leadOpen += c;
            idx++;
            continue;
          }
          var unit = leadOpen + c;
          leadOpen = "";
          idx++;
          while (idx < s.length && /[，。！？、；：）》」』”’.,!?:;)\]\}~…]/.test(s.charAt(idx))) {
            unit += s.charAt(idx);
            idx++;
          }
          var spAfter = false;
          while (idx < s.length && (s.charAt(idx) === " " || s.charAt(idx) === "　" || s.charAt(idx) === "\t")) {
            spAfter = true;
            idx++;
          }
          out.push({ text: unit, spaceAfter: spAfter });
        }
        if (leadOpen) {
          if (out.length > 0) out[out.length - 1].text += leadOpen;
          else out.push({ text: leadOpen, spaceAfter: false });
        }
        return out;
      }

      // Acoustic + Semantic Beat Segmenter: produces 1..5 rhythmic Beats per line
      function segmentLineIntoKineticBeats(mainStr, hasYrc, yrcItems, lineStartSec, lineEndSec) {
        var cleanLine = String(mainStr || "").trim();
        if (!cleanLine) return [];

        var atoms = [];
        if (hasYrc && yrcItems && yrcItems.length > 0) {
          for (var yi = 0; yi < yrcItems.length; yi++) {
            var yIt = yrcItems[yi];
            var rawT = String(yIt.text || "").trim();
            if (!rawT) continue;
            var hasAlphaOrHangul = /[A-Za-z0-9\uAC00-\uD7AF\u1100-\u11FF\u3130-\u318F]/.test(rawT);
            var cjkUnits = !hasAlphaOrHangul ? splitCjkTokenIntoCharUnits(rawT) : null;
            if (cjkUnits && cjkUnits.length >= 2) {
              var uCnt = cjkUnits.length;
              for (var uk = 0; uk < uCnt; uk++) {
                var uObj = cjkUnits[uk];
                var isLastU = (uk === uCnt - 1);
                var uSp = Boolean(uObj.spaceAfter || (isLastU && yIt.spaceAfter));
                var uPunc = /[，,\/、；。！？!?：:]$/.test(uObj.text);
                var uTim = null;
                if (yIt.timing && isFinite(yIt.timing.start) && isFinite(yIt.timing.dur)) {
                  var subDur = yIt.timing.dur / uCnt;
                  uTim = {
                    start: yIt.timing.start + uk * subDur,
                    dur: Math.max(0.04, subDur)
                  };
                }
                atoms.push({
                  coreText: uObj.text,
                  spaceAfter: uSp,
                  puncBreak: uPunc,
                  insideMultiToken: Boolean(!isLastU && !uSp && !uPunc),
                  timing: uTim,
                  visLen: Math.max(0.35, computeVisualTextLen(uObj.text)),
                  weight: computeUnitSingWeight(uObj.text, uSp)
                });
              }
            } else {
              var hasPunc = /[，,\/、；。！？!?：:]$/.test(rawT);
              atoms.push({
                coreText: rawT,
                spaceAfter: Boolean(yIt.spaceAfter),
                puncBreak: hasPunc,
                insideMultiToken: false,
                timing: yIt.timing,
                visLen: Math.max(0.35, computeVisualTextLen(rawT)),
                weight: computeUnitSingWeight(rawT, Boolean(yIt.spaceAfter))
              });
            }
          }
        } else {
          var s = cleanLine;
          var i = 0;
          while (i < s.length) {
            var ch = s.charAt(i);
            if (ch === " " || ch === "　") {
              if (atoms.length > 0) atoms[atoms.length - 1].spaceAfter = true;
              while (i < s.length && (s.charAt(i) === " " || s.charAt(i) === "　")) i++;
              continue;
            }
            var code = s.charCodeAt(i);
            if ((code <= 255 && /[A-Za-z0-9'’\-]/.test(ch)) || ((code >= 0xAC00 && code <= 0xD7AF) || (code >= 0x3130 && code <= 0x318F))) {
              var word = "";
              while (i < s.length) {
                var cNext = s.charAt(i);
                if (cNext === " " || cNext === "　") break;
                var cdNext = s.charCodeAt(i);
                var isWordCh = (cdNext <= 255 && /[A-Za-z0-9'’\-.,!?:;]/.test(cNext))
                  || (cdNext >= 0xAC00 && cdNext <= 0xD7AF)
                  || (cdNext >= 0x3130 && cdNext <= 0x318F)
                  || /[，。！？、；：~…]/.test(cNext);
                if (!isWordCh) break;
                word += cNext;
                i++;
              }
              var spAfter = false;
              while (i < s.length && (s.charAt(i) === " " || s.charAt(i) === "　")) {
                spAfter = true;
                i++;
              }
              atoms.push({
                coreText: word,
                spaceAfter: spAfter,
                puncBreak: /[，,\/、；。！？!?：:]$/.test(word),
                timing: null,
                visLen: Math.max(0.4, computeVisualTextLen(word)),
                weight: computeUnitSingWeight(word, spAfter)
              });
              continue;
            }
            var unit = ch;
            i++;
            while (i < s.length && /[，。！？、；：）》」』”’.,!?)~…]/.test(s.charAt(i))) {
              unit += s.charAt(i);
              i++;
            }
            var spAfterCjk = false;
            while (i < s.length && (s.charAt(i) === " " || s.charAt(i) === "　")) {
              spAfterCjk = true;
              i++;
            }
            atoms.push({
              coreText: unit,
              spaceAfter: spAfterCjk,
              puncBreak: /[，,\/、；。！？!?：:]$/.test(unit),
              timing: null,
              visLen: Math.max(0.45, computeVisualTextLen(unit)),
              weight: computeUnitSingWeight(unit, spAfterCjk)
            });
          }
        }

        if (!atoms.length) return [];

        var wordBlocks = [];
        var ai = 0;
        while (ai < atoms.length) {
          var a0 = atoms[ai];
          var firstCh0 = a0.coreText.charAt(0);
          if (isHangulOrLatinChar(firstCh0)) {
            var wbStart = ai;
            var wbVis = a0.visLen;
            while (
              ai + 1 < atoms.length &&
              !atoms[ai].spaceAfter &&
              !atoms[ai].puncBreak &&
              isHangulOrLatinChar(atoms[ai + 1].coreText.charAt(0))
            ) {
              ai++;
              wbVis += atoms[ai].visLen;
            }
            var lastA = atoms[ai];
            wordBlocks.push({
              aStart: wbStart,
              aEnd: ai + 1,
              isWordUnit: true,
              text: atoms.slice(wbStart, ai + 1).map(function (x) { return x.coreText; }).join(""),
              visLen: wbVis,
              hardBreakAfter: Boolean(lastA.puncBreak),
              spaceBreakAfter: Boolean(lastA.spaceAfter)
            });
            ai++;
          } else {
            wordBlocks.push({
              aStart: ai,
              aEnd: ai + 1,
              isWordUnit: false,
              text: a0.coreText,
              visLen: a0.visLen,
              hardBreakAfter: Boolean(a0.puncBreak),
              spaceBreakAfter: Boolean(a0.spaceAfter)
            });
            ai++;
          }
        }

        var hasSpaceWords = false;
        var hasCjkChars = false;
        for (var wi = 0; wi < wordBlocks.length; wi++) {
          if (wordBlocks[wi].isWordUnit) hasSpaceWords = true;
          else if (/[\u4e00-\u9fff\u3040-\u30ff]/.test(wordBlocks[wi].text)) hasCjkChars = true;
        }

        var beatAtomRanges = [];
        if (hasSpaceWords && !hasCjkChars) {
          var shortProclitic = /^(a|an|the|in|on|at|to|of|by|my|so|if|or|as|we|it|is|be|do|no|oh|up)$/i;
          var phraseGroups = [];
          var pIdx = 0;
          while (pIdx < wordBlocks.length) {
            var gStart = pIdx;
            var gVis = wordBlocks[pIdx].visLen;
            while (
              pIdx + 1 < wordBlocks.length &&
              !wordBlocks[pIdx].hardBreakAfter &&
              shortProclitic.test(wordBlocks[pIdx].text.replace(/[^A-Za-z]/g, "")) &&
              gVis + wordBlocks[pIdx + 1].visLen <= 6.2
            ) {
              pIdx++;
              gVis += 0.35 + wordBlocks[pIdx].visLen;
            }
            phraseGroups.push({
              aStart: wordBlocks[gStart].aStart,
              aEnd: wordBlocks[pIdx].aEnd,
              visLen: gVis,
              hardBreak: wordBlocks[pIdx].hardBreakAfter
            });
            pIdx++;
          }
          while (phraseGroups.length > 4) {
            var bestMerge = 0;
            var minCombined = 1e9;
            for (var mg = 0; mg < phraseGroups.length - 1; mg++) {
              var combScore = phraseGroups[mg].visLen + phraseGroups[mg + 1].visLen + (phraseGroups[mg].hardBreak ? 6.0 : 0);
              if (combScore < minCombined) {
                minCombined = combScore;
                bestMerge = mg;
              }
            }
            phraseGroups.splice(bestMerge, 2, {
              aStart: phraseGroups[bestMerge].aStart,
              aEnd: phraseGroups[bestMerge + 1].aEnd,
              visLen: phraseGroups[bestMerge].visLen + 0.35 + phraseGroups[bestMerge + 1].visLen,
              hardBreak: phraseGroups[bestMerge + 1].hardBreak
            });
          }
          for (var pg = 0; pg < phraseGroups.length; pg++) {
            beatAtomRanges.push([phraseGroups[pg].aStart, phraseGroups[pg].aEnd]);
          }
        } else {
          var clausesWb = [];
          var cStart = 0;
          for (var cw = 0; cw < wordBlocks.length; cw++) {
            var isLastWb = (cw === wordBlocks.length - 1);
            if (isLastWb || wordBlocks[cw].hardBreakAfter || wordBlocks[cw].spaceBreakAfter) {
              clausesWb.push([cStart, cw + 1]);
              cStart = cw + 1;
            }
          }

          var totalClauses = clausesWb.length;
          if (totalClauses >= 4) {
            for (var tc = 0; tc < totalClauses; tc++) {
              var rA0 = wordBlocks[clausesWb[tc][0]].aStart;
              var rA1 = wordBlocks[clausesWb[tc][1] - 1].aEnd;
              beatAtomRanges.push([rA0, rA1]);
            }
          } else {
            var clauseVis = new Float64Array(totalClauses);
            var sumClauseVis = 0;
            for (var cv = 0; cv < totalClauses; cv++) {
              var vAcc = 0;
              for (var q = clausesWb[cv][0]; q < clausesWb[cv][1]; q++) vAcc += wordBlocks[q].visLen;
              clauseVis[cv] = vAcc;
              sumClauseVis += vAcc;
            }
            var remBudget = 4;
            for (var ci = 0; ci < totalClauses; ci++) {
              var wb0 = clausesWb[ci][0];
              var wb1 = clausesWb[ci][1];
              var remClauses = totalClauses - ci;
              var maxForClause = Math.max(1, remBudget - (remClauses - 1));
              var share = sumClauseVis > 0 ? Math.round((clauseVis[ci] / sumClauseVis) * 3.8) : 1;
              var minClauseNeed = clauseVis[ci] >= 7.6 ? 3 : (clauseVis[ci] >= 4.8 ? 2 : 1);
              var clauseBudget = Math.max(1, Math.min(maxForClause, Math.max(share, minClauseNeed)));

              var allCjkAtoms = true;
              for (var chk = wb0; chk < wb1; chk++) {
                if (wordBlocks[chk].isWordUnit) { allCjkAtoms = false; break; }
              }
              if (allCjkAtoms) {
                var a0Idx = wordBlocks[wb0].aStart;
                var a1Idx = wordBlocks[wb1 - 1].aEnd;
                var subRanges = splitCjkClauseIntoBeatRanges(atoms, a0Idx, a1Idx, clauseBudget);
                for (var sr = 0; sr < subRanges.length; sr++) beatAtomRanges.push(subRanges[sr]);
                remBudget -= subRanges.length;
              } else {
                beatAtomRanges.push([wordBlocks[wb0].aStart, wordBlocks[wb1 - 1].aEnd]);
                remBudget -= 1;
              }
            }
          }

          while (beatAtomRanges.length > 4) {
            var bestM = 0;
            var bestL = 1e9;
            for (var bm = 0; bm < beatAtomRanges.length - 1; bm++) {
              var lA = (beatAtomRanges[bm][1] - beatAtomRanges[bm][0]) + (beatAtomRanges[bm + 1][1] - beatAtomRanges[bm + 1][0]);
              if (lA < bestL) { bestL = lA; bestM = bm; }
            }
            beatAtomRanges.splice(bestM, 2, [beatAtomRanges[bestM][0], beatAtomRanges[bestM + 1][1]]);
          }
        }

        var sumWeights = 0;
        for (var aw = 0; aw < atoms.length; aw++) sumWeights += atoms[aw].weight.total;
        sumWeights = Math.max(0.1, sumWeights);
        var spanDur = Math.max(0.55, lineEndSec - lineStartSec);
        // Plain LRC interlude guard: cap active singing span to natural human vocal phrasing so beats never drag across an 8-12s instrumental break!
        var naturalSingDur = Math.max(0.72, 0.38 + sumWeights * 0.275);
        var activeSingDur = hasYrc ? (spanDur * 0.90) : Math.min(spanDur * 0.90, naturalSingDur);

        var runW = 0;
        for (var at = 0; at < atoms.length; at++) {
          var atom = atoms[at];
          if (atom.timing && isFinite(atom.timing.start) && isFinite(atom.timing.dur)) {
            atom.startSec = atom.timing.start;
            atom.durSec = Math.max(0.05, atom.timing.dur);
          } else {
            atom.startSec = lineStartSec + (runW / sumWeights) * activeSingDur;
            atom.durSec = Math.max(0.06, (atom.weight.core / sumWeights) * activeSingDur);
          }
          runW += atom.weight.total;
        }

        var K = beatAtomRanges.length;
        var beats = [];
        for (var bi = 0; bi < K; bi++) {
          var r0 = beatAtomRanges[bi][0];
          var r1 = beatAtomRanges[bi][1];
          var bChars = [];
          var bVis = 0;
          var bText = "";
          for (var k = r0; k < r1; k++) {
            var ak = atoms[k];
            var addSp = Boolean(ak.spaceAfter && k < r1 - 1);
            var disp = ak.coreText + (addSp ? " " : "");
            bText += disp;
            bVis += ak.visLen + (addSp ? 0.30 : 0);
            bChars.push({
              text: disp,
              startSec: ak.startSec,
              durSec: ak.durSec,
              lit: false,
              singState: 0,
              lastFillPct: 100.0,
              liftPos: 0,
              liftVel: 0,
              hasTransform: false,
              natX: 0,
              natY: 0,
              natW: 36,
              natH: 48,
              arcDx: 0,
              arcDy: 0,
              arcCx: 0,
              arcCy: 0,
              arcDeg: 0,
              arcTheta: 0,
              caretLeftX: 0,
              caretRightX: 0,
              caretMidY: 0,
              caretH: 48,
              el: null
            });
          }
          var bStart = bChars[0].startSec;
          var lastChObj = bChars[bChars.length - 1];
          var bEnd = Math.max(bStart + 0.12, lastChObj.startSec + lastChObj.durSec);
          var cleanBeatCore = bText.trim().replace(/[，。！？、；：,.;!?\-~…]+$/g, "");
          var isCjkFuncConnector = /^[\u4e00-\u9fff]{1,2}$/.test(cleanBeatCore) &&
            /(^[的了着过在向往从把被给与和及或若当就都也却又再只还]|([的了着过吗呢吧啊呀在于与和]$))/.test(cleanBeatCore);

          var tier = "lead";
          if (K === 1 || bi === K - 1) {
            tier = "hero";
          } else if (bVis <= 2.35 || isCjkFuncConnector || (K >= 3 && bi === 0) || (K >= 4 && bi % 2 === 0)) {
            tier = "support";
          } else {
            tier = "lead";
          }

          beats.push({
            idx: bi,
            text: bText,
            visLen: bVis,
            tier: tier,
            material: tier === "support" ? "pearl" : "solid",
            isAuroraHero: tier === "hero",
            computedFontPx: tier === "hero" ? 124 : (tier === "support" ? 36 : 46),
            spine: "",
            enterStyle: tier === "hero" ? "shutter-slice" : "slit-riser",
            glideSign: ((bi % 2 === 0) ? -1 : 1) * ((_mvVocalSceneNum % 2 === 0) ? 1 : -1),
            startSec: bStart,
            endSec: bEnd,
            chars: bChars,
            el: null,
            beatTextEl: null,
            slitMaskEl: null,
            shutterPairEl: null,
            bladeTopEl: null,
            bladeBotEl: null,
            shutterLocked: false,
            slitLanded: false,
            w: 160,
            h: 68,
            envHalfW: 80,
            envHalfH: 34,
            isArcBeat: false,
            arcSign: 1,
            arcMidY: 0,
            domFontPx: 64,
            domFontWeight: "800",
            charFrac0: null,
            charFrac1: null,
            bx: 0,
            by: 0,
            bz: 0,
            bRotY: 0,
            bRotZ: 0,
            baseScale: 1.0,
            liveDx: 0,
            liveDy: 0,
            liveScale: 1.0,
            revealProg: 0,
            hasClipPath: false,
            holdEnv: 0,
            converged: false,
            landed: false,
            focused: false,
            landPerfMs: 0,
            spPos: 0,
            spVel: 0,
            pulsePos: 0,
            pulseVel: 0
          });
        }

        // Three Signature PV Cinema Entrances: slit-riser / shutter-slice / prism-unfold
        var heroPvCycle = ["shutter-slice", "shutter-slice", "prism-unfold", "shutter-slice", "slit-riser", "shutter-slice"];
        var leadPvCycle = ["slit-riser", "prism-unfold", "shutter-slice", "slit-riser", "prism-unfold", "slit-riser"];
        var famIdx = Math.abs(_mvVocalSceneNum) % 6;
        for (var ei = 0; ei < K; ei++) {
          var eb = beats[ei];
          eb.material = eb.tier === "support" ? "pearl" : "solid";
          eb.spine = "";
          if (eb.tier === "hero") {
            eb.enterStyle = climaxEnv >= 0.36 ? "shutter-slice" : heroPvCycle[(famIdx + ei) % heroPvCycle.length];
          } else {
            eb.enterStyle = leadPvCycle[(famIdx + ei * 2) % leadPvCycle.length];
          }
        }

        return beats;
      }

      function evalSmoothStep(t) {
        if (t <= 0) return 0;
        if (t >= 1) return 1;
        return t * t * (3.0 - 2.0 * t);
      }

      // Silky C2 quintic-blended deceleration curve: zero harsh linear cutoff, cushioned tail settle!
      function evalSilkyDecel(t) {
        if (t <= 0) return 0;
        if (t >= 1) return 1;
        var inv = 1.0 - t;
        var q = 1.0 - inv * inv * inv * inv;
        var s = t * t * (3.0 - 2.0 * t);
        return q * 0.78 + s * 0.22;
      }

      // Exact cubic-bezier(0.16, 1.0, 0.3, 1.0) evaluator for smooth cinema motion
      function evalEditorialBezier(t) {
        if (t <= 0) return 0;
        if (t >= 1) return 1;
        var u = t;
        for (var it = 0; it < 5; it++) {
          var inv = 1.0 - u;
          var bx = 0.48 * inv * inv * u + 0.90 * inv * u * u + u * u * u;
          var err = bx - t;
          if (Math.abs(err) < 1e-5) break;
          var dbx = 0.48 * inv * (1.0 - 3.0 * u) + 0.90 * u * (2.0 - 3.0 * u) + 3.0 * u * u;
          if (Math.abs(dbx) < 1e-5) break;
          u = Math.max(0, Math.min(1, u - err / dbx));
        }
        var om = 1.0 - u;
        return 1.0 - om * om * om;
      }

      function computeBeatWaitingTransform(bp) {
        var tx = bp.bx - bp.w * 0.5;
        var ty = bp.by - bp.h * 0.5;
        var tz = bp.bz || 0;
        var bSc = bp.baseScale || 1.0;
        if (bp.enterStyle === "prism-unfold") {
          tz -= 18.0;
        }
        return (
          "translate3d(" + tx.toFixed(1) + "px," + ty.toFixed(1) + "px," + tz.toFixed(1) + "px) " +
          "scale(" + bSc.toFixed(4) + ")"
        );
      }

      function resetLiveOrnamentRefs() {
        _mvOrnWaveEl = null;
        _mvOrnWavePathEl = null;
        _mvOrnCaretEl = null;
        _mvOrnSparkEl = null;
        _mvOrnArcEl = null;
        _mvOrnArcBaseTransform = "";
        _mvOrnHorizonEl = null;
        _mvWaterReflectEl = null;
        _mvStageWaterMirrorEl = null;
        _mvMirrorBeatEls = [];
        _mvOrnMeasureBarEl = null;
        _mvOrnMeasureTagEl = null;
        _mvOrnConstellationEl = null;
        _mvOrnConstLivePathEl = null;
        _mvOrnConstCometEl = null;
        _mvOrnConstNodeEls = [];
        _mvConstTotalLen = 0;
        _mvConstNodeCumLens = [];
        _mvStepTickEls = [];
        _mvBgMonolithCvsEl = null;
        _mvBgMonolithCssW = 0;
        _mvBgMonolithCssH = 0;
        _mvCaretInit = false;
        _mvCaretPaused = true;
        _mvSparkHeroTriggered = false;
        _mvSparkActiveCharKey = "";
      }

      function fmtSceneSlateClockSec(sec) {
        var total = Math.max(0, Math.floor(isFinite(sec) ? sec : 0));
        var mm = Math.floor(total / 60);
        var ss = total % 60;
        return (mm < 10 ? "0" : "") + mm + ":" + (ss < 10 ? "0" : "") + ss;
      }

      function fmtScopeTimecode24(sec) {
        var safe = Math.max(0, isFinite(sec) ? sec : 0);
        var total = Math.floor(safe);
        var ff = Math.min(23, Math.floor((safe - total) * 24));
        var mm = Math.floor(total / 60);
        var ss = total % 60;
        return (mm < 10 ? "0" : "") + mm + ":" + (ss < 10 ? "0" : "") + ss + ":" + (ff < 10 ? "0" : "") + ff;
      }

      // Group English sub-word syllables into natural word spans & cap non-hollow .mv-kchar units at <= 10 per beat
      function normalizeKcharUnitsForBeat(charsArr, maxUnits) {
        if (!charsArr || charsArr.length <= 1) return charsArr || [];
        var cap = maxUnits || 10;
        var grouped = [];
        for (var i = 0; i < charsArr.length; i++) {
          var cur = charsArr[i];
          if (grouped.length > 0) {
            var prev = grouped[grouped.length - 1];
            var prevLastCh = prev.text.charAt(prev.text.length - 1);
            var curFirstCh = cur.text.charAt(0);
            if (!/\s$/.test(prev.text) && isHangulOrLatinChar(prevLastCh) && isHangulOrLatinChar(curFirstCh)) {
              var newEnd = Math.max(prev.startSec + prev.durSec, cur.startSec + cur.durSec);
              prev.text += cur.text;
              prev.durSec = Math.max(0.05, newEnd - prev.startSec);
              continue;
            }
          }
          grouped.push({
            text: cur.text,
            startSec: cur.startSec,
            durSec: cur.durSec,
            lit: false,
            singState: 0,
            lastFillPct: 100.0,
            liftPos: 0,
            liftVel: 0,
            hasTransform: false,
            natX: 0,
            natY: 0,
            natW: 36,
            natH: 48,
            arcDx: 0,
            arcDy: 0,
            arcCx: 0,
            arcCy: 0,
            arcDeg: 0,
            arcTheta: 0,
            caretLeftX: 0,
            caretRightX: 0,
            caretMidY: 0,
            caretH: 48,
            el: null
          });
        }
        while (grouped.length > cap) {
          var a = grouped[grouped.length - 2];
          var b = grouped[grouped.length - 1];
          var mEnd = Math.max(a.startSec + a.durSec, b.startSec + b.durSec);
          a.text += b.text;
          a.durSec = Math.max(0.05, mEnd - a.startSec);
          grouped.pop();
        }
        return grouped;
      }

      function extractMonolithCoreKeyword(beats, mainStr) {
        var rawHero = (beats && beats.length > 0) ? String(beats[beats.length - 1].text || "") : String(mainStr || "");
        var cleanHero = stripCjkCoreChar(rawHero);
        if (/[\u4e00-\u9fff]/.test(cleanHero)) {
          var cjkOnly = (cleanHero.match(/[\u4e00-\u9fff]/g) || []).join("");
          if (cjkOnly.length >= 2 && cjkOnly.length <= 4) return cjkOnly;
          if (cjkOnly.length > 4) return cjkOnly.slice(cjkOnly.length - 4);
          var allCjk = (String(mainStr || "").match(/[\u4e00-\u9fff]/g) || []).join("");
          return allCjk.length > 4 ? allCjk.slice(allCjk.length - 4) : (allCjk || "极光");
        }
        var words = String(rawHero || mainStr || "").trim().replace(/[^A-Za-z0-9\s']/g, "").split(/\s+/).filter(Boolean);
        if (words.length > 0) {
          var pick = words[words.length - 1];
          for (var wi = words.length - 1; wi >= 0; wi--) {
            if (words[wi].length >= 3) { pick = words[wi]; break; }
          }
          return pick.slice(0, 8).toUpperCase();
        }
        return cleanHero.slice(0, 4) || "LGMP";
      }

      function renderMonolithHollowCanvas(cvs, keywordText) {
        if (!cvs || !keywordText) return;
        var txt = String(keywordText).trim();
        if (!txt) return;
        var isCjk = /[\u4e00-\u9fff]/.test(txt);
        var fontPx = isCjk ? (txt.length >= 4 ? 192 : 212) : (txt.length >= 6 ? 168 : 196);
        var S = 2;
        var fontSpec = "900 " + fontPx + "px 'Segoe UI', 'PingFang SC', 'HarmonyOS Sans SC', 'Microsoft YaHei UI', sans-serif";
        var measureCtx = cvs.getContext("2d");
        if (!measureCtx) return;
        measureCtx.font = fontSpec;
        var trackPx = isCjk ? Math.round(fontPx * 0.10) : Math.round(fontPx * 0.06);
        var chars = txt.split("");
        var totalAdv = 0;
        var charWidths = [];
        for (var i = 0; i < chars.length; i++) {
          var cw = Math.max(fontPx * 0.42, measureCtx.measureText(chars[i]).width);
          charWidths.push(cw);
          totalAdv += cw + (i < chars.length - 1 ? trackPx : 0);
        }
        var padX = 44;
        var padY = 42;
        var cssW = Math.ceil(totalAdv + padX * 2);
        var cssH = Math.ceil(fontPx * 1.24 + padY * 2);
        cvs.width = cssW * S;
        cvs.height = cssH * S;
        cvs.style.width = cssW + "px";
        cvs.style.height = cssH + "px";
        _mvBgMonolithCssW = cssW;
        _mvBgMonolithCssH = cssH;

        var ctx = cvs.getContext("2d");
        if (!ctx) return;
        ctx.clearRect(0, 0, cvs.width, cvs.height);
        ctx.scale(S, S);
        ctx.font = fontSpec;
        ctx.lineJoin = "round";
        ctx.lineCap = "round";
        ctx.miterLimit = 2;
        ctx.textAlign = "left";
        ctx.textBaseline = "alphabetic";
        var baseY = padY + fontPx * 0.88;
        var outerStroke = 2.15;

        // Pass 1: Crisp outer contour stroke across all characters
        ctx.globalCompositeOperation = "source-over";
        ctx.strokeStyle = "#ffffff";
        ctx.lineWidth = outerStroke * 2.0;
        var penX = padX;
        for (var c1 = 0; c1 < chars.length; c1++) {
          ctx.strokeText(chars[c1], penX, baseY);
          penX += charWidths[c1] + trackPx;
        }
        // Pass 2: 100% interior knockout so overlapping CJK strokes merge into a pure architectural hollow silhouette!
        ctx.globalCompositeOperation = "destination-out";
        ctx.fillStyle = "#000000";
        penX = padX;
        for (var c2 = 0; c2 < chars.length; c2++) {
          ctx.fillText(chars[c2], penX, baseY);
          penX += charWidths[c2] + trackPx;
        }
      }

      function ensureMultiBeatsForMacroArchetype(beats) {
        if (!beats || beats.length !== 1 || beats[0].chars.length < 4) return beats;
        var orig = beats[0];
        var mid = findSmartTwoWayCharSplitIdx(orig.chars);
        var c0 = orig.chars.slice(0, mid);
        var c1 = orig.chars.slice(mid);
        var t0 = c0.map(function (c) { return c.text; }).join("");
        var t1 = c1.map(function (c) { return c.text; }).join("");
        var makeHalfBeat = function (idx, charsArr, txt, tierVal, gSign) {
          return {
            idx: idx,
            text: txt,
            visLen: computeVisualTextLen(txt),
            tier: tierVal,
            material: tierVal === "support" ? "pearl" : "solid",
            isAuroraHero: tierVal === "hero",
            computedFontPx: tierVal === "hero" ? 124 : 38,
            spine: "",
            enterStyle: tierVal === "hero" ? "shutter-slice" : "slit-riser",
            glideSign: gSign,
            startSec: charsArr[0].startSec,
            endSec: Math.max(charsArr[0].startSec + 0.12, charsArr[charsArr.length - 1].startSec + charsArr[charsArr.length - 1].durSec),
            chars: charsArr,
            el: null,
            beatTextEl: null,
            slitMaskEl: null,
            shutterPairEl: null,
            bladeTopEl: null,
            bladeBotEl: null,
            shutterLocked: false,
            slitLanded: false,
            w: 160,
            h: 68,
            envHalfW: 80,
            envHalfH: 34,
            isArcBeat: false,
            arcSign: 1,
            arcMidY: 0,
            bx: 0,
            by: 0,
            bz: 0,
            bRotY: 0,
            bRotZ: 0,
            baseScale: 1.0,
            liveDx: 0,
            liveDy: 0,
            liveScale: 1.0,
            revealProg: 0,
            hasClipPath: false,
            holdEnv: 0,
            converged: false,
            landed: false,
            focused: false,
            landPerfMs: 0,
            spPos: 0,
            spVel: 0,
            pulsePos: 0,
            pulseVel: 0
          };
        };
        return [
          makeHalfBeat(0, c0, t0, "support", -1),
          makeHalfBeat(1, c1, t1, "hero", 1)
        ];
      }

      function syncInterludeDotsUi(active, litMask, kickPulse) {
        if (!mvInterludeDotsEl) return;
        var wantActive = Boolean(active && !_immPureVisual && _immersiveActive);
        if (wantActive !== _mvInterludeActive) {
          _mvInterludeActive = wantActive;
          mvInterludeDotsEl.classList.toggle("is-active", wantActive);
        }
        if (!wantActive && _mvInterludeLitMask === 0) return;
        _mvInterludeLitMask = wantActive ? litMask : 0;
        for (var di = 0; di < mvInterludeDotNodes.length; di++) {
          var dotNode = mvInterludeDotNodes[di];
          if (!dotNode) continue;
          var isLit = wantActive && ((litMask & (1 << di)) !== 0);
          dotNode.classList.toggle("is-lit", isLit);
          if (wantActive && !isLit && kickPulse > 0.01) {
            var idleOp = Math.min(0.58, 0.24 + kickPulse * 0.26);
            dotNode.style.opacity = idleOp.toFixed(2);
          } else if (dotNode.style.opacity !== "") {
            dotNode.style.opacity = "";
          }
        }
      }

      function isBeatEligibleForHollow(beat) {
        if (!beat || (beat.tier !== "lead" && beat.tier !== "support") || beat.spine === "vertical" || beat.isArcBeat) {
          return false;
        }
        var txt = String(beat.text || "").trim();
        if (!txt) return false;
        var cjkMatches = txt.match(/[\u4e00-\u9fff]/g);
        if (cjkMatches && cjkMatches.length > 0) {
          return cjkMatches.length <= 3;
        }
        return beat.visLen <= 6.4;
      }

      function computePosterTierFontPx(beat, totalBeats, sw, sh, archetype) {
        var vwRatio = Math.max(0.68, Math.min(1.24, sw / 1440.0));
        var vhRatio = Math.max(0.68, Math.min(1.22, sh / 900.0));
        var vLen = Math.max(1.0, beat.visLen || 2.0);

        if (beat.spine === "vertical") {
          if (beat.tier === "hero" || beat.tier === "colossal") {
            var baseVHero = Math.round(86 * Math.min(vwRatio, vhRatio));
            var fitVHero = Math.floor((sh * 0.54) / Math.max(2.2, vLen * 1.28));
            return Math.max(52, Math.min(96, Math.min(baseVHero, fitVHero)));
          }
          var baseVSub = beat.tier === "support" ? Math.round(35 * vhRatio) : Math.round(44 * vhRatio);
          var fitVSub = Math.floor((sh * 0.48) / Math.max(2.2, vLen * 1.26));
          return Math.max(32, Math.min(50, Math.min(baseVSub, fitVSub)));
        }

        if (beat.isArcBeat) {
          var idealArc = vLen <= 4.2 ? 124 : (vLen <= 6.2 ? 110 : 94);
          var scaledArc = Math.round(idealArc * vwRatio);
          var fitArc = Math.floor((sw * 0.68) / Math.max(3.6, vLen * 1.08));
          return Math.max(56, Math.min(130, Math.min(scaledArc, fitArc)));
        }

        if (beat.tier === "support" || beat.tier === "sub") {
          var supPx = Math.round((34 + Math.min(1, climaxEnv) * 4) * vwRatio);
          var fitSup = Math.floor((sw * 0.44) / Math.max(2.5, vLen * 1.04));
          return Math.max(32, Math.min(40, Math.min(supPx, fitSup)));
        }

        if (beat.tier === "lead") {
          var leadPx = Math.round((45 + Math.min(1, climaxEnv) * 5) * vwRatio);
          var fitLead = Math.floor((sw * 0.52) / Math.max(2.8, vLen * 1.05));
          return Math.max(38, Math.min(54, Math.min(leadPx, fitLead)));
        }

        // Hero / Colossal focal monument: 112..136px巨幕尺度 with viewport-safe clamping
        var rawHero = 112;
        if (vLen <= 2.4) rawHero = 132 + Math.min(1, climaxEnv) * 4;
        else if (vLen <= 3.4) rawHero = 126 + Math.min(1, climaxEnv) * 6;
        else if (vLen <= 4.4) rawHero = 120 + Math.min(1, climaxEnv) * 6;
        else if (vLen <= 5.5) rawHero = 112 + Math.min(1, climaxEnv) * 4;
        else rawHero = 108;

        var isInlineMultiRow = (
          totalBeats >= 2 &&
          (archetype === "split-horizon" || archetype === "constellation-drift" || archetype === "cinemascope-239")
        );
        var availHeroW = sw * (isInlineMultiRow ? (totalBeats >= 3 ? 0.56 : 0.64) : 0.74);
        var safeHeroMax = Math.floor(availHeroW / Math.max(2.4, vLen * 1.05));
        var safeHeroH = Math.floor(sh * 0.21);
        return Math.max(64, Math.min(136, Math.min(Math.round(rawHero * vwRatio), safeHeroMax, safeHeroH)));
      }

      function mergeBeatsIntoCelestialArc(beats) {
        if (!beats || beats.length <= 1) {
          if (beats && beats.length === 1) {
            beats[0].isArcBeat = true;
            beats[0].tier = "hero";
            beats[0].isAuroraHero = true;
            beats[0].material = "solid";
            beats[0].enterStyle = "prism-unfold";
          }
          return beats;
        }
        var mergedChars = [];
        var mergedText = "";
        var totalVis = 0;
        for (var bi = 0; bi < beats.length; bi++) {
          var b = beats[bi];
          for (var ci = 0; ci < b.chars.length; ci++) {
            var chClone = b.chars[ci];
            if (bi < beats.length - 1 && ci === b.chars.length - 1) {
              var nextFirst = beats[bi + 1].chars[0] ? beats[bi + 1].chars[0].text : "";
              var curLast = chClone.text.charAt(chClone.text.length - 1);
              if (!/\s$/.test(chClone.text) && (isHangulOrLatinChar(curLast) || isHangulOrLatinChar(nextFirst.charAt(0)))) {
                chClone.text += " ";
                totalVis += 0.30;
              }
            }
            mergedChars.push(chClone);
            mergedText += chClone.text;
          }
          totalVis += b.visLen;
        }
        var firstB = beats[0];
        var lastB = beats[beats.length - 1];
        firstB.idx = 0;
        firstB.text = mergedText;
        firstB.visLen = totalVis;
        firstB.chars = mergedChars;
        firstB.startSec = mergedChars[0].startSec;
        firstB.endSec = Math.max(firstB.startSec + 0.16, lastB.endSec);
        firstB.tier = "hero";
        firstB.isAuroraHero = true;
        firstB.material = "solid";
        firstB.spine = "";
        firstB.isArcBeat = true;
        firstB.enterStyle = "prism-unfold";
        return [firstB];
      }

      function ensurePoetryScrollBeats(beats) {
        if (!beats || !beats.length) return beats;
        if (beats.length === 1 && beats[0].chars.length >= 4) {
          var orig = beats[0];
          var mid = findSmartTwoWayCharSplitIdx(orig.chars);
          var c0 = orig.chars.slice(0, mid);
          var c1 = orig.chars.slice(mid);
          var t0 = c0.map(function (c) { return c.text; }).join("");
          var t1 = c1.map(function (c) { return c.text; }).join("");
          var b0 = {
            idx: 0, text: t0, visLen: computeVisualTextLen(t0), tier: "support", material: "pearl", isAuroraHero: false, computedFontPx: 38,
            spine: "vertical", enterStyle: "prism-unfold", glideSign: -1,
            startSec: c0[0].startSec, endSec: c0[c0.length - 1].startSec + c0[c0.length - 1].durSec,
            chars: c0, el: null, beatTextEl: null, slitMaskEl: null, shutterPairEl: null, bladeTopEl: null, bladeBotEl: null, shutterLocked: false, slitLanded: false,
            w: 72, h: 180, envHalfW: 36, envHalfH: 90, isArcBeat: false, arcSign: 1, arcMidY: 0,
            bx: 0, by: 0, bz: 0, bRotY: 0, bRotZ: 0, baseScale: 1.0, liveDx: 0, liveDy: 0, liveScale: 1.0,
            revealProg: 0, hasClipPath: false, holdEnv: 0, converged: false, landed: false, focused: false,
            landPerfMs: 0, spPos: 0, spVel: 0, pulsePos: 0, pulseVel: 0
          };
          var b1 = {
            idx: 1, text: t1, visLen: computeVisualTextLen(t1), tier: "hero", material: "solid", isAuroraHero: true, computedFontPx: 84,
            spine: "vertical", enterStyle: "prism-unfold", glideSign: 1,
            startSec: c1[0].startSec, endSec: c1[c1.length - 1].startSec + c1[c1.length - 1].durSec,
            chars: c1, el: null, beatTextEl: null, slitMaskEl: null, shutterPairEl: null, bladeTopEl: null, bladeBotEl: null, shutterLocked: false, slitLanded: false,
            w: 84, h: 180, envHalfW: 42, envHalfH: 90, isArcBeat: false, arcSign: 1, arcMidY: 0,
            bx: 0, by: 0, bz: 0, bRotY: 0, bRotZ: 0, baseScale: 1.0, liveDx: 0, liveDy: 0, liveScale: 1.0,
            revealProg: 0, hasClipPath: false, holdEnv: 0, converged: false, landed: false, focused: false,
            landPerfMs: 0, spPos: 0, spVel: 0, pulsePos: 0, pulseVel: 0
          };
          return [b0, b1];
        }
        return beats;
      }

      function buildStarTrackArcSvgHtml() {
        return (
          '<svg class="mv-orn-arc" width="460" height="460" viewBox="-230 -230 460 460" aria-hidden="true">' +
            '<path d="M -168.9 -99.3 A 196 196 0 0 1 99.3 -168.9"/>' +
            '<path d="M 168.9 99.3 A 196 196 0 0 1 -99.3 168.9"/>' +
            '<path d="M -154.2 66.2 A 168 168 0 0 1 -154.2 -66.2" stroke-dasharray="3 8" opacity="0.72"/>' +
            '<path d="M 154.2 -66.2 A 168 168 0 0 1 154.2 66.2" stroke-dasharray="3 8" opacity="0.72"/>' +
            '<path d="M 0 -203 L 0 -189 M 0 189 L 0 203 M -203 0 L -189 0 M 189 0 L 203 0" opacity="0.85"/>' +
            '<circle cx="99.3" cy="-168.9" r="1.8" fill="currentColor" stroke="none"/>' +
            '<circle cx="-99.3" cy="168.9" r="1.8" fill="currentColor" stroke="none"/>' +
          '</svg>'
        );
      }

      var _hollowGlyphCanvasCache = new Map();

      // 4x Supersampled Skia Vector Outer-Contour Hollow Glyph Renderer (strokeText + destination-out fillText -> 0 burrs, 0 internal stroke webs!)
      function stampCrispHollowCanvases(rootEl) {
        if (!rootEl) return;
        var nodes = (rootEl.classList && (rootEl.classList.contains("mv-bchar") || rootEl.classList.contains("mv-kchar")))
          ? [rootEl]
          : rootEl.querySelectorAll(".mv-bchar, .mv-kchar");
        var S = 4;
        for (var i = 0; i < nodes.length; i++) {
          var el = nodes[i];
          if (!el) continue;
          var rawTxt = el.getAttribute("data-ch") || el.textContent || "";
          if (!rawTxt || !rawTxt.trim()) continue;
          var w = el.offsetWidth;
          var h = el.offsetHeight;
          if (w < 2 || h < 2) continue;

          var cw = Math.round(w * S);
          var ch = Math.round(h * S);
          var existingCvs = el.querySelector(".mv-hollow-cvs");
          if (existingCvs && existingCvs.width === cw && existingCvs.height === ch) {
            continue;
          }

          var cs = window.getComputedStyle(el);
          var fontSizePx = parseFloat(cs.fontSize) || 56;
          var isVert = Boolean(cs.writingMode && cs.writingMode.indexOf("vertical") === 0);
          var key = [
            w, h,
            cs.fontWeight,
            cs.fontSize,
            cs.fontFamily,
            cs.letterSpacing,
            isVert ? "V" : "H",
            rawTxt
          ].join("|");

          var cachedCvs = _hollowGlyphCanvasCache.get(key);
          if (!cachedCvs) {
            cachedCvs = document.createElement("canvas");
            cachedCvs.width = cw;
            cachedCvs.height = ch;
            var ctx = cachedCvs.getContext("2d");
            if (ctx) {
              ctx.scale(S, S);
              ctx.font = cs.fontWeight + " " + cs.fontSize + " " + cs.fontFamily;
              if ("letterSpacing" in ctx) {
                try { ctx.letterSpacing = cs.letterSpacing; } catch (_) {}
              }
              ctx.lineJoin = "round";
              ctx.lineCap = "round";
              ctx.miterLimit = 2;
              ctx.textAlign = "left";
              ctx.textBaseline = "alphabetic";

              var drawTxt = isVert ? rawTxt.trim() : rawTxt.replace(/\s+$/, "");
              var m = ctx.measureText(drawTxt);
              var drawX = 0;
              var drawY = 0;
              if (isVert) {
                var abL = (typeof m.actualBoundingBoxLeft === "number") ? m.actualBoundingBoxLeft : 0;
                var abR = (typeof m.actualBoundingBoxRight === "number" && m.actualBoundingBoxRight > 0) ? m.actualBoundingBoxRight : fontSizePx;
                var abA = (typeof m.actualBoundingBoxAscent === "number" && m.actualBoundingBoxAscent > 0) ? m.actualBoundingBoxAscent : (fontSizePx * 0.78);
                var abD = (typeof m.actualBoundingBoxDescent === "number") ? m.actualBoundingBoxDescent : (fontSizePx * 0.18);
                drawX = w * 0.5 + (abL - abR) * 0.5;
                drawY = h * 0.5 + (abA - abD) * 0.5;
              } else {
                var padLeft = parseFloat(cs.paddingLeft) || 0;
                var padTop = parseFloat(cs.paddingTop) || 0;
                var lineH = parseFloat(cs.lineHeight) || (fontSizePx * 1.22);
                var fAsc = (typeof m.fontBoundingBoxAscent === "number" && m.fontBoundingBoxAscent > 0) ? m.fontBoundingBoxAscent : (fontSizePx * 0.80);
                var fDesc = (typeof m.fontBoundingBoxDescent === "number" && m.fontBoundingBoxDescent > 0) ? m.fontBoundingBoxDescent : (fontSizePx * 0.20);
                drawX = padLeft;
                drawY = padTop + (lineH - (fAsc + fDesc)) * 0.5 + fAsc;
              }

              // Pass 1: Rounded vector double-width outer stroke
              var outerW = Math.max(1.60, Math.min(2.35, fontSizePx * 0.028));
              ctx.globalCompositeOperation = "source-over";
              ctx.strokeStyle = "#ffffff";
              ctx.lineWidth = outerW * 2.0;
              ctx.strokeText(drawTxt, drawX, drawY);

              // Pass 2: 100% vector destination-out interior knockout (0 internal stroke crossings, 0 gray sticker fill!)
              ctx.globalCompositeOperation = "destination-out";
              ctx.fillStyle = "#000000";
              ctx.fillText(drawTxt, drawX, drawY);
            }
            if (_hollowGlyphCanvasCache.size >= 360) {
              var oldestKey = _hollowGlyphCanvasCache.keys().next().value;
              if (oldestKey !== undefined) _hollowGlyphCanvasCache.delete(oldestKey);
            }
            _hollowGlyphCanvasCache.set(key, cachedCvs);
          }

          var dstCvs = existingCvs;
          if (!dstCvs) {
            dstCvs = document.createElement("canvas");
            dstCvs.className = "mv-hollow-cvs";
            dstCvs.setAttribute("aria-hidden", "true");
            el.appendChild(dstCvs);
          }
          dstCvs.width = cw;
          dstCvs.height = ch;
          var dstCtx = dstCvs.getContext("2d");
          if (dstCtx) {
            dstCtx.clearRect(0, 0, cw, ch);
            dstCtx.drawImage(cachedCvs, 0, 0);
          }
        }
      }

      function positionSparkOnBeat(sparkEl, targetBeat) {
        if (!sparkEl || !targetBeat) return;
        var sx = targetBeat.bx + (targetBeat.envHalfW || targetBeat.w * 0.5) + 8.0;
        var sy = targetBeat.by - (targetBeat.envHalfH || targetBeat.h * 0.5) * 0.78 - 6.0;
        sparkEl.style.transform = "translate3d(" + sx.toFixed(1) + "px," + sy.toFixed(1) + "px,12px)";
      }

      // Measure real DOM offsetWidth / offsetHeight & compute 12 distinct Macro Theatrical Archetype Blueprints + Micro-Ornaments!
      function layoutKineticBeatsIn3DSpace() {
        var K = _mvBeats.length;
        if (!K || _mvShowingCredits) return;

        var sr = npSheet.getBoundingClientRect();
        var sw = Math.max(640, sr.width || window.innerWidth || 1440);
        var sh = Math.max(420, sr.height || window.innerHeight || 900);
        var isPoetryScroll = (_mvArchetype === "poetry-scroll");
        var isCelestialArc = (_mvArchetype === "celestial-arc");
        var isDiagonalDialogue = (_mvArchetype === "diagonal-dialogue");
        var isManuscriptCaret = (_mvArchetype === "manuscript-caret");
        var isChorusSymphony = (_mvArchetype === "chorus-symphony");
        var isStaircaseCascade = (_mvArchetype === "staircase-cascade");
        var isSplitHorizon = (_mvArchetype === "split-horizon");
        var isPendulumVerse = (_mvArchetype === "pendulum-verse");
        var isConstellationDrift = (_mvArchetype === "constellation-drift");
        var isImaxMonolith = (_mvArchetype === "imax-monolith");
        var isCinemascope239 = (_mvArchetype === "cinemascope-239");

        for (var m = 0; m < K; m++) {
          var bm = _mvBeats[m];
          bm.bz = 0;
          bm.bRotY = 0;
          bm.bRotZ = 0;
          bm.baseScale = 1.0;
          bm.isArcBeat = isCelestialArc;
          bm.spine = isPoetryScroll ? "vertical" : "";
          bm.computedFontPx = computePosterTierFontPx(bm, K, sw, sh, _mvArchetype);
          bm.domFontPx = bm.computedFontPx;
          if (bm.el) {
            if (bm.spine === "vertical") {
              bm.el.setAttribute("data-spine", "vertical");
            } else {
              bm.el.removeAttribute("data-spine");
            }
            bm.el.style.fontSize = bm.computedFontPx + "px";
            bm.el.style.transform = "none";
            for (var rci = 0; rci < bm.chars.length; rci++) {
              if (bm.chars[rci].el) {
                bm.chars[rci].el.style.transform = "";
              }
            }
            var wasWaiting = bm.el.classList.contains("is-waiting");
            if (wasWaiting) {
              bm.el.style.visibility = "hidden";
              bm.el.classList.remove("is-waiting");
              bm.el.classList.add("is-landed");
            }
            var fallbackW = bm.spine === "vertical" ? bm.computedFontPx : Math.round(bm.visLen * bm.computedFontPx);
            var fallbackH = bm.spine === "vertical" ? Math.round(bm.visLen * bm.computedFontPx * 1.24) : Math.round(bm.computedFontPx * 1.22);
            bm.w = Math.max(28, bm.el.offsetWidth || fallbackW);
            bm.h = Math.max(28, bm.el.offsetHeight || fallbackH);
            bm.envHalfW = bm.w * 0.5;
            bm.envHalfH = bm.h * 0.5;

            if (bm.material === "hollow") {
              stampCrispHollowCanvases(bm.el);
            }

            var estPen = 0;
            var estPenY = 0;
            var totalCharsM = Math.max(1, bm.chars.length);
            for (var mci = 0; mci < bm.chars.length; mci++) {
              var mch = bm.chars[mci];
              var cNode = mch.el;
              var cw = (cNode && cNode.offsetWidth > 0) ? cNode.offsetWidth : (bm.w / totalCharsM);
              var chH = (cNode && cNode.offsetHeight > 0) ? cNode.offsetHeight : (bm.spine === "vertical" ? (bm.h / totalCharsM) : bm.h);
              var cl = (cNode && cNode.offsetWidth > 0) ? cNode.offsetLeft : estPen;
              var ct = (cNode && cNode.offsetHeight > 0) ? cNode.offsetTop : estPenY;
              mch.natW = cw;
              mch.natH = chH;
              mch.natLeft = cl;
              mch.natX = (cl + cw * 0.5) - bm.w * 0.5;
              mch.natY = (ct + chH * 0.5) - bm.h * 0.5;
              mch.arcDx = 0;
              mch.arcDy = 0;
              mch.arcCx = 0;
              mch.arcCy = 0;
              mch.arcDeg = 0;
              mch.arcTheta = 0;
              estPen += cw;
              estPenY += chH;
            }

            if (wasWaiting) {
              bm.el.classList.remove("is-landed");
              bm.el.classList.add("is-waiting");
              bm.el.style.visibility = "";
            }
          }
        }
        _mvPortalLayoutCache = null;

        var sceneSign = (_mvVocalSceneNum % 2 === 0) ? 1 : -1;

        if (isCelestialArc) {
          // Archetype 1: celestial-arc (Blueprint 8) — Every .mv-bchar curves along radius R = 540..660px celestial ring!
          var bArc = _mvBeats[0];
          bArc.bx = 0;
          bArc.by = 0;
          bArc.baseScale = 1.0;
          var arcSign = _mvArcPolarity;
          bArc.arcSign = arcSign;
          var arcR = Math.max(540.0, Math.min(660.0, 495.0 + bArc.w * 0.22));
          var arcSpread = bArc.chars.length <= 6 ? 1.24 : 1.13;
          var arcMinCx = 1e9, arcMaxCx = -1e9, arcMinCy = 1e9, arcMaxCy = -1e9;
          for (var aci = 0; aci < bArc.chars.length; aci++) {
            var ach = bArc.chars[aci];
            var theta = Math.max(-0.66, Math.min(0.66, (ach.natX * arcSpread) / arcR));
            var cx = arcR * Math.sin(theta);
            var cy = arcSign * arcR * (1.0 - Math.cos(theta)) * 0.82;
            var rotDeg = arcSign * (theta * 180.0 / Math.PI) * 0.86;
            ach.arcTheta = theta;
            ach.arcCx = cx;
            ach.arcCy = cy;
            ach.arcDeg = rotDeg;
            if (cx - ach.natW * 0.5 < arcMinCx) arcMinCx = cx - ach.natW * 0.5;
            if (cx + ach.natW * 0.5 > arcMaxCx) arcMaxCx = cx + ach.natW * 0.5;
            if (cy < arcMinCy) arcMinCy = cy;
            if (cy > arcMaxCy) arcMaxCy = cy;
          }
          var arcMidY = (arcMinCy + arcMaxCy) * 0.5;
          bArc.arcMidY = arcMidY;
          for (var acj = 0; acj < bArc.chars.length; acj++) {
            var ach2 = bArc.chars[acj];
            ach2.arcDx = ach2.arcCx - ach2.natX;
            ach2.arcDy = ach2.arcCy - arcMidY;
            if (ach2.el) {
              ach2.el.style.transform =
                "translate3d(" + ach2.arcDx.toFixed(1) + "px," + ach2.arcDy.toFixed(1) + "px,0px) " +
                "rotateZ(" + ach2.arcDeg.toFixed(2) + "deg)";
              ach2.hasTransform = true;
            }
          }
          bArc.envHalfW = Math.max(bArc.w * 0.5, (arcMaxCx - arcMinCx) * 0.5 + 24.0);
          bArc.envHalfH = bArc.h * 0.5 + (arcMaxCy - arcMinCy) * 0.5 + 18.0;
        } else if (isPoetryScroll) {
          // Archetype 2: poetry-scroll (Blueprint 9) — Right-to-left vertical waterfall scroll (colGap 48..64px, stagger 28..52px)!
          var colGapX = K <= 2 ? 62 : (K === 3 ? 54 : 48);
          var staggerStepY = K <= 2 ? 46 : (K === 3 ? 36 : 28);
          var penRightX = 0;
          for (var pCol = 0; pCol < K; pCol++) {
            var bCol = _mvBeats[pCol];
            bCol.baseScale = (pCol === K - 1 && bCol.tier === "hero" && K >= 2) ? 0.90 : 1.0;
            var colEffW = bCol.w * bCol.baseScale;
            var colEffH = bCol.h * bCol.baseScale;
            bCol.bx = penRightX - colEffW * 0.5;
            bCol.by = pCol * staggerStepY + colEffH * 0.5;
            bCol.envHalfW = colEffW * 0.5;
            bCol.envHalfH = colEffH * 0.5;
            penRightX -= (colEffW + colGapX);
          }
        } else if (isDiagonalDialogue && K >= 2) {
          // Archetype 3: diagonal-dialogue (Blueprint 7) — Wide IMAX Upper-left call ✕ Lower-right response with diagonal wave corridor!
          var heroDiag = _mvBeats[K - 1];
          heroDiag.baseScale = 1.08;
          var leftMarginDiag = -Math.min(340, sw * 0.25);
          var curTopDiag = 0;
          for (var di = 0; di < K - 1; di++) {
            var bDiag = _mvBeats[di];
            var dSc = bDiag.baseScale || 1.0;
            var dW = bDiag.w * dSc;
            var dH = bDiag.h * dSc;
            bDiag.bx = leftMarginDiag + di * 36 + dW * 0.5;
            bDiag.by = curTopDiag + dH * 0.5;
            bDiag.envHalfW = dW * 0.5;
            bDiag.envHalfH = dH * 0.5;
            curTopDiag += dH + 16;
          }
          var diagCorridorY = 68;
          var hEffWD = heroDiag.w * heroDiag.baseScale;
          var hEffHD = heroDiag.h * heroDiag.baseScale;
          var rightMarginDiag = Math.min(340, sw * 0.25);
          heroDiag.bx = Math.max(96, rightMarginDiag - hEffWD * 0.42);
          heroDiag.by = (curTopDiag - 16) + diagCorridorY + hEffHD * 0.5;
          heroDiag.envHalfW = hEffWD * 0.5;
          heroDiag.envHalfH = hEffHD * 0.5;
        } else if (isStaircaseCascade && K >= 2) {
          // Archetype 7: staircase-cascade (Blueprint 11) — Grand Swiss Architectural Golden Staircase (+94..152px X, +66..82px Y, +18px Z)!
          var stepDx = K <= 2 ? 152 : (K === 3 ? 122 : 96);
          var stepBaseDy = K <= 2 ? 80 : (K === 3 ? 72 : 64);
          var curStepLeft = 0;
          var curStepCy = 0;
          for (var sci = 0; sci < K; sci++) {
            var bStair = _mvBeats[sci];
            bStair.baseScale = (sci === K - 1 && (bStair.tier === "hero" || bStair.tier === "colossal")) ? 1.08 : 1.02;
            var stEffW = bStair.w * bStair.baseScale;
            var stEffH = bStair.h * bStair.baseScale;
            if (sci === 0) {
              curStepCy = stEffH * 0.5;
            } else {
              var prevSt = _mvBeats[sci - 1];
              var minNoOverlapDy = prevSt.envHalfH + stEffH * 0.5 + 12;
              curStepCy += Math.max(stepBaseDy, minNoOverlapDy);
              curStepLeft += stepDx;
            }
            bStair.bx = curStepLeft + stEffW * 0.5;
            bStair.by = curStepCy;
            bStair.bz = sci * 18.0;
            bStair.envHalfW = stEffW * 0.5;
            bStair.envHalfH = stEffH * 0.5;
          }
        } else if (isSplitHorizon) {
          // Archetype 8: split-horizon (Blueprint 12) — ALL beats float above y = +18px glowing water horizon (by in -68..-22px), mirrored in full-sentence lake reflection below y = +26px!
          var hzGapX = K <= 2 ? 48 : (K === 3 ? 36 : 28);
          var penHzX = 0;
          var elevStagger = [-26, -12, -22, -8];
          for (var shi = 0; shi < K; shi++) {
            var bHz = _mvBeats[shi];
            bHz.baseScale = (shi === K - 1 && K >= 2) ? 1.06 : 0.98;
            bHz.glideSign = (shi % 2 === 0) ? -1 : 1;
            var hzEffW = bHz.w * bHz.baseScale;
            var hzEffH = bHz.h * bHz.baseScale;
            bHz.envHalfW = hzEffW * 0.5;
            bHz.envHalfH = hzEffH * 0.5;
            bHz.bx = penHzX + hzEffW * 0.5;
            // Bottom edge sits cleanly 10..26px above the y = +18px water horizon line!
            var bottomClearAboveHz = (shi === K - 1) ? 10.0 : (16.0 - (elevStagger[shi % elevStagger.length] + 18.0) * 0.5);
            bottomClearAboveHz = Math.max(9.0, Math.min(28.0, bottomClearAboveHz));
            bHz.by = (18.0 - bottomClearAboveHz) - hzEffH * 0.5;
            penHzX += hzEffW + hzGapX;
          }
        } else if (isPendulumVerse) {
          // Archetype 9: pendulum-verse (Blueprint 13) — Wide asymmetric left-right pendulum cadence + A24 1px vertical measure bar & monospace scene slate!
          var pendCurTop = 0;
          var pendSwingX = Math.min(186, Math.max(108, sw * 0.12));
          for (var pvi = 0; pvi < K; pvi++) {
            var bPend = _mvBeats[pvi];
            bPend.baseScale = (pvi === K - 1 && K >= 2) ? 1.08 : 1.02;
            var pvEffW = bPend.w * bPend.baseScale;
            var pvEffH = bPend.h * bPend.baseScale;
            bPend.envHalfW = pvEffW * 0.5;
            bPend.envHalfH = pvEffH * 0.5;
            var isRightSwing = (pvi % 2 === 1);
            bPend.glideSign = isRightSwing ? 1 : -1;
            bPend.bx = (isRightSwing ? pendSwingX : 0) + pvEffW * 0.5;
            bPend.by = pendCurTop + pvEffH * 0.5;
            pendCurTop += pvEffH + 22;
          }
        } else if (isConstellationDrift) {
          // Archetype 10: constellation-drift (Blueprint 14) — Wide-canvas golden constellation star nodes; gentle Y elevation guarantees bottom star corridor NEVER crosses glyphs!
          var constElevOffsets = [-18, 6, -12, 10];
          var constGapX = K <= 2 ? 124 : (K === 3 ? 84 : 56);
          var penConstX = 0;
          for (var cdi = 0; cdi < K; cdi++) {
            var bConst = _mvBeats[cdi];
            bConst.baseScale = (cdi === K - 1 && K >= 2) ? 1.06 : 0.98;
            var cdEffW = bConst.w * bConst.baseScale;
            var cdEffH = bConst.h * bConst.baseScale;
            bConst.envHalfW = cdEffW * 0.5;
            bConst.envHalfH = cdEffH * 0.5;
            bConst.bx = penConstX + cdEffW * 0.5;
            bConst.by = (K === 1 ? 0 : (constElevOffsets[cdi % constElevOffsets.length] * sceneSign));
            bConst.bz = (cdi % 2 === 0) ? 10.0 : -8.0;
            penConstX += cdEffW + constGapX;
          }
        } else if (isImaxMonolith) {
          // Archetype 11: imax-monolith (Blueprint 15) — Giant background hollow monolith + Upper-left Serif lead-in ✕ Lower-right 94px+ Sans focal headline!
          if (K === 1) {
            var bMono0 = _mvBeats[0];
            bMono0.baseScale = 1.12;
            bMono0.bx = 0;
            bMono0.by = 0;
            bMono0.envHalfW = bMono0.w * bMono0.baseScale * 0.5;
            bMono0.envHalfH = bMono0.h * bMono0.baseScale * 0.5;
          } else {
            var monoLeftX = -Math.min(330, sw * 0.24);
            var monoCurTop = 0;
            var monoRowX = monoLeftX;
            var monoRowMaxH = 0;
            for (var mli = 0; mli < K - 1; mli++) {
              var bMonoL = _mvBeats[mli];
              bMonoL.baseScale = 0.98;
              var mlW = bMonoL.w * bMonoL.baseScale;
              var mlH = bMonoL.h * bMonoL.baseScale;
              bMonoL.envHalfW = mlW * 0.5;
              bMonoL.envHalfH = mlH * 0.5;
              if (mli > 0 && (monoRowX - monoLeftX + mlW) > Math.min(540, sw * 0.42)) {
                monoCurTop += monoRowMaxH + 16;
                monoRowX = monoLeftX + 28;
                monoRowMaxH = 0;
              }
              bMonoL.bx = monoRowX + mlW * 0.5;
              bMonoL.by = monoCurTop + mlH * 0.5;
              monoRowX += mlW + 26;
              if (mlH > monoRowMaxH) monoRowMaxH = mlH;
            }
            var heroMono = _mvBeats[K - 1];
            heroMono.baseScale = 1.03;
            var hmW = heroMono.w * heroMono.baseScale;
            var hmH = heroMono.h * heroMono.baseScale;
            heroMono.envHalfW = hmW * 0.5;
            heroMono.envHalfH = hmH * 0.5;
            var monoRightEdge = Math.min(350, sw * 0.26);
            heroMono.bx = Math.max(88, monoRightEdge - hmW * 0.36);
            heroMono.by = monoCurTop + monoRowMaxH + 28 + hmH * 0.5;
            heroMono.bz = 24.0;
          }
        } else if (isCinemascope239) {
          // Archetype 12: cinemascope-239 (Blueprint 16) — Wong Kar-wai / Makoto Shinkai 2.39:1 Anamorphic wide-corridor staggered title cards!
          var scopeGapX = K <= 2 ? 72 : (K === 3 ? 52 : 38);
          var scopeYSteps = [-26, 22, -14, 30];
          var penScopeX = 0;
          for (var csi = 0; csi < K; csi++) {
            var bScope = _mvBeats[csi];
            bScope.baseScale = (csi === K - 1 && K >= 2) ? 1.03 : 0.98;
            var scW = bScope.w * bScope.baseScale;
            var scH = bScope.h * bScope.baseScale;
            bScope.envHalfW = scW * 0.5;
            bScope.envHalfH = scH * 0.5;
            bScope.bx = penScopeX + scW * 0.5;
            bScope.by = (K === 1) ? 0 : (scopeYSteps[csi % scopeYSteps.length] * sceneSign);
            bScope.bz = (csi === K - 1) ? 20.0 : -6.0;
            penScopeX += scW + scopeGapX;
          }
        } else if (isManuscriptCaret) {
          // Archetype 4: manuscript-caret (Blueprint 10) — Refined Serif guide row + Monumental Hero focal line with gliding tuning-fork caret!
          var maxMsW = Math.min(860, sw * 0.68);
          var gapMsX = 24;
          var gapMsY = 18;
          var msRows = [];
          var curMs = [];
          var curMsW = 0;
          for (var mi2 = 0; mi2 < K; mi2++) {
            var bMs = _mvBeats[mi2];
            bMs.baseScale = 1.0;
            var msEffW = bMs.w * bMs.baseScale;
            var msEffH = bMs.h * bMs.baseScale;
            bMs.envHalfW = msEffW * 0.5;
            bMs.envHalfH = msEffH * 0.5;
            var forceOwnHeroRow = (K >= 2 && mi2 === K - 1 && (curMsW + gapMsX + msEffW) > Math.min(720, sw * 0.56));
            var needMsW = curMs.length === 0 ? msEffW : (curMsW + gapMsX + msEffW);
            if (curMs.length > 0 && (needMsW > maxMsW || forceOwnHeroRow)) {
              msRows.push({ items: curMs, totalW: curMsW });
              curMs = [bMs];
              curMsW = msEffW;
            } else {
              curMs.push(bMs);
              curMsW = needMsW;
            }
          }
          if (curMs.length > 0) msRows.push({ items: curMs, totalW: curMsW });

          var msMaxRowW = 0;
          for (var mr = 0; mr < msRows.length; mr++) {
            if (msRows[mr].totalW > msMaxRowW) msMaxRowW = msRows[mr].totalW;
          }
          var msLeft = -msMaxRowW * 0.5;
          var curMsTop = 0;
          for (var mri = 0; mri < msRows.length; mri++) {
            var mRow = msRows[mri];
            var mRowH = 0;
            for (var mrh = 0; mrh < mRow.items.length; mrh++) {
              var itH = mRow.items[mrh].h * mRow.items[mrh].baseScale;
              if (itH > mRowH) mRowH = itH;
            }
            var mRowCY = curMsTop + mRowH * 0.5;
            var penMsX = msRows.length === 1 ? (-mRow.totalW * 0.5) : msLeft;
            for (var mci2 = 0; mci2 < mRow.items.length; mci2++) {
              var msIt = mRow.items[mci2];
              var msItW = msIt.w * msIt.baseScale;
              msIt.bx = penMsX + msItW * 0.5;
              msIt.by = mRowCY;
              penMsX += msItW + gapMsX;
            }
            curMsTop += mRowH + gapMsY;
          }
        } else if (K === 1) {
          var b0 = _mvBeats[0];
          b0.bx = 0;
          b0.by = 0;
          b0.baseScale = (isChorusSymphony || climaxEnv >= 0.42) ? 1.08 : 1.0;
          b0.envHalfW = b0.w * b0.baseScale * 0.5;
          b0.envHalfH = b0.h * b0.baseScale * 0.5;
        } else if (!isChorusSymphony && _mvBlueprintMode === 1) {
          // Archetype 5: ae-pivot-90 (Blueprint 1) — Asymmetric Swiss Editorial Poster Lockup after 90° spatial turn!
          var maxRowW = Math.min(780, sw * 0.62);
          var gapXB = 24;
          var gapYB = 16;
          var rowsB = [];
          var curRow = [];
          var curRowW = 0;

          for (var ub = 0; ub < K - 1; ub++) {
            var bu = _mvBeats[ub];
            var neededW = curRow.length === 0 ? bu.w : (curRowW + gapXB + bu.w);
            if (curRow.length > 0 && neededW > maxRowW) {
              rowsB.push({ items: curRow, totalW: curRowW });
              curRow = [bu];
              curRowW = bu.w;
            } else {
              curRow.push(bu);
              curRowW = neededW;
            }
          }
          if (curRow.length > 0) rowsB.push({ items: curRow, totalW: curRowW });
          var heroB = _mvBeats[K - 1];
          heroB.baseScale = 1.06;
          rowsB.push({ items: [heroB], totalW: heroB.w * heroB.baseScale, isHeroRow: true });

          var posterMaxW = 0;
          for (var rw = 0; rw < rowsB.length; rw++) {
            if (rowsB[rw].totalW > posterMaxW) posterMaxW = rowsB[rw].totalW;
          }
          var posterLeft = -posterMaxW * 0.5;

          var curTopY = 0;
          for (var rIdx = 0; rIdx < rowsB.length; rIdx++) {
            var rowObj = rowsB[rIdx];
            var rowH = 0;
            for (var rh = 0; rh < rowObj.items.length; rh++) {
              var rItH = rowObj.items[rh].h * (rowObj.items[rh].baseScale || 1.0);
              if (rItH > rowH) rowH = rItH;
            }
            var rowCenterY = curTopY + rowH * 0.5;
            var penXB = sceneSign > 0 ? posterLeft : (posterLeft + posterMaxW - rowObj.totalW);
            for (var ri = 0; ri < rowObj.items.length; ri++) {
              var itemB = rowObj.items[ri];
              var iEffW = itemB.w * (itemB.baseScale || 1.0);
              var iEffH = itemB.h * (itemB.baseScale || 1.0);
              itemB.bx = penXB + iEffW * 0.5;
              itemB.by = rowCenterY;
              itemB.envHalfW = iEffW * 0.5;
              itemB.envHalfH = iEffH * 0.5;
              penXB += iEffW + gapXB;
            }
            curTopY += rowH + gapYB;
          }
        } else {
          // Archetype 6: chorus-symphony (Blueprint 5) — Grand Chorus Panorama Poster Monument!
          var gapXF = 28;
          var gapYF = 18;
          var maxStackW = Math.min(780, sw * 0.62);
          var heroF = _mvBeats[K - 1];
          heroF.baseScale = 1.10;

          var stackRows = [];
          var curF = [];
          var curFW = 0;
          for (var uf = 0; uf < K - 1; uf++) {
            var bf = _mvBeats[uf];
            var needFW = curF.length === 0 ? bf.w : (curFW + gapXF + bf.w);
            if (curF.length > 0 && needFW > maxStackW) {
              stackRows.push({ items: curF, totalW: curFW });
              curF = [bf];
              curFW = bf.w;
            } else {
              curF.push(bf);
              curFW = needFW;
            }
          }
          if (curF.length > 0) stackRows.push({ items: curF, totalW: curFW });

          var curTopF = 0;
          for (var rf = 0; rf < stackRows.length; rf++) {
            var sRow = stackRows[rf];
            var sRowH = 0;
            for (var shIdx = 0; shIdx < sRow.items.length; shIdx++) {
              if (sRow.items[shIdx].h > sRowH) sRowH = sRow.items[shIdx].h;
            }
            var rowCY = curTopF + sRowH * 0.5;
            var penXF = -sRow.totalW * 0.5;
            for (var si = 0; si < sRow.items.length; si++) {
              var sIt = sRow.items[si];
              sIt.bx = penXF + sIt.w * 0.5;
              sIt.by = rowCY;
              sIt.envHalfW = sIt.w * 0.5;
              sIt.envHalfH = sIt.h * 0.5;
              penXF += sIt.w + gapXF;
            }
            curTopF += sRowH + gapYF;
          }

          var heroEffWF = heroF.w * heroF.baseScale;
          var heroEffHF = heroF.h * heroF.baseScale;
          heroF.bx = 0;
          heroF.by = curTopF + heroEffHF * 0.5;
          heroF.envHalfW = heroEffWF * 0.5;
          heroF.envHalfH = heroEffHF * 0.5;
        }

        // Geometrically center composition around (0, 0); for split-horizon keep horizon locked at y = +18px so upper lyrics & lower lake mirror stay balanced!
        var minX = 1e9, maxX = -1e9, minY = 1e9, maxY = -1e9;
        for (var s = 0; s < K; s++) {
          var bs = _mvBeats[s];
          var hw = (bs.envHalfW || (bs.w * (bs.baseScale || 1.0) * 0.5)) + 8;
          var hh = (bs.envHalfH || (bs.h * (bs.baseScale || 1.0) * 0.5)) + 6;
          if (bs.bx - hw < minX) minX = bs.bx - hw;
          if (bs.bx + hw > maxX) maxX = bs.bx + hw;
          if (bs.by - hh < minY) minY = bs.by - hh;
          if (bs.by + hh > maxY) maxY = bs.by + hh;
        }
        var midX = (minX + maxX) * 0.5;
        var midY = isSplitHorizon ? 0.0 : ((minY + maxY) * 0.5);
        for (var g = 0; g < K; g++) {
          _mvBeats[g].bx -= midX;
          _mvBeats[g].by -= midY;
        }
        minX -= midX;
        maxX -= midX;
        minY -= midY;
        maxY -= midY;

        // Precompute exact per-character caret coordinates in centered .mv-live-phrase space
        for (var cbIdx = 0; cbIdx < K; cbIdx++) {
          var cBeat = _mvBeats[cbIdx];
          var cbSc = cBeat.baseScale || 1.0;
          var cCaretH = Math.max(26, Math.round(cBeat.h * cbSc * 0.72));
          for (var cci = 0; cci < cBeat.chars.length; cci++) {
            var cCh = cBeat.chars[cci];
            cCh.caretLeftX = cBeat.bx + (cCh.natX - cCh.natW * 0.5) * cbSc - 3.0;
            cCh.caretRightX = cBeat.bx + (cCh.natX + cCh.natW * 0.5) * cbSc + 4.0;
            cCh.caretMidY = cBeat.by;
            cCh.caretH = cCaretH;
          }
        }

        // Position Round 15 Musical & Editorial Micro-Ornaments inside _mvLivePhraseEl
        if (_mvLivePhraseEl) {
          if (_mvOrnArcEl) {
            _mvOrnArcBaseTransform = "translate3d(-230px,-230px,-90px)";
            _mvOrnArcEl.style.transform = _mvOrnArcBaseTransform;
          }
          if (isPoetryScroll) {
            var sealEl = _mvLivePhraseEl.querySelector(".mv-orn-seal");
            var col0 = _mvBeats[0];
            if (sealEl && col0) {
              var sealX = col0.bx - 6.0;
              var sealY = col0.by - col0.envHalfH - 24.0;
              sealEl.style.transform = "translate3d(" + sealX.toFixed(1) + "px," + sealY.toFixed(1) + "px,6px)";
            }
            var colRules = _mvLivePhraseEl.querySelectorAll(".mv-orn-col-rule");
            for (var cri = 0; cri < colRules.length && cri + 1 < K; cri++) {
              var rightCol = _mvBeats[cri];
              var leftCol = _mvBeats[cri + 1];
              var ruleMidX = ((rightCol.bx - rightCol.envHalfW) + (leftCol.bx + leftCol.envHalfW)) * 0.5;
              var overlapTop = Math.min(rightCol.by - rightCol.envHalfH, leftCol.by - leftCol.envHalfH) + 12.0;
              var overlapBot = Math.max(rightCol.by + rightCol.envHalfH, leftCol.by + leftCol.envHalfH) - 12.0;
              var ruleH = Math.max(72.0, (overlapBot - overlapTop) * 0.72);
              var ruleTopY = (overlapTop + overlapBot) * 0.5 - ruleH * 0.5;
              colRules[cri].style.height = Math.round(ruleH) + "px";
              colRules[cri].style.transform = "translate3d(" + ruleMidX.toFixed(1) + "px," + ruleTopY.toFixed(1) + "px,-10px)";
            }
          }
          if (_mvOrnWaveEl) {
            var lastBeatW = _mvBeats[K - 1];
            var waveCx = 0;
            var waveCy = maxY + 28.0;
            var waveRotStr = "";
            if (isDiagonalDialogue && K >= 2) {
              var prevDiagB = _mvBeats[K - 2];
              var upperBot = prevDiagB.by + prevDiagB.envHalfH;
              var lowerTop = lastBeatW.by - lastBeatW.envHalfH;
              waveCx = (_mvBeats[0].bx + lastBeatW.bx) * 0.5;
              waveCy = (upperBot + lowerTop) * 0.5;
              waveRotStr = " rotateZ(-7deg)";
            } else if (lastBeatW) {
              waveCx = lastBeatW.bx;
              waveCy = lastBeatW.by + lastBeatW.envHalfH + 28.0;
              maxY = Math.max(maxY, waveCy + 14.0);
            }
            _mvOrnWaveEl.style.transform =
              "translate3d(" + (waveCx - _mvOrnWaveWidth * 0.5).toFixed(1) + "px," + (waveCy - 16.0).toFixed(1) + "px,4px)" + waveRotStr;
          }
          var qOpenEl = _mvLivePhraseEl.querySelector(".mv-orn-quote-open");
          var qCloseEl = _mvLivePhraseEl.querySelector(".mv-orn-quote-close");
          if (qOpenEl) {
            var bFirstQ = _mvBeats[0];
            var qOx = (bFirstQ ? (bFirstQ.bx - bFirstQ.envHalfW) : minX) - 44.0;
            var qOy = (bFirstQ ? (bFirstQ.by - bFirstQ.envHalfH) : minY) - 24.0;
            qOpenEl.style.transform = "translate3d(" + qOx.toFixed(1) + "px," + qOy.toFixed(1) + "px,-40px)";
          }
          if (qCloseEl) {
            var bLastQ = _mvBeats[K - 1];
            var qCx = (bLastQ ? (bLastQ.bx + bLastQ.envHalfW) : maxX) + 10.0;
            var qCy = (bLastQ ? (bLastQ.by + bLastQ.envHalfH) : maxY) - 32.0;
            qCloseEl.style.transform = "translate3d(" + qCx.toFixed(1) + "px," + qCy.toFixed(1) + "px,-40px)";
          }
          if (_mvOrnSparkEl && _mvBeats[K - 1]) {
            positionSparkOnBeat(_mvOrnSparkEl, _mvBeats[K - 1]);
          }
          if (_mvOrnCaretEl && _mvBeats[0] && _mvBeats[0].chars[0] && !_mvCaretInit) {
            var ch0Caret = _mvBeats[0].chars[0];
            _mvCaretX = ch0Caret.caretLeftX;
            _mvCaretY = ch0Caret.caretMidY;
            _mvCaretH = ch0Caret.caretH;
            _mvCaretInit = true;
            _mvOrnCaretEl.style.height = _mvCaretH + "px";
            _mvOrnCaretEl.style.transform =
              "translate3d(" + _mvCaretX.toFixed(1) + "px," + (_mvCaretY - _mvCaretH * 0.5).toFixed(1) + "px,8px)";
          }
          if (isStaircaseCascade && K >= 2) {
            _mvStepTickEls = Array.prototype.slice.call(_mvLivePhraseEl.querySelectorAll(".mv-orn-step-tick"));
            for (var sti = 0; sti < _mvStepTickEls.length && sti + 1 < K; sti++) {
              var upperSt = _mvBeats[sti];
              var lowerSt = _mvBeats[sti + 1];
              var tickX = (lowerSt.bx - lowerSt.envHalfW) - 24.0;
              var tickY = ((upperSt.by + upperSt.envHalfH) + (lowerSt.by - lowerSt.envHalfH)) * 0.5 - 4.0;
              var tickZ = ((upperSt.bz || 0) + (lowerSt.bz || 0)) * 0.5 + 6.0;
              _mvStepTickEls[sti].style.transform =
                "translate3d(" + tickX.toFixed(1) + "px," + tickY.toFixed(1) + "px," + tickZ.toFixed(1) + "px)";
              _mvStepTickEls[sti].style.opacity = lowerSt.landed ? "1" : "0";
            }
          }
          if (isSplitHorizon) {
            var horizonFixedY = 18.0;
            var hzW = Math.round(Math.min(960, sw * 0.74));
            if (_mvOrnHorizonEl) {
              _mvOrnHorizonEl.style.width = hzW + "px";
              _mvOrnHorizonEl.style.transform =
                "translate3d(" + (-hzW * 0.5).toFixed(1) + "px," + horizonFixedY.toFixed(1) + "px,2px)";
            }
            if (_mvStageWaterMirrorEl) {
              _mvStageWaterMirrorEl.style.transform = "translate3d(0px,26px,-8px)";
              _mvMirrorBeatEls = Array.prototype.slice.call(_mvStageWaterMirrorEl.querySelectorAll(".mv-mirror-beat"));
              var maxMirrorBottom = 96.0;
              for (var mbi2 = 0; mbi2 < _mvMirrorBeatEls.length && mbi2 < K; mbi2++) {
                var srcB = _mvBeats[mbi2];
                var mirEl = _mvMirrorBeatEls[mbi2];
                if (!srcB || !mirEl) continue;
                if (srcB.el) {
                  var srcCs = window.getComputedStyle(srcB.el);
                  mirEl.style.fontSize = srcCs.fontSize;
                  mirEl.style.fontWeight = srcCs.fontWeight;
                  mirEl.style.letterSpacing = srcCs.letterSpacing;
                }
                mirEl.style.position = "absolute";
                mirEl.style.left = "0px";
                mirEl.style.top = "0px";
                mirEl.style.whiteSpace = "nowrap";
                mirEl.style.transformOrigin = "50% 0%";
                var mW = Math.max(28, mirEl.offsetWidth || srcB.w);
                var mH = Math.max(28, mirEl.offsetHeight || srcB.h);
                var mSc = srcB.baseScale || 1.0;
                var distAboveWater = Math.max(4.0, horizonFixedY - (srcB.by + srcB.envHalfH));
                var mirAnchorX = srcB.bx - mW * 0.5;
                var mirAnchorY = distAboveWater * 0.85 + mH * 0.84 * mSc;
                mirEl.dataset.baseX = mirAnchorX.toFixed(1);
                mirEl.dataset.baseY = mirAnchorY.toFixed(1);
                mirEl.style.opacity = srcB.landed ? "0.78" : "0";
                mirEl.style.transform =
                  "translate3d(" + mirAnchorX.toFixed(1) + "px," + mirAnchorY.toFixed(1) + "px,0px) " +
                  "scale(" + mSc.toFixed(3) + "," + (-0.84 * mSc).toFixed(3) + ")";
                maxMirrorBottom = Math.max(maxMirrorBottom, 26.0 + mirAnchorY + 8.0);
              }
              maxY = Math.max(maxY, Math.min(168.0, maxMirrorBottom));
              minX = Math.min(minX, -hzW * 0.42);
              maxX = Math.max(maxX, hzW * 0.42);
            }
          }
          if (isPendulumVerse) {
            var pendLeftEdge = minX - 28.0;
            var pendBarTop = (_mvBeats[0].by - _mvBeats[0].envHalfH) + 4.0;
            var pendBarBot = (_mvBeats[K - 1].by + _mvBeats[K - 1].envHalfH) - 4.0;
            var pendBarH = Math.max(52.0, pendBarBot - pendBarTop);
            if (_mvOrnMeasureBarEl) {
              _mvOrnMeasureBarEl.style.height = Math.round(pendBarH) + "px";
              _mvOrnMeasureBarEl.style.transform =
                "translate3d(" + pendLeftEdge.toFixed(1) + "px," + pendBarTop.toFixed(1) + "px,-4px)";
            }
            if (_mvOrnMeasureTagEl) {
              var tagY = pendBarTop - 24.0;
              _mvOrnMeasureTagEl.style.transform =
                "translate3d(" + pendLeftEdge.toFixed(1) + "px," + tagY.toFixed(1) + "px,2px)";
              minY = Math.min(minY, tagY - 6.0);
              minX = Math.min(minX, pendLeftEdge - 8.0);
            }
          }
          if (isConstellationDrift && _mvOrnConstellationEl) {
            var starPts = [];
            for (var spi = 0; spi < K; spi++) {
              var sb = _mvBeats[spi];
              var sbEffH = (sb.h || 64) * (sb.baseScale || 1.0);
              starPts.push({
                x: sb.bx,
                y: sb.by + sbEffH * 0.54 + 22.0
              });
            }
            if (K === 1) {
              var soloEffH = (_mvBeats[0].h || 64) * (_mvBeats[0].baseScale || 1.0);
              starPts = [
                { x: _mvBeats[0].bx - _mvBeats[0].envHalfW, y: _mvBeats[0].by + soloEffH * 0.54 + 22.0 },
                { x: _mvBeats[0].bx + _mvBeats[0].envHalfW, y: _mvBeats[0].by + soloEffH * 0.54 + 22.0 }
              ];
            }
            var dConst = "M " + starPts[0].x.toFixed(1) + " " + starPts[0].y.toFixed(1);
            var approxCum = [0];
            var runApprox = 0;
            for (var spj = 0; spj < starPts.length - 1; spj++) {
              var pA = starPts[spj];
              var pB = starPts[spj + 1];
              var dxSeg = pB.x - pA.x;
              var safeLowY = Math.max(pA.y, pB.y) + 16.0;
              var cp1x = pA.x + dxSeg * 0.34;
              var cp1y = Math.max(pA.y + 8.0, pA.y * 0.55 + safeLowY * 0.45);
              var cp2x = pB.x - dxSeg * 0.34;
              var cp2y = Math.max(pB.y + 8.0, pB.y * 0.55 + safeLowY * 0.45);
              dConst +=
                " C " + cp1x.toFixed(1) + " " + cp1y.toFixed(1) +
                ", " + cp2x.toFixed(1) + " " + cp2y.toFixed(1) +
                ", " + pB.x.toFixed(1) + " " + pB.y.toFixed(1);
              var segHyp = Math.hypot(dxSeg, pB.y - pA.y) * 1.08;
              runApprox += Math.max(12.0, segHyp);
              approxCum.push(runApprox);
            }
            var basePathEl = _mvOrnConstellationEl.querySelector(".mv-const-base");
            var livePathEl = _mvOrnConstellationEl.querySelector(".mv-const-live");
            _mvOrnConstCometEl = _mvOrnConstellationEl.querySelector(".mv-const-comet");
            if (basePathEl) basePathEl.setAttribute("d", dConst);
            if (livePathEl) livePathEl.setAttribute("d", dConst);
            _mvOrnConstLivePathEl = livePathEl || null;

            var realTotLen = runApprox;
            if (livePathEl && typeof livePathEl.getTotalLength === "function") {
              try {
                var measL = livePathEl.getTotalLength();
                if (isFinite(measL) && measL > 4) realTotLen = measL;
              } catch (_) {}
            }
            _mvConstTotalLen = Math.max(12.0, realTotLen);
            var lenScale = runApprox > 0.1 ? (_mvConstTotalLen / runApprox) : 1.0;
            _mvConstNodeCumLens = approxCum.map(function (v) { return v * lenScale; });
            if (livePathEl) {
              livePathEl.style.strokeDasharray = _mvConstTotalLen.toFixed(2);
              livePathEl.style.strokeDashoffset = _mvConstTotalLen.toFixed(2);
            }

            var greekSyms = ["α", "β", "γ", "δ", "ε"];
            var nodesGroup = _mvOrnConstellationEl.querySelector(".mv-const-nodes");
            if (nodesGroup) {
              var starHtml = "";
              for (var npIdx = 0; npIdx < starPts.length; npIdx++) {
                var npPt = starPts[npIdx];
                var rS = 5.4;
                var sx = npPt.x.toFixed(1);
                var sy = npPt.y.toFixed(1);
                var starD =
                  "M " + sx + " " + (npPt.y - rS).toFixed(1) +
                  " Q " + sx + " " + sy + " " + (npPt.x + rS).toFixed(1) + " " + sy +
                  " Q " + sx + " " + sy + " " + sx + " " + (npPt.y + rS).toFixed(1) +
                  " Q " + sx + " " + sy + " " + (npPt.x - rS).toFixed(1) + " " + sy +
                  " Q " + sx + " " + sy + " " + sx + " " + (npPt.y - rS).toFixed(1) + " Z";
                var lblCode = (greekSyms[npIdx % greekSyms.length]) + "·0" + (npIdx + 1);
                starHtml +=
                  '<path class="mv-const-star mv-const-node" d="' + starD + '"/>' +
                  '<text class="mv-const-label" x="' + (npPt.x + 8.5).toFixed(1) + '" y="' + (npPt.y + 12.5).toFixed(1) + '">' + lblCode + '</text>';
              }
              nodesGroup.innerHTML = starHtml;
              _mvOrnConstNodeEls = Array.prototype.slice.call(nodesGroup.querySelectorAll(".mv-const-star"));
            }
            if (_mvOrnConstCometEl && starPts[0]) {
              _mvOrnConstCometEl.setAttribute("cx", starPts[0].x.toFixed(1));
              _mvOrnConstCometEl.setAttribute("cy", starPts[0].y.toFixed(1));
              _mvOrnConstCometEl.style.opacity = "0";
            }
            _mvOrnConstellationEl.style.transform = "translate3d(-700px,-260px,-6px)";
            for (var spm = 0; spm < starPts.length; spm++) {
              maxY = Math.max(maxY, starPts[spm].y + 26.0);
            }
          }
          if (isImaxMonolith && _mvBgMonolithCvsEl) {
            _mvBgMonolithCvsEl.style.transform =
              "translate3d(" + (-_mvBgMonolithCssW * 0.5).toFixed(1) + "px," + (-_mvBgMonolithCssH * 0.5 - 12.0).toFixed(1) + "px,-110px)";
          }
        }

        var sculptW = Math.max(120, maxX - minX);
        var sculptH = Math.max(60, maxY - minY);
        var safeViewW = Math.min(sw * 0.88, Math.max(380, sw - 112));
        var safeViewH = Math.min(sh * (_mvCurrentTransStr ? 0.64 : 0.72), Math.max(220, sh - (_mvCurrentTransStr ? 196 : 152)));
        var fitScale = Math.min(safeViewW / (sculptW * 1.03), safeViewH / (sculptH * 1.04));
        _mvSculptFullZoom = Math.max(0.50, Math.min(1.08 + climaxEnv * 0.06, fitScale));

        for (var p = 0; p < K; p++) {
          var bp = _mvBeats[p];
          if (!bp.el) continue;
          if (bp.landed) {
            var tx = bp.bx - bp.w * 0.5;
            var ty = bp.by - bp.h * 0.5;
            var tzLanded = bp.bz || 0;
            bp.liveDx = 0;
            bp.liveDy = 0;
            bp.liveScale = bp.baseScale || 1.0;
            bp.revealProg = 1.0;
            if (bp.hasClipPath) {
              bp.el.style.clipPath = "";
              bp.hasClipPath = false;
            }
            bp.el.style.transform =
              "translate3d(" + tx.toFixed(1) + "px," + ty.toFixed(1) + "px," + tzLanded.toFixed(1) + "px) " +
              "scale(" + (bp.baseScale || 1.0).toFixed(4) + ")";
          } else {
            bp.el.style.clipPath = "";
            bp.hasClipPath = false;
            bp.el.style.transform = computeBeatWaitingTransform(bp);
          }
        }
      }

      function projectCharToGlUv(beat, ch, cpVal) {
        var sr = npSheet.getBoundingClientRect();
        var sw = Math.max(320, sr.width || window.innerWidth || 1440);
        var sh = Math.max(240, sr.height || window.innerHeight || 900);
        var bSc = beat.liveScale || beat.baseScale || 1.0;
        var localX = 0.0;
        var localY = 0.0;
        if (beat.isArcBeat) {
          localX = ch.arcCx || 0.0;
          localY = (ch.arcCy || 0.0) - (beat.arcMidY || 0.0);
        } else if (beat.spine === "vertical") {
          localX = 0.0;
          localY = (ch.natY || 0.0) + ((cpVal - 0.5) * (ch.natH || 36.0) * 0.35);
        } else {
          localX = (ch.natX || 0.0) + ((cpVal - 0.5) * (ch.natW || 32.0) * 0.42);
          localY = 0.0;
        }
        var stageX = beat.bx + (beat.liveDx || 0.0) + localX * bSc;
        var stageY = beat.by + (beat.liveDy || 0.0) + localY * bSc;
        var screenDx = rigX + stageX * _mvRigZoom;
        var screenDy = rigY + stageY * _mvRigZoom;
        return {
          uvX: Math.max(0.06, Math.min(0.94, 0.50 + screenDx / sw)),
          uvY: Math.max(0.10, Math.min(0.90, 0.56 - screenDy / sh))
        };
      }

      function projectBeatToGlCoords(beat, useTargetFocus) {
        var sr = npSheet.getBoundingClientRect();
        var sw = Math.max(320, sr.width || window.innerWidth || 1440);
        var sh = Math.max(240, sr.height || window.innerHeight || 900);
        var aspect = sw / sh;
        var effZoom = useTargetFocus ? (1.14 + climaxEnv * 0.12) : _mvRigZoom;
        var effRigX = useTargetFocus ? (-beat.bx * 0.84) : rigX;
        var effRigY = useTargetFocus ? (-beat.by * 0.84) : rigY;

        var screenDx = effRigX + beat.bx * effZoom;
        var screenDy = effRigY + beat.by * effZoom;
        var uvX = Math.max(0.06, Math.min(0.94, 0.50 + screenDx / sw));
        var uvY = Math.max(0.10, Math.min(0.90, 0.56 - screenDy / sh));
        var spanW = Math.max(0.07, Math.min(1.6, (beat.w * effZoom / sw) * 2.0 * aspect));
        var spanH = Math.max(0.05, Math.min(0.9, (beat.h * effZoom / sh) * 2.0));
        return {
          uvX: uvX,
          uvY: uvY,
          wx: (uvX * 2.0 - 1.0) * aspect,
          wy: uvY * 2.0 - 1.0,
          spanW: spanW,
          spanH: spanH
        };
      }

      // Particle spray disabled for pure Apple cover nebula & AE spatial canvas typography
      function emitBeatParticlesCompat() {}

      function formatTrailPoseTransform(item) {
        return (
          "translate3d(" + item.x.toFixed(1) + "px," + item.y.toFixed(1) + "px," + item.z.toFixed(1) + "px) " +
          "rotateZ(" + item.rz.toFixed(2) + "deg) " +
          "scale(" + item.scale.toFixed(4) + ")"
        );
      }

      function clearMvTrailHistory() {
        resetLiveOrnamentRefs();
        _mvCorridorOut = null;
        _mvCorridorMem = null;
        _mvMemActive = false;
        for (var ti = 0; ti < _mvTrailHistory.length; ti++) {
          var tNode = _mvTrailHistory[ti] && _mvTrailHistory[ti].el;
          if (tNode && tNode.parentNode) {
            tNode.parentNode.removeChild(tNode);
          }
        }
        _mvTrailHistory = [];
        if (mvShotEl) {
          var strayTrails = mvShotEl.querySelectorAll(".mv-trail-phrase");
          for (var si = 0; si < strayTrails.length; si++) {
            if (strayTrails[si].parentNode) strayTrails[si].parentNode.removeChild(strayTrails[si]);
          }
        }
        if (mvOutgoingEl) {
          mvOutgoingEl.classList.remove("animating");
          mvOutgoingEl.innerHTML = "";
          mvOutgoingEl.style.opacity = "0";
          mvOutgoingEl.style.transform = "";
          mvOutgoingEl.style.filter = "";
          mvOutgoingEl.style.transition = "";
        }
        if (mvMemoryEl) {
          mvMemoryEl.innerHTML = "";
          mvMemoryEl.style.opacity = "0";
          mvMemoryEl.style.transform = "";
          mvMemoryEl.style.filter = "";
          mvMemoryEl.style.transition = "";
        }
        _mvLivePhraseEl = null;
        _mvLastCutWasPivot90 = false;
        _mvLastCutType = "clear";
      }

      // 3-Plane 3D Z-Corridor (#lgmp-mv-shot [Z=0..+40px] -> #lgmp-mv-outgoing [Z=-280px, scale 0.76, blur 2.6px] -> #lgmp-mv-memory [Z=-540px, scale 0.56, blur 6.5px + Ink-Smoke Dissolve])
      function archiveCurrentPhraseToWorldTrail(isPivot90, nowPerf, nextLineSpanSec) {
        resetLiveOrnamentRefs();

        // 1. Promote existing Midground Outgoing Phrase (#lgmp-mv-outgoing) into Deep Memory Plane (#lgmp-mv-memory, Z = -540px)
        if (_mvCorridorOut && _mvCorridorOut.el && mvMemoryEl) {
          var promotedEl = _mvCorridorOut.el;
          promotedEl.setAttribute("data-age", "2");
          mvMemoryEl.innerHTML = "";
          mvMemoryEl.appendChild(promotedEl);
          mvMemoryEl.style.transition = "none";
          _mvCorridorMem = {
            el: promotedEl,
            birthMs: nowPerf,
            durMs: Math.max(3200.0, Math.min(6400.0, (nextLineSpanSec || 3.8) * 1050.0)),
            startX: _mvCorridorOut.curX,
            startY: _mvCorridorOut.curY,
            startZ: _mvCorridorOut.curZ,
            startRz: _mvCorridorOut.curRz,
            startScale: _mvCorridorOut.curScale,
            startOp: _mvCorridorOut.curOp,
            startBlur: _mvCorridorOut.curBlur,
            targetX: _mvCorridorOut.curX + _mvCorridorOut.driftSign * 135.0,
            targetY: _mvCorridorOut.curY - 72.0,
            targetZ: -560.0,
            targetRz: _mvCorridorOut.curRz * 0.55,
            targetScale: 0.52,
            windSign: _mvCorridorOut.driftSign
          };
          _mvMemActive = true;
        } else if (mvMemoryEl && !_mvCorridorMem) {
          mvMemoryEl.innerHTML = "";
          mvMemoryEl.style.opacity = "0";
          _mvMemActive = false;
        }
        _mvCorridorOut = null;

        if (!_mvLivePhraseEl || !_mvLivePhraseEl.parentNode || !_mvBeats.length) {
          if (mvOutgoingEl) {
            mvOutgoingEl.classList.remove("animating");
            mvOutgoingEl.innerHTML = "";
            mvOutgoingEl.style.opacity = "0";
          }
          return;
        }

        // 2. Strip transient ornaments & dual-blade shutter overlays from the finishing foreground phrase
        var oldOrnaments = _mvLivePhraseEl.querySelectorAll(
          ".mv-measure-rule, .mv-orn-wave, .mv-orn-caret, .mv-orn-spark, .mv-orn-quote, .mv-orn-seal, .mv-orn-col-rule, .mv-orn-arc, " +
          ".mv-orn-step-tick, .mv-orn-horizon, .mv-water-reflect, .mv-stage-water-mirror, .mv-orn-measure-bar, .mv-orn-measure-tag, .mv-orn-constellation, .mv-bg-monolith-cvs, .mv-shutter-pair"
        );
        for (var ri = 0; ri < oldOrnaments.length; ri++) {
          if (oldOrnaments[ri].parentNode) oldOrnaments[ri].parentNode.removeChild(oldOrnaments[ri]);
        }
        _mvMeasureRuleEl = null;

        var keptCount = 0;
        for (var bi = 0; bi < _mvBeats.length; bi++) {
          var ob = _mvBeats[bi];
          if (!ob.el) continue;
          if (!ob.landed) {
            if (ob.el.parentNode) ob.el.parentNode.removeChild(ob.el);
            continue;
          }
          keptCount++;
          ob.el.classList.remove("is-waiting", "is-focus", "shutter-locked");
          ob.el.classList.add("is-landed", "is-settled", "is-receding-hollow");
          ob.el.removeAttribute("data-accent");
          ob.el.style.clipPath = "";
          ob.el.style.opacity = "";
          var slitWrap = ob.el.querySelector(".mv-slit-mask");
          if (slitWrap) {
            slitWrap.classList.add("is-landed");
            slitWrap.style.overflow = "visible";
          }
          var btWrap = ob.el.querySelector(".mv-beat-text");
          if (btWrap) {
            btWrap.classList.remove("has-kchars", "is-aurora-hero");
            btWrap.style.opacity = "";
          }
          var rTx = ob.bx - ob.w * 0.5;
          var rTy = ob.by - ob.h * 0.5;
          var rTz = ob.bz || 0.0;
          var rSc = ob.baseScale || 1.0;
          ob.el.style.transform =
            "translate3d(" + rTx.toFixed(1) + "px," + rTy.toFixed(1) + "px," + rTz.toFixed(1) + "px) " +
            "scale(" + rSc.toFixed(4) + ")";
          for (var ci = 0; ci < ob.chars.length; ci++) {
            var och = ob.chars[ci];
            if (och && och.el) {
              och.el.classList.remove("is-singing", "is-sung");
              if (ob.isArcBeat) {
                och.el.style.transform =
                  "translate3d(" + (och.arcDx || 0).toFixed(1) + "px," + (och.arcDy || 0).toFixed(1) + "px,0px) " +
                  "rotateZ(" + (och.arcDeg || 0).toFixed(2) + "deg)";
              } else {
                och.el.style.transform = "";
              }
              och.el.style.opacity = "";
              och.el.style.filter = "";
              och.el.style.textShadow = "none";
              och.el.style.clipPath = "";
            }
          }
          // Stamp 4x supersampled zero-burr outer hollow canvases while still at live 1:1 layout scale!
          stampCrispHollowCanvases(ob.el);
          var hollowHosts = ob.el.querySelectorAll(".mv-kchar, .mv-bchar");
          for (var hhi = 0; hhi < hollowHosts.length; hhi++) {
            var hhNode = hollowHosts[hhi];
            if (hhNode.querySelector(".mv-hollow-cvs")) {
              hhNode.style.color = "transparent";
              hhNode.style.webkitTextFillColor = "transparent";
              hhNode.style.background = "none";
              hhNode.style.textShadow = "none";
            }
          }
        }

        if (keptCount === 0 || !mvOutgoingEl) {
          if (_mvLivePhraseEl.parentNode) _mvLivePhraseEl.parentNode.removeChild(_mvLivePhraseEl);
          _mvLivePhraseEl = null;
          return;
        }

        // 3. Mount into Midground 3D Z-Corridor (#lgmp-mv-outgoing: Z = -280px, scale = 0.76, opacity 0.34 -> 0.16, blur 2.6px)
        var outNode = _mvLivePhraseEl;
        _mvLivePhraseEl = null;
        outNode.className = "mv-corridor-phrase mv-trail-phrase";
        outNode.removeAttribute("id");
        outNode.setAttribute("data-age", "1");
        outNode.setAttribute("aria-hidden", "true");
        outNode.style.opacity = "1";
        outNode.style.filter = "none";
        outNode.style.transition = "none";
        outNode.style.transform = "none";

        mvOutgoingEl.classList.remove("animating");
        mvOutgoingEl.innerHTML = "";
        mvOutgoingEl.appendChild(outNode);
        mvOutgoingEl.style.transition = "none";

        _mvCorridorSidePolarity = -_mvCorridorSidePolarity;
        var cSign = _mvCorridorSidePolarity;
        if (isPivot90) {
          _mvPivotPolarity = -_mvPivotPolarity;
          cSign = _mvPivotPolarity;
          _mvLastCutWasPivot90 = true;
          _mvLastCutType = "corridor-pivot";
        } else {
          _mvRoamStepIdx++;
          _mvLastCutWasPivot90 = false;
          _mvLastCutType = "z-corridor";
        }

        var startPoseX = rigX;
        var startPoseY = rigY;
        var startPoseZ = rigZ;
        var startPoseRz = rigRz;
        var startPoseScale = Math.max(0.55, Math.min(1.25, _mvRigZoom));
        var targetOutX = cSign * (isPivot90 ? 320.0 : 295.0);
        var targetOutY = -142.0;
        var targetOutRz = isPivot90 ? (cSign * 11.0) : (cSign * 2.2);

        _mvCorridorOut = {
          el: outNode,
          birthMs: nowPerf,
          durMs: Math.max(2500.0, Math.min(6500.0, (nextLineSpanSec || 3.6) * 1000.0)),
          startX: startPoseX,
          startY: startPoseY,
          startZ: startPoseZ,
          startRz: startPoseRz,
          startScale: startPoseScale,
          targetX: targetOutX,
          targetY: targetOutY,
          targetZ: -280.0,
          targetRz: targetOutRz,
          targetScale: 0.76,
          curX: startPoseX,
          curY: startPoseY,
          curZ: startPoseZ,
          curRz: startPoseRz,
          curScale: startPoseScale,
          curOp: 0.34,
          curBlur: 0.4,
          driftSign: cSign
        };

        // 4. Propel Camera Forward Through the 3D Cloud Corridor into the incoming foreground phrase!
        var prevWorldX = _mvWorldCamBaseX + rigX;
        var prevWorldY = _mvWorldCamBaseY + rigY;
        var prevWorldRz = _mvWorldCamBaseRz + rigRz;
        _mvWorldCamBaseZ += 210.0;
        rigX = -cSign * (isPivot90 ? 54.0 : 22.0);
        rigY = 24.0;
        rigZ = -72.0;
        rigRz = isPivot90 ? (-cSign * 8.5) : 0.0;
        rigVx *= 0.20;
        rigVy *= 0.20;
        rigVz = 156.0 + climaxEnv * 64.0;
        rigVrz = 0;
        _mvWorldCamBaseX = prevWorldX - rigX;
        _mvWorldCamBaseY = prevWorldY - rigY;
        _mvWorldCamBaseRz = prevWorldRz - rigRz;
        _mvCutTransPerfMs = nowPerf;
      }

      function updateMv3DCorridorFrame(nowMs, reducedMotion) {
        if (_mvShowingCredits || _immPureVisual) {
          if (mvOutgoingEl && mvOutgoingEl.style.opacity !== "0") mvOutgoingEl.style.opacity = "0";
          if (mvMemoryEl && mvMemoryEl.style.opacity !== "0") mvMemoryEl.style.opacity = "0";
          return;
        }

        // Plane 2: Midground Outgoing 4x Hollow Phrase (#lgmp-mv-outgoing: Z = -280px, scale = 0.76, opacity = 0.34 -> 0.16, blur = 2.6px)
        if (_mvCorridorOut && mvOutgoingEl) {
          var oElap = Math.max(0.0, nowMs - _mvCorridorOut.birthMs);
          var oFlyT = reducedMotion ? 1.0 : evalSilkyDecel(Math.min(1.0, oElap / 880.0));
          var oLifeT = Math.min(1.0, oElap / _mvCorridorOut.durMs);
          var oParX = reducedMotion ? 0.0 : (-mouseX * 16.0 + Math.sin(phase * 0.44) * 4.2);
          var oParY = reducedMotion ? 0.0 : (-mouseY * 11.0 - oLifeT * 18.0);

          var ox = _mvCorridorOut.startX + (_mvCorridorOut.targetX - _mvCorridorOut.startX) * oFlyT + oParX;
          var oy = _mvCorridorOut.startY + (_mvCorridorOut.targetY - _mvCorridorOut.startY) * oFlyT + oParY;
          var oz = _mvCorridorOut.startZ + (-280.0 - _mvCorridorOut.startZ) * oFlyT - oLifeT * 26.0;
          var orz = _mvCorridorOut.startRz + (_mvCorridorOut.targetRz - _mvCorridorOut.startRz) * oFlyT;
          var osc = _mvCorridorOut.startScale + (0.68 - _mvCorridorOut.startScale) * oFlyT;
          var oOp = 0.24 - (0.24 - 0.08) * evalSmoothStep(oLifeT);
          var oBlur = 0.35 + 2.45 * oFlyT + 0.55 * oLifeT;

          _mvCorridorOut.curX = ox;
          _mvCorridorOut.curY = oy;
          _mvCorridorOut.curZ = oz;
          _mvCorridorOut.curRz = orz;
          _mvCorridorOut.curScale = osc;
          _mvCorridorOut.curOp = oOp;
          _mvCorridorOut.curBlur = oBlur;

          mvOutgoingEl.style.opacity = oOp.toFixed(3);
          mvOutgoingEl.style.filter = "blur(" + oBlur.toFixed(2) + "px)";
          mvOutgoingEl.style.transform =
            "translate3d(" + ox.toFixed(1) + "px," + oy.toFixed(1) + "px," + oz.toFixed(1) + "px)" +
            (Math.abs(orz) >= 0.05 ? (" rotateZ(" + orz.toFixed(2) + "deg)") : "") +
            " scale(" + osc.toFixed(4) + ")";
        }

        // Plane 3: Far Deep-Space Memory Echo (#lgmp-mv-memory: Z = -540px, scale = 0.56, opacity = 0.11, blur = 6.5px + Upward Ink-Smoke Wind Dissolve)
        if (_mvCorridorMem && mvMemoryEl) {
          var mElap = Math.max(0.0, nowMs - _mvCorridorMem.birthMs);
          var mFlyT = reducedMotion ? 1.0 : evalSilkyDecel(Math.min(1.0, mElap / 960.0));
          var mLifeT = Math.min(1.0, mElap / _mvCorridorMem.durMs);
          var tailT = Math.max(0.0, (mLifeT - 0.36) / 0.64);
          var smokeEase = tailT * tailT;

          var baseMemOp = _mvCorridorMem.startOp + (0.11 - _mvCorridorMem.startOp) * Math.min(1.0, mFlyT * 1.25);
          var mOp = baseMemOp * (1.0 - evalSmoothStep(tailT));
          if (mLifeT >= 1.0 || mOp <= 0.0025) {
            mvMemoryEl.innerHTML = "";
            mvMemoryEl.style.opacity = "0";
            mvMemoryEl.style.transform = "";
            mvMemoryEl.style.filter = "";
            _mvCorridorMem = null;
            _mvMemActive = false;
          } else {
            var smokeWindX = _mvCorridorMem.windSign * smokeEase * 46.0 +
              (reducedMotion ? 0.0 : Math.sin(phase * 0.58 + mLifeT * 3.1) * (5.5 + tailT * 12.0));
            var smokeRiseY = -smokeEase * 68.0 - mLifeT * 16.0;
            var mParX = reducedMotion ? 0.0 : (-mouseX * 24.0);
            var mParY = reducedMotion ? 0.0 : (-mouseY * 16.0);

            var mx = _mvCorridorMem.startX + (_mvCorridorMem.targetX - _mvCorridorMem.startX) * mFlyT + smokeWindX + mParX;
            var my = _mvCorridorMem.startY + (_mvCorridorMem.targetY - _mvCorridorMem.startY) * mFlyT + smokeRiseY + mParY;
            var mz = _mvCorridorMem.startZ + (-540.0 - _mvCorridorMem.startZ) * mFlyT - tailT * 58.0;
            var mrz = _mvCorridorMem.startRz + (_mvCorridorMem.targetRz - _mvCorridorMem.startRz) * mFlyT;
            var msc = _mvCorridorMem.startScale + (0.56 - _mvCorridorMem.startScale) * mFlyT + smokeEase * 0.04;
            var mBlur = _mvCorridorMem.startBlur + (6.5 - _mvCorridorMem.startBlur) * mFlyT + smokeEase * 4.5;

            mvMemoryEl.style.opacity = mOp.toFixed(3);
            mvMemoryEl.style.filter = "blur(" + mBlur.toFixed(2) + "px)";
            mvMemoryEl.style.transform =
              "translate3d(" + mx.toFixed(1) + "px," + my.toFixed(1) + "px," + mz.toFixed(1) + "px)" +
              (Math.abs(mrz) >= 0.05 ? (" rotateZ(" + mrz.toFixed(2) + "deg)") : "") +
              " scale(" + msc.toFixed(4) + ")";
          }
        }
      }

      // Round 10: _occluderCanvas 2D bitmap shadow mask permanently retired (100% eliminates 14px gray offset ghosting!)
      function syncOccluderMaskToGl(eng) {
        _occluderActiveNow = false;
        if (eng && eng.ready && typeof eng.updateOccluderMask === "function" && _occluderWasUploadedActive) {
          eng.updateOccluderMask(null, false);
          _occluderWasUploadedActive = false;
        }
      }

      function measureMvCharWorldCenters() {
        if (!_immersiveActive || _mvShowingCredits || !_mvBeats.length) return;
        layoutKineticBeatsIn3DSpace();
      }

      function getLivePlaybackSec() {
        var tel = window.__lgmpAudioTelemetry;
        if (tel && typeof tel.getExactLyricTimeSec === "function") {
          var exactSec = tel.getExactLyricTimeSec();
          if (typeof exactSec === "number" && isFinite(exactSec)) {
            return exactSec;
          }
        }

        var nowPerf = performance.now();
        var aud = document.querySelector("audio");
        var rawSec = -1;
        var rate = 1.0;
        var playing = isCurrentlyPlayingLive();

        if (aud && aud.src && isFinite(aud.currentTime) && (aud.currentTime > 0 || !aud.paused)) {
          rawSec = aud.currentTime;
          if (isFinite(aud.playbackRate) && aud.playbackRate > 0.1) rate = aud.playbackRate;
          playing = !aud.paused;
        } else {
          var durMs = _mediaDurMs;
          if (durMs <= 0) {
            var pt = document.getElementById("progress-track");
            var vm = pt ? parseFloat(pt.getAttribute("aria-valuemax") || "0") : 0;
            if (vm > 0) durMs = vm * 1000;
          }
          if (durMs > 0) {
            var progFill = document.getElementById("progress-fill");
            var pm = progFill && progFill.style && progFill.style.transform
              ? progFill.style.transform.match(/scaleX\(\s*([0-9.eE+-]+)\s*\)/)
              : null;
            var ratio = pm ? parseFloat(pm[1]) : readLiveMiniRatio();
            if (isFinite(ratio)) rawSec = Math.max(0, Math.min(1, ratio)) * (durMs * 0.001);
          }
        }

        var baseSec = _mvClockMonoSec;
        if (rawSec >= 0) {
          if (Math.abs(rawSec - _mvClockLastRawSec) > 0.0005) {
            if (rawSec < _mvClockMonoSec - 0.28 || rawSec > _mvClockMonoSec + 0.28) {
              _mvClockMonoSec = rawSec;
            }
            _mvClockLastRawSec = rawSec;
            _mvClockAnchorSec = rawSec;
            _mvClockAnchorPerf = nowPerf;
          }
          var canExtrap = playing && (!aud || (!aud.seeking && aud.readyState >= 3));
          if (canExtrap) {
            var dtSec = Math.min(0.45, Math.max(0, (nowPerf - _mvClockAnchorPerf) * 0.001)) * rate;
            var extrap = _mvClockAnchorSec + dtSec;
            if (extrap > _mvClockMonoSec) {
              _mvClockMonoSec = extrap;
            }
          } else if (!playing) {
            _mvClockMonoSec = rawSec;
          }
          baseSec = _mvClockMonoSec;
        }

        var badgeEl = document.getElementById("lyric-offset-badge");
        var offSec = badgeEl ? (parseFloat(badgeEl.textContent) || 0) : 0;
        return Math.max(0, baseSec + offSec);
      }

      function getLineFirstSoundSec(line) {
        if (!line) return 0;
        var baseT = (typeof line.time === "number" && isFinite(line.time)) ? line.time : 0;
        if (Array.isArray(line.words) && line.words.length > 0) {
          var w0 = line.words[0];
          if (w0 && typeof w0.start === "number" && isFinite(w0.start)) {
            return Math.min(baseT, w0.start);
          }
        }
        return baseT;
      }

      function getLineLastWordEndSec(line) {
        if (!line || !Array.isArray(line.words) || line.words.length === 0) return NaN;
        var lastW = line.words[line.words.length - 1];
        if (!lastW) return NaN;
        if (typeof lastW.end === "number" && isFinite(lastW.end)) return lastW.end;
        if (typeof lastW.start === "number" && isFinite(lastW.start)) {
          var d = (typeof lastW.dur === "number" && isFinite(lastW.dur) && lastW.dur > 0) ? lastW.dur : 0.08;
          return lastW.start + d;
        }
        return NaN;
      }

      function computeLineCutSec(prevLine, nextLine) {
        var nextFirstSound = getLineFirstSoundSec(nextLine);
        var cutSec = nextFirstSound - 0.062;
        var prevLastWordEnd = getLineLastWordEndSec(prevLine);
        if (isFinite(prevLastWordEnd) && prevLastWordEnd > cutSec) {
          cutSec = Math.min(nextFirstSound, Math.max(nextFirstSound - 0.062, prevLastWordEnd - 0.012));
        }
        return cutSec;
      }

      function buildYrcItemsFromMemoryWords(wordsArr) {
        var out = [];
        if (!Array.isArray(wordsArr) || !wordsArr.length) return out;
        var pendingLead = "";
        for (var wi = 0; wi < wordsArr.length; wi++) {
          var wObj = wordsArr[wi];
          if (!wObj) continue;
          var rawTx = String(wObj.tx != null ? wObj.tx : (wObj.text || ""));
          if (!rawTx) continue;
          if (/^\s+$/.test(rawTx)) {
            if (out.length > 0) {
              out[out.length - 1].spaceAfter = true;
              out[out.length - 1].breakHint = true;
            }
            continue;
          }
          if (/^\s/.test(rawTx) && out.length > 0) {
            out[out.length - 1].spaceAfter = true;
            out[out.length - 1].breakHint = true;
          }
          var hasTrailSp = /\s$/.test(rawTx);
          var coreTx = rawTx.trim();
          if (!coreTx && !pendingLead) continue;
          var mergedTx = pendingLead + coreTx;
          pendingLead = "";
          var ws = Number(wObj.start);
          var wd = Number(wObj.dur);
          if ((!isFinite(wd) || wd <= 0) && isFinite(Number(wObj.end)) && isFinite(ws)) {
            wd = Number(wObj.end) - ws;
          }
          var wTiming = (isFinite(ws) && isFinite(wd) && wd > 0)
            ? { start: ws, dur: Math.max(0.04, wd) }
            : null;
          out.push({
            src: null,
            timing: wTiming,
            text: mergedTx,
            spaceAfter: hasTrailSp,
            breakHint: hasTrailSp || /[，,\/、；]$/.test(mergedTx)
          });
        }
        return out;
      }

      function syncMvDirectorLine(force, optPayload) {
        if (!_immersiveActive) return;

        var lyrPayload = optPayload !== undefined ? optPayload : readLiveLyricsPayload();
        var trackMeta = readReliableTrackMeta(lyrPayload);
        var titleText = trackMeta.title;
        var artistText = trackMeta.artist;
        var albumText = trackMeta.album;
        var trackSig = titleText + "||" + artistText + ((lyrPayload && lyrPayload.trackKey) ? ("||" + lyrPayload.trackKey) : "");
        var prevWasPlaceholder = /^LGMP\|\|/.test(_mvActiveTrackSig);
        var trackChanged = trackSig !== _mvActiveTrackSig;
        if (trackChanged) {
          _mvActiveTrackSig = trackSig;
          if (!prevWasPlaceholder || _mvTrackSwitchPerfMs <= 0) {
            _mvTrackSwitchPerfMs = performance.now();
          }
          _mvActiveRowIdx = -999;
          _mvActiveRowEl = null;
          _mvActiveLyricsRef = null;
          _mvActiveLineRef = null;
          _mvActiveLineWordsRef = null;
          _mvActiveLineWordsLen = 0;
          _mvActiveLineTrans = "";
          _mvCreditsHoldExitSec = NaN;
          _mvCreditsHoldExitPerfMs = 0;
          _mvVocalSceneNum = 0;
          _mvClockLastRawSec = -1;
          _mvClockMonoSec = 0;
          _mvSeenLinesMap = Object.create(null);
          _mvLineIsRepeatHook = false;
          _mvVocalEnergySmooth = 0;
          _mvCurrentHoldEnv = 0;
          _mvBeats = [];
          _mvFocusedBeatIdx = -1;
          _mvCurrentTransStr = "";
          _mvLastBlueprintMode = -1;
          _mvSceneMode = 0;
          _mvLastSceneMode = -1;
          _mvScenesSincePortal = 2;
          _mvNextCutSec = NaN;
          _mvPortalZoom = 1.0;
          _mvPortalLayoutCache = null;
          _mvSceneW0 = 1.0; _mvSceneW1 = 0.0; _mvSceneW2 = 0.0; _mvSceneW3 = 0.0;
          _mvWorldCamBaseX = 0; _mvWorldCamBaseY = 0; _mvWorldCamBaseZ = 0; _mvWorldCamBaseRz = 0;
          _mvCutTransPerfMs = 0;
          _mvRoamStepIdx = 0;
          _mvPrevLineWasClimax = false;
          _mvSoloCutMode = false;
          _mvLastLineWasSoloCut = false;
          _mvLinesSinceStamp = 2;
          _mvHeroPullbackPerfMs = 0;
          _mvMeasureRuleEl = null;
          clearMvTrailHistory();
          _mvMemActive = false;
          if (mvMemoryEl) {
            mvMemoryEl.innerHTML = "";
            mvMemoryEl.style.opacity = "0";
          }
          mvOutgoingEl.classList.remove("animating");
          mvOutgoingEl.innerHTML = "";
          songFloorE = 0.44;
          songPeakE = 0.78;
          macroE = 0.40;
          climaxEnv = 0.0;
          beatDensity = 0.0;
          waveTidePos = 0.16; waveTideVel = 0;
          waveLeftPos = 0.16; waveLeftVel = 0;
          waveRightPos = 0.16; waveRightVel = 0;
          waveSloshPos = 0.0; waveSloshVel = 0;
          syncMvShotEnergyVars(0, 0, 1.0, true);
          syncMvMeasureRuleProg(0, true);
          syncCinemaTransDisplay();
          syncCornerMetaDisplay(trackMeta, _mvShowingCredits);
          syncImmOffsetPillUi(lyrPayload && typeof lyrPayload.offsetSec === "number" ? lyrPayload.offsetSec : undefined);
          force = true;
        }

        var transToggle = document.getElementById("toggle-tlyric-btn");
        var allowTrans = !transToggle || transToggle.style.display === "none" || transToggle.classList.contains("active");

        var hasPayloadObj = Boolean(lyrPayload && typeof lyrPayload === "object");
        var payloadUnsynced = Boolean(hasPayloadObj && (lyrPayload.isUnsynced || (lyrPayload.lyrics && lyrPayload.lyrics._unsynced)));
        var memLyrics = (hasPayloadObj && !payloadUnsynced && Array.isArray(lyrPayload.lyrics)) ? lyrPayload.lyrics : null;
        var useMemTimeline = Boolean(memLyrics && memLyrics.length > 0);
        var curPlaySec = (hasPayloadObj && typeof lyrPayload.exactTimeSec === "number" && isFinite(lyrPayload.exactTimeSec))
          ? lyrPayload.exactTimeSec
          : getLivePlaybackSec();

        var rowCount = 0;
        var activeIdx = -1;
        var activeRow = null;
        var mainEl = null;
        var mainStr = "";
        var rowStart = NaN;
        var rowEnd = NaN;
        var curMemLine = null;
        var curMemWords = null;
        var curMemWordsLen = 0;
        var candidateTransStr = "";
        var lyricsRefChanged = false;

        if (useMemTimeline) {
          rowCount = memLyrics.length;
          activeIdx = 0;
          for (var mi = 0; mi < rowCount - 1; mi++) {
            if (curPlaySec >= computeLineCutSec(memLyrics[mi], memLyrics[mi + 1])) {
              activeIdx = mi + 1;
            } else {
              break;
            }
          }
          curMemLine = memLyrics[activeIdx] || null;
          curMemWords = (curMemLine && Array.isArray(curMemLine.words) && curMemLine.words.length > 0) ? curMemLine.words : null;
          curMemWordsLen = curMemWords ? curMemWords.length : 0;
          candidateTransStr = (allowTrans && curMemLine && curMemLine.trans) ? String(curMemLine.trans).trim() : "";
          lyricsRefChanged = (_mvActiveLyricsRef !== null && _mvActiveLyricsRef !== memLyrics);
          rowStart = getLineFirstSoundSec(curMemLine);
          var needPreIntroFlip = (
            activeIdx === 0 &&
            isFinite(rowStart) &&
            rowStart > 1.2 &&
            !_mvShowingCredits &&
            curPlaySec < rowStart - 0.35
          );

          if (
            !force &&
            !trackChanged &&
            !needPreIntroFlip &&
            activeIdx === _mvActiveRowIdx &&
            memLyrics === _mvActiveLyricsRef &&
            curMemLine === _mvActiveLineRef &&
            curMemWords === _mvActiveLineWordsRef &&
            curMemWordsLen === _mvActiveLineWordsLen &&
            candidateTransStr === _mvActiveLineTrans
          ) {
            return;
          }

          mainStr = (curMemLine && curMemLine.text) ? String(curMemLine.text).trim() : "";

          var nextVocalLine = null;
          for (var mni = activeIdx + 1; mni < rowCount; mni++) {
            var mnTxt = (memLyrics[mni] && memLyrics[mni].text) ? String(memLyrics[mni].text).trim() : "";
            if (mnTxt && !isCreditOrMetaLine(mnTxt, mni, titleText, artistText)) {
              nextVocalLine = memLyrics[mni];
              break;
            }
          }
          _mvNextTargetRow = null;
          _mvNextRowStartSec = nextVocalLine ? getLineFirstSoundSec(nextVocalLine) : NaN;
          var nextAdjLine = (activeIdx + 1 < rowCount) ? memLyrics[activeIdx + 1] : nextVocalLine;
          _mvNextCutSec = (curMemLine && nextAdjLine) ? computeLineCutSec(curMemLine, nextAdjLine) : (isFinite(_mvNextRowStartSec) ? (_mvNextRowStartSec - 0.062) : NaN);
          if (nextAdjLine) {
            rowEnd = getLineFirstSoundSec(nextAdjLine);
          } else if (curMemLine && typeof curMemLine.endTime === "number" && isFinite(curMemLine.endTime)) {
            rowEnd = curMemLine.endTime;
          }
        } else if (hasPayloadObj && (payloadUnsynced || (Array.isArray(lyrPayload.lyrics) && lyrPayload.lyrics.length === 0))) {
          rowCount = 0;
          activeIdx = -1;
          if (!force && !trackChanged && _mvShowingCredits && _mvActiveRowIdx === -1) {
            return;
          }
        } else {
          // Safe DOM .lyric-row fallback when telemetry payload is unavailable
          if (
            !force &&
            !trackChanged &&
            _mvActiveRowEl &&
            _mvActiveRowEl.isConnected &&
            _mvActiveRowEl.classList.contains("active") &&
            (_mvShowingCredits || _mvIsYrcLine === _mvActiveRowEl.classList.contains("has-yrc"))
          ) {
            return;
          }

          var stage = document.getElementById("lyrics-scroll-stage");
          var rows = stage ? stage.querySelectorAll(".lyric-row") : null;
          rowCount = rows ? rows.length : 0;
          if (rows && rowCount > 0) {
            for (var i = 0; i < rowCount; i++) {
              if (rows[i].classList.contains("active")) { activeIdx = i; break; }
            }
          }
          activeRow = (activeIdx >= 0 && rows) ? rows[activeIdx] : null;
          var activeHasYrcClass = Boolean(activeRow && activeRow.classList.contains("has-yrc"));
          if (
            !force &&
            activeIdx === _mvActiveRowIdx &&
            activeRow === _mvActiveRowEl &&
            (_mvShowingCredits || _mvIsYrcLine === activeHasYrcClass)
          ) {
            return;
          }

          mainEl = activeRow ? (activeRow.querySelector(".lyric-row-main") || activeRow) : null;
          mainStr = mainEl ? (mainEl.textContent || "").trim() : "";

          var nextVocalRow = null;
          if (rows && rowCount > 1) {
            for (var ni = Math.max(0, activeIdx + 1); ni < rowCount; ni++) {
              var nMain = rows[ni].querySelector(".lyric-row-main") || rows[ni];
              var nTxt = (nMain.textContent || "").trim();
              if (nTxt && !isCreditOrMetaLine(nTxt, ni, titleText, artistText)) {
                nextVocalRow = rows[ni];
                break;
              }
            }
          }
          _mvNextTargetRow = nextVocalRow;
          _mvNextRowStartSec = nextVocalRow ? parseFloat(nextVocalRow.getAttribute("data-time") || "NaN") : NaN;
          rowStart = activeRow ? parseFloat(activeRow.getAttribute("data-time") || "NaN") : NaN;
          var nextRow = (rows && activeIdx >= 0 && activeIdx + 1 < rowCount) ? rows[activeIdx + 1] : nextVocalRow;
          rowEnd = nextRow ? parseFloat(nextRow.getAttribute("data-time") || "NaN") : NaN;
          _mvNextCutSec = isFinite(rowEnd) ? (rowEnd - 0.062) : NaN;
          var domTransNode = activeRow ? activeRow.querySelector(".lyric-row-trans") : null;
          candidateTransStr = (allowTrans && domTransNode) ? (domTransNode.textContent || "").trim() : "";
        }

        var vLen = computeVisualTextLen(mainStr);
        var nowPerfCheck = performance.now();
        _mvLineStartSec = isFinite(rowStart) ? rowStart : curPlaySec;
        if (isFinite(rowEnd) && rowEnd > _mvLineStartSec + 0.35) {
          var rawSpan = rowEnd - _mvLineStartSec;
          _mvLineEndSec = _mvLineStartSec + Math.max(0.65, Math.min(14.0, rawSpan));
        } else {
          _mvLineEndSec = _mvLineStartSec + Math.max(2.2, vLen * 0.30 + 0.8);
        }

        if (mvStage) mvStage.removeAttribute("data-gpu-lyrics");
        if (mvShotEl) mvShotEl.removeAttribute("data-gpu-lyrics");

        var engDisableTex = ensureGlEngine();
        if (engDisableTex && engDisableTex.ready && typeof engDisableTex.updateLyricField === "function") {
          engDisableTex.updateLyricField(null, { active: false });
        }

        var isHeaderTitleArtist = isTitleArtistHeaderLine(mainStr, activeIdx, titleText, artistText);
        var isActualCreditRow = isCreditOrMetaLine(mainStr, activeIdx, titleText, artistText);
        // 1) Pre-first-vocal intro guard: when player pre-highlights row 0 at 00:00 while row 0 starts at e.g. 14.5s
        var isPreVocalIntro = Boolean(
          activeIdx === 0 &&
          !isActualCreditRow &&
          isFinite(rowStart) &&
          rowStart > 1.2 &&
          curPlaySec < rowStart - 0.35
        );
        // 2) Zero-intro opening splash: even if vocals start right at 0.0s, show grand title card for first 1.6s after track switch!
        var isZeroIntroSplash = Boolean(
          !isActualCreditRow &&
          !isPreVocalIntro &&
          _mvTrackSwitchPerfMs > 0 &&
          (nowPerfCheck - _mvTrackSwitchPerfMs) < 1520 &&
          curPlaySec < 1.48
        );

        var showCreditsCard = (rowCount <= 1) || activeIdx < 0 || isActualCreditRow || isPreVocalIntro || isZeroIntroSplash;

        if (showCreditsCard) {
          if (isPreVocalIntro) {
            _mvCreditsHoldExitSec = rowStart - 0.30;
            _mvCreditsHoldExitPerfMs = 0;
          } else if (isZeroIntroSplash) {
            _mvCreditsHoldExitSec = 1.56;
            _mvCreditsHoldExitPerfMs = _mvTrackSwitchPerfMs + 1600;
          } else {
            _mvCreditsHoldExitSec = NaN;
            _mvCreditsHoldExitPerfMs = 0;
          }

          var subCaption = "";
          if (
            isActualCreditRow &&
            !isHeaderTitleArtist &&
            mainStr &&
            rowCount > 1 &&
            !/^(暂无歌词|请欣赏|纯音乐|Instrumental)/i.test(mainStr)
          ) {
            subCaption = (artistText && mainStr.indexOf(artistText) === -1)
              ? (artistText + "  ·  " + mainStr)
              : mainStr;
          } else {
            subCaption = artistText + (albumText && albumText !== titleText ? ("  ·  " + albumText) : "");
          }

          if (_mvShowingCredits && !trackChanged && mvShotEl.querySelector(".mv-credits-card")) {
            _mvActiveRowIdx = activeIdx;
            _mvActiveRowEl = activeRow;
            _mvActiveLyricsRef = memLyrics;
            _mvActiveLineRef = curMemLine;
            _mvActiveLineWordsRef = curMemWords;
            _mvActiveLineWordsLen = curMemWordsLen;
            _mvActiveLineTrans = "";
            mvShotEl.setAttribute("data-mv-credits", "1");
            var titleNode = mvShotEl.querySelector(".mv-credits-title");
            if (titleNode && titleNode.textContent !== titleText) titleNode.textContent = titleText;
            var subNode = mvShotEl.querySelector(".mv-credits-sub");
            if (subNode) subNode.textContent = subCaption || artistText || "LGMP";
            _mvOrnWaveEl = mvShotEl.querySelector(".mv-credits-card .mv-orn-wave");
            _mvOrnWavePathEl = _mvOrnWaveEl ? _mvOrnWaveEl.querySelector("path") : null;
            _mvOrnWaveWidth = 168;
          } else {
            if (!trackChanged && _mvBeats.length > 0) {
              camImpulseZ = Math.min(1.6, camImpulseZ + 0.65);
              lineFlash = 0.45;
            }
            _mvShowingCredits = true;
            _mvActiveRowIdx = activeIdx;
            _mvActiveRowEl = activeRow;
            _mvActiveLyricsRef = memLyrics;
            _mvActiveLineRef = curMemLine;
            _mvActiveLineWordsRef = curMemWords;
            _mvActiveLineWordsLen = curMemWordsLen;
            _mvActiveLineTrans = "";
            _mvIsYrcLine = false;
            _mvBeats = [];
            _mvFocusedBeatIdx = -1;
            _mvCurrentTransStr = "";
            _mvIsClimaxActive = false;
            _mvSoloCutMode = false;
            _mvMeasureRuleEl = null;
            clearMvTrailHistory();
            syncMvMeasureRuleProg(0, true);
            mvShotEl.classList.remove("is-climax");
            mvShotEl.removeAttribute("data-mode");
            _mvCurrentHeadlineStr = titleText;
            mvShotEl.setAttribute("data-mv-credits", "1");
            mvShotEl.style.transform = "translate3d(0px,-10px,0px)";
            mvShotEl.innerHTML =
              '<div class="mv-credits-card">' +
                '<div class="mv-credits-kicker">OFFICIAL LYRIC THEATRE</div>' +
                '<div class="mv-credits-title">' + escapeMvHtml(titleText) + '</div>' +
                '<div class="mv-credits-rule"></div>' +
                '<svg class="mv-orn-wave mv-credits-wave" width="168" height="24" viewBox="0 0 168 32" aria-hidden="true"><path d="M 0 16 L 168 16"/></svg>' +
                '<div class="mv-credits-sub">' + escapeMvHtml(subCaption || artistText || "LGMP") + '</div>' +
              '</div>';
            _mvOrnWaveEl = mvShotEl.querySelector(".mv-credits-card .mv-orn-wave");
            _mvOrnWavePathEl = _mvOrnWaveEl ? _mvOrnWaveEl.querySelector("path") : null;
            _mvOrnWaveWidth = 168;
            if (mvEchoEl) mvEchoEl.textContent = "";
          }

          // Guarantee 100% residue-free backdrop & clear GPU occluder behind OFFICIAL LYRIC THEATRE credits card!
          if (_immLetterboxEl) _immLetterboxEl.classList.remove("is-active");
          _mvSceneMode = 0;
          _mvPortalZoom = 1.0;
          _mvPortalLayoutCache = null;
          mvShotEl.setAttribute("data-scene", "credits");
          var engClearCr = ensureGlEngine();
          if (engClearCr && engClearCr.ready && typeof engClearCr.updateOccluderMask === "function") {
            engClearCr.updateOccluderMask(null, false);
          }
          _occluderActiveNow = false;
          _occluderWasUploadedActive = false;
          _mvMemActive = false;
          if (mvMemoryEl) {
            mvMemoryEl.innerHTML = "";
            mvMemoryEl.style.opacity = "0";
          }
          if (mvOutgoingEl) {
            mvOutgoingEl.classList.remove("animating");
            mvOutgoingEl.innerHTML = "";
          }

          syncCinemaTransDisplay();
          syncCornerMetaDisplay(trackMeta, true);
          focusTargetUvX = 0.50;
          focusTargetUvY = 0.56;
          return;
        }

        _mvCreditsHoldExitSec = NaN;
        _mvCreditsHoldExitPerfMs = 0;

        var seamlessYrcUpgrade = Boolean(
          !trackChanged &&
          !_mvShowingCredits &&
          mainStr &&
          mainStr === _mvCurrentHeadlineStr &&
          (activeIdx === _mvActiveRowIdx || lyricsRefChanged)
        );

        var isUserSeekJump = Boolean(
          !trackChanged &&
          !_mvShowingCredits &&
          _mvActiveRowIdx >= 0 &&
          (activeIdx < _mvActiveRowIdx || activeIdx > _mvActiveRowIdx + 2)
        );
        var didContinuousWorldCut = false;
        var nextScenePreview = _mvVocalSceneNum + 1;
        var enteringChorusNow = (!_mvPrevLineWasClimax && climaxEnv >= 0.40);
        var plannedPivot90 = false;
        if (!trackChanged && !seamlessYrcUpgrade && !_mvShowingCredits && _mvBeats.length > 0 && !isUserSeekJump) {
          if (_mvForcedArchetype === "ae-pivot-90") {
            plannedPivot90 = true;
          } else if (_mvForcedArchetype) {
            plannedPivot90 = false;
          } else {
            plannedPivot90 = Boolean(
              nextScenePreview >= 2 &&
              !_mvLastCutWasPivot90 &&
              ((nextScenePreview % 5 === 0) || enteringChorusNow)
            );
          }
        }

        if (isUserSeekJump) {
          clearMvTrailHistory();
          rigRz = 0;
          rigVrz = 0;
          _mvCutTransPerfMs = 0;
        } else if (!trackChanged && !seamlessYrcUpgrade && !_mvShowingCredits && _mvBeats.length > 0) {
          var nextEstSpanSec = Math.max(1.8, Math.min(8.5, _mvLineEndSec - _mvLineStartSec));
          archiveCurrentPhraseToWorldTrail(plannedPivot90, nowPerfCheck, nextEstSpanSec);
          didContinuousWorldCut = true;
          camImpulseZ = Math.max(camImpulseZ, 1.35);
          lineFlash = Math.min(0.75, 0.28 + climaxEnv * 0.36);
        } else if (trackChanged) {
          clearMvTrailHistory();
          vocalBrushInit = false;
        }
        _mvPrevLineWasClimax = (climaxEnv >= 0.40);

        _mvShowingCredits = false;
        _mvActiveRowIdx = activeIdx;
        _mvActiveRowEl = activeRow;
        _mvActiveLyricsRef = memLyrics;
        _mvActiveLineRef = curMemLine;
        _mvActiveLineWordsRef = curMemWords;
        _mvActiveLineWordsLen = curMemWordsLen;
        _mvActiveLineTrans = candidateTransStr;
        _mvCurrentHeadlineStr = mainStr;
        syncCornerMetaDisplay(trackMeta, false);

        if (!seamlessYrcUpgrade) {
          _mvVocalSceneNum++;
          var normHookKey = mainStr.replace(/\s+/g, "").toLowerCase();
          if (normHookKey.length >= 4) {
            var seenCnt = (_mvSeenLinesMap[normHookKey] || 0) + 1;
            _mvSeenLinesMap[normHookKey] = seenCnt;
            _mvLineIsRepeatHook = seenCnt >= 2;
          } else {
            _mvLineIsRepeatHook = false;
          }
        }

        _mvCurrentTransStr = candidateTransStr;
        syncCinemaTransDisplay();

        var yrcItems = [];
        if (useMemTimeline) {
          if (curMemWords && curMemWords.length > 0) {
            yrcItems = buildYrcItemsFromMemoryWords(curMemWords);
          }
        } else if (activeRow && activeRow.classList.contains("has-yrc") && mainEl) {
          var cNodes = mainEl.childNodes;
          var pendingLead = "";
          for (var cn = 0; cn < cNodes.length; cn++) {
            var nd = cNodes[cn];
            if (nd.nodeType === 1 && nd.classList && nd.classList.contains("yrc-word")) {
              var rawSpanTxt = nd.textContent || "";
              if (/^\s+$/.test(rawSpanTxt)) {
                if (yrcItems.length > 0) {
                  yrcItems[yrcItems.length - 1].spaceAfter = true;
                  yrcItems[yrcItems.length - 1].breakHint = true;
                }
                continue;
              }
              if (/^\s/.test(rawSpanTxt) && yrcItems.length > 0) {
                yrcItems[yrcItems.length - 1].spaceAfter = true;
                yrcItems[yrcItems.length - 1].breakHint = true;
              }
              var hasTrailSp = /\s$/.test(rawSpanTxt);
              var coreSpanTxt = rawSpanTxt.trim();
              if (!coreSpanTxt && !pendingLead) continue;
              var wText = pendingLead + coreSpanTxt;
              pendingLead = "";
              var ws = parseFloat(nd.getAttribute("data-ws"));
              var wd = parseFloat(nd.getAttribute("data-wd"));
              var wTiming = (isFinite(ws) && isFinite(wd) && wd > 0)
                ? { start: ws, dur: Math.max(0.04, wd) }
                : null;
              yrcItems.push({
                src: nd,
                timing: wTiming,
                text: wText,
                spaceAfter: hasTrailSp,
                breakHint: hasTrailSp || /[，,\/、；]$/.test(wText)
              });
            } else if (nd.nodeType === 3) {
              var tVal = nd.nodeValue || "";
              if (!tVal) continue;
              if (yrcItems.length > 0) {
                var prevIt = yrcItems[yrcItems.length - 1];
                var trimT = tVal.trim();
                if (trimT) prevIt.text += trimT;
                if (/\s/.test(tVal)) {
                  prevIt.spaceAfter = true;
                  prevIt.breakHint = true;
                }
                if (/[，,\/、；]/.test(tVal)) {
                  prevIt.breakHint = true;
                }
              } else if (tVal.trim()) {
                pendingLead += tVal.trim();
              }
            }
          }
        }

        var hasYrc = yrcItems.length > 0;
        if (hasYrc) {
          var firstTimed = yrcItems[0].timing;
          var lastTimed = yrcItems[yrcItems.length - 1].timing;
          if (firstTimed && lastTimed && (lastTimed.start + lastTimed.dur) > _mvLineStartSec + 0.25) {
            _mvLineEndSec = lastTimed.start + lastTimed.dur;
          }
        }
        _mvIsYrcLine = hasYrc;

        var beats = segmentLineIntoKineticBeats(mainStr, hasYrc, yrcItems, _mvLineStartSec, _mvLineEndSec);
        // Permanently retire rapid center pop-and-vanish mode: all phrase beats coexist gracefully until line completes!
        _mvSoloCutMode = false;
        _mvLastLineWasSoloCut = false;
        syncInterludeDotsUi(false, 0, 0);

        if (!seamlessYrcUpgrade) {
          var nextScene = 0;
          if (typeof _mvForcedSceneMode === "number" && _mvForcedSceneMode >= 0 && _mvForcedSceneMode <= 3 && _mvForcedSceneMode !== 1) {
            nextScene = _mvForcedSceneMode;
          } else if (climaxEnv >= 0.40 || (_mvLineIsRepeatHook && climaxEnv >= 0.30)) {
            nextScene = 3;
          } else if (beatDensity >= 0.28 || (_mvVocalSceneNum >= 3 && (_mvVocalSceneNum % 2 === 1))) {
            nextScene = 2;
          } else {
            nextScene = 0;
          }

          _mvPortalZoom = 1.0;
          _mvSceneMode = nextScene;
          _mvLastSceneMode = nextScene;
          _mvSceneEnterPerfMs = performance.now();

          var Kcount = beats.length;
          var isPureCjkLine = /[\u4e00-\u9fff]/.test(mainStr) && !/[A-Za-z0-9\uAC00-\uD7AF]/.test(mainStr);
          var canMultiMacro = (Kcount >= 2 || (Kcount === 1 && beats[0].chars.length >= 4));
          var canCelestialArc = (vLen >= 3.2 && vLen <= 11.6);
          var canPoetryScroll = (isPureCjkLine && canMultiMacro && Kcount <= 4 && vLen >= 3.8 && vLen <= 13.5);
          var canDiagonal = canMultiMacro;
          var canStaircase = (canMultiMacro && Kcount <= 4);
          var canSplitHorizon = (canMultiMacro && vLen >= 3.2);
          var canPendulum = canMultiMacro;
          var canConstellation = (canMultiMacro && vLen >= 3.4);
          var isChorusLine = (nextScene === 3 || climaxEnv >= 0.40 || _mvLineIsRepeatHook);

          var chosenArch = "manuscript-caret";
          if (_mvForcedArchetype) {
            chosenArch = _mvForcedArchetype;
          } else if (plannedPivot90 && didContinuousWorldCut) {
            chosenArch = "ae-pivot-90";
          } else if (canPoetryScroll && _mvLinesSincePoetry >= 5 && _mvLastArchetype !== "poetry-scroll") {
            chosenArch = "poetry-scroll";
          } else if (isChorusLine) {
            var chorusPool = [
              "imax-monolith",
              "chorus-symphony",
              "cinemascope-239",
              "split-horizon",
              "constellation-drift",
              "staircase-cascade",
              "celestial-arc",
              "diagonal-dialogue"
            ];
            for (var chOff = 0; chOff < chorusPool.length; chOff++) {
              var chCand = chorusPool[(_mvVocalSceneNum + chOff) % chorusPool.length];
              if (chCand === _mvLastArchetype) continue;
              if (chCand === "celestial-arc" && !canCelestialArc) continue;
              if (chCand === "staircase-cascade" && !canStaircase) continue;
              if (chCand === "split-horizon" && !canSplitHorizon) continue;
              if (chCand === "constellation-drift" && !canConstellation) continue;
              if (chCand === "diagonal-dialogue" && !canDiagonal) continue;
              if ((chCand === "imax-monolith" || chCand === "cinemascope-239") && !canMultiMacro) continue;
              chosenArch = chCand;
              break;
            }
          } else if (canCelestialArc && _mvLinesSinceArc >= 5 && _mvLastArchetype !== "celestial-arc") {
            chosenArch = "celestial-arc";
          } else {
            var verseCycle = isPureCjkLine
              ? [
                  "cinemascope-239", "split-horizon", "imax-monolith", "pendulum-verse",
                  "constellation-drift", "staircase-cascade", "manuscript-caret", "celestial-arc",
                  "diagonal-dialogue", "poetry-scroll", "ae-pivot-90", "chorus-symphony"
                ]
              : [
                  "cinemascope-239", "imax-monolith", "pendulum-verse", "constellation-drift",
                  "staircase-cascade", "split-horizon", "manuscript-caret", "celestial-arc",
                  "diagonal-dialogue", "ae-pivot-90", "chorus-symphony"
                ];
            for (var cycOff = 0; cycOff < verseCycle.length; cycOff++) {
              var cand = verseCycle[(_mvVocalSceneNum - 1 + cycOff) % verseCycle.length];
              if (cand === _mvLastArchetype && cycOff < verseCycle.length - 1) continue;
              if (cand === "poetry-scroll" && !canPoetryScroll) continue;
              if (cand === "celestial-arc" && !canCelestialArc) continue;
              if (cand === "diagonal-dialogue" && !canDiagonal) continue;
              if (cand === "staircase-cascade" && !canStaircase) continue;
              if (cand === "split-horizon" && !canSplitHorizon) continue;
              if (cand === "pendulum-verse" && !canPendulum) continue;
              if (cand === "constellation-drift" && !canConstellation) continue;
              if ((cand === "imax-monolith" || cand === "cinemascope-239") && !canMultiMacro) continue;
              if (cand === "ae-pivot-90" && !_mvCorridorOut && _mvTrailHistory.length === 0) continue;
              chosenArch = cand;
              break;
            }
          }

          _mvArchetype = chosenArch;
          _mvLastArchetype = chosenArch;
          if (chosenArch === "poetry-scroll") {
            _mvLinesSincePoetry = 0;
          } else {
            _mvLinesSincePoetry++;
          }
          if (chosenArch === "celestial-arc") {
            _mvLinesSinceArc = 0;
            _mvArcPolarity = -_mvArcPolarity;
          } else {
            _mvLinesSinceArc++;
          }

          var archToBp = {
            "celestial-arc": 8,
            "poetry-scroll": 9,
            "diagonal-dialogue": 7,
            "manuscript-caret": 10,
            "ae-pivot-90": 1,
            "chorus-symphony": 5,
            "staircase-cascade": 11,
            "split-horizon": 12,
            "pendulum-verse": 13,
            "constellation-drift": 14,
            "imax-monolith": 15,
            "cinemascope-239": 16
          };
          _mvBlueprintMode = archToBp[chosenArch] !== undefined ? archToBp[chosenArch] : 5;
          _mvLastBlueprintMode = _mvBlueprintMode;
          _mvLinesSinceStamp++;
        }

        if (_mvArchetype === "celestial-arc") {
          beats = mergeBeatsIntoCelestialArc(beats);
        } else if (_mvArchetype === "poetry-scroll") {
          beats = ensurePoetryScrollBeats(beats);
        } else if (
          _mvArchetype === "staircase-cascade" ||
          _mvArchetype === "split-horizon" ||
          _mvArchetype === "pendulum-verse" ||
          _mvArchetype === "constellation-drift" ||
          _mvArchetype === "diagonal-dialogue" ||
          _mvArchetype === "imax-monolith" ||
          _mvArchetype === "cinemascope-239"
        ) {
          beats = ensureMultiBeatsForMacroArchetype(beats);
        }

        // Smart Material, Editorial Serif ✕ Display Sans Font-Mood & Signature PV Entrance Assignment:
        var bLen = beats.length;
        var serifGuideArch = (
          _mvArchetype === "manuscript-caret" ||
          _mvArchetype === "pendulum-verse" ||
          _mvArchetype === "split-horizon" ||
          _mvArchetype === "imax-monolith" ||
          _mvArchetype === "cinemascope-239"
        );
        for (var mbi = 0; mbi < bLen; mbi++) {
          var mbt = beats[mbi];
          mbt.accent = "";
          if (mbt.tier === "sub") mbt.tier = "support";
          if (mbt.tier === "colossal") mbt.tier = "hero";

          if (_mvArchetype === "poetry-scroll") {
            mbt.fontMood = "serif";
          } else if (serifGuideArch && mbi < bLen - 1) {
            mbt.fontMood = "serif";
          } else {
            mbt.fontMood = "sans";
          }

          var isLastFocal = (mbi === bLen - 1);
          if (_mvArchetype === "poetry-scroll") {
            mbt.spine = "vertical";
            mbt.enterStyle = "prism-unfold";
            mbt.material = (bLen >= 3 && mbi === 0) ? "pearl" : "solid";
          } else if (_mvArchetype === "celestial-arc") {
            mbt.spine = "";
            mbt.isArcBeat = true;
            mbt.tier = "hero";
            mbt.enterStyle = "prism-unfold";
            mbt.material = "solid";
          } else if (_mvArchetype === "manuscript-caret") {
            mbt.spine = "";
            mbt.enterStyle = isLastFocal ? ((_mvVocalSceneNum % 2 === 0) ? "shutter-slice" : "prism-unfold") : "slit-riser";
            mbt.material = mbt.tier === "support" ? "pearl" : "solid";
          } else if (_mvArchetype === "split-horizon") {
            mbt.spine = "";
            mbt.enterStyle = isLastFocal ? ((_mvVocalSceneNum % 2 === 1) ? "shutter-slice" : "slit-riser") : "slit-riser";
            mbt.glideSign = (mbi % 2 === 0) ? -1 : 1;
            mbt.material = mbt.tier === "support" ? "pearl" : "solid";
          } else if (_mvArchetype === "pendulum-verse") {
            mbt.spine = "";
            mbt.enterStyle = isLastFocal ? "shutter-slice" : ((mbi % 2 === 0) ? "prism-unfold" : "slit-riser");
            mbt.glideSign = (mbi % 2 === 1) ? 1 : -1;
            mbt.material = mbt.tier === "support" ? "pearl" : "solid";
          } else if (_mvArchetype === "staircase-cascade") {
            mbt.spine = "";
            mbt.enterStyle = isLastFocal ? "shutter-slice" : "slit-riser";
            mbt.material = mbt.tier === "support" ? "pearl" : "solid";
          } else if (_mvArchetype === "constellation-drift") {
            mbt.spine = "";
            mbt.enterStyle = isLastFocal ? ((_mvVocalSceneNum % 2 === 0) ? "prism-unfold" : "shutter-slice") : "prism-unfold";
            mbt.material = mbt.tier === "support" ? "pearl" : "solid";
          } else if (_mvArchetype === "imax-monolith") {
            mbt.spine = "";
            mbt.enterStyle = isLastFocal ? "shutter-slice" : "slit-riser";
            mbt.glideSign = -1;
            mbt.material = mbt.tier === "support" ? "pearl" : "solid";
          } else if (_mvArchetype === "cinemascope-239") {
            mbt.spine = "";
            mbt.enterStyle = isLastFocal ? "shutter-slice" : "prism-unfold";
            mbt.material = mbt.tier === "support" ? "pearl" : "solid";
          } else {
            // chorus-symphony, diagonal-dialogue, ae-pivot-90
            mbt.spine = "";
            mbt.enterStyle = isLastFocal ? "shutter-slice" : ((mbi % 2 === 0) ? "slit-riser" : "prism-unfold");
            mbt.material = mbt.tier === "support" ? "pearl" : "solid";
          }
        }

        var allowHollowLead = (
          bLen >= 2 &&
          (
            _mvArchetype === "chorus-symphony" ||
            _mvArchetype === "diagonal-dialogue" ||
            _mvArchetype === "ae-pivot-90" ||
            _mvArchetype === "staircase-cascade" ||
            _mvArchetype === "pendulum-verse"
          )
        );
        if (allowHollowLead) {
          var hollowIdx = -1;
          var bestHollowVis = 1e9;
          for (var hci = 0; hci < bLen - 1; hci++) {
            if (isBeatEligibleForHollow(beats[hci]) && beats[hci].visLen < bestHollowVis) {
              bestHollowVis = beats[hci].visLen;
              hollowIdx = hci;
            }
          }
          if (hollowIdx >= 0) {
            beats[hollowIdx].material = "hollow";
            if (beats[hollowIdx].enterStyle === "shutter-slice") {
              beats[hollowIdx].enterStyle = "prism-unfold";
            }
          }
        }

        // Normalize non-hollow beats into natural word / CJK char .mv-kchar spans (<= 10 units per beat)
        for (var nki = 0; nki < bLen; nki++) {
          var nbIt = beats[nki];
          if (nbIt.material !== "hollow") {
            nbIt.chars = normalizeKcharUnitsForBeat(nbIt.chars, 10);
          }
          nbIt.isAuroraHero = Boolean(nbIt.material !== "hollow" && (nbIt.tier === "hero" || nbIt.isArcBeat));
          if (nbIt.isAuroraHero) {
            nbIt.accent = "tint";
          }
        }

        _mvBeats = beats;
        _mvFocusedBeatIdx = -1;
        _mvHeroPullbackPerfMs = 0;
        _mvPortalLayoutCache = null;
        resetLiveOrnamentRefs();

        mvShotEl.setAttribute("data-scene", "ae-canvas");
        mvShotEl.setAttribute("data-mode", "poster");
        mvShotEl.setAttribute("data-archetype", _mvArchetype);
        if (_immLetterboxEl) {
          var scopeActive = Boolean(!_immPureVisual && _mvArchetype === "cinemascope-239");
          _immLetterboxEl.classList.toggle("is-active", scopeActive);
          if (scopeActive && _immScopeSceneEl) {
            var scPad = (_mvVocalSceneNum < 10 ? "0" : "") + Math.max(1, _mvVocalSceneNum);
            _immScopeSceneEl.textContent = "SCENE " + scPad;
          }
        }

        var ornPrefixHtml = "";
        var ornSuffixHtml = "";
        if (_mvArchetype === "imax-monolith") {
          ornPrefixHtml += '<canvas class="mv-bg-monolith-cvs" style="opacity:0.088;" aria-hidden="true"></canvas>';
        }
        if (_mvArchetype === "celestial-arc" || _mvArchetype === "chorus-symphony") {
          ornPrefixHtml += buildStarTrackArcSvgHtml();
        }
        if (_mvArchetype === "diagonal-dialogue" || _mvArchetype === "manuscript-caret") {
          ornPrefixHtml +=
            '<span class="mv-orn-quote mv-orn-quote-open" aria-hidden="true">“</span>' +
            '<span class="mv-orn-quote mv-orn-quote-close" aria-hidden="true">”</span>';
        }
        if (_mvArchetype === "poetry-scroll") {
          ornPrefixHtml += '<span class="mv-orn-seal" aria-hidden="true"></span>';
          for (var cr = 0; cr < Math.max(0, beats.length - 1); cr++) {
            ornPrefixHtml += '<span class="mv-orn-col-rule" aria-hidden="true"></span>';
          }
        }
        if (_mvArchetype === "staircase-cascade" && beats.length >= 2) {
          for (var stIdx = 0; stIdx < beats.length - 1; stIdx++) {
            var stepPad = (stIdx + 1 < 10 ? "0" : "") + (stIdx + 1);
            ornPrefixHtml +=
              '<span class="mv-orn-step-tick" data-step="' + (stIdx + 1) + '" style="opacity:0;" aria-hidden="true">' +
                '<span class="mv-step-idx">' + stepPad + '</span>' +
              '</span>';
          }
        }
        if (_mvArchetype === "split-horizon") {
          ornPrefixHtml += '<div class="mv-orn-horizon" aria-hidden="true"></div>';
          var mirrorBeatsHtml = "";
          for (var mhi = 0; mhi < beats.length; mhi++) {
            var mbIt = beats[mhi];
            mirrorBeatsHtml +=
              '<div class="mv-mirror-beat" data-tier="' + mbIt.tier + '" data-font-mood="' + (mbIt.fontMood || "sans") + '">' +
                escapeMvHtml(String(mbIt.text || "").trim()) +
              '</div>';
          }
          ornSuffixHtml += '<div class="mv-stage-water-mirror" aria-hidden="true">' + mirrorBeatsHtml + '</div>';
        }
        if (_mvArchetype === "pendulum-verse") {
          var sceneNumPad = (_mvVocalSceneNum < 10 ? "0" : "") + Math.max(1, _mvVocalSceneNum);
          var slateText = "SCENE " + sceneNumPad + "  ·  " + fmtSceneSlateClockSec(_mvLineStartSec);
          ornPrefixHtml +=
            '<span class="mv-orn-measure-bar" aria-hidden="true"></span>' +
            '<span class="mv-orn-measure-tag" aria-hidden="true">' + escapeMvHtml(slateText) + '</span>';
        }
        if (_mvArchetype === "constellation-drift") {
          ornPrefixHtml +=
            '<svg class="mv-orn-constellation" width="1400" height="520" viewBox="-700 -260 1400 520" aria-hidden="true">' +
              '<path class="mv-const-base" d="M 0 0" fill="none"/>' +
              '<path class="mv-const-live" d="M 0 0" fill="none"/>' +
              '<g class="mv-const-nodes"></g>' +
              '<circle class="mv-const-comet" cx="0" cy="0" r="3.2" style="opacity:0;"/>' +
            '</svg>';
        }
        if (_mvArchetype === "diagonal-dialogue" || _mvArchetype === "chorus-symphony" || _mvArchetype === "manuscript-caret" || _mvArchetype === "ae-pivot-90") {
          _mvOrnWaveWidth = _mvArchetype === "chorus-symphony" ? 196 : 176;
          ornSuffixHtml +=
            '<svg class="mv-orn-wave" width="' + _mvOrnWaveWidth + '" height="32" viewBox="0 0 ' + _mvOrnWaveWidth + ' 32" aria-hidden="true">' +
              '<path d="M 0 16 L ' + _mvOrnWaveWidth + ' 16"/>' +
            '</svg>';
        }
        if (_mvArchetype === "manuscript-caret") {
          ornSuffixHtml += '<span class="mv-orn-caret is-breathing" aria-hidden="true"></span>';
        }
        ornSuffixHtml +=
          '<svg class="mv-orn-spark" width="14" height="14" viewBox="0 0 24 24" style="opacity:0;" aria-hidden="true">' +
            '<path d="M12 1.2 C12.7 8.2 15.8 11.3 22.8 12 C15.8 12.7 12.7 15.8 12 22.8 C11.3 15.8 8.2 12.7 1.2 12 C8.2 11.3 11.3 8.2 12 1.2 Z"/>' +
          '</svg>';

        var beatsHtml = "";
        for (var bi = 0; bi < beats.length; bi++) {
          var bt = beats[bi];
          var matVal = (bt.material === "hollow" || bt.material === "pearl") ? bt.material : "solid";
          var moodVal = bt.fontMood || "sans";
          var enterKind = bt.enterStyle || "slit-riser";
          if ((matVal === "hollow" || bt.isArcBeat || bt.spine === "vertical") && enterKind === "shutter-slice") {
            enterKind = "prism-unfold";
            bt.enterStyle = enterKind;
          }
          var accentAttr = bt.accent ? (' data-accent="' + bt.accent + '"') : "";
          var spineAttr = bt.spine === "vertical" ? ' data-spine="vertical"' : "";
          var innerHtml = "";
          if (matVal === "hollow") {
            var bcharsHtml = "";
            for (var ci = 0; ci < bt.chars.length; ci++) {
              var chTxt = bt.chars[ci].text;
              var spCls = /\s$/.test(chTxt) ? " has-space" : "";
              var escCh = escapeMvHtml(chTxt);
              bcharsHtml += '<span class="mv-bchar is-dim' + spCls + '" data-ch="' + escCh + '" style="--bchar-fill:100.0%;">' + escCh + '</span>';
            }
            innerHtml = enterKind === "slit-riser"
              ? ('<span class="mv-slit-mask">' + bcharsHtml + '</span>')
              : bcharsHtml;
          } else {
            var kcharsHtml = "";
            for (var kci = 0; kci < bt.chars.length; kci++) {
              var kTxt = bt.chars[kci].text;
              var escK = escapeMvHtml(kTxt);
              kcharsHtml += '<span class="mv-kchar" data-ci="' + kci + '" data-ch="' + escK + '">' + escK + '</span>';
            }
            var auroraCls = bt.isAuroraHero ? " is-aurora-hero" : "";
            var beatTextHtml = '<span class="mv-beat-text has-kchars' + auroraCls + '">' + kcharsHtml + '</span>';
            if (enterKind === "slit-riser") {
              innerHtml = '<span class="mv-slit-mask">' + beatTextHtml + '</span>';
            } else if (enterKind === "shutter-slice") {
              var escFullTxt = escapeMvHtml(bt.text);
              innerHtml =
                beatTextHtml +
                '<span class="mv-shutter-pair" aria-hidden="true">' +
                  '<span class="mv-blade-top" style="font:inherit;letter-spacing:inherit;line-height:inherit;white-space:pre;">' + escFullTxt + '</span>' +
                  '<span class="mv-blade-bot" style="font:inherit;letter-spacing:inherit;line-height:inherit;white-space:pre;">' + escFullTxt + '</span>' +
                '</span>';
            } else {
              innerHtml = beatTextHtml;
            }
          }
          beatsHtml +=
            '<div class="mv-kinetic-beat is-waiting" data-tier="' + bt.tier + '" data-material="' + matVal + '" data-font-mood="' + moodVal + '" data-enter="' + enterKind + '"' + spineAttr + accentAttr + '>' +
              innerHtml +
            '</div>';
        }

        mvShotEl.removeAttribute("data-mv-credits");
        mvShotEl.classList.toggle("is-climax", _mvIsClimaxActive);
        var staleCards = mvShotEl.querySelectorAll(".mv-credits-card");
        for (var sci = 0; sci < staleCards.length; sci++) {
          if (staleCards[sci].parentNode) staleCards[sci].parentNode.removeChild(staleCards[sci]);
        }
        if (!_mvLivePhraseEl || !_mvLivePhraseEl.parentNode || _mvLivePhraseEl.parentNode !== mvShotEl) {
          var oldLive = mvShotEl.querySelectorAll(".mv-live-phrase");
          for (var oli = 0; oli < oldLive.length; oli++) {
            if (oldLive[oli].parentNode) oldLive[oli].parentNode.removeChild(oldLive[oli]);
          }
          _mvLivePhraseEl = document.createElement("div");
          _mvLivePhraseEl.className = "mv-live-phrase";
          mvShotEl.appendChild(_mvLivePhraseEl);
        }
        _mvLivePhraseEl.setAttribute("data-archetype", _mvArchetype);
        _mvLivePhraseEl.innerHTML = ornPrefixHtml + beatsHtml + ornSuffixHtml;
        _mvMeasureRuleEl = null;
        _mvOrnArcEl = _mvLivePhraseEl.querySelector(".mv-orn-arc");
        _mvOrnWaveEl = _mvLivePhraseEl.querySelector(".mv-orn-wave");
        _mvOrnWavePathEl = _mvOrnWaveEl ? _mvOrnWaveEl.querySelector("path") : null;
        _mvOrnCaretEl = _mvLivePhraseEl.querySelector(".mv-orn-caret");
        _mvOrnSparkEl = _mvLivePhraseEl.querySelector(".mv-orn-spark");
        _mvOrnHorizonEl = _mvLivePhraseEl.querySelector(".mv-orn-horizon");
        _mvWaterReflectEl = _mvLivePhraseEl.querySelector(".mv-water-reflect");
        _mvStageWaterMirrorEl = _mvLivePhraseEl.querySelector(".mv-stage-water-mirror");
        _mvOrnMeasureBarEl = _mvLivePhraseEl.querySelector(".mv-orn-measure-bar");
        _mvOrnMeasureTagEl = _mvLivePhraseEl.querySelector(".mv-orn-measure-tag");
        _mvOrnConstellationEl = _mvLivePhraseEl.querySelector(".mv-orn-constellation");
        _mvBgMonolithCvsEl = _mvLivePhraseEl.querySelector(".mv-bg-monolith-cvs");
        if (_mvBgMonolithCvsEl) {
          renderMonolithHollowCanvas(_mvBgMonolithCvsEl, extractMonolithCoreKeyword(beats, mainStr));
        }

        if (mvEchoEl) mvEchoEl.textContent = "";
        if (mvNextEl) {
          mvNextEl.textContent = "";
          mvNextEl.style.display = "none";
        }

        var beatEls = _mvLivePhraseEl.querySelectorAll(".mv-kinetic-beat");
        var nowPerfInit = performance.now();
        for (var k = 0; k < beats.length; k++) {
          var bNode = beatEls[k];
          beats[k].el = bNode || null;
          beats[k].beatTextEl = bNode ? bNode.querySelector(".mv-beat-text") : null;
          beats[k].slitMaskEl = bNode ? bNode.querySelector(".mv-slit-mask") : null;
          beats[k].shutterPairEl = bNode ? bNode.querySelector(".mv-shutter-pair") : null;
          beats[k].bladeTopEl = bNode ? bNode.querySelector(".mv-blade-top") : null;
          beats[k].bladeBotEl = bNode ? bNode.querySelector(".mv-blade-bot") : null;
          beats[k].shutterLocked = false;
          beats[k].slitLanded = false;
          if (bNode) {
            var chSelector = beats[k].material === "hollow" ? ".mv-bchar" : ".mv-kchar";
            var chNodes = bNode.querySelectorAll(chSelector);
            for (var cj = 0; cj < beats[k].chars.length; cj++) {
              beats[k].chars[cj].el = chNodes[cj] || null;
              beats[k].chars[cj].singState = 0;
            }
          }
          if ((seamlessYrcUpgrade && curPlaySec >= beats[k].startSec - 0.080) || (!seamlessYrcUpgrade && curPlaySec > beats[k].startSec + 0.22)) {
            beats[k].converged = true;
            beats[k].landed = true;
            beats[k].landPerfMs = nowPerfInit - 860;
            beats[k].spPos = 1.0;
            beats[k].spVel = 0;
            _mvFocusedBeatIdx = k;
            if (bNode) {
              bNode.classList.remove("is-waiting");
              bNode.classList.add("is-landed");
              if (beats[k].enterStyle === "shutter-slice") {
                bNode.classList.add("shutter-locked");
                beats[k].shutterLocked = true;
                if (beats[k].beatTextEl) beats[k].beatTextEl.style.opacity = "";
              }
              if (beats[k].slitMaskEl) {
                beats[k].slitMaskEl.classList.add("is-landed");
                beats[k].slitLanded = true;
              }
            }
          }
        }
        if (_mvFocusedBeatIdx >= 0 && beats[_mvFocusedBeatIdx] && beats[_mvFocusedBeatIdx].el) {
          beats[_mvFocusedBeatIdx].focused = true;
          beats[_mvFocusedBeatIdx].el.classList.add("is-focus");
        }

        layoutKineticBeatsIn3DSpace();

        if (!didContinuousWorldCut && (trackChanged || force || isUserSeekJump) && beats.length > 0 && _mvFocusedBeatIdx <= 0) {
          rigX = -beats[0].bx * 0.75;
          rigY = -beats[0].by * 0.75;
          rigRz = 0;
          rigVrz = 0;
          _mvRigZoom = beats.length === 1 ? _mvSculptFullZoom : 1.14;
        }

        if (_mvCharCenterTimer) clearTimeout(_mvCharCenterTimer);
        _mvCharCenterTimer = setTimeout(measureMvCharWorldCenters, 180);
      }

      var _mvForcedInterludeRemSec = null;

      function triggerMvSparkBloom(targetBeat, nowMs) {
        if (!_mvOrnSparkEl || !targetBeat) return;
        if (nowMs - _mvSparkLastTriggerMs < 680) return;
        _mvSparkLastTriggerMs = nowMs;
        positionSparkOnBeat(_mvOrnSparkEl, targetBeat);
        _mvOrnSparkEl.style.opacity = "";
        _mvOrnSparkEl.classList.remove("is-blooming");
        void _mvOrnSparkEl.offsetWidth;
        _mvOrnSparkEl.classList.add("is-blooming");
      }

      function updateMvChoreographyFrame(dt, nowMs, snap, cHi, reducedMotion, optExactSec) {
        var curSec = (typeof optExactSec === "number" && isFinite(optExactSec)) ? optExactSec : getLivePlaybackSec();
        // Automatically transition out of pre-vocal intro / opening title card right before Beat 0 sings!
        if (_mvShowingCredits) {
          var introReady = (_mvActiveRowIdx === 0 && isFinite(_mvLineStartSec) && _mvLineStartSec > 1.2 && curSec >= _mvLineStartSec - 0.30);
          var holdSecReady = (isFinite(_mvCreditsHoldExitSec) && curSec >= _mvCreditsHoldExitSec);
          var splashPerfReady = (_mvCreditsHoldExitPerfMs > 0 && nowMs >= _mvCreditsHoldExitPerfMs);
          if (introReady || holdSecReady || splashPerfReady) {
            _mvCreditsHoldExitSec = NaN;
            _mvCreditsHoldExitPerfMs = 0;
            syncMvDirectorLine(true);
          }
        }
        var playingLive = Boolean(snap && snap.isPlaying);
        var K = _mvBeats.length;
        var heldWordEnv = 0;
        var isSingingNow = false;
        var activeUvBeat = null;
        var activeUvChar = null;
        var activeUvCp = 0.5;

        // Live In-Stroke Flowing Aurora Shift (--mv-aurora-shift on #lgmp-mv-shot) + 3-Plane 3D Z-Corridor Update
        if (mvShotEl) {
          var rawAuroraCycle = ((phase * 42.0) % 200.0 + 200.0) % 200.0;
          var auroraShiftPct = rawAuroraCycle <= 100.0 ? rawAuroraCycle : (200.0 - rawAuroraCycle);
          var auroraShiftStr = auroraShiftPct.toFixed(1) + "%";
          if (auroraShiftStr !== _mvLastCssAuroraShift) {
            _mvLastCssAuroraShift = auroraShiftStr;
            mvShotEl.style.setProperty("--mv-aurora-shift", auroraShiftStr);
          }
        }
        updateMv3DCorridorFrame(nowMs, reducedMotion);

        // Stage Persistent Dual-Ribbon Live Acoustic Silk (#lgmp-imm-acoustic-silk)
        if (_immSilkMainPathEl && _immSilkSubPathEl) {
          var wantSilkAmp = (!reducedMotion && playingLive && !_immPureVisual)
            ? Math.min(1.0, 0.24 + _mvVocalEnergySmooth * 0.56 + bassE * 0.34 + kickSmooth * 0.22)
            : 0.0;
          _immSilkAmpSmooth += (wantSilkAmp - _immSilkAmpSmooth) * (1.0 - Math.exp(-dt * (wantSilkAmp > _immSilkAmpSmooth ? 9.5 : 4.2)));
          if (_immSilkAmpSmooth < 0.006) {
            if (_immAcousticSilkEl && _immAcousticSilkEl.dataset.flat !== "1") {
              _immAcousticSilkEl.dataset.flat = "1";
              _immSilkMainPathEl.setAttribute("d", "M 0 20 L 600 20");
              _immSilkSubPathEl.setAttribute("d", "M 0 20 L 600 20");
            }
          } else {
            if (_immAcousticSilkEl) _immAcousticSilkEl.dataset.flat = "0";
            var skSegs = 26;
            var skMainY = new Array(skSegs + 1);
            var skSubY = new Array(skSegs + 1);
            for (var ski = 0; ski <= skSegs; ski++) {
              if (ski === 0 || ski === skSegs) {
                skMainY[ski] = 20.0;
                skSubY[ski] = 20.0;
              } else {
                var su = ski / skSegs;
                var shann = Math.sin(su * Math.PI);
                var swin = shann * shann;
                var tIdx = Math.min(255, Math.round(su * 238) + 8);
                var fIdxSilk = Math.min(200, Math.round(su * 136) + 10);
                var pcmV = (timeSmooth256[tIdx] - 128.0) / 128.0;
                var fftV = (fftSmooth256[fIdxSilk] || 0) / 255.0;
                var mWave = Math.sin(phase * 2.4 + su * 9.2) * (3.2 + fftV * 5.8) + pcmV * 13.5;
                var sWave = Math.sin(phase * 1.85 - su * 7.4 + 1.3) * (2.6 + bassE * 5.2) - pcmV * 8.4;
                skMainY[ski] = 20.0 + Math.max(-15.5, Math.min(15.5, mWave * swin * _immSilkAmpSmooth));
                skSubY[ski] = 20.0 + Math.max(-13.0, Math.min(13.0, sWave * swin * _immSilkAmpSmooth));
              }
            }
            var dSkMain = "M 0.0 20.0";
            var dSkSub = "M 0.0 20.0";
            for (var skp = 1; skp < skSegs; skp++) {
              var sx0 = (skp / skSegs) * 600.0;
              var sx1 = ((skp + 1) / skSegs) * 600.0;
              var smx = (sx0 + sx1) * 0.5;
              dSkMain += " Q " + sx0.toFixed(1) + " " + skMainY[skp].toFixed(2) + " " + smx.toFixed(1) + " " + ((skMainY[skp] + skMainY[skp + 1]) * 0.5).toFixed(2);
              dSkSub += " Q " + sx0.toFixed(1) + " " + skSubY[skp].toFixed(2) + " " + smx.toFixed(1) + " " + ((skSubY[skp] + skSubY[skp + 1]) * 0.5).toFixed(2);
            }
            dSkMain += " L 600.0 20.0";
            dSkSub += " L 600.0 20.0";
            _immSilkMainPathEl.setAttribute("d", dSkMain);
            _immSilkSubPathEl.setAttribute("d", dSkSub);
          }
        }

        // Anamorphic 2.39:1 Cinemascope Letterbox Frame Live Timecode & Climax Breath
        if (_immLetterboxEl) {
          var wantScope = Boolean(!_immPureVisual && !_mvShowingCredits && _mvArchetype === "cinemascope-239");
          if (_immLetterboxEl.classList.contains("is-active") !== wantScope) {
            _immLetterboxEl.classList.toggle("is-active", wantScope);
          }
          if (wantScope) {
            if (_immScopeTcEl) {
              var tcStr = fmtScopeTimecode24(curSec);
              if (_immScopeTcEl.textContent !== tcStr) _immScopeTcEl.textContent = tcStr;
            }
            _immLetterboxEl.classList.toggle("is-climax", climaxEnv >= 0.40);
            var scopeBreathPx = reducedMotion ? 0 : (climaxEnv * 12.0 + kickSmooth * 4.5);
            _immLetterboxEl.style.setProperty("--scope-breath", scopeBreathPx.toFixed(1) + "px");
          } else {
            _immLetterboxEl.classList.remove("is-climax");
          }
        }

        // Apple Music Style 3-Beat Interlude Breathing & 1.8s -> 1.2s -> 0.6s Countdown Cue Dots (#lgmp-mv-interlude-dots)
        var showInterludeDots = false;
        var interludeRemSec = 99.0;
        if (typeof _mvForcedInterludeRemSec === "number" && isFinite(_mvForcedInterludeRemSec) && _mvForcedInterludeRemSec > 0) {
          showInterludeDots = true;
          interludeRemSec = _mvForcedInterludeRemSec;
        } else if (!_immPureVisual) {
          if (!_mvShowingCredits && K > 0 && isFinite(_mvNextRowStartSec)) {
            var phraseEndSingSec = Math.max(_mvBeats[0].startSec + 0.35, _mvBeats[K - 1].endSec);
            var interludeGapSec = _mvNextRowStartSec - phraseEndSingSec;
            var remNext = _mvNextRowStartSec - curSec;
            if (interludeGapSec >= 2.6 && curSec >= phraseEndSingSec + 0.14 && remNext > 0.06) {
              showInterludeDots = true;
              interludeRemSec = remNext;
            }
          }
          if (!showInterludeDots && _mvShowingCredits && _mvActiveRowIdx === 0 && isFinite(_mvLineStartSec) && _mvLineStartSec >= 2.6) {
            var remIntro = _mvLineStartSec - curSec;
            if (curSec >= 0.35 && remIntro > 0.08 && remIntro <= Math.min(8.5, _mvLineStartSec - 0.25)) {
              showInterludeDots = true;
              interludeRemSec = remIntro;
            }
          }
          if (!showInterludeDots && !_mvShowingCredits && _mvVocalSceneNum === 1 && K > 0 && _mvBeats[0].startSec >= 2.6) {
            var remPreBeat0 = _mvBeats[0].startSec - curSec;
            if (remPreBeat0 > 0.06 && remPreBeat0 <= 0.45) {
              showInterludeDots = true;
              interludeRemSec = remPreBeat0;
            }
          }
        }
        var interludeMask = 0;
        if (showInterludeDots) {
          if (interludeRemSec <= 1.80) interludeMask |= 1;
          if (interludeRemSec <= 1.20) interludeMask |= 2;
          if (interludeRemSec <= 0.60) interludeMask |= 4;
        }
        var interludeBreath = reducedMotion ? 0 : (kickSmooth * 0.75 + 0.25 * (0.5 + 0.5 * Math.sin(nowMs * 0.0038)));
        syncInterludeDotsUi(showInterludeDots, interludeMask, interludeBreath);

        var sr = npSheet.getBoundingClientRect();
        var sw = Math.max(640, sr.width || window.innerWidth || 1440);
        var sh = Math.max(420, sr.height || window.innerHeight || 900);

        // Smoothly advance Four-Act Scene Weights, Roaming Spotlight UV, Shutter Pose & Portal Fly-Through Zoom
        var activeTargetMode = (_mvShowingCredits || _immPureVisual) ? 0 : _mvSceneMode;
        var tw0 = activeTargetMode === 0 ? 1.0 : 0.0;
        var tw1 = activeTargetMode === 1 ? 1.0 : 0.0;
        var tw2 = activeTargetMode === 2 ? 1.0 : 0.0;
        var tw3 = activeTargetMode === 3 ? 1.0 : 0.0;
        var involvesPortal = (activeTargetMode === 1 || _mvSceneW1 > 0.02);
        var wStep = 1.0 - Math.exp(-dt * (involvesPortal ? 18.0 : 7.0));
        _mvSceneW0 += (tw0 - _mvSceneW0) * wStep;
        _mvSceneW1 += (tw1 - _mvSceneW1) * wStep;
        _mvSceneW2 += (tw2 - _mvSceneW2) * wStep;
        _mvSceneW3 += (tw3 - _mvSceneW3) * wStep;
        var wSum = _mvSceneW0 + _mvSceneW1 + _mvSceneW2 + _mvSceneW3;
        if (wSum > 0.0001) {
          _mvSceneW0 /= wSum; _mvSceneW1 /= wSum; _mvSceneW2 /= wSum; _mvSceneW3 /= wSum;
        } else {
          _mvSceneW0 = 1.0; _mvSceneW1 = 0.0; _mvSceneW2 = 0.0; _mvSceneW3 = 0.0;
        }

        // Portal Knockout final 160ms camera-through-glyph zoom sprint (1.0 -> 3.2)!
        if (!reducedMotion && activeTargetMode === 1) {
          var nextBoundary = isFinite(_mvNextCutSec) ? _mvNextCutSec : NaN;
          if (isFinite(nextBoundary)) {
            var remToNext = nextBoundary - curSec;
            if (remToNext <= 0.165 && remToNext >= -0.06) {
              var zp = Math.max(0, Math.min(1, (0.165 - remToNext) / 0.165));
              var zoomBurst = 1.0 + 2.2 * Math.pow(zp, 2.05);
              if (zoomBurst > _mvPortalZoom) _mvPortalZoom = zoomBurst;
            } else if (remToNext > 0.25) {
              _mvPortalZoom += (1.0 - _mvPortalZoom) * (1.0 - Math.exp(-dt * 10.0));
            }
          }
        } else if (!reducedMotion && _mvSceneW1 > 0.015 && _mvPortalZoom > 1.02) {
          _mvPortalZoom = Math.min(3.4, _mvPortalZoom + dt * 9.0);
        } else {
          _mvPortalZoom = 1.0;
        }

        // Roaming Backstage Eclipse Spotlight (pivots 28-step volumetric shadow corridors behind strokes!)
        var spotAngle = phase * 0.36 + _mvVocalSceneNum * 0.92;
        var targetLightX = reducedMotion ? 0.50 : (0.50 + Math.sin(spotAngle) * 0.24 + mouseX * 0.08);
        var targetLightY = reducedMotion ? 0.60 : (0.61 + Math.cos(spotAngle * 0.72) * 0.09 - mouseY * 0.05 + kickSmooth * 0.024);
        var lStep = 1.0 - Math.exp(-dt * 5.2);
        _mvLightUvX += (Math.max(0.16, Math.min(0.84, targetLightX)) - _mvLightUvX) * lStep;
        _mvLightUvY += (Math.max(0.42, Math.min(0.82, targetLightY)) - _mvLightUvY) * lStep;

        _mvShutterDir += (_mvShutterDirTarget - _mvShutterDir) * (1.0 - Math.exp(-dt * 7.5));
        var targetShutterOpen = Math.max(0.18, Math.min(0.95, _mvShutterBaseOpen + kickSmooth * 0.24 + snareSmooth * 0.14));
        _mvShutterOpenSmooth += (targetShutterOpen - _mvShutterOpenSmooth) * (1.0 - Math.exp(-dt * 11.0));

        if (K > 0 && !_mvShowingCredits && !_immPureVisual) {
          var spDt = Math.min(0.030, Math.max(0.001, dt));
          var beatLive = kickEnv * 0.85 + snareEnv * 0.52;
          var ruleStartS = isFinite(_mvBeats[0].startSec) ? _mvBeats[0].startSec : _mvLineStartSec;
          var ruleEndS = Math.max(ruleStartS + 0.45, isFinite(_mvBeats[K - 1].endSec) ? _mvBeats[K - 1].endSec : _mvLineEndSec);
          var liveRuleProg = Math.max(0.0, Math.min(1.0, (curSec - ruleStartS) / (ruleEndS - ruleStartS)));
          syncMvMeasureRuleProg(liveRuleProg, false);

          for (var i = 0; i < K; i++) {
            var b = _mvBeats[i];

            // Cleanly re-arm beat if user seeks backward within the current line
            if (b.landed && curSec < b.startSec - 0.42) {
              b.landed = false;
              b.converged = false;
              b.focused = false;
              b.shutterLocked = false;
              b.slitLanded = false;
              b.spPos = 0;
              b.spVel = 0;
              b.pulsePos = 0;
              b.pulseVel = 0;
              b.holdEnv = 0;
              b.revealProg = 0;
              b.liveDx = 0;
              b.liveDy = 0;
              b.liveScale = b.baseScale || 1.0;
              if (b.el) {
                b.el.classList.remove("is-landed", "is-focus", "is-receding-hollow", "shutter-locked");
                b.el.classList.add("is-waiting");
                b.el.style.opacity = "0";
                b.el.style.clipPath = "";
                b.hasClipPath = false;
                b.el.style.transform = computeBeatWaitingTransform(b);
              }
              if (b.beatTextEl) b.beatTextEl.style.opacity = "";
              if (b.slitMaskEl) b.slitMaskEl.classList.remove("is-landed");
              for (var rci = 0; rci < b.chars.length; rci++) {
                var rch = b.chars[rci];
                rch.lit = false;
                rch.singState = 0;
                rch.cp = 0;
                rch.lastFillPct = 100.0;
                rch.liftPos = 0;
                rch.liftVel = 0;
                if (rch.el) {
                  if (b.material === "hollow") {
                    var rSpCls = /\s$/.test(rch.text) ? " has-space" : "";
                    rch.el.className = "mv-bchar is-dim" + rSpCls;
                    rch.el.style.setProperty("--bchar-fill", "100.0%");
                  } else {
                    rch.el.classList.remove("is-singing", "is-sung");
                    rch.el.style.opacity = b.isAuroraHero ? "" : "0.34";
                    rch.el.style.filter = "";
                    rch.el.style.textShadow = "";
                  }
                  if (b.isArcBeat) {
                    rch.el.style.transform =
                      "translate3d(" + (rch.arcDx || 0).toFixed(1) + "px," + (rch.arcDy || 0).toFixed(1) + "px,0px) " +
                      "rotateZ(" + (rch.arcDeg || 0).toFixed(2) + "deg)";
                    rch.hasTransform = true;
                  } else if (rch.hasTransform) {
                    rch.el.style.transform = "";
                    rch.hasTransform = false;
                  }
                }
              }
            }

            if (!b.converged && curSec >= b.startSec - 0.30) {
              b.converged = true;
            }

            // PV Signature Pre-Trigger: shutter-slice pre-arms 230ms ahead to snap shut right on the vocal downbeat; slit-riser & prism-unfold pre-arm 175ms ahead!
            var beatPreTriggerSec = b.enterStyle === "shutter-slice" ? 0.23 : 0.175;
            if (!b.landed && curSec >= b.startSec - beatPreTriggerSec) {
              b.landed = true;
              b.converged = true;
              b.landPerfMs = nowMs;
              b.spPos = reducedMotion ? 1.0 : 0.0;
              b.spVel = 0.0;

              if (_mvFocusedBeatIdx >= 0 && _mvBeats[_mvFocusedBeatIdx] && _mvBeats[_mvFocusedBeatIdx].el) {
                _mvBeats[_mvFocusedBeatIdx].focused = false;
                _mvBeats[_mvFocusedBeatIdx].el.classList.remove("is-focus");
              }
              _mvFocusedBeatIdx = i;
              b.focused = true;
              if (i === K - 1) {
                if (climaxEnv >= 0.38 || _mvArchetype === "chorus-symphony") {
                  _mvHeroPullbackPerfMs = nowMs;
                }
                if (!_mvSparkHeroTriggered && !reducedMotion && (_mvArchetype === "chorus-symphony" || _mvArchetype === "diagonal-dialogue" || climaxEnv >= 0.36 || b.isAuroraHero)) {
                  _mvSparkHeroTriggered = true;
                  triggerMvSparkBloom(b, nowMs);
                }
              }

              if (b.el) {
                b.el.classList.remove("is-waiting", "is-receding-hollow");
                b.el.classList.add("is-landed");
                b.el.classList.add("is-focus");
              }
            }

            // Drive PV Twin-Blade Shutter Slice (.mv-shutter-pair: .mv-blade-top & .mv-blade-bot) -> sub-pixel lock at eProg >= 0.97!
            var bHeld = 0;
            var charCount = b.chars.length;
            var beatElapsedMs = b.landed ? Math.max(0, nowMs - b.landPerfMs) : 0;
            var isHollowBeat = (b.material === "hollow");
            var minCharEnterProg = 1.0;

            if (b.landed && b.enterStyle === "shutter-slice" && !isHollowBeat) {
              var shutterRawT = reducedMotion ? 1.0 : Math.min(1.0, beatElapsedMs / 320.0);
              var shutterEProg = reducedMotion ? 1.0 : evalSilkyDecel(shutterRawT);
              if (shutterEProg < 0.97) {
                if (b.shutterLocked) {
                  b.shutterLocked = false;
                  if (b.el) b.el.classList.remove("shutter-locked");
                }
                if (b.beatTextEl && b.beatTextEl.style.opacity !== "0") {
                  b.beatTextEl.style.opacity = "0";
                }
                var invSh = 1.0 - shutterEProg;
                var bladeOffPx = invSh * 48.0;
                var bladeBlurPx = invSh * 5.0;
                var bladeBlurStr = bladeBlurPx >= 0.15 ? ("blur(" + bladeBlurPx.toFixed(1) + "px)") : "none";
                var bladeFadeOp = Math.min(1.0, beatElapsedMs / 85.0).toFixed(3);
                if (b.bladeTopEl) {
                  b.bladeTopEl.style.opacity = bladeFadeOp;
                  b.bladeTopEl.style.transform = "translate3d(" + (-bladeOffPx).toFixed(2) + "px,0px,0px)";
                  b.bladeTopEl.style.filter = bladeBlurStr;
                }
                if (b.bladeBotEl) {
                  b.bladeBotEl.style.opacity = bladeFadeOp;
                  b.bladeBotEl.style.transform = "translate3d(" + bladeOffPx.toFixed(2) + "px,0px,0px)";
                  b.bladeBotEl.style.filter = bladeBlurStr;
                }
              } else if (!b.shutterLocked) {
                b.shutterLocked = true;
                if (b.el) b.el.classList.add("shutter-locked");
                if (b.beatTextEl) b.beatTextEl.style.opacity = "";
              }
            }

            // Compute Per-Character PV Entrances (slit-riser / prism-unfold) + 3D Z-Pop Vocal Wavefront + Aurora Hero States!
            for (var ci = 0; ci < charCount; ci++) {
              var ch = b.chars[ci];
              var cDur = Math.max(0.08, ch.durSec);
              var waveDurK = isHollowBeat ? cDur : Math.max(0.24, cDur * 1.18);
              var cp = Math.max(0, Math.min(1, (curSec - ch.startSec) / waveDurK));
              ch.cp = cp;
              if (b.landed) {
                var vocalSpan = Math.max(0.14, ch.durSec);
                if (curSec >= ch.startSec - 0.018 && curSec <= ch.startSec + vocalSpan + 0.048) {
                  if (curSec >= ch.startSec) {
                    isSingingNow = true;
                    activeUvBeat = b;
                    activeUvChar = ch;
                    activeUvCp = cp;
                  }
                  if (ch.durSec >= 0.50 && curSec >= ch.startSec) {
                    var hp = Math.max(0, Math.min(1, (curSec - ch.startSec) / ch.durSec));
                    var he = Math.sin(hp * Math.PI);
                    if (he > bHeld) bHeld = he;
                    if (he > heldWordEnv) heldWordEnv = he;
                    var spkKey = i + ":" + ci;
                    if (!reducedMotion && hp >= 0.08 && hp <= 0.65 && _mvSparkActiveCharKey !== spkKey) {
                      _mvSparkActiveCharKey = spkKey;
                      triggerMvSparkBloom(b, nowMs);
                    }
                  }
                } else if (!activeUvChar && cp > 0.001 && cp < 0.999) {
                  activeUvBeat = b;
                  activeUvChar = ch;
                  activeUvCp = cp;
                }

                if (!isHollowBeat) {
                  if (ch.el) {
                    var wantSingState = cp <= 0.001 ? 0 : (cp < 0.999 ? 1 : 2);
                    if (wantSingState !== ch.singState) {
                      ch.singState = wantSingState;
                      ch.el.classList.toggle("is-singing", wantSingState === 1);
                      ch.el.classList.toggle("is-sung", wantSingState === 2);
                    }

                    var baseKx = b.isArcBeat ? (ch.arcDx || 0.0) : 0.0;
                    var baseKy = b.isArcBeat ? (ch.arcDy || 0.0) : 0.0;
                    var baseKrz = b.isArcBeat ? (ch.arcDeg || 0.0) : 0.0;

                    var charEnterEased = 1.0;
                    var charAppearOp = 1.0;
                    var riserPctY = 0.0;
                    var riserTiltDeg = 0.0;
                    var unfoldDy = 0.0;
                    var unfoldDz = 0.0;
                    var unfoldRy = 0.0;
                    var unfoldRx = 0.0;
                    var enterBlurPx = 0.0;
                    var needPersp = false;

                    if (!reducedMotion) {
                      if (b.enterStyle === "slit-riser") {
                        var slitStag = beatElapsedMs - ci * 42.0;
                        if (slitStag <= 0.0) {
                          charEnterEased = 0.0;
                          charAppearOp = 0.0;
                        } else {
                          charEnterEased = evalSilkyDecel(Math.min(1.0, slitStag / 520.0));
                          charAppearOp = evalSmoothStep(Math.min(1.0, slitStag / 125.0));
                        }
                        if (charEnterEased < minCharEnterProg) minCharEnterProg = charEnterEased;
                        var invSlit = 1.0 - charEnterEased;
                        riserPctY = invSlit * 105.0;
                        riserTiltDeg = invSlit * 5.0;
                      } else if (b.enterStyle === "prism-unfold") {
                        var prStag = beatElapsedMs - ci * 48.0;
                        if (prStag <= 0.0) {
                          charEnterEased = 0.0;
                          charAppearOp = 0.0;
                        } else {
                          charEnterEased = evalSilkyDecel(Math.min(1.0, prStag / 560.0));
                          charAppearOp = evalSmoothStep(Math.min(1.0, prStag / 170.0));
                        }
                        if (charEnterEased < minCharEnterProg) minCharEnterProg = charEnterEased;
                        var invPr = 1.0 - charEnterEased;
                        if (invPr > 0.002) {
                          unfoldDy = invPr * 14.0;
                          unfoldDz = -invPr * 85.0;
                          unfoldRy = -invPr * 56.0;
                          unfoldRx = invPr * 14.0;
                          enterBlurPx = invPr * 8.0;
                          needPersp = true;
                        }
                      }
                    }

                    // Combine Entrance with 3D Z-Pop Vocal Wavefront!
                    var vocalDx = 0.0;
                    var vocalDy = 0.0;
                    var vocalDz = 0.0;
                    var vocalRx = 0.0;
                    var vocalSc = 1.0;
                    var targetCharOp = 1.0;
                    var targetGlowShadow = "";

                    if (cp <= 0.001) {
                      // Unsung state: for .is-aurora-hero CSS already dims via rgba(248,250,252,0.28), avoiding double-dimming!
                      targetCharOp = (b.isAuroraHero ? 1.0 : 0.34) * charAppearOp;
                      vocalDy = reducedMotion ? 0.0 : 2.5;
                      vocalSc = 0.985;
                    } else if (cp < 0.999 && !reducedMotion) {
                      // 3D Z-Pop Vocal Wavefront: leaps toward camera lens on the exact singing syllable!
                      var crest = Math.sin(cp * Math.PI);
                      var popLift = -crest * (10.0 + _mvVocalEnergySmooth * 7.0 + climaxEnv * 5.0);
                      vocalDx = b.spine === "vertical" ? (-popLift * 0.55) : 0.0;
                      vocalDy = b.spine === "vertical" ? (popLift * 0.25) : popLift;
                      vocalDz = crest * (36.0 + climaxEnv * 22.0);
                      vocalRx = crest * 8.0;
                      vocalSc = 1.0 + crest * (0.11 + climaxEnv * 0.05);
                      var singRamp = b.isAuroraHero ? 1.0 : (0.42 + 0.58 * Math.min(1.0, cp * 1.65));
                      targetCharOp = Math.min(1.0, singRamp * Math.max(0.25, charAppearOp));
                      if (!b.isAuroraHero) {
                        targetGlowShadow = "0 0 " + Math.round(18 + crest * 22) + "px var(--imm-lyric-glow)";
                      }
                    } else {
                      var breathVal = reducedMotion ? 0.0 : (Math.sin(phase * 2.1 + ci * 0.75) * 1.2 * _mvVocalEnergySmooth);
                      vocalDx = b.spine === "vertical" ? breathVal : 0.0;
                      vocalDy = b.spine === "vertical" ? 0.0 : breathVal;
                      targetCharOp = charAppearOp;
                    }

                    var sumX = baseKx + vocalDx;
                    var sumY = baseKy + vocalDy + unfoldDy;
                    var sumZ = vocalDz + unfoldDz;
                    var sumRx = vocalRx + unfoldRx;
                    var sumRz = baseKrz + riserTiltDeg;

                    var yCssStr = riserPctY > 0.08
                      ? ("calc(" + riserPctY.toFixed(2) + "% + " + sumY.toFixed(2) + "px)")
                      : (sumY.toFixed(2) + "px");
                    var tfK = (needPersp ? "perspective(900px) " : "") +
                      "translate3d(" + sumX.toFixed(2) + "px," + yCssStr + "," + sumZ.toFixed(1) + "px)";
                    if (Math.abs(unfoldRy) >= 0.06) tfK += " rotateY(" + unfoldRy.toFixed(2) + "deg)";
                    if (Math.abs(sumRx) >= 0.06) tfK += " rotateX(" + sumRx.toFixed(2) + "deg)";
                    if (Math.abs(sumRz) >= 0.06) tfK += " rotateZ(" + sumRz.toFixed(2) + "deg)";
                    if (Math.abs(vocalSc - 1.0) >= 0.001) tfK += " scale(" + vocalSc.toFixed(3) + ")";

                    ch.el.style.transform = tfK;
                    if (targetCharOp >= 0.998) {
                      if (ch.el.style.opacity !== "") ch.el.style.opacity = "";
                    } else {
                      ch.el.style.opacity = targetCharOp.toFixed(3);
                    }
                    var nextFilterStr = enterBlurPx >= 0.14 ? ("blur(" + enterBlurPx.toFixed(1) + "px)") : "";
                    if (ch.el.style.filter !== nextFilterStr) {
                      ch.el.style.filter = nextFilterStr;
                    }
                    if (ch.el.style.textShadow !== targetGlowShadow) {
                      ch.el.style.textShadow = targetGlowShadow;
                    }
                    ch.hasTransform = true;
                  }
                  continue;
                }

                // 4x Supersampled Hollow Lead Beat (.mv-bchar) with slit-riser / prism-unfold + 3D Z-Pop
                var shouldLit = cp > 0.012;
                if (shouldLit !== ch.lit) {
                  ch.lit = shouldLit;
                  if (ch.el) {
                    var spSuffix = /\s$/.test(ch.text) ? " has-space" : "";
                    ch.el.className = (shouldLit ? "mv-bchar is-lit" : "mv-bchar is-dim") + spSuffix;
                  }
                }

                var liftTarget = 0.0;
                if (curSec >= ch.startSec - 0.018 && curSec <= ch.startSec + vocalSpan + 0.048) {
                  var waveWin = vocalSpan + 0.066;
                  var waveP = Math.max(0.0, Math.min(1.0, (curSec - (ch.startSec - 0.018)) / waveWin));
                  liftTarget = Math.sin(waveP * Math.PI);
                }

                if (!reducedMotion) {
                  ch.liftVel += ((liftTarget - ch.liftPos) * 135.0 - ch.liftVel * 17.0) * spDt;
                  ch.liftPos += ch.liftVel * spDt;
                  if (ch.liftPos < -0.06) ch.liftPos = -0.06;
                  else if (ch.liftPos > 1.12) ch.liftPos = 1.12;
                  if (liftTarget === 0.0 && Math.abs(ch.liftPos) < 0.003 && Math.abs(ch.liftVel) < 0.015) {
                    ch.liftPos = 0.0;
                    ch.liftVel = 0.0;
                  }
                } else {
                  ch.liftPos = 0.0;
                  ch.liftVel = 0.0;
                }

                if (ch.el) {
                  var fillPct = (1.0 - cp) * 100.0;
                  if (
                    Math.abs(fillPct - ch.lastFillPct) >= 0.2 ||
                    (cp >= 1.0 && ch.lastFillPct !== 0.0) ||
                    (cp <= 0.0 && ch.lastFillPct !== 100.0)
                  ) {
                    ch.lastFillPct = cp >= 1.0 ? 0.0 : (cp <= 0.0 ? 100.0 : fillPct);
                    ch.el.style.setProperty("--bchar-fill", ch.lastFillPct.toFixed(1) + "%");
                  }

                  if (!reducedMotion) {
                    var hEntDy = 0.0, hEntDz = 0.0, hEntRx = 0.0, hEntRy = 0.0, hEntRz = 0.0, hRiserPct = 0.0;
                    var charOp = 1.0;
                    var hasCharEnt = false;
                    if (b.enterStyle === "slit-riser") {
                      var hSlitStag = beatElapsedMs - ci * 42.0;
                      var hSlitE = hSlitStag <= 0.0 ? 0.0 : evalSilkyDecel(Math.min(1.0, hSlitStag / 520.0));
                      if (hSlitE < minCharEnterProg) minCharEnterProg = hSlitE;
                      if (hSlitE < 0.999) {
                        charOp = hSlitStag <= 0.0 ? 0.0 : evalSmoothStep(Math.min(1.0, hSlitStag / 125.0));
                        hRiserPct = (1.0 - hSlitE) * 105.0;
                        hEntRz = (1.0 - hSlitE) * 5.0;
                        hasCharEnt = true;
                      }
                    } else {
                      var hPrStag = beatElapsedMs - ci * 48.0;
                      var hPrE = hPrStag <= 0.0 ? 0.0 : evalSilkyDecel(Math.min(1.0, hPrStag / 560.0));
                      if (hPrE < minCharEnterProg) minCharEnterProg = hPrE;
                      if (hPrE < 0.999) {
                        var invHp = 1.0 - hPrE;
                        charOp = hPrStag <= 0.0 ? 0.0 : evalSmoothStep(Math.min(1.0, hPrStag / 170.0));
                        hEntDy = invHp * 14.0;
                        hEntDz = -invHp * 85.0;
                        hEntRy = -invHp * 56.0;
                        hEntRx = invHp * 14.0;
                        hasCharEnt = true;
                      }
                    }

                    var hasLift = Math.abs(ch.liftPos) >= 0.003;
                    if (hasCharEnt || hasLift) {
                      var vDy = -8.5 * ch.liftPos;
                      var vDz = 26.0 * ch.liftPos;
                      var vRx = 6.0 * ch.liftPos;
                      var vSc = 1.0 + 0.075 * ch.liftPos;
                      var totDy = hEntDy + vDy;
                      var totDz = hEntDz + vDz;
                      var totRx = hEntRx + vRx;
                      var hYStr = hRiserPct > 0.08
                        ? ("calc(" + hRiserPct.toFixed(2) + "% + " + totDy.toFixed(1) + "px)")
                        : (totDy.toFixed(1) + "px");
                      var tfStr = (Math.abs(hEntRy) >= 0.08 ? "perspective(900px) " : "") +
                        "translate3d(0.0px," + hYStr + "," + totDz.toFixed(1) + "px)";
                      if (Math.abs(hEntRy) >= 0.08) tfStr += " rotateY(" + hEntRy.toFixed(1) + "deg)";
                      if (Math.abs(totRx) >= 0.08) tfStr += " rotateX(" + totRx.toFixed(1) + "deg)";
                      if (Math.abs(hEntRz) >= 0.06) tfStr += " rotateZ(" + hEntRz.toFixed(2) + "deg)";
                      if (Math.abs(vSc - 1.0) >= 0.001) tfStr += " scale(" + vSc.toFixed(3) + ")";
                      ch.el.style.transform = tfStr;
                      if (hasCharEnt && charOp < 0.998) {
                        ch.el.style.opacity = charOp.toFixed(3);
                      } else if (ch.el.style.opacity !== "") {
                        ch.el.style.opacity = "";
                      }
                      ch.hasTransform = true;
                    } else if (ch.hasTransform) {
                      ch.el.style.transform = "";
                      if (ch.el.style.opacity !== "") ch.el.style.opacity = "";
                      ch.hasTransform = false;
                    }
                  } else if (ch.hasTransform) {
                    ch.el.style.transform = "";
                    if (ch.el.style.opacity !== "") ch.el.style.opacity = "";
                    ch.hasTransform = false;
                  }
                }
              }
            }

            // Unlock .mv-slit-mask overflow: visible once all characters reach eProg >= 0.98 so 3D Z-Pop & aurora drop-shadow never clip!
            if (b.landed && b.slitMaskEl) {
              var wantSlitLanded = Boolean(reducedMotion || minCharEnterProg >= 0.98);
              if (wantSlitLanded !== b.slitLanded) {
                b.slitLanded = wantSlitLanded;
                b.slitMaskEl.classList.toggle("is-landed", wantSlitLanded);
              }
            }

            if (b.landed) {
              var bHoldRate = bHeld > b.holdEnv ? 13.0 : 5.2;
              b.holdEnv += (bHeld - b.holdEnv) * (1.0 - Math.exp(-spDt * bHoldRate));
              if (b.holdEnv < 0.002) b.holdEnv = 0;

              var revSpanMs = 520.0;
              if (b.enterStyle === "shutter-slice") revSpanMs = 340.0;
              else if (b.enterStyle === "slit-riser") revSpanMs = 520.0 + Math.max(0, charCount - 1) * 42.0;
              else revSpanMs = 560.0 + Math.max(0, charCount - 1) * 48.0;

              var rawRevT = reducedMotion ? 1.0 : Math.min(1.0, Math.max(0.0, beatElapsedMs / revSpanMs));
              var easedRev = reducedMotion ? 1.0 : evalSilkyDecel(rawRevT);
              b.spPos = easedRev;
              b.revealProg = easedRev;

              if (!reducedMotion && b.el) {
                if (b.el.classList.contains("is-receding-hollow")) {
                  b.el.classList.remove("is-receding-hollow");
                }
                if (b.hasClipPath) {
                  b.el.style.clipPath = "";
                  b.hasClipPath = false;
                }

                var pulseTarget = b.focused ? (b.holdEnv * 0.22 * (0.75 + climaxEnv * 0.42)) : 0;
                if (b.focused && beatLive > 0.02) {
                  b.pulseVel += beatLive * (5.2 + climaxEnv * 4.2) * spDt;
                }
                var pAcc = (pulseTarget - b.pulsePos) * 105.0 - b.pulseVel * 14.5;
                b.pulseVel += pAcc * spDt;
                b.pulsePos += b.pulseVel * spDt;
                b.pulsePos = Math.max(-0.06, Math.min(1.0, b.pulsePos));

                // Gentle zero-gravity 3D floating breath in Foreground Plane (Z = 0..+40px)
                var hoverPh = phase * 0.68 + i * 1.43 + _mvVocalSceneNum * 0.67;
                var hoverEnv = playingLive ? (0.35 + 0.65 * easedRev) : (0.18 * easedRev);
                var floatDx = Math.sin(hoverPh) * 1.6 * hoverEnv;
                var floatDy = Math.cos(hoverPh * 0.86 + 0.6) * 2.0 * hoverEnv;
                var floatDz = Math.sin(hoverPh * 0.70 + 1.1) * 5.2 * hoverEnv;
                var floatRotY = Math.sin(hoverPh * 0.74) * 1.4 * hoverEnv;
                var arcOrbitRz = b.isArcBeat
                  ? (((liveRuleProg - 0.5) * -5.2 * (b.arcSign || 1)) + Math.sin(phase * 0.42) * 1.2)
                  : 0.0;

                var isHeroOrCol = (b.tier === "hero" || b.tier === "colossal");
                var resSc = isHeroOrCol
                  ? ((kickSmooth * 0.036 + climaxEnv * 0.042) * easedRev)
                  : ((kickSmooth * 0.020 + climaxEnv * 0.022) * easedRev);
                var holdMul = 1.0 + b.holdEnv * 0.036;
                var baseSc = b.baseScale || 1.0;
                var sc = Math.max(0.70, baseSc * (1.0 + resSc + b.pulsePos * 0.018) * holdMul);

                var focusResW = (b.focused ? 1.0 : 0.48) * easedRev;
                var kickBz = playingLive
                  ? ((isHeroOrCol)
                      ? ((14.0 * Math.min(1.0, climaxEnv) + kickSmooth * 18.0 + b.holdEnv * 8.0) * focusResW)
                      : ((kickSmooth * 10.5 + b.holdEnv * 5.5) * focusResW))
                  : 0.0;

                var horizonSlideDx = (_mvArchetype === "split-horizon")
                  ? (((i % 2 === 0) ? 1.0 : -1.0) * (liveRuleProg - 0.4) * 10.0)
                  : 0.0;
                var totalDx = floatDx + horizonSlideDx;
                var totalDy = floatDy;
                var totalDz = (b.bz || 0.0) + floatDz + kickBz;
                var totalRotY = floatRotY;

                b.liveDx = totalDx;
                b.liveDy = totalDy;
                b.liveScale = sc;

                var tx = b.bx - b.w * 0.5 + totalDx;
                var ty = b.by - b.h * 0.5 + totalDy;
                if (b.el.style.opacity !== "") b.el.style.opacity = "";
                b.el.style.transform =
                  "translate3d(" + tx.toFixed(1) + "px," + ty.toFixed(1) + "px," + totalDz.toFixed(1) + "px) " +
                  (Math.abs(totalRotY) >= 0.05 ? ("rotateY(" + totalRotY.toFixed(2) + "deg) ") : "") +
                  (Math.abs(arcOrbitRz) >= 0.05 ? ("rotateZ(" + arcOrbitRz.toFixed(2) + "deg) ") : "") +
                  "scale(" + sc.toFixed(4) + ")";
              } else if (b.el) {
                b.liveDx = 0;
                b.liveDy = 0;
                b.liveScale = b.baseScale || 1.0;
                if (b.hasClipPath) {
                  b.el.style.clipPath = "";
                  b.hasClipPath = false;
                }
                var rTx = b.bx - b.w * 0.5;
                var rTy = b.by - b.h * 0.5;
                var rTz = b.bz || 0.0;
                if (b.el.style.opacity !== "") b.el.style.opacity = "";
                b.el.style.transform =
                  "translate3d(" + rTx.toFixed(1) + "px," + rTy.toFixed(1) + "px," + rTz.toFixed(1) + "px) " +
                  "scale(" + (b.baseScale || 1.0).toFixed(4) + ")";
              }
            }
          }

          // Update Round 15..17 Live Musical, Staircase, Water-Mirror, Pendulum, Constellation & Monolith Ornaments (60/120fps)
          if (_mvStepTickEls.length > 0) {
            for (var stUp = 0; stUp < _mvStepTickEls.length && stUp + 1 < K; stUp++) {
              var dstBeat = _mvBeats[stUp + 1];
              var tickOp = (dstBeat && dstBeat.landed) ? Math.min(1.0, (dstBeat.revealProg || 0.0) * 1.15) : 0.0;
              _mvStepTickEls[stUp].style.opacity = tickOp.toFixed(3);
            }
          }
          if (_mvOrnHorizonEl) {
            var hzOp = Math.min(0.98, 0.48 + _mvVocalEnergySmooth * 0.46);
            _mvOrnHorizonEl.style.opacity = hzOp.toFixed(3);
          }
          if (_mvStageWaterMirrorEl) {
            var waterSkewDeg = reducedMotion ? 0.0 : (Math.sin(phase * 1.4) * 2.4);
            _mvStageWaterMirrorEl.style.transform =
              "translate3d(0px,26px,-8px) skewX(" + waterSkewDeg.toFixed(2) + "deg)";
            for (var mbi3 = 0; mbi3 < _mvMirrorBeatEls.length && mbi3 < K; mbi3++) {
              var srcBtM = _mvBeats[mbi3];
              var mirNode = _mvMirrorBeatEls[mbi3];
              if (!srcBtM || !mirNode) continue;
              if (!srcBtM.landed) {
                if (mirNode.style.opacity !== "0") mirNode.style.opacity = "0";
                continue;
              }
              var mBaseX = parseFloat(mirNode.dataset.baseX || "0");
              var mBaseY = parseFloat(mirNode.dataset.baseY || "0");
              var mLiveSc = srcBtM.liveScale || srcBtM.baseScale || 1.0;
              var mLiveDx = srcBtM.liveDx || 0.0;
              var mLiveDy = -(srcBtM.liveDy || 0.0) * 0.55;
              var mRev = Math.min(1.0, srcBtM.revealProg || 0.0);
              var mOp = mRev * (0.68 + _mvVocalEnergySmooth * 0.22);
              mirNode.style.opacity = mOp.toFixed(3);
              mirNode.style.transform =
                "translate3d(" + (mBaseX + mLiveDx).toFixed(1) + "px," + (mBaseY + mLiveDy).toFixed(1) + "px,0px) " +
                "scale(" + mLiveSc.toFixed(3) + "," + (-0.84 * mLiveSc).toFixed(3) + ")";
            }
          }
          if (_mvBgMonolithCvsEl) {
            var monoPx = -_mvBgMonolithCssW * 0.5 - (reducedMotion ? 0 : (rigX * 1.5));
            var monoPy = -_mvBgMonolithCssH * 0.5 - (reducedMotion ? 12.0 : (rigY * 1.2 + 12.0));
            _mvBgMonolithCvsEl.style.transform =
              "translate3d(" + monoPx.toFixed(1) + "px," + monoPy.toFixed(1) + "px,-110px)";
          }
          if (_mvOrnMeasureBarEl) {
            var barOp = 0.28 + _mvVocalEnergySmooth * 0.36;
            _mvOrnMeasureBarEl.style.opacity = barOp.toFixed(3);
          }
          if (_mvOrnConstLivePathEl && _mvConstTotalLen > 1.0 && _mvConstNodeCumLens.length >= 2) {
            var drawnLen = 0.0;
            if (K === 1) {
              var bSingleC = _mvBeats[0];
              var sProg = Math.max(0.0, Math.min(1.0, (curSec - bSingleC.startSec) / Math.max(0.15, bSingleC.endSec - bSingleC.startSec)));
              drawnLen = _mvConstTotalLen * sProg;
            } else {
              if (curSec <= _mvBeats[0].startSec - 0.05) {
                drawnLen = 0.0;
              } else {
                drawnLen = _mvConstTotalLen;
                for (var cSeg = 0; cSeg < K - 1; cSeg++) {
                  var segT0 = _mvBeats[cSeg].startSec - 0.04;
                  var segT1 = Math.max(segT0 + 0.12, _mvBeats[cSeg + 1].startSec);
                  if (curSec <= segT1) {
                    var segP = evalSmoothStep(Math.max(0.0, Math.min(1.0, (curSec - segT0) / (segT1 - segT0))));
                    var cL0 = _mvConstNodeCumLens[cSeg] || 0;
                    var cL1 = _mvConstNodeCumLens[cSeg + 1] !== undefined ? _mvConstNodeCumLens[cSeg + 1] : _mvConstTotalLen;
                    drawnLen = cL0 + (cL1 - cL0) * segP;
                    break;
                  }
                }
              }
            }
            var dashOff = Math.max(0.0, _mvConstTotalLen - drawnLen);
            _mvOrnConstLivePathEl.style.strokeDashoffset = dashOff.toFixed(2);
            for (var cni = 0; cni < _mvOrnConstNodeEls.length; cni++) {
              var nodeThreshold = (_mvConstNodeCumLens[cni] || 0) - 3.0;
              _mvOrnConstNodeEls[cni].classList.toggle("is-lit", drawnLen >= nodeThreshold && curSec >= _mvBeats[0].startSec - 0.08);
            }
            if (_mvOrnConstCometEl) {
              if (drawnLen > 1.2 && typeof _mvOrnConstLivePathEl.getPointAtLength === "function") {
                try {
                  var cometPt = _mvOrnConstLivePathEl.getPointAtLength(Math.max(0.0, Math.min(_mvConstTotalLen, drawnLen)));
                  _mvOrnConstCometEl.setAttribute("cx", cometPt.x.toFixed(1));
                  _mvOrnConstCometEl.setAttribute("cy", cometPt.y.toFixed(1));
                  _mvOrnConstCometEl.style.opacity = (drawnLen >= _mvConstTotalLen - 0.5) ? "0.72" : "1";
                } catch (_) {}
              } else {
                _mvOrnConstCometEl.style.opacity = "0";
              }
            }
          }
          if (_mvOrnArcEl && !reducedMotion) {
            var arcSpinDeg = (phase * 7.6 + _mvVocalSceneNum * 29.0) % 360.0;
            _mvOrnArcEl.style.transform = "translate3d(-230px,-230px,-90px) rotateZ(" + arcSpinDeg.toFixed(2) + "deg)";
          }
          if (_mvOrnWavePathEl) {
            var wSegs = 20;
            var wSpan = _mvOrnWaveWidth || 180;
            var wPtsY = new Array(wSegs + 1);
            for (var ws = 0; ws <= wSegs; ws++) {
              if (ws === 0 || ws === wSegs || reducedMotion) {
                wPtsY[ws] = 16.0;
              } else {
                var uFrac = ws / wSegs;
                var hann = Math.sin(uFrac * Math.PI);
                var winEnv = hann * hann;
                var pcmIdx = Math.min(255, Math.round(uFrac * 236) + 8);
                var pcmNorm = (timeSmooth256[pcmIdx] - 128.0) / 128.0;
                var vocalCarrier = playingLive
                  ? (Math.sin(phase * 2.9 + ws * 0.62) * (0.85 + _mvVocalEnergySmooth * 3.1 + (isSingingNow ? 1.5 : 0.0)))
                  : (Math.sin(nowMs * 0.0018 + ws * 0.5) * 0.35);
                var pcmDisp = playingLive ? (pcmNorm * (16.5 + _mvVocalEnergySmooth * 11.5)) : 0.0;
                var rawDy = (pcmDisp + vocalCarrier) * winEnv;
                var clampedDy = Math.max(-13.2, Math.min(13.2, rawDy));
                wPtsY[ws] = 16.0 + clampedDy;
              }
            }
            var dPath = "M 0.0 16.0";
            for (var wp = 1; wp < wSegs; wp++) {
              var xCur = (wp / wSegs) * wSpan;
              var xNext = ((wp + 1) / wSegs) * wSpan;
              var mx = (xCur + xNext) * 0.5;
              var my = (wPtsY[wp] + wPtsY[wp + 1]) * 0.5;
              dPath += " Q " + xCur.toFixed(1) + " " + wPtsY[wp].toFixed(2) + " " + mx.toFixed(1) + " " + my.toFixed(2);
            }
            dPath += " L " + wSpan.toFixed(1) + " 16.0";
            _mvOrnWavePathEl.setAttribute("d", dPath);
          }
          if (_mvOrnCaretEl) {
            var targetCx = _mvCaretX;
            var targetCy = _mvCaretY;
            var targetCh = _mvCaretH;
            var caretIsPaused = true;
            var latestStartedChar = null;
            var activeSingingChar = null;
            for (var cbi = 0; cbi < K; cbi++) {
              var cb = _mvBeats[cbi];
              for (var cci2 = 0; cci2 < cb.chars.length; cci2++) {
                var cch = cb.chars[cci2];
                if (curSec >= cch.startSec) {
                  latestStartedChar = cch;
                  if (curSec <= cch.startSec + Math.max(0.05, cch.durSec)) {
                    activeSingingChar = cch;
                  }
                }
              }
            }
            if (activeSingingChar) {
              var cProg = Math.max(0, Math.min(1, (curSec - activeSingingChar.startSec) / Math.max(0.05, activeSingingChar.durSec)));
              targetCx = activeSingingChar.caretLeftX + (activeSingingChar.caretRightX - activeSingingChar.caretLeftX) * cProg;
              targetCy = activeSingingChar.caretMidY;
              targetCh = activeSingingChar.caretH;
              caretIsPaused = false;
            } else if (latestStartedChar) {
              targetCx = latestStartedChar.caretRightX + 2.0;
              targetCy = latestStartedChar.caretMidY;
              targetCh = latestStartedChar.caretH;
              caretIsPaused = true;
            } else if (_mvBeats[0] && _mvBeats[0].chars[0]) {
              var firstCaretCh = _mvBeats[0].chars[0];
              targetCx = firstCaretCh.caretLeftX - 4.0;
              targetCy = firstCaretCh.caretMidY;
              targetCh = firstCaretCh.caretH;
              caretIsPaused = true;
            }
            var caretLerp = reducedMotion ? 1.0 : (1.0 - Math.exp(-spDt * 20.0));
            if (!_mvCaretInit) {
              _mvCaretX = targetCx;
              _mvCaretY = targetCy;
              _mvCaretH = targetCh;
              _mvCaretInit = true;
            } else {
              _mvCaretX += (targetCx - _mvCaretX) * caretLerp;
              _mvCaretY += (targetCy - _mvCaretY) * caretLerp;
              _mvCaretH += (targetCh - _mvCaretH) * caretLerp;
            }
            if (caretIsPaused !== _mvCaretPaused) {
              _mvCaretPaused = caretIsPaused;
              _mvOrnCaretEl.classList.toggle("is-breathing", caretIsPaused);
            }
            _mvOrnCaretEl.style.height = Math.round(_mvCaretH) + "px";
            _mvOrnCaretEl.style.transform =
              "translate3d(" + _mvCaretX.toFixed(1) + "px," + (_mvCaretY - _mvCaretH * 0.5).toFixed(1) + "px,8px)";
          }
        }

        var holdRate = heldWordEnv > _mvCurrentHoldEnv ? 14.0 : 5.5;
        _mvCurrentHoldEnv += (heldWordEnv - _mvCurrentHoldEnv) * (1 - Math.exp(-dt * holdRate));

        var vocalDynamic = Math.max(0, Math.min(1, (midE - 0.24) / 0.54));
        var rawVocalE = (!reducedMotion && playingLive)
          ? Math.min(0.97,
              0.18 +
              vocalDynamic * (0.26 + climaxEnv * 0.22) +
              kickSmooth * (0.14 + climaxEnv * 0.12) +
              snareSmooth * 0.09 +
              _mvCurrentHoldEnv * 0.18 +
              (isSingingNow ? 0.05 : 0) +
              climaxEnv * 0.18
            )
          : 0.0;
        var veRate = rawVocalE > _mvVocalEnergySmooth ? 10.5 : 4.2;
        _mvVocalEnergySmooth += (rawVocalE - _mvVocalEnergySmooth) * (1 - Math.exp(-dt * veRate));
        var rawDepthMul = (!reducedMotion && playingLive)
          ? (1.0 + climaxEnv * 0.48 + kickSmooth * (0.34 + climaxEnv * 0.22) + _mvCurrentHoldEnv * 0.36)
          : 1.0;
        var depthMul = Math.max(1.0, Math.min(1.95, rawDepthMul));
        syncMvShotEnergyVars(_mvVocalEnergySmooth, reducedMotion ? 0 : climaxEnv, depthMul, false);

        if (!_mvShowingCredits) {
          if (!_mvIsClimaxActive && climaxEnv >= 0.42) {
            _mvIsClimaxActive = true;
            mvShotEl.classList.add("is-climax");
          } else if (_mvIsClimaxActive && climaxEnv < 0.34) {
            _mvIsClimaxActive = false;
            mvShotEl.classList.remove("is-climax");
          }
        }

        if (_mvShowingCredits) {
          // Gentle low-amplitude breathing acoustic wave inside .mv-credits-card during intros & instrumentals
          if (_mvOrnWavePathEl) {
            var crSegs = 18;
            var crSpan = _mvOrnWaveWidth || 168;
            var crPtsY = new Array(crSegs + 1);
            for (var cws = 0; cws <= crSegs; cws++) {
              if (cws === 0 || cws === crSegs || reducedMotion) {
                crPtsY[cws] = 16.0;
              } else {
                var cuFrac = cws / crSegs;
                var chann = Math.sin(cuFrac * Math.PI);
                var cwinEnv = chann * chann;
                var cpcmIdx = Math.min(255, Math.round(cuFrac * 236) + 8);
                var cpcmNorm = (timeSmooth256[cpcmIdx] - 128.0) / 128.0;
                var cBreath = playingLive
                  ? (Math.sin(phase * 2.2 + cws * 0.58) * (0.65 + _mvVocalEnergySmooth * 1.45) + cpcmNorm * 6.8)
                  : (Math.sin(nowMs * 0.0017 + cws * 0.52) * 0.55);
                var cDy = Math.max(-5.8, Math.min(5.8, cBreath * cwinEnv));
                crPtsY[cws] = 16.0 + cDy;
              }
            }
            var crPath = "M 0.0 16.0";
            for (var cwp = 1; cwp < crSegs; cwp++) {
              var cxCur = (cwp / crSegs) * crSpan;
              var cxNext = ((cwp + 1) / crSegs) * crSpan;
              var cmx = (cxCur + cxNext) * 0.5;
              var cmy = (crPtsY[cwp] + crPtsY[cwp + 1]) * 0.5;
              crPath += " Q " + cxCur.toFixed(1) + " " + crPtsY[cwp].toFixed(2) + " " + cmx.toFixed(1) + " " + cmy.toFixed(2);
            }
            crPath += " L " + crSpan.toFixed(1) + " 16.0";
            _mvOrnWavePathEl.setAttribute("d", crPath);
          }
          if (!reducedMotion) {
            var crDt = Math.min(0.032, Math.max(0.001, dt));
            var crTargetX = -mouseX * 10;
            var crTargetY = -10 - mouseY * 8;
            var crRx = -mouseY * 3.8 + Math.sin(phase * 0.42) * 1.1;
            var crRy = mouseX * 4.6 + Math.cos(phase * 0.34) * 1.4;
            rigVx += ((crTargetX - rigX) * 18.0 - rigVx * 9.0) * crDt;
            rigVy += ((crTargetY - rigY) * 18.0 - rigVy * 9.0) * crDt;
            rigVz += ((0 - rigZ) * 14.0 - rigVz * 8.0) * crDt;
            rigVrz += ((0 - rigRz) * 14.0 - rigVrz * 8.0) * crDt;
            rigX += rigVx * crDt;
            rigY += rigVy * crDt;
            rigZ += rigVz * crDt;
            rigRz += rigVrz * crDt;
            mvShotEl.style.transform =
              "translate3d(" + crTargetX.toFixed(1) + "px," + crTargetY.toFixed(1) + "px,0px) " +
              "rotateX(" + crRx.toFixed(2) + "deg) rotateY(" + crRy.toFixed(2) + "deg)";
          }
          focusTargetUvX = 0.50;
          focusTargetUvY = 0.56;
          return;
        }

        if (K > 0) {
          var fIdx = _mvFocusedBeatIdx >= 0 ? _mvFocusedBeatIdx : 0;
          var fb = _mvBeats[fIdx];
          var isFinalHeroLanded = (_mvFocusedBeatIdx === K - 1 && fb.landed);
          var sinceHeroSec = isFinalHeroLanded ? Math.max(0, (nowMs - fb.landPerfMs) * 0.001) : 0;

          var dollyT = 0;
          if (
            K === 1 ||
            _mvArchetype === "poetry-scroll" ||
            _mvArchetype === "manuscript-caret" ||
            _mvArchetype === "split-horizon" ||
            _mvArchetype === "constellation-drift" ||
            _mvArchetype === "cinemascope-239" ||
            _mvArchetype === "imax-monolith"
          ) {
            dollyT = _mvArchetype === "poetry-scroll" ? 0.88 : (_mvArchetype === "constellation-drift" ? 0.82 : (_mvArchetype === "imax-monolith" ? 0.86 : 1.0));
          } else if (isFinalHeroLanded && sinceHeroSec > 0.28) {
            var rawD = Math.min(1, (sinceHeroSec - 0.28) / 0.68);
            dollyT = rawD * rawD * (3.0 - 2.0 * rawD);
          }

          var fbEffW = fb.w * (fb.baseScale || 1.0);
          var closeZoomCap = Math.min(1.12 + climaxEnv * 0.10, (sw * 0.76) / Math.max(220, fbEffW * 1.18));
          closeZoomCap = Math.max(_mvSculptFullZoom, closeZoomCap);

          var closeCamX = -fb.bx * 0.78;
          var closeCamY = -fb.by * 0.78;
          var fullCamX = Math.sin(phase * 0.26 + _mvVocalSceneNum) * (7 + climaxEnv * 8);
          var fullCamY = Math.cos(phase * 0.22 + _mvVocalSceneNum) * 5.5;

          var targetX = closeCamX + (fullCamX - closeCamX) * dollyT + mouseX * -11 + waveSloshPos * (3.5 + climaxEnv * 4.2);
          var targetY = closeCamY + (fullCamY - closeCamY) * dollyT + mouseY * -8.5;
          var kickLensBreath = (!reducedMotion && playingLive) ? (1.0 + kickSmooth * (0.014 + climaxEnv * 0.018)) : 1.0;
          var heroPullbackMul = 1.0;
          if (!reducedMotion && _mvHeroPullbackPerfMs > 0 && (climaxEnv >= 0.38 || _mvArchetype === "chorus-symphony")) {
            var pbT = Math.min(1.0, Math.max(0.0, (nowMs - _mvHeroPullbackPerfMs) / 720.0));
            var pbEase = pbT * pbT * (3.0 - 2.0 * pbT);
            heroPullbackMul = 1.10 - 0.10 * pbEase;
          }
          var baseTargetZoom = closeZoomCap + (_mvSculptFullZoom - closeZoomCap) * dollyT;
          var targetZoom = baseTargetZoom * heroPullbackMul * kickLensBreath;

          // Compute exact 2D screen envelope across active beats so camera tracking stays strictly inside [56, sw-56] x [60, sh-120]!
          var landedMinX = 1e9, landedMaxX = -1e9, landedMinY = 1e9, landedMaxY = -1e9;
          var hasAnyLanded = false;
          for (var li2 = 0; li2 < K; li2++) {
            var lb = _mvBeats[li2];
            if (!lb.landed && li2 !== fIdx) continue;
            hasAnyLanded = true;
            var lbSc = (lb.liveScale || lb.baseScale || 1.0) * 1.03;
            var lbHw = (lb.envHalfW || lb.w * 0.5) * (lbSc / Math.max(0.5, lb.baseScale || 1.0)) + 16;
            var lbHh = (lb.envHalfH || lb.h * 0.5) * (lbSc / Math.max(0.5, lb.baseScale || 1.0)) + 16;
            if (lb.bx - lbHw < landedMinX) landedMinX = lb.bx - lbHw;
            if (lb.bx + lbHw > landedMaxX) landedMaxX = lb.bx + lbHw;
            if (lb.by - lbHh < landedMinY) landedMinY = lb.by - lbHh;
            if (lb.by + lbHh > landedMaxY) landedMaxY = lb.by + lbHh;
          }
          if (_mvOrnWaveEl && _mvArchetype !== "diagonal-dialogue") {
            landedMaxY += 36;
          }
          if (_mvArchetype === "split-horizon" && _mvStageWaterMirrorEl) {
            landedMaxY = Math.max(landedMaxY, 136);
          }
          if (!hasAnyLanded) {
            landedMinX = fb.bx - (fb.envHalfW || fb.w * 0.55);
            landedMaxX = fb.bx + (fb.envHalfW || fb.w * 0.55);
            landedMinY = fb.by - (fb.envHalfH || fb.h * 0.55);
            landedMaxY = fb.by + (fb.envHalfH || fb.h * 0.55);
          }

          var originX = sw * 0.50;
          var originY = sh * 0.44;
          var safeTopPx = 68;
          var safeBotPx = sh - (_mvCurrentTransStr ? 168 : 122);
          var safeSidePx = 62;
          var availSafeW = Math.max(280, sw - safeSidePx * 2);
          var availSafeH = Math.max(180, safeBotPx - safeTopPx);
          var landedSpanW = Math.max(80, landedMaxX - landedMinX);
          var landedSpanH = Math.max(48, landedMaxY - landedMinY);

          var landedZoomCap = Math.max(
            0.42,
            Math.min(
              availSafeW / (landedSpanW * 1.08),
              availSafeH / (landedSpanH * 1.08)
            )
          );
          if (targetZoom > landedZoomCap) {
            targetZoom = landedZoomCap;
          }

          var minTargetY = (safeTopPx - originY) - landedMinY * targetZoom;
          var maxTargetY = (safeBotPx - originY) - landedMaxY * targetZoom;
          if (minTargetY <= maxTargetY) {
            targetY = Math.max(minTargetY, Math.min(maxTargetY, targetY));
          } else {
            targetY = (minTargetY + maxTargetY) * 0.5;
          }

          var minTargetX = (safeSidePx - originX) - landedMinX * targetZoom;
          var maxTargetX = (sw - safeSidePx - originX) - landedMaxX * targetZoom;
          if (minTargetX <= maxTargetX) {
            targetX = Math.max(minTargetX, Math.min(maxTargetX, targetX));
          } else {
            targetX = (minTargetX + maxTargetX) * 0.5;
          }

          if (!reducedMotion) {
            // Leisurely Long-Take Cinema Steadicam Gimbal (stiffXY=30, stiffRz=32, stiffZ=28 + 180ms gentle onset ramp -> ~0.95s silky pan!)
            var cDt = Math.min(0.032, Math.max(0.001, dt));
            var hDt = cDt * 0.5;
            var sinceCutSec = _mvCutTransPerfMs > 0 ? Math.max(0, (nowMs - _mvCutTransPerfMs) * 0.001) : 9.0;
            var onsetRamp = sinceCutSec < 0.18 ? (0.32 + 0.68 * evalSmoothStep(sinceCutSec / 0.18)) : 1.0;

            var baseStiffXY = 30.0 + climaxEnv * 4.0;
            var stiffXY = baseStiffXY * onsetRamp;
            var dampXY = 2.06 * Math.sqrt(baseStiffXY);

            var baseStiffRz = 32.0;
            var stiffRz = baseStiffRz * onsetRamp;
            var dampRz = 2.06 * Math.sqrt(baseStiffRz);

            var baseStiffZ = 28.0 + climaxEnv * 3.5;
            var stiffZ = baseStiffZ * onsetRamp;
            var dampZ = 2.06 * Math.sqrt(baseStiffZ);

            var orbitSign = (_mvVocalSceneNum % 2 === 0) ? 1.0 : -1.0;
            var targetRx = -mouseY * 3.2 + Math.sin(phase * 0.30 + _mvVocalSceneNum * 0.65) * (3.0 + climaxEnv * 1.5);
            var targetRy = mouseX * 4.5 + orbitSign * (5.4 + climaxEnv * 2.4) * (0.58 + 0.42 * Math.cos(phase * 0.24)) + Math.sin(phase * 0.20) * 1.8;
            var targetRigZ = playingLive ? (kickSmooth * (12.0 + climaxEnv * 14.0) - (1.0 - dollyT) * 6.0) : 0.0;

            for (var sub = 0; sub < 2; sub++) {
              rigVx += ((targetX - rigX) * stiffXY - rigVx * dampXY) * hDt;
              rigVy += ((targetY - rigY) * stiffXY - rigVy * dampXY) * hDt;
              rigVz += ((targetRigZ - rigZ) * 26.0 - rigVz * 10.6) * hDt;
              rigVrx += ((targetRx - rigRx) * 24.0 - rigVrx * 10.2) * hDt;
              rigVry += ((targetRy - rigRy) * 22.0 - rigVry * 9.8) * hDt;
              rigVrz += ((0.0 - rigRz) * stiffRz - rigVrz * dampRz) * hDt;
              _mvRigVzoom += ((targetZoom - _mvRigZoom) * stiffZ - _mvRigVzoom * dampZ) * hDt;

              rigX += rigVx * hDt;
              rigY += rigVy * hDt;
              rigZ += rigVz * hDt;
              rigRx += rigVrx * hDt;
              rigRy += rigVry * hDt;
              rigRz += rigVrz * hDt;
              _mvRigZoom = Math.max(0.42, Math.min(1.50, _mvRigZoom + _mvRigVzoom * hDt));
            }
            if (Math.abs(rigRz) < 0.015 && Math.abs(rigVrz) < 0.06) {
              rigRz = 0;
              rigVrz = 0;
            }

            // Smooth cut-transition pan allowance decays over 1.05s matching ~0.95s softer gimbal settle -> strict [56, sw-56] x [60, sh-120] viewport guard!
            var cutPanAllowance = sinceCutSec < 1.05 ? (Math.pow(1.0 - sinceCutSec / 1.05, 2.0) * 680.0) : 0.0;

            var hardBotPx = sh - (_mvCurrentTransStr ? 158 : 120);
            var hardSpanW = Math.max(280, sw - 112);
            var hardSpanH = Math.max(180, hardBotPx - 60);
            var hardMaxZoom = Math.max(
              0.42,
              Math.min(
                hardSpanW / (landedSpanW * 1.05),
                hardSpanH / (landedSpanH * 1.05)
              )
            );
            if (_mvRigZoom > hardMaxZoom) {
              _mvRigZoom = hardMaxZoom;
              if (_mvRigVzoom > 0) _mvRigVzoom = 0;
            }

            var hardMinY = (60 - originY) - landedMinY * _mvRigZoom - cutPanAllowance;
            var hardMaxY = (hardBotPx - originY) - landedMaxY * _mvRigZoom + cutPanAllowance;
            if (hardMinY <= hardMaxY) {
              if (rigY < hardMinY) { rigY = hardMinY; if (rigVy < 0) rigVy = 0; }
              else if (rigY > hardMaxY) { rigY = hardMaxY; if (rigVy > 0) rigVy = 0; }
            } else {
              rigY = (hardMinY + hardMaxY) * 0.5;
              rigVy = 0;
            }

            var hardMinX = (56 - originX) - landedMinX * _mvRigZoom - cutPanAllowance;
            var hardMaxX = (sw - 56 - originX) - landedMaxX * _mvRigZoom + cutPanAllowance;
            if (hardMinX <= hardMaxX) {
              if (rigX < hardMinX) { rigX = hardMinX; if (rigVx < 0) rigVx = 0; }
              else if (rigX > hardMaxX) { rigX = hardMaxX; if (rigVx > 0) rigVx = 0; }
            } else {
              rigX = (hardMinX + hardMaxX) * 0.5;
              rigVx = 0;
            }

            var rzDisp = Math.abs(rigRz) < 0.025 ? 0 : rigRz;
            mvShotEl.style.transform =
              "translate3d(" + rigX.toFixed(2) + "px," + rigY.toFixed(2) + "px," + rigZ.toFixed(2) + "px) " +
              "rotateX(" + rigRx.toFixed(2) + "deg) " +
              "rotateY(" + rigRy.toFixed(2) + "deg) " +
              (rzDisp !== 0 ? ("rotateZ(" + rzDisp.toFixed(2) + "deg) ") : "") +
              "scale(" + _mvRigZoom.toFixed(4) + ")";
          } else {
            rigX = fullCamX; rigY = fullCamY; rigZ = 0; rigRx = 0; rigRy = 0; rigRz = 0;
            _mvRigZoom = _mvSculptFullZoom;
            mvShotEl.style.transform = "translate3d(0px,0px,0px) scale(" + _mvSculptFullZoom.toFixed(4) + ")";
          }

          if (activeUvBeat && activeUvChar) {
            var liveCharProj = projectCharToGlUv(activeUvBeat, activeUvChar, activeUvCp);
            focusTargetUvX = liveCharProj.uvX;
            focusTargetUvY = liveCharProj.uvY;
          } else {
            var liveFocusProj = projectBeatToGlCoords(fb, false);
            focusTargetUvX = liveFocusProj.uvX;
            focusTargetUvY = liveFocusProj.uvY;
          }
        }
      }

      function togglePureVisual(forceVal) {
        _immPureVisual = typeof forceVal === "boolean" ? forceVal : !_immPureVisual;
        document.body.classList.toggle("lgmp-imm-pure", _immPureVisual);
        syncCinemaTransDisplay();
        if (_immLetterboxEl) {
          _immLetterboxEl.classList.toggle("is-active", Boolean(!_immPureVisual && !_mvShowingCredits && _mvArchetype === "cinemascope-239"));
        }
        var pBtn = document.getElementById("lgmp-imm-pure-btn");
        if (pBtn) {
          pBtn.classList.toggle("active", _immPureVisual);
          pBtn.title = _immPureVisual ? "显示 3D 跟焦动态字效 MV (V)" : "纯享光影画布 / 隐藏动态歌词 (V)";
        }
        showImmOsdPill(_immPureVisual ? "纯享光影画布 · 已开启" : "动态导演剧场 · 已恢复");
        wakeImmHud();
      }
      _immTogglePureFn = togglePureVisual;

      // Director Style Switcher (#lgmp-imm-style-btn + #lgmp-imm-style-menu + C shortcut)
      var immStyleWrap = document.getElementById("lgmp-imm-style-wrap");
      var immStyleBtn = document.getElementById("lgmp-imm-style-btn");
      var immStyleLabel = document.getElementById("lgmp-imm-style-label");
      var immStyleMenu = document.getElementById("lgmp-imm-style-menu");

      function setStyleMenuOpen(openVal) {
        if (!immStyleMenu || !immStyleBtn) return;
        var nextOpen = typeof openVal === "boolean" ? openVal : !immStyleMenu.classList.contains("open");
        immStyleMenu.classList.toggle("open", nextOpen);
        immStyleBtn.setAttribute("aria-expanded", nextOpen ? "true" : "false");
      }

      function syncImmStyleSelectorUi() {
        var curId = _mvForcedArchetype || "auto";
        var found = DIRECTOR_STYLE_ITEMS[0];
        for (var si = 0; si < DIRECTOR_STYLE_ITEMS.length; si++) {
          if (DIRECTOR_STYLE_ITEMS[si].id === curId) {
            found = DIRECTOR_STYLE_ITEMS[si];
            break;
          }
        }
        if (immStyleLabel) {
          immStyleLabel.textContent = curId === "auto" ? found.shortLabel : ("✦ " + found.shortLabel);
        }
        if (immStyleBtn) {
          immStyleBtn.classList.toggle("is-locked", curId !== "auto");
        }
        if (immStyleMenu) {
          var opts = immStyleMenu.querySelectorAll(".imm-style-opt");
          for (var oi = 0; oi < opts.length; oi++) {
            opts[oi].classList.toggle("active", opts[oi].getAttribute("data-style") === curId);
          }
        }
        return found;
      }

      function selectImmDirectorStyle(styleId, showOsd) {
        var targetId = (!styleId || styleId === "auto") ? null : String(styleId);
        if (targetId) {
          var exists = false;
          for (var i = 0; i < DIRECTOR_STYLE_ITEMS.length; i++) {
            if (DIRECTOR_STYLE_ITEMS[i].id === targetId) { exists = true; break; }
          }
          if (!exists) targetId = null;
        }
        _mvForcedArchetype = targetId;
        var item = syncImmStyleSelectorUi();
        if (_immersiveActive) {
          syncMvDirectorLine(true);
          if (showOsd) {
            showImmOsdPill("导演风格 · " + item.label);
          }
        }
        return item;
      }

      function cycleImmDirectorStyle(step) {
        var curId = _mvForcedArchetype || "auto";
        var curIdx = 0;
        for (var i = 0; i < DIRECTOR_STYLE_ITEMS.length; i++) {
          if (DIRECTOR_STYLE_ITEMS[i].id === curId) { curIdx = i; break; }
        }
        var len = DIRECTOR_STYLE_ITEMS.length;
        var nextIdx = ((curIdx + (step || 1)) % len + len) % len;
        setStyleMenuOpen(false);
        return selectImmDirectorStyle(DIRECTOR_STYLE_ITEMS[nextIdx].id, true);
      }
      _immCycleStyleFn = cycleImmDirectorStyle;

      if (immStyleBtn) {
        immStyleBtn.addEventListener("click", function (ev) {
          ev.stopPropagation();
          setStyleMenuOpen();
          wakeImmHud();
        });
      }
      if (immStyleMenu) {
        immStyleMenu.querySelectorAll(".imm-style-opt").forEach(function (optBtn) {
          optBtn.addEventListener("click", function (ev) {
            ev.stopPropagation();
            var st = optBtn.getAttribute("data-style") || "auto";
            setStyleMenuOpen(false);
            selectImmDirectorStyle(st, true);
            wakeImmHud();
          });
        });
      }
      document.addEventListener("pointerdown", function (ev) {
        if (!immStyleMenu || !immStyleMenu.classList.contains("open")) return;
        if (immStyleWrap && immStyleWrap.contains(ev.target)) return;
        setStyleMenuOpen(false);
      });

      function toggleImmBilingualTrans() {
        var srcTrans = document.getElementById("toggle-tlyric-btn");
        if (!srcTrans || srcTrans.style.display === "none") {
          showImmOsdPill("当前曲目暂无双语翻译歌词");
          return;
        }
        srcTrans.click();
        setTimeout(function () {
          syncImmUi();
          syncMvDirectorLine(true);
          var isOn = srcTrans.classList.contains("active");
          showImmOsdPill(isOn ? "双语翻译歌词 · 已开启" : "双语翻译歌词 · 已关闭");
        }, 35);
      }
      _immToggleTransFn = toggleImmBilingualTrans;

      // Bind Top HUD buttons
      document.getElementById("lgmp-imm-hud-track").addEventListener("click", function (ev) {
        ev.stopPropagation();
        if (typeof window.__nativeMediaAction === "function") window.__nativeMediaAction("toggle");
        setTimeout(syncImmUi, 40);
        wakeImmHud();
      });
      document.getElementById("lgmp-imm-exit-btn").addEventListener("click", function () {
        setImmersiveActive(false, true);
      });
      document.getElementById("lgmp-imm-pure-btn").addEventListener("click", function () {
        togglePureVisual();
      });
      document.getElementById("lgmp-imm-fs-btn").addEventListener("click", function () {
        postHost({ type: "toggleFullscreen" });
        wakeImmHud();
      });
      document.getElementById("lgmp-imm-min-btn").addEventListener("click", function () {
        postHost({ type: "minimize" });
      });
      document.getElementById("lgmp-imm-close-btn").addEventListener("click", function () {
        postHost({ type: "close" });
      });
      var motionBtn = document.getElementById("lgmp-imm-motion-btn");
      motionBtn.addEventListener("click", function () {
        _immMotionPaused = !_immMotionPaused;
        motionBtn.classList.toggle("active", _immMotionPaused);
        motionBtn.title = _immMotionPaused ? "恢复镜头与粒子动效" : "暂停镜头与粒子动效";
        wakeImmHud();
      });

      function applyImmLyricOffsetAdjust(deltaSec, resetZero) {
        var nextOff = 0;
        var tel = window.__lgmpAudioTelemetry;
        if (tel && typeof tel.adjustActiveLyricOffset === "function") {
          nextOff = Number(tel.adjustActiveLyricOffset(deltaSec, Boolean(resetZero))) || 0;
        } else if (window.__lgmpDiag && typeof window.__lgmpDiag.adjustLyricOffset === "function") {
          nextOff = Number(window.__lgmpDiag.adjustLyricOffset(null, deltaSec, Boolean(resetZero))) || 0;
        } else if (resetZero) {
          document.getElementById("lyric-offset-badge")?.click();
          nextOff = 0;
        }
        _lastSyncPillTenths = -9999;
        syncImmOffsetPillUi(nextOff);
        syncMvDirectorLine(true);
        var tenthsNow = Math.round((Number(nextOff) || 0) * 10);
        var dispVal = tenthsNow / 10;
        showImmOsdPill(resetZero ? "歌词同步 · 已重置 0.0s" : ("歌词同步 · " + (dispVal > 0 ? "+" : "") + dispVal.toFixed(1) + "s"));
        wakeImmHud();
      }
      _immAdjustOffsetFn = applyImmLyricOffsetAdjust;

      document.getElementById("lgmp-imm-sync-minus").addEventListener("click", function (ev) {
        ev.stopPropagation();
        applyImmLyricOffsetAdjust(-0.1, false);
      });
      document.getElementById("lgmp-imm-sync-val").addEventListener("click", function (ev) {
        ev.stopPropagation();
        applyImmLyricOffsetAdjust(0, true);
      });
      document.getElementById("lgmp-imm-sync-plus").addEventListener("click", function (ev) {
        ev.stopPropagation();
        applyImmLyricOffsetAdjust(0.1, false);
      });

      // Bind Bottom Dock buttons
      document.getElementById("lgmp-imm-fav-btn").addEventListener("click", function () {
        document.getElementById("fav-btn")?.click();
        setTimeout(syncImmUi, 40);
      });
      document.getElementById("lgmp-imm-mode-btn").addEventListener("click", function () {
        document.getElementById("mode-btn")?.click();
        setTimeout(syncImmUi, 40);
      });
      document.getElementById("lgmp-imm-roma-btn").addEventListener("click", function () {
        document.getElementById("toggle-romalrc-btn")?.click();
        setTimeout(function () { syncImmUi(); syncMvDirectorLine(true); }, 40);
      });
      document.getElementById("lgmp-imm-trans-btn").addEventListener("click", function () {
        toggleImmBilingualTrans();
      });
      document.getElementById("lgmp-imm-prev-btn").addEventListener("click", function () {
        if (typeof window.__nativeMediaAction === "function") window.__nativeMediaAction("prev");
      });
      document.getElementById("lgmp-imm-play-btn").addEventListener("click", function () {
        if (typeof window.__nativeMediaAction === "function") window.__nativeMediaAction("toggle");
        setTimeout(syncImmUi, 40);
      });
      document.getElementById("lgmp-imm-next-btn").addEventListener("click", function () {
        if (typeof window.__nativeMediaAction === "function") window.__nativeMediaAction("next");
      });
      document.getElementById("lgmp-imm-eq-btn").addEventListener("click", function () {
        document.getElementById("sheet-toggle-eq-btn")?.click();
      });
      document.getElementById("lgmp-imm-queue-btn").addEventListener("click", function () {
        var qSh = document.getElementById("np-queue-sheet");
        if (qSh && qSh.classList.contains("open")) {
          document.getElementById("queue-close-btn")?.click();
        } else {
          document.getElementById("goto-lib-btn")?.click();
        }
      });

      // Immersive volume controls
      var immVolSlider = document.getElementById("lgmp-imm-vol-slider");
      immVolSlider.addEventListener("input", function () {
        var v = parseInt(immVolSlider.value || "88", 10);
        if (v > 0) _lastSavedVol = v;
        var realSlider = document.getElementById("np-volume-range");
        if (realSlider) {
          realSlider.value = String(v);
          realSlider.dispatchEvent(new Event("input", { bubbles: true }));
        }
        syncPcVolumeVisual(v);
      });
      document.getElementById("lgmp-imm-vol-btn").addEventListener("click", function () {
        var cur = parseInt(immVolSlider.value || "88", 10);
        var next = cur > 0 ? 0 : (_lastSavedVol > 0 ? _lastSavedVol : 80);
        immVolSlider.value = String(next);
        immVolSlider.dispatchEvent(new Event("input", { bubbles: true }));
        showImmOsdPill(next <= 0 ? "音量 · 已静音" : ("音量 · " + next + "%"));
      });

      // Immersive interactive seek bar
      var immSeekBar = document.getElementById("lgmp-imm-seek-bar");
      var immSeekFill = document.getElementById("lgmp-imm-seek-fill");
      var getImmDurMs = function () {
        if (_mediaDurMs > 0) return _mediaDurMs;
        var pt = document.getElementById("progress-track");
        var vm = pt ? parseFloat(pt.getAttribute("aria-valuemax") || "0") : 0;
        return vm > 0 ? vm * 1000 : 0;
      };
      var computeImmSeekRatio = function (clientX) {
        var r = immSeekBar.getBoundingClientRect();
        return Math.max(0, Math.min(1, (clientX - r.left) / Math.max(1, r.width)));
      };
      immSeekBar.addEventListener("pointerdown", function (e) {
        var dur = getImmDurMs();
        if (e.button !== 0 || dur <= 0) return;
        e.stopPropagation();
        _isSeekingImmBar = true;
        immSeekBar.classList.add("dragging");
        try { immSeekBar.setPointerCapture(e.pointerId); } catch (_) {}
        var ratio = computeImmSeekRatio(e.clientX);
        immSeekFill.style.width = (ratio * 100).toFixed(2) + "%";
        var curEl = document.getElementById("lgmp-imm-cur-time");
        if (curEl) curEl.textContent = fmtMs(ratio * dur);
      });
      immSeekBar.addEventListener("pointermove", function (e) {
        if (!_isSeekingImmBar) return;
        var dur = getImmDurMs();
        var ratio = computeImmSeekRatio(e.clientX);
        immSeekFill.style.width = (ratio * 100).toFixed(2) + "%";
        var curEl = document.getElementById("lgmp-imm-cur-time");
        if (curEl && dur > 0) curEl.textContent = fmtMs(ratio * dur);
      });
      var endImmSeek = function (e, commit) {
        if (!_isSeekingImmBar) return;
        _isSeekingImmBar = false;
        immSeekBar.classList.remove("dragging");
        var dur = getImmDurMs();
        if (commit && e && dur > 0 && typeof window.__nativeMediaAction === "function") {
          var ratio = computeImmSeekRatio(e.clientX);
          window.__nativeMediaAction("seek", Math.round(ratio * dur));
        }
        scheduleImmIdle();
      };
      immSeekBar.addEventListener("pointerup", function (e) { endImmSeek(e, true); });
      immSeekBar.addEventListener("pointercancel", function (e) { endImmSeek(e, false); });
      if (typeof _bindSeekTooltipFn === "function") {
        _bindSeekTooltipFn(immSeekBar, getImmDurMs);
      }
      if (typeof _bindVolumeWheelFn === "function") {
        _bindVolumeWheelFn(bottomDock.querySelector(".imm-vol-wrap"));
      }

      // Bottom player bar quick Immersive Mode button
      var pbImmBtn = document.getElementById("lgmp-pc-p-immersive");
      if (pbImmBtn) {
        pbImmBtn.addEventListener("click", function () {
          if (_immersiveActive) {
            setImmersiveActive(false, true);
          } else {
            if (npSheet.classList.contains("collapsed") || npSheet.classList.contains("sheet-hidden")) {
              document.getElementById("floating-mini-player")?.click();
              setTimeout(function () { setImmersiveActive(true); }, 55);
            } else {
              setImmersiveActive(true);
            }
          }
        });
      }

      // Upgrade low-res thumbnail URLs (e.g. NetEase 130y130, QQ 150x150, Kugou /150/) to sharp 800x800 HD for PC display!
      function upgradeProxiedCoverUrlToHd(src) {
        if (!src || typeof src !== "string") return src;
        try {
          var m = src.match(/\/__win\/img\?u=([^&]+)/);
          var raw = m ? decodeURIComponent(m[1]) : src;
          var upgraded = raw;
          if (/music\.126\.net/i.test(raw)) {
            if (/([?&])param=\d+y\d+/i.test(raw)) {
              upgraded = raw.replace(/([?&])param=\d+y\d+/i, "$1param=800y800");
            } else {
              upgraded = raw + (raw.indexOf("?") >= 0 ? "&" : "?") + "param=800y800";
            }
          } else if (/y\.gtimg\.cn/i.test(raw)) {
            upgraded = raw.replace(/T002R\d+x\d+/i, "T002R800x800");
          } else if (/kugou\.com/i.test(raw)) {
            upgraded = raw.replace(/\/stdmusic\/\d+\//i, "/stdmusic/400/").replace(/\{size\}/gi, "400");
          }
          if (upgraded !== raw) {
            return m ? ("/__win/img?u=" + encodeURIComponent(upgraded)) : toLocalImgProxy(upgraded);
          }
        } catch (_) {}
        return src;
      }

      var _hdCoverLoader = null;
      var _hdCoverSrcSig = "";
      function syncHdCoverIntoStageAndGl(srcArt) {
        if (!srcArt) return;
        var img = srcArt.querySelector("img");
        if (!img) {
          if (glEngine && glEngine.ready) glEngine.uploadCoverImage(null, "");
          return;
        }
        var rawSrc = img.getAttribute("src") || "";
        var hdSrc = upgradeProxiedCoverUrlToHd(rawSrc);
        if (hdSrc && hdSrc !== rawSrc) {
          img.setAttribute("src", hdSrc);
        }
        var finalSrc = hdSrc || rawSrc;
        if (!finalSrc) return;

        if (glEngine && glEngine.ready) {
          if (img.complete && img.naturalWidth > 0) {
            if (glEngine.uploadCoverImage(img, finalSrc)) {
              lineFlash = Math.max(lineFlash, 0.45);
            }
          } else if (_hdCoverSrcSig !== finalSrc) {
            _hdCoverSrcSig = finalSrc;
            _hdCoverLoader = new Image();
            _hdCoverLoader.onload = function () {
              if (glEngine && glEngine.ready) {
                if (glEngine.uploadCoverImage(_hdCoverLoader, finalSrc)) {
                  lineFlash = Math.max(lineFlash, 0.45);
                }
              }
            };
            _hdCoverLoader.src = finalSrc;
          }
        }
      }

      // Sync track info, hidden background palette extraction, cover-free HUD pill, Pure Visual title card & MV Lyric Director
      function syncImmUi() {
        try {
          var playingNow = isCurrentlyPlayingLive();
          document.body.classList.toggle("lgmp-imm-playing", playingNow);
          if (!playingNow) document.body.classList.remove("lgmp-imm-idle");

          // Keep reading hidden #cover-svg-art ONLY for WebGL2 harmonic jewel palette extraction (zero visible cover art on stage!)
          var srcArt = document.getElementById("cover-svg-art");
          syncHdCoverIntoStageAndGl(srcArt);

          var relMeta = readReliableTrackMeta();
          var titleText = relMeta.title;
          var artistText = relMeta.artist;
          var albumText = relMeta.album;

          var hudTrackTxt = document.getElementById("lgmp-imm-hud-track-text");
          var pillLabel = artistText ? (titleText + " · " + artistText) : titleText;
          if (hudTrackTxt && hudTrackTxt.textContent !== pillLabel) hudTrackTxt.textContent = pillLabel;

          var pureTitle = document.getElementById("lgmp-mv-pure-title");
          if (pureTitle && pureTitle.textContent !== titleText) pureTitle.textContent = titleText;
          var pureSub = document.getElementById("lgmp-mv-pure-sub");
          var pureSubStr = artistText + (albumText ? ("  ·  " + albumText) : "");
          if (pureSub && pureSub.textContent !== (pureSubStr || "LGMP")) pureSub.textContent = pureSubStr || "LGMP";

          syncCornerMetaDisplay(relMeta, _mvShowingCredits);
          syncImmOffsetPillUi();

          if (_immersiveActive) {
            var lyrSeg = document.querySelector('#np-stage-seg [data-npview="lyrics"]');
            if (lyrSeg && !lyrSeg.classList.contains("active")) lyrSeg.click();
            syncMvDirectorLine(false);
          }

          // Mirror Play/Pause icon
          var iPlay = document.getElementById("lgmp-imm-play-btn");
          if (iPlay && iPlay.dataset.playing !== String(playingNow)) {
            iPlay.dataset.playing = String(playingNow);
            iPlay.innerHTML = playingNow
              ? '<svg width="17" height="17" viewBox="0 0 24 24" fill="currentColor"><rect x="6" y="4" width="4.2" height="16" rx="1.4"/><rect x="13.8" y="4" width="4.2" height="16" rx="1.4"/></svg>'
              : '<svg width="17" height="17" viewBox="0 0 24 24" fill="currentColor" style="margin-left:2px;"><path d="M7.5 4.8c0-1.1 1.2-1.8 2.1-1.2l10.2 6.6c.9.6.9 1.9 0 2.4L9.6 19.2c-.9.6-2.1-.1-2.1-1.2V4.8z"/></svg>';
          }

          // Mirror Favorite heart
          var favIcon = document.getElementById("fav-icon");
          var iFav = document.getElementById("lgmp-imm-fav-btn");
          if (favIcon && iFav) {
            var f = (favIcon.getAttribute("fill") || "").toLowerCase();
            var liked = Boolean(f && f !== "none" && f !== "transparent");
            iFav.classList.toggle("active", liked);
            var fsvg = iFav.querySelector("svg");
            if (fsvg) {
              fsvg.setAttribute("fill", liked ? "#ff5d70" : "none");
              fsvg.setAttribute("stroke", liked ? "#ff5d70" : "currentColor");
            }
          }

          // Mirror Loop Mode button
          var modeBtn = document.getElementById("mode-btn");
          var iMode = document.getElementById("lgmp-imm-mode-btn");
          if (modeBtn && iMode && iMode.dataset.sig !== modeBtn.innerHTML) {
            iMode.innerHTML = modeBtn.innerHTML;
            iMode.dataset.sig = modeBtn.innerHTML;
            var msvg = iMode.querySelector("svg");
            if (msvg) { msvg.setAttribute("width", "17"); msvg.setAttribute("height", "17"); }
            iMode.title = modeBtn.title || "循环模式";
          }

          // Mirror Romaji & Translation chips
          var srcRoma = document.getElementById("toggle-romalrc-btn");
          var dstRoma = document.getElementById("lgmp-imm-roma-btn");
          if (srcRoma && dstRoma) {
            dstRoma.style.display = srcRoma.style.display !== "none" ? "" : "none";
            dstRoma.classList.toggle("active", srcRoma.classList.contains("active"));
          }
          var srcTrans = document.getElementById("toggle-tlyric-btn");
          var dstTrans = document.getElementById("lgmp-imm-trans-btn");
          if (srcTrans && dstTrans) {
            dstTrans.style.display = srcTrans.style.display !== "none" ? "" : "none";
            dstTrans.classList.toggle("active", srcTrans.classList.contains("active"));
          }

          var pbImm = document.getElementById("lgmp-pc-p-immersive");
          if (pbImm) pbImm.classList.toggle("active", _immersiveActive);
          syncImmStyleSelectorUi();
          syncPcSpatialDspVisuals();
        } catch (_) {}
      }
      _immSyncUiHook = syncImmUi;

      // ==================== Hardware-Accelerated WebGL2 3D Cinema & Glyph-Particle Loop ====================
      var glEngine = null;
      var freqRaw = new Uint8Array(256);
      var timeRaw = new Uint8Array(512);
      var fftSmooth256 = new Float32Array(256);
      var fftPeak256 = new Float32Array(256);
      var timeSmooth256 = new Float32Array(256);
      for (var initT = 0; initT < 256; initT++) timeSmooth256[initT] = 128;

      var logLut = new Int32Array(256);
      for (var li = 0; li < 256; li++) {
        logLut[li] = Math.min(254, Math.max(1, Math.floor(1 * Math.pow(172, li / 255))));
      }

      var curCols = [
        [240, 88, 124],
        [98, 134, 242],
        [255, 186, 136],
        [44, 52, 92]
      ];
      var lastTs = 0;
      var phase = 0;
      var bassE = 0, midE = 0, highE = 0, rmsE = 0, beatE = 0, prevBass = 0;
      // Studio-grade Sub-Bass Kick Onset, Snare Snap, Groove Sway & Adaptive Chorus Climax State
      var kickEnv = 0, kickSmooth = 0, snareEnv = 0, snareSmooth = 0, climaxEnv = 0;
      // OriginOS Damped-Spring Liquid Tide & Dual-Flank Wave State (smooth liquid wave physics, zero twitch!)
      var waveTidePos = 0.16, waveTideVel = 0;
      var waveLeftPos = 0.16, waveLeftVel = 0;
      var waveRightPos = 0.16, waveRightVel = 0;
      var waveSloshPos = 0.0, waveSloshVel = 0;
      var rollingFlux = 0.02, prevKickRaw = 0, prevSnareRaw = 0;
      var fastSubFloor = 0.12, fastSnareFloor = 0.10;
      var lastKickMs = 0, lastSnareMs = 0;
      var beatPolarity = 1, grooveSwing = 0, grooveSwingTarget = 0;
      var beatDensity = 0, macroE = 0.40, songFloorE = 0.44, songPeakE = 0.78;
      var silentFrameCount = 0;
      var coverCheckTick = 0;

      function ensureGlEngine() {
        if (glEngine) return glEngine;
        if (typeof window.LgmpImmersiveGL === "function") {
          glEngine = new window.LgmpImmersiveGL(immCanvas);
        }
        return glEngine;
      }

      function rgbToHsl(r, g, b) {
        r /= 255; g /= 255; b /= 255;
        var max = Math.max(r, g, b), min = Math.min(r, g, b);
        var h = 0, s = 0, l = (max + min) * 0.5;
        if (max !== min) {
          var d = max - min;
          s = l > 0.5 ? d / (2 - max - min) : d / (max + min);
          if (max === r) h = ((g - b) / d + (g < b ? 6 : 0)) * 60;
          else if (max === g) h = ((b - r) / d + 2) * 60;
          else h = ((r - g) / d + 4) * 60;
        }
        return [h, s, l];
      }

      function hslToRgb(h, s, l) {
        h = ((h % 360) + 360) % 360;
        var c = (1 - Math.abs(2 * l - 1)) * s;
        var x = c * (1 - Math.abs(((h / 60) % 2) - 1));
        var m = l - c * 0.5;
        var r = 0, g = 0, b = 0;
        if (h < 60) { r = c; g = x; }
        else if (h < 120) { r = x; g = c; }
        else if (h < 180) { g = c; b = x; }
        else if (h < 240) { g = x; b = c; }
        else if (h < 300) { r = x; b = c; }
        else { r = c; b = x; }
        return [Math.round((r + m) * 255), Math.round((g + m) * 255), Math.round((b + m) * 255)];
      }

      function tuneJewelColor(rgb, satMin, satMax, lumTarget) {
        var hsl = rgbToHsl(rgb[0], rgb[1], rgb[2]);
        if (hsl[1] < 0.08) return hslToRgb(222, 0.16, lumTarget);
        var s = Math.max(satMin, Math.min(satMax, hsl[1] * 1.18));
        var l = hsl[2] * 0.18 + lumTarget * 0.82;
        return hslToRgb(hsl[0], s, l);
      }

      function resizeGlCanvas() {
        var dpr = Math.min(1.25, window.devicePixelRatio || 1);
        var w = Math.max(320, Math.round(npSheet.clientWidth * dpr));
        var h = Math.max(240, Math.round(npSheet.clientHeight * dpr));
        if (immCanvas.width !== w || immCanvas.height !== h) {
          immCanvas.width = w;
          immCanvas.height = h;
        }
      }

      function sampleAudioToGpu(dt, nowMs, snap) {
        var isPlaying = Boolean(snap && snap.isPlaying);
        var hasFft = false;
        var tel = window.__lgmpAudioTelemetry;
        if (isPlaying && tel && typeof tel.readSpectrum === "function") {
          if (tel.readSpectrum(freqRaw, timeRaw)) {
            var sum = 0;
            for (var k = 1; k < 48; k++) sum += freqRaw[k];
            if (sum > 8) {
              hasFft = true;
              silentFrameCount = 0;
            } else {
              silentFrameCount++;
            }
          }
        }

        var rawBass = 0, rawMid = 0, rawHigh = 0;
        var instSubKick = 0, instSnareBand = 0, instVocalBand = 0, instAirBand = 0;
        var atk = 1 - Math.exp(-dt * 22.0);
        var rel = 1 - Math.exp(-dt * 7.2);

        if (isPlaying && hasFft) {
          // Direct un-smeared raw FFT bin inspection (93.75 Hz / bin at 48kHz, fftSize=512):
          // Bins 0..2 = 0..280Hz Sub-Bass & Kick Drum Punch
          instSubKick = (freqRaw[0] * 0.35 + freqRaw[1] * 0.42 + freqRaw[2] * 0.23) / 255;
          // Bins 4..16 = 375..1500Hz Vocal & Instrument Core
          var vSum = 0;
          for (var vb = 4; vb <= 16; vb++) vSum += freqRaw[vb];
          instVocalBand = vSum / (13 * 255);
          // Bins 17..48 = 1.6..4.5kHz Snare Crack, Plucks & Vocal Belting Presence
          var sSum = 0;
          for (var sb = 17; sb <= 48; sb++) sSum += freqRaw[sb];
          instSnareBand = sSum / (32 * 255);
          // Bins 49..120 = 4.6..11.2kHz Hi-Hats, Crash Cymbals & Chorus Air
          var aSum = 0;
          for (var ab = 49; ab <= 120; ab++) aSum += freqRaw[ab];
          instAirBand = aSum / (72 * 255);

          for (var i = 0; i < 256; i++) {
            var bin = logLut[i];
            var rawVal = (freqRaw[bin] + freqRaw[Math.min(255, bin + 1)]) * (0.5 / 255);
            var lift = 0.88 + (i / 255) * 0.56;
            var target = Math.min(1, Math.pow(rawVal * lift, 1.12));
            var cur = fftSmooth256[i];
            fftSmooth256[i] = cur + (target - cur) * (target > cur ? atk : rel);
            if (fftSmooth256[i] > fftPeak256[i]) fftPeak256[i] = fftSmooth256[i];
            else fftPeak256[i] = Math.max(fftSmooth256[i], fftPeak256[i] - dt * 0.28);

            var tSample = timeRaw[i * 2];
            timeSmooth256[i] += (tSample - timeSmooth256[i]) * (1 - Math.exp(-dt * 28.0));

            if (i < 42) rawBass += fftSmooth256[i];
            else if (i < 136) rawMid += fftSmooth256[i];
            else rawHigh += fftSmooth256[i];
          }
          rawBass /= 42;
          rawMid /= 94;
          rawHigh /= 120;
        } else if (isPlaying && silentFrameCount > 16) {
          var bpm = (snap && snap.bpm) || 108;
          var tSec = nowMs * 0.001;
          var kick = Math.pow(Math.max(0, Math.cos(tSec * (bpm / 60) * Math.PI)), 10);
          var snareSim = Math.pow(Math.max(0, Math.sin(tSec * (bpm / 60) * Math.PI)), 14);
          for (var fi = 0; fi < 256; fi++) {
            var u = fi / 255;
            var env = Math.exp(-Math.pow((u - 0.16) * 2.5, 2)) * (0.24 + kick * 0.52)
              + Math.exp(-Math.pow((u - 0.50) * 3.0, 2)) * (0.18 + snareSim * 0.34);
            fftSmooth256[fi] += (Math.min(0.92, Math.max(0, env)) - fftSmooth256[fi]) * rel;
            fftPeak256[fi] = Math.max(fftSmooth256[fi], fftPeak256[fi] - dt * 0.24);
          }
          rawBass = 0.20 + kick * 0.56;
          rawMid = 0.22 + snareSim * 0.28;
          rawHigh = 0.16 + snareSim * 0.20;
          instSubKick = rawBass;
          instVocalBand = rawMid;
          instSnareBand = rawMid;
          instAirBand = rawHigh;
        } else {
          for (var ri = 0; ri < 256; ri++) {
            fftSmooth256[ri] *= Math.exp(-dt * 5.2);
            fftPeak256[ri] *= Math.exp(-dt * 3.8);
            timeSmooth256[ri] += (128 - timeSmooth256[ri]) * (1 - Math.exp(-dt * 8.0));
          }
        }

        // 1. Sub-Bass Kick Drum Onset -> Smooth Optical Breath Envelope (220ms refractory + 80ms rounded attack, ZERO sharp snap!)
        var subFlux = instSubKick - fastSubFloor;
        fastSubFloor += (instSubKick - fastSubFloor) * (1 - Math.exp(-dt * (instSubKick < fastSubFloor ? 5.5 : 2.1)));
        if (isPlaying && subFlux > 0.062 && instSubKick > 0.18 && (nowMs - lastKickMs) > 220) {
          lastKickMs = nowMs;
          var kStr = Math.min(1.0, 0.38 + subFlux * 3.8);
          kickEnv = Math.max(kickEnv, kStr);
          beatDensity = Math.min(1.6, beatDensity + 0.30 * kStr);
        }
        kickEnv *= Math.exp(-dt * 5.2);
        if (kickEnv < 0.003) kickEnv = 0;
        // Rounded 80ms attack / 380ms decay so optical light breathes like warm glass rather than flickering!
        kickSmooth += (kickEnv - kickSmooth) * (1 - Math.exp(-dt * (kickEnv > kickSmooth ? 12.0 : 4.2)));

        // 2. Snare / Presence Envelope (rounded optical sheen)
        var snareFlux = instSnareBand - fastSnareFloor;
        fastSnareFloor += (instSnareBand - fastSnareFloor) * (1 - Math.exp(-dt * (instSnareBand < fastSnareFloor ? 6.0 : 2.4)));
        if (isPlaying && snareFlux > 0.050 && instSnareBand > 0.13 && (nowMs - lastSnareMs) > 200) {
          lastSnareMs = nowMs;
          snareEnv = Math.min(1.0, Math.max(snareEnv, 0.32 + snareFlux * 4.0));
          beatDensity = Math.min(1.6, beatDensity + 0.16);
        }
        snareEnv *= Math.exp(-dt * 6.0);
        if (snareEnv < 0.003) snareEnv = 0;
        snareSmooth += (snareEnv - snareSmooth) * (1 - Math.exp(-dt * (snareEnv > snareSmooth ? 12.0 : 4.5)));

        beatDensity *= Math.exp(-dt * 0.52);
        grooveSwingTarget *= Math.exp(-dt * 2.6);
        grooveSwing += (grooveSwingTarget - grooveSwing) * (1 - Math.exp(-dt * 10.5));

        // OriginOS Damped-Spring Liquid Tide & Dual-Flank Wave Physics (Kick -> Left Wave rises; Snare/Vocal -> Right Wave rises!)
        var dK = Math.max(0, instSubKick - prevKickRaw);
        var dS = Math.max(0, instSnareBand - prevSnareRaw);
        prevKickRaw = instSubKick;
        prevSnareRaw = instSnareBand;
        var instFlux = dK * 1.45 + dS * 0.75;
        rollingFlux += (instFlux - rollingFlux) * Math.min(1, dt * 3.2);
        var onsetOver = instFlux - (rollingFlux * 1.32 + 0.018);

        if (isPlaying && onsetOver > 0) {
          var imp = Math.min(1.0, onsetOver * 5.2);
          if (imp > 0.12) {
            var kickDom = dK >= dS * 0.85;
            waveTideVel += imp * (1.8 + climaxEnv * 1.4);
            if (kickDom) {
              waveLeftVel += imp * (3.1 + climaxEnv * 1.2);
              waveRightVel += imp * 0.85;
              waveSloshVel -= imp * 2.5;
            } else {
              waveRightVel += imp * (3.0 + climaxEnv * 1.2);
              waveLeftVel += imp * 0.85;
              waveSloshVel += imp * 2.5;
            }
          }
        }

        function stepWaveSpring(pos, vel, target, omega, zeta) {
          var sDt = Math.min(0.034, dt);
          var f = omega * omega * (target - pos) - 2 * zeta * omega * vel;
          var nv = vel + f * sDt;
          var np = pos + nv * sDt;
          if (np < 0) { np = 0; if (nv < 0) nv *= -0.25; }
          if (np > 1.30) { np = 1.30; if (nv > 0) nv *= 0.30; }
          return [np, nv];
        }

        var slowW = Math.sin(phase * 0.75);
        var counterW = Math.cos(phase * 0.68);
        var baseIdle = isPlaying ? (0.12 + climaxEnv * 0.38) : 0.10;
        var tideTarget = baseIdle + bassE * (0.28 + climaxEnv * 0.38) + rmsE * 0.16;
        var leftTarget = baseIdle * 1.05 + bassE * (0.36 + climaxEnv * 0.36) + Math.max(0, -slowW) * (isPlaying ? 0.16 : 0.03);
        var rightTarget = baseIdle * 0.95 + midE * (0.34 + climaxEnv * 0.36) + highE * 0.18 + Math.max(0, counterW) * (isPlaying ? 0.16 : 0.03);
        var sloshTarget = isPlaying ? ((midE - bassE) * 0.45 + slowW * 0.34) : 0.0;

        var resT = stepWaveSpring(waveTidePos, waveTideVel, tideTarget, 13.5, 0.72);
        waveTidePos = resT[0]; waveTideVel = resT[1];
        var resL = stepWaveSpring(waveLeftPos, waveLeftVel, leftTarget, 14.5, 0.68);
        waveLeftPos = resL[0]; waveLeftVel = resL[1];
        var resR = stepWaveSpring(waveRightPos, waveRightVel, rightTarget, 13.6, 0.70);
        waveRightPos = resR[0]; waveRightVel = resR[1];
        var slDt = Math.min(0.034, dt);
        var slF = 11.5 * 11.5 * (sloshTarget - waveSloshPos) - 2 * 0.74 * 11.5 * waveSloshVel;
        waveSloshVel += slF * slDt;
        waveSloshPos = Math.max(-1, Math.min(1, waveSloshPos + waveSloshVel * slDt));
        beatE = Math.max(beatE * Math.exp(-dt * 5.0), kickSmooth * 0.82);
        bassE += (rawBass - bassE) * (1 - Math.exp(-dt * 12));
        midE += (rawMid - midE) * (1 - Math.exp(-dt * 10));
        highE += (rawHigh - highE) * (1 - Math.exp(-dt * 11));
        rmsE = bassE * 0.46 + midE * 0.38 + highE * 0.16;

        // 3. Adaptive Verse -> Pre-Chorus -> Chorus Climax Section Detector (Verse: 0.05..0.24 -> Chorus: 0.75..0.96!)
        if (isPlaying) {
          // Full-band chorus signature: requires simultaneous sub-bass weight + vocal belt + snare/cymbal air!
          var fullBandComposite = instSubKick * 0.30 + instVocalBand * 0.26 + instSnareBand * 0.24 + instAirBand * 0.20;
          var chorusSynergy = Math.max(0, (instSubKick - 0.34) * (instSnareBand + instAirBand - 0.40));
          var fullSpectrumBonus = Math.min(0.20, Math.sqrt(chorusSynergy) * 0.46);
          var instSectionE = fullBandComposite + fullSpectrumBonus;
          macroE += (instSectionE - macroE) * (1 - Math.exp(-dt * 1.10));

          // Track song's quiet verse floor & loud chorus ceiling across true WebAudio AnalyserNode dynamic range (0.24..0.86)
          if (macroE < songFloorE) {
            songFloorE += (macroE - songFloorE) * (1 - Math.exp(-dt * 0.90));
          } else {
            // In opening verse lines, adapt verse floor faster so Verse 1 establishes a calm baseline instead of looking like a climax
            var upFloorRate = (_mvVocalSceneNum <= 4 && !_mvLineIsRepeatHook) ? 0.22 : 0.055;
            songFloorE += (macroE - songFloorE) * (1 - Math.exp(-dt * upFloorRate));
          }
          songFloorE = Math.max(0.24, Math.min(0.62, songFloorE));

          if (macroE > songPeakE) {
            songPeakE += (macroE - songPeakE) * (1 - Math.exp(-dt * 1.45));
          } else {
            songPeakE += (Math.max(0.70, songFloorE + 0.25) - songPeakE) * (1 - Math.exp(-dt * 0.022));
          }
          var dynSpan = Math.max(0.24, songPeakE - songFloorE);
          var normLoud = Math.max(0, Math.min(1, (macroE - songFloorE) / dynSpan));

          // Combine normalized loudness + percussive beat drive + high-air chorus density + repeated chorus lyric hook cue
          var airDrive = Math.max(0, Math.min(1, (instSnareBand * 0.55 + instAirBand * 0.85 - 0.24) / 0.34));
          var rawClimaxTarget = 0.06
            + normLoud * 0.56
            + airDrive * 0.16
            + Math.min(1, beatDensity * 0.68) * 0.14
            + (_mvLineIsRepeatHook ? 0.14 : 0.0);

          // Keep opening solo verse calm unless full-band drums + high air genuinely explode
          if (_mvVocalSceneNum >= 1 && _mvVocalSceneNum <= 4 && !_mvLineIsRepeatHook && airDrive < 0.52) {
            rawClimaxTarget = Math.min(rawClimaxTarget, 0.24);
          }

          rawClimaxTarget = Math.max(0.05, Math.min(0.97, rawClimaxTarget));
          var shapedClimax = rawClimaxTarget * rawClimaxTarget * (3.0 - 2.0 * rawClimaxTarget);
          shapedClimax = Math.max(0.05, Math.min(0.96, shapedClimax));
          var cRate = shapedClimax > climaxEnv ? 0.95 : 0.52;
          climaxEnv += (shapedClimax - climaxEnv) * (1 - Math.exp(-dt * cRate));
        } else {
          climaxEnv *= Math.exp(-dt * 1.4);
          kickSmooth *= Math.exp(-dt * 4.0);
          snareSmooth *= Math.exp(-dt * 4.0);
        }
      }

      function tickImmersive(nowMs) {
        _immRafId = 0;
        if (!_immersiveActive || document.hidden) {
          lastTs = 0;
          return;
        }
        var dt = lastTs > 0 ? Math.min(0.05, Math.max(0.004, (nowMs - lastTs) * 0.001)) : 0.016;
        lastTs = nowMs;

        resizeGlCanvas();

        var tel = window.__lgmpAudioTelemetry;
        var snap = tel && typeof tel.getSnapshot === "function" ? tel.getSnapshot() : { isPlaying: isCurrentlyPlayingLive() };

        // Smooth chromatic cross-fade: prefer vibrant canvas-extracted jewel palette (avoids white-cover gray mud!)
        var engNow = ensureGlEngine();
        var extPal = engNow && engNow.extractedPalette;
        var targetCols = extPal
          ? [extPal.c0, extPal.c1, extPal.c2, extPal.deep]
          : ((snap && snap.targetColors && snap.targetColors.length >= 4) ? snap.targetColors : (snap && snap.colors));
        if (targetCols && targetCols.length >= 4) {
          var cStep = 1 - Math.exp(-dt * 3.0);
          for (var ci = 0; ci < 4; ci++) {
            for (var ch = 0; ch < 3; ch++) {
              curCols[ci][ch] += (targetCols[ci][ch] - curCols[ci][ch]) * cStep;
            }
          }
        }

        var cPri = extPal ? curCols[0] : tuneJewelColor(curCols[0], 0.62, 0.94, 0.56);
        var cSec = extPal ? curCols[1] : tuneJewelColor(curCols[1], 0.56, 0.90, 0.48);
        var cHi = extPal ? curCols[2] : tuneJewelColor(curCols[2], 0.64, 0.96, 0.66);
        var cDeep = extPal ? curCols[3] : tuneJewelColor(curCols[3], 0.50, 0.80, 0.18);

        // Smoothly damp mouse 3D camera orbit, optical spotlight focus & Z-axis MV camera propulsion
        var mStep = 1 - Math.exp(-dt * 4.8);
        mouseX += (mouseTargetX - mouseX) * mStep;
        mouseY += (mouseTargetY - mouseY) * mStep;

        var reducedMotion = Boolean(_immMotionPaused || (window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches));
        if (!reducedMotion) {
          sampleAudioToGpu(dt, nowMs, snap);
          phase += dt * (snap.isPlaying ? (0.42 + rmsE * 0.80 + climaxEnv * 0.72 + kickSmooth * 0.25) : 0.12);
        } else {
          bassE *= 0.92; midE *= 0.92; highE *= 0.92; beatE *= 0.88; rmsE *= 0.92;
          kickEnv *= 0.85; kickSmooth *= 0.85; snareEnv *= 0.85; snareSmooth *= 0.85; climaxEnv *= 0.90;
        }

        var lyrPayload = (tel && typeof tel.getActiveLyricsPayload === "function")
          ? tel.getActiveLyricsPayload()
          : null;
        if (lyrPayload && typeof lyrPayload.offsetSec === "number") {
          syncImmOffsetPillUi(lyrPayload.offsetSec);
        }
        var curExactSec = (lyrPayload && typeof lyrPayload.exactTimeSec === "number" && isFinite(lyrPayload.exactTimeSec))
          ? lyrPayload.exactTimeSec
          : undefined;
        syncMvDirectorLine(false, lyrPayload);
        updateMvChoreographyFrame(dt, nowMs, snap, cHi, reducedMotion, curExactSec);

        var fStep = 1 - Math.exp(-dt * 9.5);
        focusUvX += (focusTargetUvX - focusUvX) * fStep;
        focusUvY += (focusTargetUvY - focusUvY) * fStep;

        var camVelZ = 0;
        if (!reducedMotion) {
          camVelZ = (snap.isPlaying ? (0.20 + bassE * 0.45 + climaxEnv * 0.65 + kickSmooth * 0.40) : 0.06) + camImpulseZ * 1.50;
          camZ += camVelZ * dt;
          camImpulseZ *= Math.exp(-dt * 4.2);
          if (camImpulseZ < 0.002) camImpulseZ = 0;
          if (rippleAge < 1.2) {
            rippleAge += dt * 0.72;
          }
        } else {
          rippleStr = 0;
        }
        lineFlash *= Math.exp(-dt * 3.8);
        if (lineFlash < 0.002) lineFlash = 0;

        // Sync harmonic glow & iridescent vocal wavefront crest variables only when palette RGB actually shifts
        var hiR = Math.round(cHi[0] / 3) * 3, hiG = Math.round(cHi[1] / 3) * 3, hiB = Math.round(cHi[2] / 3) * 3;
        var prR = Math.round(cPri[0] / 3) * 3, prG = Math.round(cPri[1] / 3) * 3, prB = Math.round(cPri[2] / 3) * 3;
        var crR = Math.min(255, Math.round(hiR * 0.28 + 255 * 0.72));
        var crG = Math.min(255, Math.round(hiG * 0.28 + 255 * 0.72));
        var crB = Math.min(255, Math.round(hiB * 0.28 + 255 * 0.72));
        var glowSig = hiR + "," + hiG + "," + hiB + "|" + prR + "," + prG + "," + prB;
        if (glowSig !== _lastImmGlowSig) {
          _lastImmGlowSig = glowSig;
          npSheet.style.setProperty("--imm-accent", "rgb(" + hiR + "," + hiG + "," + hiB + ")");
          npSheet.style.setProperty("--imm-wave-crest", "rgb(" + crR + "," + crG + "," + crB + ")");
          npSheet.style.setProperty("--imm-cover-halo", "rgba(" + prR + "," + prG + "," + prB + ",0.42)");
          npSheet.style.setProperty("--imm-lyric-glow", "rgba(" + hiR + "," + hiG + "," + hiB + ",0.52)");
        }

        var cursorTarget = (!reducedMotion && nowMs < cursorActiveUntil) ? 1.0 : 0.0;
        cursorSmoothStr += (cursorTarget - cursorSmoothStr) * (1 - Math.exp(-dt * 7.5));
        var swirlTarget = (!reducedMotion && snap.isPlaying) ? (0.55 + rmsE * 0.65 + lineFlash * 0.5) : 0.0;
        swirlStrSmooth += (swirlTarget - swirlStrSmooth) * (1 - Math.exp(-dt * 5.0));

        var eng = ensureGlEngine();
        if (eng && eng.ready) {
          if (coverCheckTick++ > 18) {
            coverCheckTick = 0;
            syncHdCoverIntoStageAndGl(document.getElementById("cover-svg-art"));
          }

          var aspect = immCanvas.width / Math.max(1, immCanvas.height);
          var cursorWorldX = (cursorUvX * 2.0 - 1.0) * aspect;
          var cursorWorldY = cursorUvY * 2.0 - 1.0;
          var swirlWorldX = (focusUvX * 2.0 - 1.0) * aspect;
          var swirlWorldY = focusUvY * 2.0 - 1.0;
          var sw = Math.max(640, npSheet.clientWidth || window.innerWidth || 1440);
          var sh = Math.max(420, npSheet.clientHeight || window.innerHeight || 900);
          var camPose = reducedMotion
            ? { x: 0, y: 0, z: 0, roll: 0, vx: 0, vy: 0, vz: 0 }
            : {
                x: (_mvWorldCamBaseX + rigX) / sw,
                y: -(_mvWorldCamBaseY + rigY) / sh,
                z: (_mvWorldCamBaseZ + rigZ) / 600,
                roll: (_mvWorldCamBaseRz + rigRz) * Math.PI / 180,
                vx: rigVx / sw,
                vy: -rigVy / sh,
                vz: rigVz / 600
              };

          syncOccluderMaskToGl(eng);

          _glSceneWeightsParam[0] = _glSceneWeightsParam.x = _mvSceneW0;
          _glSceneWeightsParam[1] = _glSceneWeightsParam.y = _mvSceneW1;
          _glSceneWeightsParam[2] = _glSceneWeightsParam.z = _mvSceneW2;
          _glSceneWeightsParam[3] = _glSceneWeightsParam.w = _mvSceneW3;

          _glLightPosParam[0] = _glLightPosParam.x = _mvLightUvX;
          _glLightPosParam[1] = _glLightPosParam.y = _mvLightUvY;

          _glShutterPoseParam[0] = _glShutterPoseParam.x = _mvShutterDir;
          _glShutterPoseParam[1] = _glShutterPoseParam.y = _mvShutterOpenSmooth;

          eng.uploadAudioData(fftSmooth256, fftPeak256, timeSmooth256);
          eng.render({
            width: immCanvas.width,
            height: immCanvas.height,
            dt: dt,
            timeSec: nowMs * 0.001,
            phase: phase,
            camZ: camZ,
            camVelZ: camVelZ,
            camPose: camPose,
            bass: bassE,
            mid: midE,
            high: highE,
            rms: rmsE,
            beat: beatE,
            kick: kickSmooth,
            snare: snareSmooth,
            climax: climaxEnv,
            tidePos: waveTidePos,
            leftWavePos: waveLeftPos,
            rightWavePos: waveRightPos,
            sloshPos: waveSloshPos,
            lineFlash: lineFlash,
            mouseX: reducedMotion ? 0 : mouseX,
            mouseY: reducedMotion ? 0 : mouseY,
            focusUvX: focusUvX,
            focusUvY: focusUvY,
            occluderActive: _occluderActiveNow ? 1.0 : 0.0,
            sceneWeights: _glSceneWeightsParam,
            lightPos: _glLightPosParam,
            lightPosX: _mvLightUvX,
            lightPosY: _mvLightUvY,
            portalZoom: _mvPortalZoom,
            shutterPose: _glShutterPoseParam,
            shutterDir: _mvShutterDir,
            shutterOpen: _mvShutterOpenSmooth,
            rippleX: rippleX,
            rippleY: rippleY,
            rippleAge: rippleAge,
            rippleStr: rippleStr,
            cursorWorldX: cursorWorldX,
            cursorWorldY: cursorWorldY,
            cursorStr: cursorSmoothStr,
            swirlWorldX: swirlWorldX,
            swirlWorldY: swirlWorldY,
            swirlStr: swirlStrSmooth,
            motionPaused: reducedMotion,
            c0: cPri,
            c1: cSec,
            c2: cHi,
            cDeep: cDeep,
            gpuLyrics: {
              enabled: false,
              vocalEnergy: _mvVocalEnergySmooth,
              holdEnv: _mvCurrentHoldEnv
            }
          });
        }

        _immRafId = requestAnimationFrame(tickImmersive);
      }

      function setImmersiveActive(enable, exitFullscreenIfNeeded) {
        enable = Boolean(enable);
        if (enable && !document.body.classList.contains("lgmp-pc-mode")) return;
        if (_immersiveActive === enable) return;
        _immersiveActive = enable;

        if (enable) {
          var lyrBtn = document.querySelector('#np-stage-seg [data-npview="lyrics"]');
          if (lyrBtn && !lyrBtn.classList.contains("active")) {
            lyrBtn.click();
          }
          document.body.classList.add("lgmp-pc-immersive");
          document.body.classList.remove("lgmp-imm-idle");
          document.body.classList.toggle("lgmp-imm-pure", _immPureVisual);
          postHost({ type: "immersiveChanged", active: true });
          ensureGlEngine();

          _mvActiveRowIdx = -999;
          _mvActiveRowEl = null;
          _mvActiveLyricsRef = null;
          _mvActiveLineRef = null;
          _mvActiveLineWordsRef = null;
          _mvActiveLineWordsLen = 0;
          _mvActiveLineTrans = "";
          _lastSyncPillTenths = -9999;
          _mvShowingCredits = false;
          _mvCreditsHoldExitSec = NaN;
          _mvCreditsHoldExitPerfMs = 0;
          _mvClockLastRawSec = -1;
          _mvVocalEnergySmooth = 0;
          _mvCurrentHoldEnv = 0;
          _mvBeats = [];
          _mvFocusedBeatIdx = -1;
          _mvRigZoom = 1.0;
          _mvRigVzoom = 0.0;
          _mvLastBlueprintMode = -1;
          _mvSceneMode = 0;
          _mvLastSceneMode = -1;
          _mvScenesSincePortal = 2;
          _mvPortalZoom = 1.0;
          _mvPortalLayoutCache = null;
          _mvSceneW0 = 1.0; _mvSceneW1 = 0.0; _mvSceneW2 = 0.0; _mvSceneW3 = 0.0;
          _mvWorldCamBaseX = 0; _mvWorldCamBaseY = 0; _mvWorldCamBaseZ = 0; _mvWorldCamBaseRz = 0;
          _mvCutTransPerfMs = 0;
          _mvRoamStepIdx = 0;
          _mvPrevLineWasClimax = false;
          _mvSoloCutMode = false;
          _mvLastLineWasSoloCut = false;
          _mvLinesSinceStamp = 2;
          _mvHeroPullbackPerfMs = 0;
          _mvMeasureRuleEl = null;
          clearMvTrailHistory();
          _occluderActiveNow = false;
          _occluderWasUploadedActive = true;
          _mvMemActive = false;
          if (mvMemoryEl) { mvMemoryEl.innerHTML = ""; mvMemoryEl.style.opacity = "0"; }
          syncMvShotEnergyVars(0, 0, 1.0, true);
          syncMvMeasureRuleProg(0, true);
          syncImmOffsetPillUi();
          syncCinemaTransDisplay();
          syncPcThemeChrome(false);
          applyHostStateToButtons();
          syncImmUi();
          syncMvDirectorLine(true);
          syncSeekProgress();

          // Observe active lyric line switches & async verbatim YRC/KRC DOM upgrades (filtering out any .yrc-word class noise!)
          var lyrStage = document.getElementById("lyrics-scroll-stage");
          if (lyrStage && !_lyrMvObserver) {
            _lyrMvObserver = new MutationObserver(function (records) {
              for (var ri = 0; ri < records.length; ri++) {
                var rec = records[ri];
                var tgt = rec.target;
                if (rec.type === "childList") {
                  if (!tgt || !tgt.classList || !tgt.classList.contains("yrc-word")) {
                    syncMvDirectorLine(false);
                    return;
                  }
                } else if (tgt && tgt.classList && tgt.classList.contains("lyric-row")) {
                  syncMvDirectorLine(false);
                  return;
                }
              }
            });
            _lyrMvObserver.observe(lyrStage, { childList: true, subtree: true, attributes: true, attributeFilter: ["class"] });
          }

          if (window.__lgmpAudioTelemetry && typeof window.__lgmpAudioTelemetry.setImmersiveActive === "function") {
            window.__lgmpAudioTelemetry.setImmersiveActive(true);
          }
          lastTs = 0;
          coverCheckTick = 99;
          camImpulseZ = 0.95;
          lineFlash = 0.65;
          rigX = 0; rigY = -10; rigZ = -90;
          rigRx = -4; rigRy = 0; rigRz = 0;
          rigVx = 0; rigVy = 0; rigVz = 135;
          rigVrx = 0; rigVry = 0; rigVrz = 0;
          vocalBrushInit = false;
          if (!_immRafId) _immRafId = requestAnimationFrame(tickImmersive);
          scheduleImmIdle();
        } else {
          document.body.classList.remove("lgmp-pc-immersive", "lgmp-imm-idle", "lgmp-imm-playing", "lgmp-imm-pure");
          postHost({ type: "immersiveChanged", active: false });
          setStyleMenuOpen(false);
          if (_immLetterboxEl) _immLetterboxEl.classList.remove("is-active");
          if (_immOsdTimer) { clearTimeout(_immOsdTimer); _immOsdTimer = null; }
          if (immOsdPill) immOsdPill.classList.remove("show", "visible", "active");
          if (mvStage) mvStage.removeAttribute("data-gpu-lyrics");
          if (mvShotEl) {
            mvShotEl.removeAttribute("data-gpu-lyrics");
            mvShotEl.removeAttribute("data-scene");
          }
          if (glEngine && glEngine.ready && typeof glEngine.updateOccluderMask === "function") {
            glEngine.updateOccluderMask(null, false);
          }
          _occluderActiveNow = false;
          _occluderWasUploadedActive = false;
          _mvSoloCutMode = false;
          _mvForcedInterludeRemSec = null;
          syncInterludeDotsUi(false, 0, 0);
          _mvMeasureRuleEl = null;
          clearMvTrailHistory();
          syncMvMeasureRuleProg(0, true);
          _mvMemActive = false;
          if (mvMemoryEl) { mvMemoryEl.innerHTML = ""; mvMemoryEl.style.opacity = "0"; }
          if (mvOutgoingEl) { mvOutgoingEl.classList.remove("animating"); mvOutgoingEl.innerHTML = ""; }
          if (mvCinemaTransEl) mvCinemaTransEl.textContent = "";
          if (_immIdleTimer) { clearTimeout(_immIdleTimer); _immIdleTimer = null; }
          if (_mvCharCenterTimer) { clearTimeout(_mvCharCenterTimer); _mvCharCenterTimer = null; }
          if (_mvCharCenterTimer2) { clearTimeout(_mvCharCenterTimer2); _mvCharCenterTimer2 = null; }
          if (_immRafId) { cancelAnimationFrame(_immRafId); _immRafId = 0; }
          if (_lyrMvObserver) { _lyrMvObserver.disconnect(); _lyrMvObserver = null; }
          if (window.__lgmpAudioTelemetry && typeof window.__lgmpAudioTelemetry.setImmersiveActive === "function") {
            window.__lgmpAudioTelemetry.setImmersiveActive(false);
          }
          if (exitFullscreenIfNeeded && _hostState.fullscreen) {
            postHost({ type: "setFullscreen", fullscreen: false });
          }
          var pbImm = document.getElementById("lgmp-pc-p-immersive");
          if (pbImm) pbImm.classList.remove("active");
          syncPcThemeChrome(false);
        }
      }
      _immSetActiveFn = setImmersiveActive;

      document.addEventListener("visibilitychange", function () {
        if (!_immersiveActive) return;
        if (document.hidden) {
          if (_immRafId) { cancelAnimationFrame(_immRafId); _immRafId = 0; }
        } else if (!_immRafId) {
          lastTs = 0;
          _immRafId = requestAnimationFrame(tickImmersive);
        }
      });

      window.__lgmpMvDirector = {
        getState: function () {
          return {
            sceneMode: _mvSceneMode,
            sceneName: _mvShowingCredits ? "credits" : "ae-canvas",
            layoutMode: _mvShowingCredits ? "credits" : "poster",
            soloCutActive: false,
            archetype: _mvShowingCredits ? "credits" : _mvArchetype,
            forcedArchetype: _mvForcedArchetype,
            blueprintMode: _mvBlueprintMode,
            lastCutType: _mvLastCutType,
            trailCount: (_mvCorridorOut ? 1 : 0) + (_mvCorridorMem ? 1 : 0),
            corridor: {
              hasOutgoing: Boolean(_mvCorridorOut),
              outgoingZ: _mvCorridorOut ? _mvCorridorOut.curZ : 0,
              hasMemory: Boolean(_mvCorridorMem)
            },
            auroraShift: _mvLastCssAuroraShift,
            ruleProg: _mvLastRuleProg,
            hollowCanvasCount: document.querySelectorAll(".mv-hollow-cvs").length,
            hollowCacheSize: _hollowGlyphCanvasCache.size,
            interludeDots: {
              active: _mvInterludeActive,
              litMask: _mvInterludeLitMask
            },
            ornaments: {
              wave: Boolean(_mvOrnWaveEl && _mvOrnWaveEl.isConnected),
              caret: Boolean(_mvOrnCaretEl && _mvOrnCaretEl.isConnected),
              spark: Boolean(_mvOrnSparkEl && _mvOrnSparkEl.isConnected),
              arc: Boolean(_mvOrnArcEl && _mvOrnArcEl.isConnected),
              seal: Boolean(_mvLivePhraseEl && _mvLivePhraseEl.querySelector(".mv-orn-seal")),
              quote: Boolean(_mvLivePhraseEl && _mvLivePhraseEl.querySelector(".mv-orn-quote")),
              stepTick: Boolean(_mvLivePhraseEl && _mvLivePhraseEl.querySelector(".mv-orn-step-tick")),
              horizon: Boolean(_mvOrnHorizonEl && _mvOrnHorizonEl.isConnected),
              waterMirror: Boolean(_mvStageWaterMirrorEl && _mvStageWaterMirrorEl.isConnected),
              waterReflect: Boolean((_mvStageWaterMirrorEl && _mvStageWaterMirrorEl.isConnected) || (_mvWaterReflectEl && _mvWaterReflectEl.isConnected)),
              measureBar: Boolean(_mvOrnMeasureBarEl && _mvOrnMeasureBarEl.isConnected),
              measureTag: Boolean(_mvOrnMeasureTagEl && _mvOrnMeasureTagEl.isConnected),
              constellation: Boolean(_mvOrnConstellationEl && _mvOrnConstellationEl.isConnected),
              monolith: Boolean(_mvBgMonolithCvsEl && _mvBgMonolithCvsEl.isConnected),
              letterbox: Boolean(_immLetterboxEl && _immLetterboxEl.classList.contains("is-active")),
              acousticSilk: Boolean(_immAcousticSilkEl && _immAcousticSilkEl.isConnected)
            },
            beatFontMoods: _mvBeats.map(function (b) { return b.fontMood || "sans"; }),
            beatTiers: _mvBeats.map(function (b) { return b.tier || "lead"; }),
            beatFontPxs: _mvBeats.map(function (b) { return b.computedFontPx || 0; }),
            beatAuroraHeroes: _mvBeats.map(function (b) { return Boolean(b.isAuroraHero); }),
            beatAccents: _mvBeats.map(function (b) { return b.accent || "none"; }),
            beatMaterials: _mvBeats.map(function (b) { return b.material || "solid"; }),
            beatSpines: _mvBeats.map(function (b) { return b.spine || "horizontal"; }),
            beatEnterStyles: _mvBeats.map(function (b) { return b.enterStyle || "slit-riser"; }),
            rigPose: { x: rigX, y: rigY, z: rigZ, rx: rigRx, ry: rigRy, rz: rigRz, zoom: _mvRigZoom },
            worldCamPose: {
              x: _mvWorldCamBaseX + rigX,
              y: _mvWorldCamBaseY + rigY,
              rz: _mvWorldCamBaseRz + rigRz
            },
            sceneWeights: [_mvSceneW0, _mvSceneW1, _mvSceneW2, _mvSceneW3],
            occluderActive: false
          };
        },
        testSplitLine: function (str) {
          var beats = segmentLineIntoKineticBeats(String(str || ""), false, null, 0, 4.0);
          return beats.map(function (b) { return b.text; });
        },
        setForcedSoloCut: function () {
          // Rapid center solo-cut permanently retired in Round 15
          _mvForcedSoloCut = false;
          _mvSoloCutMode = false;
          return false;
        },
        setForcedArchetype: function (archOrNull) {
          var validArchs = {
            "celestial-arc": true,
            "poetry-scroll": true,
            "diagonal-dialogue": true,
            "manuscript-caret": true,
            "ae-pivot-90": true,
            "chorus-symphony": true,
            "staircase-cascade": true,
            "split-horizon": true,
            "pendulum-verse": true,
            "constellation-drift": true,
            "imax-monolith": true,
            "cinemascope-239": true
          };
          var nextArch = (typeof archOrNull === "string" && validArchs[archOrNull]) ? archOrNull : null;
          selectImmDirectorStyle(nextArch || "auto", false);
          return _mvForcedArchetype;
        },
        cycleStyle: function (step) {
          return cycleImmDirectorStyle(step || 1);
        },
        getStyles: function () {
          return DIRECTOR_STYLE_ITEMS.slice();
        },
        previewInterludeDots: function (remSecOrNull) {
          _mvForcedInterludeRemSec = (typeof remSecOrNull === "number" && isFinite(remSecOrNull) && remSecOrNull > 0)
            ? remSecOrNull
            : null;
          if (_mvForcedInterludeRemSec === null) {
            syncInterludeDotsUi(false, 0, 0);
          }
          return _mvForcedInterludeRemSec;
        },
        triggerSparkNow: function () {
          if (_mvBeats.length > 0) {
            _mvSparkLastTriggerMs = -9999;
            triggerMvSparkBloom(_mvBeats[_mvBeats.length - 1], performance.now());
            return true;
          }
          return false;
        },
        setForcedSceneMode: function (modeOrNull) {
          if (typeof modeOrNull === "number" && modeOrNull >= 0 && modeOrNull <= 3 && modeOrNull !== 1) {
            _mvForcedSceneMode = modeOrNull;
            _mvSceneMode = modeOrNull;
            _mvSceneEnterPerfMs = performance.now();
            if (mvShotEl && !_mvShowingCredits) {
              mvShotEl.setAttribute("data-scene", "ae-canvas");
            }
          } else {
            _mvForcedSceneMode = null;
          }
          if (_immersiveActive) syncMvDirectorLine(true);
        }
      };

      window.addEventListener("resize", function () {
        if (!_immersiveActive) return;
        resizeGlCanvas();
        measureMvCharWorldCenters();
      });
    })();

    // 8. Desktop Keyboard Shortcuts Cheat-Sheet Modal (#lgmp-pc-shortcuts-modal) & Global Keybindings
    var shortcutsModal = document.createElement("div");
    shortcutsModal.id = "lgmp-pc-shortcuts-modal";
    shortcutsModal.className = "pc-shortcuts-modal";
    shortcutsModal.setAttribute("role", "dialog");
    shortcutsModal.setAttribute("aria-modal", "true");
    shortcutsModal.setAttribute("aria-label", "桌面键盘快捷键速查");
    shortcutsModal.innerHTML =
      '<div class="pc-shortcuts-card pc-shortcuts-dialog">' +
        '<div class="pc-shortcuts-head pc-shortcuts-header">' +
          '<div class="pc-shortcuts-title">桌面键盘快捷键速查</div>' +
          '<button type="button" class="pc-shortcuts-close" id="lgmp-pc-shortcuts-close" title="关闭 (Esc)" aria-label="关闭">' +
            '<svg width="14" height="14" viewBox="0 0 12 12" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"><line x1="2" y1="2" x2="10" y2="10"/><line x1="10" y1="2" x2="2" y2="10"/></svg>' +
          '</button>' +
        '</div>' +
        '<div class="pc-shortcuts-grid pc-shortcuts-list">' +
          '<div class="pc-shortcut-item pc-shortcut-row"><span class="pc-shortcut-desc">播放 / 暂停</span><span class="pc-shortcut-keys"><kbd>Space</kbd></span></div>' +
          '<div class="pc-shortcut-item pc-shortcut-row"><span class="pc-shortcut-desc">快退 / 快进 5 秒</span><span class="pc-shortcut-keys"><kbd>←</kbd><kbd>→</kbd></span></div>' +
          '<div class="pc-shortcut-item pc-shortcut-row"><span class="pc-shortcut-desc">上一首 / 下一首</span><span class="pc-shortcut-keys"><kbd>Ctrl</kbd>+<kbd>←</kbd> / <kbd>→</kbd></span></div>' +
          '<div class="pc-shortcut-item pc-shortcut-row"><span class="pc-shortcut-desc">调节音量</span><span class="pc-shortcut-keys"><kbd>↑</kbd><kbd>↓</kbd></span></div>' +
          '<div class="pc-shortcut-item pc-shortcut-row"><span class="pc-shortcut-desc">喜欢 / 取消喜欢</span><span class="pc-shortcut-keys"><kbd>L</kbd></span></div>' +
          '<div class="pc-shortcut-item pc-shortcut-row"><span class="pc-shortcut-desc">快速搜索音乐</span><span class="pc-shortcut-keys"><kbd>Ctrl</kbd>+<kbd>F</kbd> 或 <kbd>/</kbd></span></div>' +
          '<div class="pc-shortcut-item pc-shortcut-row"><span class="pc-shortcut-desc">3D 沉浸歌词剧场</span><span class="pc-shortcut-keys"><kbd>I</kbd></span></div>' +
          '<div class="pc-shortcut-item pc-shortcut-row"><span class="pc-shortcut-desc">切换沉浸导演风格</span><span class="pc-shortcut-keys"><kbd>C</kbd></span></div>' +
          '<div class="pc-shortcut-item pc-shortcut-row"><span class="pc-shortcut-desc">切换双语歌词翻译</span><span class="pc-shortcut-keys"><kbd>T</kbd></span></div>' +
          '<div class="pc-shortcut-item pc-shortcut-row"><span class="pc-shortcut-desc">沉浸纯享光影画布</span><span class="pc-shortcut-keys"><kbd>V</kbd></span></div>' +
          '<div class="pc-shortcut-item pc-shortcut-row"><span class="pc-shortcut-desc">歌词同步微调 / 重置</span><span class="pc-shortcut-keys"><kbd>[</kbd><kbd>]</kbd><kbd>\\</kbd></span></div>' +
          '<div class="pc-shortcut-item pc-shortcut-row"><span class="pc-shortcut-desc">桌面悬浮歌词</span><span class="pc-shortcut-keys"><kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>L</kbd></span></div>' +
          '<div class="pc-shortcut-item pc-shortcut-row"><span class="pc-shortcut-desc">迷你小窗 / 标准窗口</span><span class="pc-shortcut-keys"><kbd>M</kbd></span></div>' +
          '<div class="pc-shortcut-item pc-shortcut-row"><span class="pc-shortcut-desc">真全屏 / 快捷键面板</span><span class="pc-shortcut-keys"><kbd>F11</kbd> / <kbd>?</kbd></span></div>' +
        '</div>' +
      '</div>';
    document.body.appendChild(shortcutsModal);

    var setShortcutsModalOpen = function (open) {
      var next = typeof open === "boolean" ? open : !shortcutsModal.classList.contains("open");
      shortcutsModal.classList.toggle("open", next);
      shortcutsModal.classList.toggle("show", next);
      shortcutsModal.classList.toggle("active", next);
    };
    _toggleShortcutsModalFn = setShortcutsModalOpen;
    document.getElementById("lgmp-pc-shortcuts-close").addEventListener("click", function () {
      setShortcutsModalOpen(false);
    });
    shortcutsModal.addEventListener("click", function (ev) {
      if (ev.target === shortcutsModal) setShortcutsModalOpen(false);
    });

    var focusPcSearchBox = function () {
      if (_immersiveActive && typeof _immSetActiveFn === "function") {
        _immSetActiveFn(false, false);
      }
      var np = document.getElementById("now-playing-sheet");
      if (np && !np.classList.contains("collapsed") && !np.classList.contains("sheet-hidden")) {
        document.getElementById("collapse-sheet-btn")?.click();
      }
      var inp = document.getElementById("lgmp-pc-search-input") || document.getElementById("search-input");
      if (inp) {
        inp.focus();
        if (typeof inp.select === "function") inp.select();
      }
    };

    var seekRelativeBySec = function (deltaSec) {
      var hooks = window.__lgmpPcBridgeHooks;
      if (hooks && typeof hooks.seekRelativeSec === "function") {
        hooks.seekRelativeSec(deltaSec);
        setTimeout(syncSeekProgress, 30);
        return;
      }
      var dur = getActiveDurMs();
      if (dur <= 0 || typeof window.__nativeMediaAction !== "function") return;
      var curMs = Math.round(readLiveMiniRatio() * dur);
      var nextMs = Math.max(0, Math.min(dur, curMs + Math.round(deltaSec * 1000)));
      window.__nativeMediaAction("seek", nextMs);
      setTimeout(syncSeekProgress, 30);
    };

    window.addEventListener("keydown", function (e) {
      // Global Ctrl+F focuses top search box even from anywhere
      if ((e.key === "f" || e.key === "F" || e.code === "KeyF") && e.ctrlKey && !e.altKey && !e.metaKey) {
        if (document.body && document.body.classList.contains("lgmp-pc-mode")) {
          e.preventDefault();
          focusPcSearchBox();
          return;
        }
      }

      var tag = (e.target && e.target.tagName) ? e.target.tagName.toUpperCase() : "";
      if (tag === "INPUT" || tag === "TEXTAREA" || (e.target && e.target.isContentEditable)) {
        if (e.key === "Escape" && e.target && typeof e.target.blur === "function") {
          e.target.blur();
        }
        return;
      }

      if (e.key === "F11") {
        e.preventDefault();
        postHost({ type: "toggleFullscreen" });
        return;
      }

      if ((e.key === "?" || (e.code === "Slash" && e.shiftKey)) && !e.ctrlKey && !e.altKey && !e.metaKey) {
        e.preventDefault();
        setShortcutsModalOpen();
        return;
      }

      if (e.key === "/" && !e.shiftKey && !e.ctrlKey && !e.altKey && !e.metaKey) {
        if (document.body && document.body.classList.contains("lgmp-pc-mode")) {
          e.preventDefault();
          focusPcSearchBox();
          return;
        }
      }

      if (e.code === "KeyL" && !e.ctrlKey && !e.altKey && !e.metaKey) {
        e.preventDefault();
        document.getElementById("fav-btn")?.click();
        setTimeout(syncPcPlayerBarVisuals, 40);
        return;
      }

      if (e.code === "KeyI" && !e.ctrlKey && !e.altKey && !e.metaKey) {
        e.preventDefault();
        if (typeof _immSetActiveFn === "function") {
          if (_immersiveActive) {
            _immSetActiveFn(false, true);
          } else {
            var npEl = document.getElementById("now-playing-sheet");
            if (npEl && (npEl.classList.contains("collapsed") || npEl.classList.contains("sheet-hidden"))) {
              document.getElementById("floating-mini-player")?.click();
              setTimeout(function () { _immSetActiveFn(true); }, 55);
            } else {
              _immSetActiveFn(true);
            }
          }
        }
        return;
      }

      if (_immersiveActive && !e.ctrlKey && !e.altKey && !e.metaKey) {
        if (e.code === "KeyC" && typeof _immCycleStyleFn === "function") {
          e.preventDefault();
          _immCycleStyleFn(e.shiftKey ? -1 : 1);
          return;
        }
        if (e.code === "KeyT" && typeof _immToggleTransFn === "function") {
          e.preventDefault();
          _immToggleTransFn();
          return;
        }
        if (e.code === "KeyV" && typeof _immTogglePureFn === "function") {
          e.preventDefault();
          _immTogglePureFn();
          return;
        }
        if (typeof _immAdjustOffsetFn === "function") {
          if (e.code === "BracketLeft") {
            e.preventDefault();
            _immAdjustOffsetFn(-0.1, false);
            return;
          }
          if (e.code === "BracketRight") {
            e.preventDefault();
            _immAdjustOffsetFn(0.1, false);
            return;
          }
          if (e.code === "Backslash") {
            e.preventDefault();
            _immAdjustOffsetFn(0, true);
            return;
          }
        }
      } else if (e.code === "KeyT" && !e.ctrlKey && !e.altKey && !e.metaKey) {
        var npOpenForT = document.getElementById("now-playing-sheet");
        if (npOpenForT && !npOpenForT.classList.contains("collapsed") && !npOpenForT.classList.contains("sheet-hidden")) {
          var tBtnStd = document.getElementById("toggle-tlyric-btn");
          if (tBtnStd && tBtnStd.style.display !== "none") {
            e.preventDefault();
            tBtnStd.click();
            return;
          }
        }
      }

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
      } else if (e.key === "ArrowRight" && !e.ctrlKey && !e.altKey && !e.metaKey) {
        e.preventDefault();
        seekRelativeBySec(5);
      } else if (e.key === "ArrowLeft" && !e.ctrlKey && !e.altKey && !e.metaKey) {
        e.preventDefault();
        seekRelativeBySec(-5);
      } else if (e.key === "ArrowUp" && !e.ctrlKey && !e.altKey) {
        e.preventDefault();
        window.__lgmpAdjustVolume(0.06);
      } else if (e.key === "ArrowDown" && !e.ctrlKey && !e.altKey) {
        e.preventDefault();
        window.__lgmpAdjustVolume(-0.06);
      } else if (e.code === "KeyM" && !e.ctrlKey && !e.altKey && !e.metaKey) {
        e.preventDefault();
        if (_immersiveActive && typeof _immSetActiveFn === "function") _immSetActiveFn(false, true);
        postHost({ type: "toggleMiniMode" });
      } else if (e.key === "Escape") {
        if (shortcutsModal.classList.contains("open")) {
          e.preventDefault();
          setShortcutsModalOpen(false);
          return;
        }
        var immMenuEl = document.getElementById("lgmp-imm-style-menu");
        if (immMenuEl && immMenuEl.classList.contains("open")) {
          e.preventDefault();
          immMenuEl.classList.remove("open");
          var immStyleBtnEl = document.getElementById("lgmp-imm-style-btn");
          if (immStyleBtnEl) immStyleBtnEl.setAttribute("aria-expanded", "false");
          return;
        }
        var ctx = document.getElementById("context-menu-backdrop");
        if (ctx && ctx.classList.contains("open")) return;
        var qSh = document.getElementById("np-queue-sheet");
        if (qSh && qSh.classList.contains("open")) {
          document.getElementById("queue-close-btn")?.click();
          return;
        }
        if (_immersiveActive && typeof _immSetActiveFn === "function") {
          _immSetActiveFn(false, true);
          return;
        }
        if (_hostState.fullscreen) {
          postHost({ type: "setFullscreen", fullscreen: false });
          return;
        }
        var np = document.getElementById("now-playing-sheet");
        if (np && !np.classList.contains("collapsed")) {
          document.getElementById("collapse-sheet-btn")?.click();
        }
      }
    });

    // Zero-Padding Full-Bleed 8-Direction Native Borderless Window Resize Bridge
    // Replaces old 4px white WinForms Form.Padding so WebView2 covers 100% edge-to-edge while preserving native Win32 resizing!
    (function bindFullBleedWindowEdgeResize() {
      if (!hasWebViewHost()) return;
      var EDGE_PX = 5;
      var CORNER_PX = 11;
      var activeEdgeCursor = "";

      function detectResizeEdge(e) {
        if (_hostState.maximized || _hostState.fullscreen) return "";
        var vw = window.innerWidth || document.documentElement.clientWidth || 0;
        var vh = window.innerHeight || document.documentElement.clientHeight || 0;
        if (vw < 120 || vh < 120) return "";
        var x = e.clientX;
        var y = e.clientY;
        var nearL = x >= 0 && x < EDGE_PX;
        var nearR = x <= vw && x > vw - EDGE_PX;
        var nearT = y >= 0 && y < EDGE_PX;
        var nearB = y <= vh && y > vh - EDGE_PX;
        if (!nearL && !nearR && !nearT && !nearB) return "";

        // Protect top-right window control buttons (-, □, ×) unless pointer is on the outermost 2px rim
        var tgt = e.target;
        if (tgt && tgt.closest && tgt.closest("button, input, a") && x > 2 && x < vw - 2 && y > 2 && y < vh - 2) {
          return "";
        }

        var cL = x < CORNER_PX;
        var cR = x > vw - CORNER_PX;
        var cT = y < CORNER_PX;
        var cB = y > vh - CORNER_PX;
        if ((nearT && cL) || (nearL && cT)) return "nw";
        if ((nearT && cR) || (nearR && cT)) return "ne";
        if ((nearB && cL) || (nearL && cB)) return "sw";
        if ((nearB && cR) || (nearR && cB)) return "se";
        if (nearL) return "w";
        if (nearR) return "e";
        if (nearT) return "n";
        if (nearB) return "s";
        return "";
      }

      function edgeToCursor(edge) {
        if (edge === "nw" || edge === "se") return "nwse-resize";
        if (edge === "ne" || edge === "sw") return "nesw-resize";
        if (edge === "n" || edge === "s") return "ns-resize";
        if (edge === "w" || edge === "e") return "ew-resize";
        return "";
      }

      function setRootResizeCursor(cur) {
        if (activeEdgeCursor === cur) return;
        activeEdgeCursor = cur;
        if (document.documentElement) {
          document.documentElement.style.cursor = cur || "";
        }
      }

      window.addEventListener("mousemove", function (e) {
        if (e.buttons !== 0) return;
        var edge = detectResizeEdge(e);
        setRootResizeCursor(edgeToCursor(edge));
      }, { passive: true, capture: true });

      window.addEventListener("mouseleave", function () {
        setRootResizeCursor("");
      }, { passive: true });

      window.addEventListener("mousedown", function (e) {
        if (e.button !== 0) return;
        var edge = detectResizeEdge(e);
        if (!edge) return;
        e.preventDefault();
        e.stopPropagation();
        setRootResizeCursor("");
        postHost({ type: "resizeWindow", edge: edge });
      }, true);
    })();
  });
})();
