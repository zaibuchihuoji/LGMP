using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Text;
using System.Text.Json;
using Microsoft.Web.WebView2.Core;
using Microsoft.Web.WebView2.WinForms;

namespace LGMP.Desktop;

public sealed class MainForm : Form
{
    private const int WM_NCHITTEST = 0x0084;
    private const int WM_NCLBUTTONDOWN = 0x00A1;
    private const int WM_COMMAND = 0x0111;
    private const int WM_HOTKEY = 0x0312;
    private const int HT_CAPTION = 2;
    private const int HT_LEFT = 10;
    private const int HT_RIGHT = 11;
    private const int HT_TOP = 12;
    private const int HT_TOPLEFT = 13;
    private const int HT_TOPRIGHT = 14;
    private const int HT_BOTTOM = 15;
    private const int HT_BOTTOMLEFT = 16;
    private const int HT_BOTTOMRIGHT = 17;

    private const int DWMWA_USE_IMMERSIVE_DARK_MODE = 20;
    private const int DWMWA_WINDOW_CORNER_PREFERENCE = 33;
    private const int DWMWA_BORDER_COLOR = 34;
    private const int DWMWCP_DONOTROUND = 1;
    private const int DWMWCP_ROUND = 2;
    private const uint DWMWA_COLOR_DEFAULT = 0xFFFFFFFF;
    private const uint DWM_IMMERSIVE_DARK_BORDER_COLORREF = 0x00100A08; // BGR: deep obsidian (R=8, G=10, B=16)

    private const uint MOD_ALT = 0x0001;
    private const uint MOD_CONTROL = 0x0002;
    private const uint MOD_NOREPEAT = 0x4000;

    private const int HK_TOGGLE_PLAY = 1001;
    private const int HK_PREV_TRACK = 1002;
    private const int HK_NEXT_TRACK = 1003;
    private const int HK_TOGGLE_LYRIC = 1004;

    private const int THBN_CLICKED = 0x1800;
    private const uint THUMB_BTN_PREV = 2001;
    private const uint THUMB_BTN_TOGGLE = 2002;
    private const uint THUMB_BTN_NEXT = 2003;

    private const uint THB_ICON = 0x0002;
    private const uint THB_TOOLTIP = 0x0004;
    private const uint THB_FLAGS = 0x0008;
    private const uint THBF_ENABLED = 0x0000;

    private const uint MSGFLT_ALLOW = 1;

    private const int MaxLocalLibraryTracks = 3000;

    private enum ThumbGlyphKind
    {
        Prev,
        Play,
        Pause,
        Next
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct MARGINS { public int cxLeftWidth, cxRightWidth, cyTopHeight, cyBottomHeight; }

    [StructLayout(LayoutKind.Sequential, Pack = 8, CharSet = CharSet.Unicode)]
    private struct THUMBBUTTON
    {
        public uint dwMask;
        public uint iId;
        public uint iBitmap;
        public IntPtr hIcon;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 260)]
        public string szTip;
        public uint dwFlags;
    }

    [ComImport]
    [Guid("56FDF344-FD6D-11d0-958A-006097C9A090")]
    [ClassInterface(ClassInterfaceType.None)]
    private class TaskbarListComObject
    {
    }

    [ComImport]
    [Guid("EA1AFB91-9E28-4B86-90E9-9E9F8A5EEFAF")]
    [InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    private interface ITaskbarList3
    {
        // ITaskbarList
        [PreserveSig]
        int HrInit();
        [PreserveSig]
        int AddTab(IntPtr hwnd);
        [PreserveSig]
        int DeleteTab(IntPtr hwnd);
        [PreserveSig]
        int ActivateTab(IntPtr hwnd);
        [PreserveSig]
        int SetActiveAlt(IntPtr hwnd);

        // ITaskbarList2
        [PreserveSig]
        int MarkFullscreenWindow(IntPtr hwnd, [MarshalAs(UnmanagedType.Bool)] bool fFullscreen);

        // ITaskbarList3
        [PreserveSig]
        int SetProgressValue(IntPtr hwnd, ulong ullCompleted, ulong ullTotal);
        [PreserveSig]
        int SetProgressState(IntPtr hwnd, int tbpFlags);
        [PreserveSig]
        int RegisterTab(IntPtr hwndTab, IntPtr hwndMDI);
        [PreserveSig]
        int UnregisterTab(IntPtr hwndTab);
        [PreserveSig]
        int SetTabOrder(IntPtr hwndTab, IntPtr hwndInsertBefore);
        [PreserveSig]
        int SetTabActive(IntPtr hwndTab, IntPtr hwndMDI, uint dwReserved);
        [PreserveSig]
        int ThumbBarAddButtons(IntPtr hwnd, uint cButtons, [In, MarshalAs(UnmanagedType.LPArray, SizeParamIndex = 1)] THUMBBUTTON[] pButtons);
        [PreserveSig]
        int ThumbBarUpdateButtons(IntPtr hwnd, uint cButtons, [In, MarshalAs(UnmanagedType.LPArray, SizeParamIndex = 1)] THUMBBUTTON[] pButtons);
        [PreserveSig]
        int ThumbBarSetImageList(IntPtr hwnd, IntPtr himl);
        [PreserveSig]
        int SetOverlayIcon(IntPtr hwnd, IntPtr hIcon, [MarshalAs(UnmanagedType.LPWStr)] string? pszDescription);
        [PreserveSig]
        int SetThumbnailTooltip(IntPtr hwnd, [MarshalAs(UnmanagedType.LPWStr)] string? pszTip);
        [PreserveSig]
        int SetThumbnailClip(IntPtr hwnd, IntPtr prcClip);
    }

    [DllImport("user32.dll")]
    private static extern bool ReleaseCapture();

    [DllImport("user32.dll")]
    private static extern IntPtr SendMessage(IntPtr hWnd, int msg, IntPtr wParam, IntPtr lParam);

    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    private static extern uint RegisterWindowMessage(string lpString);

    [DllImport("user32.dll", SetLastError = true)]
    private static extern bool ChangeWindowMessageFilterEx(IntPtr hWnd, uint message, uint action, IntPtr pChangeFilterStruct);

    [DllImport("user32.dll", SetLastError = true)]
    private static extern bool DestroyIcon(IntPtr hIcon);

    [DllImport("dwmapi.dll")]
    private static extern int DwmSetWindowAttribute(IntPtr hwnd, int attr, ref int attrValue, int attrSize);

    [DllImport("dwmapi.dll")]
    private static extern int DwmExtendFrameIntoClientArea(IntPtr hWnd, ref MARGINS pMarInset);

    [DllImport("user32.dll")]
    private static extern bool RegisterHotKey(IntPtr hWnd, int id, uint fsModifiers, uint vk);

    [DllImport("user32.dll")]
    private static extern bool UnregisterHotKey(IntPtr hWnd, int id);

    private static readonly int WM_TASKBAR_BUTTON_CREATED = (int)RegisterWindowMessage("TaskbarButtonCreated");
    private static readonly UTF8Encoding StrictUtf8NoBom = new(encoderShouldEmitUTF8Identifier: false, throwOnInvalidBytes: true);

    static MainForm()
    {
        Encoding.RegisterProvider(CodePagesEncodingProvider.Instance);
    }

    private static readonly HashSet<string> AudioExtensions = new(StringComparer.OrdinalIgnoreCase)
    {
        ".mp3", ".flac", ".wav", ".m4a", ".ogg", ".aac", ".opus", ".wma"
    };

    private static readonly Color LightFrameBackColor = Color.FromArgb(234, 236, 240);
    private static readonly Color LightWebBackColor = Color.White;
    private static readonly Color DarkFrameBackColor = Color.FromArgb(6, 17, 36);
    private static readonly Color DarkWebBackColor = Color.FromArgb(6, 17, 36);
    private static readonly Color ImmersiveObsidianColor = Color.FromArgb(4, 5, 10);

    private readonly LocalServer _server;
    private readonly DesktopSettings _settings;
    private readonly object _localSettingsLock = new();
    private readonly WebView2 _webView;
    private readonly NotifyIcon _trayIcon;
    private readonly DesktopLyricForm _lyricForm;

    private ToolStripMenuItem _trayTrackItem = null!;
    private ToolStripMenuItem _trayPlayItem = null!;
    private ToolStripMenuItem _trayLyricItem = null!;
    private ToolStripMenuItem _trayLockLyricItem = null!;
    private ToolStripMenuItem _trayMiniItem = null!;

    private bool _isExiting = false;
    private bool _webReady = false;
    private bool _isPlaying = false;
    private bool _isFullscreen = false;
    private bool _isDarkTheme = false;
    private bool _isImmersiveStage = false;
    private bool _isLocalDialogBusy = false;
    private Rectangle _preFullscreenBounds;
    private FormWindowState _preFullscreenWindowState = FormWindowState.Normal;
    private string _curTitle = "";
    private string _curArtist = "";

    private ITaskbarList3? _taskbarList;
    private bool _thumbBarAdded = false;
    private int _thumbIconPixelSide = 0;
    private Icon? _thumbIconPrev;
    private Icon? _thumbIconPlay;
    private Icon? _thumbIconPause;
    private Icon? _thumbIconNext;
    private IntPtr _hIconPrev;
    private IntPtr _hIconPlay;
    private IntPtr _hIconPause;
    private IntPtr _hIconNext;

    public MainForm(LocalServer server, DesktopSettings settings)
    {
        _server = server;
        _settings = settings;

        Text = "LGMP";
        Icon = LoadAppIcon();
        FormBorderStyle = FormBorderStyle.None;
        StartPosition = FormStartPosition.Manual;
        BackColor = LightFrameBackColor;
        MinimumSize = new Size(390, 580);
        DoubleBuffered = true;
        Padding = Padding.Empty;

        // Restore window bounds safely within visible screens
        var wa = Screen.PrimaryScreen?.WorkingArea ?? new Rectangle(0, 0, 1920, 1080);
        int w = _settings.IsMiniMode ? 410 : _settings.WindowWidth;
        int h = _settings.IsMiniMode ? 760 : _settings.WindowHeight;
        w = Math.Min(w, wa.Width - 20);
        h = Math.Min(h, wa.Height - 20);
        int x = _settings.WindowX >= 0 ? _settings.WindowX : wa.Left + (wa.Width - w) / 2;
        int y = _settings.WindowY >= 0 ? _settings.WindowY : wa.Top + (wa.Height - h) / 2;
        if (!Screen.AllScreens.Any(s => s.WorkingArea.IntersectsWith(new Rectangle(x, y, 200, 120))))
        {
            x = wa.Left + (wa.Width - w) / 2;
            y = wa.Top + (wa.Height - h) / 2;
        }
        Bounds = new Rectangle(x, y, w, h);
        MaximizedBounds = wa;

        // Floating desktop lyrics window with persisted theme & font scale
        _lyricForm = new DesktopLyricForm(
            _settings.LyricX,
            _settings.LyricY,
            _settings.DesktopLyricsLocked,
            _settings.DesktopLyricTheme,
            _settings.DesktopLyricFontScale);
        _lyricForm.MediaActionRequested += act => SendMediaAction(act);
        _lyricForm.LockStateChanged += locked =>
        {
            _settings.DesktopLyricsLocked = locked;
            _settings.Save();
            PushHostStateToWeb();
            SyncTrayMenuText();
        };
        _lyricForm.AppearanceChanged += (theme, fontScale) =>
        {
            _settings.DesktopLyricTheme = theme;
            _settings.DesktopLyricFontScale = fontScale;
            _settings.Save();
        };
        _lyricForm.HideRequested += () => SetDesktopLyricsVisible(false);
        _lyricForm.PositionChanged += (lx, ly) =>
        {
            _settings.LyricX = lx;
            _settings.LyricY = ly;
            _settings.Save();
        };

        // System tray
        _trayIcon = BuildTrayIcon();

        // Embedded WebView2 host
        _webView = new WebView2
        {
            Dock = DockStyle.Fill,
            DefaultBackgroundColor = LightWebBackColor,
            AllowExternalDrop = true
        };
        Controls.Add(_webView);

        // Pre-register persisted local folders & individual local files in background for instant rehydration
        _ = Task.Run(PrewarmPersistedLocalLibrary);

        Load += MainForm_Load;
        Resize += MainForm_Resize;
        Move += MainForm_Move;
        FormClosing += MainForm_FormClosing;
    }

    private static Icon LoadAppIcon()
    {
        try
        {
            using var s = Assembly.GetExecutingAssembly().GetManifestResourceStream("LGMP.app.ico");
            if (s != null) return new Icon(s);
        }
        catch
        {
        }
        return SystemIcons.Application;
    }

    protected override CreateParams CreateParams
    {
        get
        {
            var cp = base.CreateParams;
            // Allow taskbar minimize/restore animation & native drop shadow on borderless window
            cp.Style |= 0x00020000; // WS_MINIMIZEBOX
            cp.ClassStyle |= 0x00020000; // CS_DROPSHADOW (fallback on Win10)
            return cp;
        }
    }

    protected override void OnHandleCreated(EventArgs e)
    {
        base.OnHandleCreated(e);
        ApplyWin11RoundedCorners();
        ApplyDwmDarkFrame(_isDarkTheme);
        RegisterGlobalHotkeys();
        AllowTaskbarWindowMessages();
    }

    protected override void OnShown(EventArgs e)
    {
        base.OnShown(e);
        EnsureTaskbarThumbBarInitialized();
    }

    protected override void OnDpiChanged(DpiChangedEventArgs e)
    {
        base.OnDpiChanged(e);
        RefreshTaskbarThumbIconsForDpi();
    }

    private void AllowTaskbarWindowMessages()
    {
        try
        {
            if (WM_TASKBAR_BUTTON_CREATED != 0)
            {
                ChangeWindowMessageFilterEx(Handle, (uint)WM_TASKBAR_BUTTON_CREATED, MSGFLT_ALLOW, IntPtr.Zero);
            }
            ChangeWindowMessageFilterEx(Handle, WM_COMMAND, MSGFLT_ALLOW, IntPtr.Zero);
        }
        catch
        {
        }
    }

    private void ApplyWin11RoundedCorners(bool rounded = true)
    {
        try
        {
            int pref = rounded ? DWMWCP_ROUND : DWMWCP_DONOTROUND;
            DwmSetWindowAttribute(Handle, DWMWA_WINDOW_CORNER_PREFERENCE, ref pref, sizeof(int));
            var margins = new MARGINS { cxLeftWidth = 0, cxRightWidth = 0, cyTopHeight = 0, cyBottomHeight = rounded ? 1 : 0 };
            DwmExtendFrameIntoClientArea(Handle, ref margins);
        }
        catch
        {
        }
    }

    private void ApplyDwmDarkFrame(bool dark)
    {
        if (!IsHandleCreated) return;
        try
        {
            int flag = dark ? 1 : 0;
            DwmSetWindowAttribute(Handle, DWMWA_USE_IMMERSIVE_DARK_MODE, ref flag, sizeof(int));
            int borderColor = unchecked((int)(dark ? DWM_IMMERSIVE_DARK_BORDER_COLORREF : DWMWA_COLOR_DEFAULT));
            DwmSetWindowAttribute(Handle, DWMWA_BORDER_COLOR, ref borderColor, sizeof(int));
        }
        catch
        {
        }
    }

    private void ApplyHostThemeChrome(bool isDark, bool isImmersive = false)
    {
        _isDarkTheme = isDark;
        _isImmersiveStage = isImmersive;
        bool useDarkFrame = isDark || isImmersive;
        var targetBg = isImmersive
            ? ImmersiveObsidianColor
            : (isDark ? DarkFrameBackColor : LightFrameBackColor);
        var targetWebBg = isImmersive
            ? ImmersiveObsidianColor
            : (isDark ? DarkWebBackColor : LightWebBackColor);
        BackColor = targetBg;
        try
        {
            _webView.DefaultBackgroundColor = targetWebBg;
        }
        catch
        {
        }
        ApplyDwmDarkFrame(useDarkFrame);
    }

    private void RegisterGlobalHotkeys()
    {
        try
        {
            RegisterHotKey(Handle, HK_TOGGLE_PLAY, MOD_CONTROL | MOD_ALT | MOD_NOREPEAT, (uint)Keys.Space);
            RegisterHotKey(Handle, HK_PREV_TRACK, MOD_CONTROL | MOD_ALT | MOD_NOREPEAT, (uint)Keys.Left);
            RegisterHotKey(Handle, HK_NEXT_TRACK, MOD_CONTROL | MOD_ALT | MOD_NOREPEAT, (uint)Keys.Right);
            RegisterHotKey(Handle, HK_TOGGLE_LYRIC, MOD_CONTROL | MOD_ALT | MOD_NOREPEAT, (uint)Keys.L);
        }
        catch
        {
        }
    }

    private void UnregisterGlobalHotkeys()
    {
        try
        {
            UnregisterHotKey(Handle, HK_TOGGLE_PLAY);
            UnregisterHotKey(Handle, HK_PREV_TRACK);
            UnregisterHotKey(Handle, HK_NEXT_TRACK);
            UnregisterHotKey(Handle, HK_TOGGLE_LYRIC);
        }
        catch
        {
        }
    }

    private NotifyIcon BuildTrayIcon()
    {
        var menu = new ContextMenuStrip();
        _trayTrackItem = new ToolStripMenuItem("LGMP · 尚未播放") { Enabled = false };
        _trayPlayItem = new ToolStripMenuItem("播放 / 暂停  (Ctrl+Alt+Space)", null, (_, _) => SendMediaAction("toggle"));
        var prevItem = new ToolStripMenuItem("上一首  (Ctrl+Alt+←)", null, (_, _) => SendMediaAction("prev"));
        var nextItem = new ToolStripMenuItem("下一首  (Ctrl+Alt+→)", null, (_, _) => SendMediaAction("next"));
        _trayLyricItem = new ToolStripMenuItem("显示桌面歌词  (Ctrl+Alt+L)", null, (_, _) => SetDesktopLyricsVisible(!_lyricForm.Visible));
        _trayLockLyricItem = new ToolStripMenuItem("锁定桌面歌词穿透", null, (_, _) => _lyricForm.SetLocked(!_lyricForm.IsLocked));
        _trayMiniItem = new ToolStripMenuItem("切换迷你小窗模式", null, (_, _) => ToggleMiniMode());
        var pickFilesItem = new ToolStripMenuItem("导入本地音频文件...", null, (_, _) => OpenAndPickLocalFiles());
        var scanItem = new ToolStripMenuItem("导入本地音乐文件夹...", null, (_, _) => OpenAndScanLocalFolder());
        var showItem = new ToolStripMenuItem("显示主窗口", null, (_, _) => RestoreFromTray());
        var exitItem = new ToolStripMenuItem("退出 LGMP", null, (_, _) => ExitApplication());

        menu.Items.AddRange(new ToolStripItem[]
        {
            _trayTrackItem,
            new ToolStripSeparator(),
            _trayPlayItem,
            prevItem,
            nextItem,
            new ToolStripSeparator(),
            _trayLyricItem,
            _trayLockLyricItem,
            _trayMiniItem,
            pickFilesItem,
            scanItem,
            new ToolStripSeparator(),
            showItem,
            exitItem
        });

        var ni = new NotifyIcon
        {
            Icon = Icon,
            Text = "LGMP 音乐播放器",
            Visible = true,
            ContextMenuStrip = menu
        };
        ni.MouseClick += (_, e) =>
        {
            if (e.Button == MouseButtons.Left) RestoreFromTray();
        };
        return ni;
    }

    private void SyncTrayMenuText()
    {
        if (InvokeRequired) { BeginInvoke(SyncTrayMenuText); return; }
        _trayTrackItem.Text = string.IsNullOrWhiteSpace(_curTitle)
            ? "LGMP · 尚未播放"
            : $"{(_isPlaying ? "▶ " : "⏸ ")}{_curTitle}{(string.IsNullOrWhiteSpace(_curArtist) ? "" : " - " + _curArtist)}";
        _trayPlayItem.Text = _isPlaying ? "暂停播放  (Ctrl+Alt+Space)" : "继续播放  (Ctrl+Alt+Space)";
        _trayLyricItem.Text = _lyricForm.Visible ? "隐藏桌面歌词  (Ctrl+Alt+L)" : "显示桌面歌词  (Ctrl+Alt+L)";
        _trayLockLyricItem.Text = _lyricForm.IsLocked ? "解锁桌面歌词（可拖动）" : "锁定桌面歌词穿透";
        _trayLockLyricItem.Enabled = _lyricForm.Visible;
        _trayMiniItem.Text = _settings.IsMiniMode ? "恢复标准窗口" : "切换迷你小窗模式";

        var tip = string.IsNullOrWhiteSpace(_curTitle)
            ? "LGMP 音乐播放器"
            : $"{(_isPlaying ? "▶ " : "⏸ ")}{_curTitle} - {_curArtist}";
        _trayIcon.Text = tip.Length > 63 ? tip[..62] + "…" : tip;

        UpdateTaskbarThumbBarState();
    }

    private async void MainForm_Load(object? sender, EventArgs e)
    {
        if (_settings.WindowMaximized && !_settings.IsMiniMode)
        {
            WindowState = FormWindowState.Maximized;
            Padding = Padding.Empty;
        }
        if (_settings.DesktopLyricsVisible)
        {
            _lyricForm.Show();
        }
        SyncTrayMenuText();

        try
        {
            Directory.CreateDirectory(DesktopSettings.WebViewDataDir);
            var env = await CoreWebView2Environment.CreateAsync(
                browserExecutableFolder: null,
                userDataFolder: DesktopSettings.WebViewDataDir,
                options: new CoreWebView2EnvironmentOptions("--autoplay-policy=no-user-gesture-required"));
            await _webView.EnsureCoreWebView2Async(env);

            var core = _webView.CoreWebView2;
            core.Settings.AreDefaultContextMenusEnabled = false;
            core.Settings.AreDevToolsEnabled = true;
            core.Settings.IsStatusBarEnabled = false;
            core.Settings.IsZoomControlEnabled = false;
            core.Settings.AreBrowserAcceleratorKeysEnabled = false;
            core.Settings.IsSwipeNavigationEnabled = false;

            core.WebMessageReceived += Core_WebMessageReceived;
            core.NewWindowRequested += (_, args) => { args.Handled = true; };

            _webView.Source = new Uri(_server.BaseUrl + "/liquid_glass_music_player.html");
        }
        catch (Exception ex)
        {
            MessageBox.Show(
                $"初始化 WebView2 失败，请确认系统已安装 Microsoft Edge WebView2 Runtime。\n\n详细信息：{ex.Message}",
                "LGMP 启动失败",
                MessageBoxButtons.OK,
                MessageBoxIcon.Error);
            ExitApplication();
        }
    }

    private void Core_WebMessageReceived(object? sender, CoreWebView2WebMessageReceivedEventArgs e)
    {
        try
        {
            using var doc = JsonDocument.Parse(e.WebMessageAsJson);
            var root = doc.RootElement;
            if (!root.TryGetProperty("type", out var tEl)) return;
            var type = tEl.GetString() ?? "";

            switch (type)
            {
                case "ready":
                    _webReady = true;
                    PushHostStateToWeb();
                    break;
                case "dragWindow":
                    if (_isFullscreen) break;
                    if (WindowState == FormWindowState.Maximized)
                    {
                        RestoreFromMaximizedForDrag();
                    }
                    ReleaseCapture();
                    SendMessage(Handle, WM_NCLBUTTONDOWN, (IntPtr)HT_CAPTION, IntPtr.Zero);
                    break;
                case "resizeWindow":
                    if (_isFullscreen || WindowState != FormWindowState.Normal) break;
                    var edge = root.TryGetProperty("edge", out var edgeEl) && edgeEl.ValueKind == JsonValueKind.String
                        ? (edgeEl.GetString() ?? "")
                        : "";
                    int htEdge = edge switch
                    {
                        "n" => HT_TOP,
                        "s" => HT_BOTTOM,
                        "w" => HT_LEFT,
                        "e" => HT_RIGHT,
                        "nw" => HT_TOPLEFT,
                        "ne" => HT_TOPRIGHT,
                        "sw" => HT_BOTTOMLEFT,
                        "se" => HT_BOTTOMRIGHT,
                        _ => 0
                    };
                    if (htEdge != 0)
                    {
                        ReleaseCapture();
                        SendMessage(Handle, WM_NCLBUTTONDOWN, (IntPtr)htEdge, IntPtr.Zero);
                    }
                    break;
                case "immersiveChanged":
                    bool immActive = root.TryGetProperty("active", out var immEl) && immEl.ValueKind == JsonValueKind.True;
                    ApplyHostThemeChrome(_isDarkTheme, immActive);
                    break;
                case "minimize":
                    WindowState = FormWindowState.Minimized;
                    break;
                case "toggleMaximize":
                    if (_isFullscreen) SetFullscreen(false);
                    else ToggleMaximize();
                    break;
                case "toggleFullscreen":
                    SetFullscreen(!_isFullscreen);
                    break;
                case "setFullscreen":
                    var wantFs = root.TryGetProperty("fullscreen", out var fsEl) && fsEl.ValueKind == JsonValueKind.True;
                    SetFullscreen(wantFs);
                    break;
                case "close":
                    Close();
                    break;
                case "toggleLyrics":
                    SetDesktopLyricsVisible(!_lyricForm.Visible);
                    break;
                case "toggleMiniMode":
                    ToggleMiniMode();
                    break;
                case "scanLocalFolder":
                    OpenAndScanLocalFolder();
                    break;
                case "pickLocalFiles":
                    OpenAndPickLocalFiles();
                    break;
                case "droppedFiles":
                    var droppedPaths = new List<string>();
                    if (e.AdditionalObjects != null)
                    {
                        foreach (var obj in e.AdditionalObjects)
                        {
                            if (obj is CoreWebView2File webFile && !string.IsNullOrWhiteSpace(webFile.Path))
                            {
                                droppedPaths.Add(webFile.Path);
                            }
                        }
                    }
                    if (droppedPaths.Count == 0 &&
                        root.TryGetProperty("paths", out var pathsEl) &&
                        pathsEl.ValueKind == JsonValueKind.Array)
                    {
                        foreach (var item in pathsEl.EnumerateArray())
                        {
                            if (item.ValueKind == JsonValueKind.String)
                            {
                                var p = item.GetString();
                                if (!string.IsNullOrWhiteSpace(p)) droppedPaths.Add(p);
                            }
                        }
                    }
                    if (droppedPaths.Count > 0)
                    {
                        _ = HandleDroppedFilesAsync(droppedPaths);
                    }
                    break;
                case "themeChanged":
                    var themeName = root.TryGetProperty("theme", out var thEl) && thEl.ValueKind == JsonValueKind.String
                        ? (thEl.GetString() ?? "")
                        : "";
                    bool isDark = themeName.Equals("navy", StringComparison.OrdinalIgnoreCase) ||
                                  themeName.Equals("dark", StringComparison.OrdinalIgnoreCase) ||
                                  (root.TryGetProperty("dark", out var dkEl) && dkEl.ValueKind == JsonValueKind.True) ||
                                  (root.TryGetProperty("isDark", out var idkEl) && idkEl.ValueKind == JsonValueKind.True);
                    bool isImm = root.TryGetProperty("immersive", out var imFlagEl)
                        ? imFlagEl.ValueKind == JsonValueKind.True
                        : _isImmersiveStage;
                    ApplyHostThemeChrome(isDark, isImm);
                    break;
                case "mediaState":
                    _curTitle = root.TryGetProperty("title", out var ti) ? ti.GetString() ?? "" : "";
                    _curArtist = root.TryGetProperty("artist", out var ar) ? ar.GetString() ?? "" : "";
                    _isPlaying = root.TryGetProperty("isPlaying", out var pl) && pl.ValueKind == JsonValueKind.True;
                    Text = string.IsNullOrWhiteSpace(_curTitle) ? "LGMP" : $"{_curTitle} - {_curArtist} · LGMP";
                    _lyricForm.UpdateTrackFallback(_curTitle, _curArtist, _isPlaying);
                    SyncTrayMenuText();
                    break;
                case "lyric":
                    var cur = root.TryGetProperty("current", out var cEl) ? cEl.GetString() ?? "" : "";
                    var nxt = root.TryGetProperty("next", out var nEl) ? nEl.GetString() ?? "" : "";
                    _lyricForm.UpdateLyric(cur, nxt);
                    break;
            }
        }
        catch
        {
        }
    }

    private float DpiScale => Math.Max(1.0f, DeviceDpi / 96.0f);

    private Padding NormalBorderPadding()
    {
        return Padding.Empty;
    }

    private void RestoreFromMaximizedForDrag()
    {
        var cursor = Cursor.Position;
        var screen = Screen.FromPoint(cursor).WorkingArea;
        float ratioX = (float)(cursor.X - Left) / Math.Max(1, Width);
        WindowState = FormWindowState.Normal;
        Padding = NormalBorderPadding();
        int miniW = (int)Math.Round(420 * DpiScale);
        int miniH = (int)Math.Round(760 * DpiScale);
        Width = Math.Clamp(_settings.IsMiniMode ? miniW : _settings.StandardWidth, (int)Math.Round(390 * DpiScale), screen.Width);
        Height = Math.Clamp(_settings.IsMiniMode ? miniH : _settings.StandardHeight, (int)Math.Round(580 * DpiScale), screen.Height);
        Left = (int)(cursor.X - Width * ratioX);
        Top = Math.Max(screen.Top, cursor.Y - 16);
        PushHostStateToWeb();
    }

    private void ToggleMaximize()
    {
        if (WindowState == FormWindowState.Maximized)
        {
            WindowState = FormWindowState.Normal;
            Padding = NormalBorderPadding();
            _settings.WindowMaximized = false;
        }
        else
        {
            MaximizedBounds = Screen.FromControl(this).WorkingArea;
            if (_settings.IsMiniMode) _settings.IsMiniMode = false;
            Padding = Padding.Empty;
            WindowState = FormWindowState.Maximized;
            _settings.WindowMaximized = true;
        }
        _settings.Save();
        PushHostStateToWeb();
        SyncTrayMenuText();
    }

    private void SetFullscreen(bool enable)
    {
        if (_isFullscreen == enable) return;
        if (enable)
        {
            if (_settings.IsMiniMode)
            {
                _settings.IsMiniMode = false;
            }
            _preFullscreenWindowState = WindowState;
            _preFullscreenBounds = WindowState == FormWindowState.Normal ? Bounds : RestoreBounds;
            _isFullscreen = true;
            var screenBounds = Screen.FromControl(this).Bounds;
            WindowState = FormWindowState.Normal;
            Padding = Padding.Empty;
            ApplyWin11RoundedCorners(false);
            Bounds = screenBounds;
            TopMost = false;
            Activate();
        }
        else
        {
            _isFullscreen = false;
            ApplyWin11RoundedCorners(true);
            if (_preFullscreenWindowState == FormWindowState.Maximized)
            {
                MaximizedBounds = Screen.FromControl(this).WorkingArea;
                Padding = Padding.Empty;
                WindowState = FormWindowState.Maximized;
            }
            else
            {
                WindowState = FormWindowState.Normal;
                Padding = NormalBorderPadding();
                if (_preFullscreenBounds.Width >= 390 && _preFullscreenBounds.Height >= 580)
                {
                    Bounds = _preFullscreenBounds;
                }
            }
        }
        PushHostStateToWeb();
        SyncTrayMenuText();
    }

    private void ToggleMiniMode()
    {
        if (_isFullscreen) SetFullscreen(false);
        if (WindowState == FormWindowState.Maximized)
        {
            WindowState = FormWindowState.Normal;
            Padding = NormalBorderPadding();
            _settings.WindowMaximized = false;
        }
        var wa = Screen.FromControl(this).WorkingArea;
        float scale = DpiScale;
        if (!_settings.IsMiniMode)
        {
            _settings.StandardWidth = Width;
            _settings.StandardHeight = Height;
            _settings.IsMiniMode = true;
            int targetW = Math.Min((int)Math.Round(420 * scale), wa.Width - 40);
            int targetH = Math.Min((int)Math.Round(760 * scale), wa.Height - 40);
            int targetX = Math.Clamp(Right - targetW, wa.Left, wa.Right - targetW);
            int targetY = Math.Clamp(Top, wa.Top, wa.Bottom - targetH);
            Bounds = new Rectangle(targetX, targetY, targetW, targetH);
        }
        else
        {
            _settings.IsMiniMode = false;
            int minStdW = (int)Math.Round(960 * scale);
            int minStdH = (int)Math.Round(660 * scale);
            int targetW = Math.Clamp(Math.Max(_settings.StandardWidth, minStdW), minStdW, wa.Width - 20);
            int targetH = Math.Clamp(Math.Max(_settings.StandardHeight, minStdH), minStdH, wa.Height - 20);
            int targetX = Math.Clamp(Left - (targetW - Width) / 2, wa.Left, wa.Right - targetW);
            int targetY = Math.Clamp(Top, wa.Top, wa.Bottom - targetH);
            Bounds = new Rectangle(targetX, targetY, targetW, targetH);
        }
        _settings.Save();
        PushHostStateToWeb();
        SyncTrayMenuText();
    }

    private void SetDesktopLyricsVisible(bool visible)
    {
        if (visible) _lyricForm.Show();
        else _lyricForm.Hide();
        _settings.DesktopLyricsVisible = visible;
        _settings.Save();
        PushHostStateToWeb();
        SyncTrayMenuText();
    }

    private void PushHostStateToWeb()
    {
        if (!_webReady || _webView.CoreWebView2 == null) return;
        try
        {
            var payload = JsonSerializer.Serialize(new
            {
                maximized = WindowState == FormWindowState.Maximized,
                fullscreen = _isFullscreen,
                lyricsVisible = _lyricForm.Visible,
                lyricsLocked = _lyricForm.IsLocked,
                miniMode = _settings.IsMiniMode
            });
            _ = _webView.CoreWebView2.ExecuteScriptAsync($"window.__lgmpUpdateHostState && window.__lgmpUpdateHostState({payload});");
        }
        catch
        {
        }
    }

    private void SendMediaAction(string action)
    {
        if (!_webReady || _webView.CoreWebView2 == null) return;
        try
        {
            var safe = JsonSerializer.Serialize(action);
            _ = _webView.CoreWebView2.ExecuteScriptAsync($"window.__nativeMediaAction && window.__nativeMediaAction({safe});");
        }
        catch
        {
        }
    }

    private void PrewarmPersistedLocalLibrary()
    {
        try
        {
            List<string> filesSnapshot;
            List<string> foldersSnapshot;
            bool dirty = false;

            lock (_localSettingsLock)
            {
                var seenFiles = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
                var cleanedFiles = new List<string>();
                foreach (var raw in _settings.LocalFiles)
                {
                    if (string.IsNullOrWhiteSpace(raw)) { dirty = true; continue; }
                    string full;
                    try { full = Path.GetFullPath(raw); } catch { dirty = true; continue; }
                    if (!AudioExtensions.Contains(Path.GetExtension(full)) || !File.Exists(full))
                    {
                        dirty = true;
                        continue;
                    }
                    if (!seenFiles.Add(full))
                    {
                        dirty = true;
                        continue;
                    }
                    cleanedFiles.Add(full);
                }

                var seenFolders = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
                var cleanedFolders = new List<string>();
                foreach (var raw in _settings.LocalFolders)
                {
                    if (string.IsNullOrWhiteSpace(raw)) { dirty = true; continue; }
                    string full;
                    try { full = Path.GetFullPath(raw); } catch { dirty = true; continue; }
                    if (!Directory.Exists(full))
                    {
                        dirty = true;
                        continue;
                    }
                    if (!seenFolders.Add(full))
                    {
                        dirty = true;
                        continue;
                    }
                    cleanedFolders.Add(full);
                }

                if (dirty)
                {
                    _settings.LocalFiles = cleanedFiles;
                    _settings.LocalFolders = cleanedFolders;
                }

                filesSnapshot = new List<string>(cleanedFiles);
                foldersSnapshot = new List<string>(cleanedFolders);
            }

            if (dirty)
            {
                _settings.Save();
            }

            int registeredCount = 0;
            var registeredPaths = new HashSet<string>(StringComparer.OrdinalIgnoreCase);

            foreach (var file in filesSnapshot)
            {
                if (registeredCount >= MaxLocalLibraryTracks) break;
                if (registeredPaths.Add(file))
                {
                    _server.RegisterLocalTrack(file);
                    registeredCount++;
                }
            }

            var enumOpts = new EnumerationOptions
            {
                RecurseSubdirectories = true,
                IgnoreInaccessible = true
            };

            foreach (var folder in foldersSnapshot)
            {
                if (registeredCount >= MaxLocalLibraryTracks) break;
                try
                {
                    foreach (var file in Directory.EnumerateFiles(folder, "*.*", enumOpts))
                    {
                        if (!AudioExtensions.Contains(Path.GetExtension(file))) continue;
                        if (registeredPaths.Add(file))
                        {
                            _server.RegisterLocalTrack(file);
                            registeredCount++;
                            if (registeredCount >= MaxLocalLibraryTracks) break;
                        }
                    }
                }
                catch
                {
                }
            }
        }
        catch
        {
        }
    }

    private void PushScannedTracksToWeb(IReadOnlyCollection<LocalServer.LocalTrackItem> tracks)
    {
        if (tracks.Count == 0 || _webView.CoreWebView2 == null) return;
        try
        {
            var json = JsonSerializer.Serialize(tracks);
            var jsArg = JsonSerializer.Serialize(json);
            _ = _webView.CoreWebView2.ExecuteScriptAsync($"window.onAndroidLocalTracksScanned && window.onAndroidLocalTracksScanned({jsArg});");
        }
        catch
        {
        }
    }

    private static string ReadLrcTextSmart(string lrcPath)
    {
        try
        {
            var info = new FileInfo(lrcPath);
            if (!info.Exists || info.Length <= 0 || info.Length > 5 * 1024 * 1024) return "";

            byte[] bytes = File.ReadAllBytes(lrcPath);
            if (bytes.Length >= 3 && bytes[0] == 0xEF && bytes[1] == 0xBB && bytes[2] == 0xBF)
            {
                return Encoding.UTF8.GetString(bytes, 3, bytes.Length - 3).TrimStart('\uFEFF');
            }
            if (bytes.Length >= 2 && bytes[0] == 0xFF && bytes[1] == 0xFE)
            {
                return Encoding.Unicode.GetString(bytes, 2, bytes.Length - 2).TrimStart('\uFEFF');
            }
            if (bytes.Length >= 2 && bytes[0] == 0xFE && bytes[1] == 0xFF)
            {
                return Encoding.BigEndianUnicode.GetString(bytes, 2, bytes.Length - 2).TrimStart('\uFEFF');
            }

            try
            {
                return StrictUtf8NoBom.GetString(bytes).TrimStart('\uFEFF');
            }
            catch (DecoderFallbackException)
            {
                try
                {
                    return Encoding.GetEncoding("GB18030").GetString(bytes);
                }
                catch
                {
                    return Encoding.UTF8.GetString(bytes);
                }
            }
        }
        catch
        {
            return "";
        }
    }

    private async Task HandleDroppedFilesAsync(IReadOnlyList<string> rawPaths)
    {
        try
        {
            var (registeredTracks, droppedLrcs) = await Task.Run(() =>
            {
                var uniqueInputs = new List<string>(rawPaths.Count);
                var seenInputs = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
                foreach (var raw in rawPaths)
                {
                    if (string.IsNullOrWhiteSpace(raw)) continue;
                    string full;
                    try { full = Path.GetFullPath(raw); }
                    catch { continue; }
                    if (seenInputs.Add(full))
                    {
                        uniqueInputs.Add(full);
                    }
                }

                var newFolders = new List<string>();
                var newDirectAudioFiles = new List<string>();
                var audioPathsToRegister = new List<string>();
                var seenAudioPaths = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
                var lrcItems = new List<(string FileName, string Content)>();

                var enumOpts = new EnumerationOptions
                {
                    RecurseSubdirectories = true,
                    IgnoreInaccessible = true
                };

                foreach (var path in uniqueInputs)
                {
                    if (Directory.Exists(path))
                    {
                        newFolders.Add(path);
                        if (audioPathsToRegister.Count < MaxLocalLibraryTracks)
                        {
                            try
                            {
                                foreach (var file in Directory.EnumerateFiles(path, "*.*", enumOpts))
                                {
                                    if (!AudioExtensions.Contains(Path.GetExtension(file))) continue;
                                    if (seenAudioPaths.Add(file))
                                    {
                                        audioPathsToRegister.Add(file);
                                        if (audioPathsToRegister.Count >= MaxLocalLibraryTracks) break;
                                    }
                                }
                            }
                            catch
                            {
                            }
                        }
                    }
                    else if (File.Exists(path))
                    {
                        var ext = Path.GetExtension(path);
                        if (AudioExtensions.Contains(ext))
                        {
                            newDirectAudioFiles.Add(path);
                            if (audioPathsToRegister.Count < MaxLocalLibraryTracks && seenAudioPaths.Add(path))
                            {
                                audioPathsToRegister.Add(path);
                            }
                        }
                        else if (path.EndsWith(".lrc", StringComparison.OrdinalIgnoreCase))
                        {
                            var lrcText = ReadLrcTextSmart(path);
                            if (!string.IsNullOrWhiteSpace(lrcText))
                            {
                                lrcItems.Add((Path.GetFileName(path), lrcText));
                            }
                        }
                    }
                }

                var tracks = new List<LocalServer.LocalTrackItem>(audioPathsToRegister.Count);
                foreach (var audioFile in audioPathsToRegister)
                {
                    try
                    {
                        tracks.Add(_server.RegisterLocalTrack(audioFile));
                    }
                    catch
                    {
                    }
                }

                bool settingsChanged = false;
                lock (_localSettingsLock)
                {
                    if (newFolders.Count > 0)
                    {
                        var existingFolders = new HashSet<string>(_settings.LocalFolders, StringComparer.OrdinalIgnoreCase);
                        foreach (var folder in newFolders)
                        {
                            if (existingFolders.Add(folder))
                            {
                                _settings.LocalFolders.Add(folder);
                                settingsChanged = true;
                            }
                        }
                    }

                    if (newDirectAudioFiles.Count > 0)
                    {
                        var existingFiles = new HashSet<string>(_settings.LocalFiles, StringComparer.OrdinalIgnoreCase);
                        foreach (var file in newDirectAudioFiles)
                        {
                            if (existingFiles.Add(file))
                            {
                                _settings.LocalFiles.Add(file);
                                settingsChanged = true;
                            }
                        }
                        if (_settings.LocalFiles.Count > MaxLocalLibraryTracks)
                        {
                            _settings.LocalFiles.RemoveRange(0, _settings.LocalFiles.Count - MaxLocalLibraryTracks);
                            settingsChanged = true;
                        }
                    }
                }

                if (settingsChanged)
                {
                    _settings.Save();
                }

                return (tracks, lrcItems);
            });

            if (_isExiting || _webView.CoreWebView2 == null) return;

            if (registeredTracks.Count > 0)
            {
                PushScannedTracksToWeb(registeredTracks);
            }

            if (droppedLrcs.Count > 0)
            {
                foreach (var (fileName, content) in droppedLrcs)
                {
                    var jsContent = JsonSerializer.Serialize(content);
                    var jsFileName = JsonSerializer.Serialize(fileName);
                    _ = _webView.CoreWebView2.ExecuteScriptAsync(
                        $"window.__lgmpApplyDroppedLrcText && window.__lgmpApplyDroppedLrcText({jsContent}, {jsFileName});");
                }
            }

            if (registeredTracks.Count == 0 && droppedLrcs.Count == 0)
            {
                _ = _webView.CoreWebView2.ExecuteScriptAsync(
                    "typeof showToast === 'function' && showToast('未在拖入项中发现支持的音频或 LRC 歌词文件');");
            }
        }
        catch
        {
        }
    }

    private int GetTargetThumbIconSide()
    {
        Size sm = SystemInformation.SmallIconSize;
        int sysSide = Math.Max(sm.Width, sm.Height);
        int dpiSide = (int)Math.Round(16 * DpiScale);
        return Math.Clamp(Math.Max(sysSide, dpiSide), 16, 64);
    }

    private void EnsureTaskbarThumbIcons(bool forceRebuild = false)
    {
        int side = GetTargetThumbIconSide();
        if (!forceRebuild &&
            _thumbIconPixelSide == side &&
            _thumbIconPrev != null &&
            _thumbIconPlay != null &&
            _thumbIconPause != null &&
            _thumbIconNext != null)
        {
            return;
        }

        var oldPrev = _thumbIconPrev;
        var oldPlay = _thumbIconPlay;
        var oldPause = _thumbIconPause;
        var oldNext = _thumbIconNext;
        var oldHPrev = _hIconPrev;
        var oldHPlay = _hIconPlay;
        var oldHPause = _hIconPause;
        var oldHNext = _hIconNext;

        (_thumbIconPrev, _hIconPrev) = CreateThumbVectorIcon(ThumbGlyphKind.Prev, side);
        (_thumbIconPlay, _hIconPlay) = CreateThumbVectorIcon(ThumbGlyphKind.Play, side);
        (_thumbIconPause, _hIconPause) = CreateThumbVectorIcon(ThumbGlyphKind.Pause, side);
        (_thumbIconNext, _hIconNext) = CreateThumbVectorIcon(ThumbGlyphKind.Next, side);
        _thumbIconPixelSide = side;

        DestroySingleThumbIcon(oldPrev, oldHPrev);
        DestroySingleThumbIcon(oldPlay, oldHPlay);
        DestroySingleThumbIcon(oldPause, oldHPause);
        DestroySingleThumbIcon(oldNext, oldHNext);
    }

    private static void DestroySingleThumbIcon(Icon? icon, IntPtr hIcon)
    {
        try { icon?.Dispose(); } catch { }
        try
        {
            if (hIcon != IntPtr.Zero) DestroyIcon(hIcon);
        }
        catch
        {
        }
    }

    private static (Icon Icon, IntPtr Handle) CreateThumbVectorIcon(ThumbGlyphKind kind, int side)
    {
        using var bmp = new Bitmap(side, side, PixelFormat.Format32bppArgb);
        using (var g = Graphics.FromImage(bmp))
        {
            g.Clear(Color.Transparent);
            g.SmoothingMode = SmoothingMode.AntiAlias;
            g.PixelOffsetMode = PixelOffsetMode.HighQuality;
            g.CompositingQuality = CompositingQuality.HighQuality;

            float s = side / 16f;
            using var brush = new SolidBrush(Color.White);
            using var roundPen = new Pen(Color.White, Math.Max(1f, 1.05f * s))
            {
                LineJoin = LineJoin.Round,
                StartCap = LineCap.Round,
                EndCap = LineCap.Round
            };

            switch (kind)
            {
                case ThumbGlyphKind.Prev:
                {
                    FillRoundedRect(g, brush, 2.75f * s, 3.1f * s, 1.9f * s, 9.8f * s, 0.9f * s);
                    var tri = new[]
                    {
                        new PointF(5.85f * s, 8.0f * s),
                        new PointF(12.35f * s, 3.65f * s),
                        new PointF(12.35f * s, 12.35f * s)
                    };
                    g.FillPolygon(brush, tri);
                    g.DrawPolygon(roundPen, tri);
                    break;
                }
                case ThumbGlyphKind.Next:
                {
                    FillRoundedRect(g, brush, 11.35f * s, 3.1f * s, 1.9f * s, 9.8f * s, 0.9f * s);
                    var tri = new[]
                    {
                        new PointF(10.15f * s, 8.0f * s),
                        new PointF(3.65f * s, 3.65f * s),
                        new PointF(3.65f * s, 12.35f * s)
                    };
                    g.FillPolygon(brush, tri);
                    g.DrawPolygon(roundPen, tri);
                    break;
                }
                case ThumbGlyphKind.Play:
                {
                    var tri = new[]
                    {
                        new PointF(4.65f * s, 3.35f * s),
                        new PointF(12.35f * s, 8.0f * s),
                        new PointF(4.65f * s, 12.65f * s)
                    };
                    g.FillPolygon(brush, tri);
                    g.DrawPolygon(roundPen, tri);
                    break;
                }
                case ThumbGlyphKind.Pause:
                {
                    FillRoundedRect(g, brush, 3.8f * s, 2.95f * s, 2.7f * s, 10.1f * s, 1.15f * s);
                    FillRoundedRect(g, brush, 9.5f * s, 2.95f * s, 2.7f * s, 10.1f * s, 1.15f * s);
                    break;
                }
            }
        }

        IntPtr hIcon = bmp.GetHicon();
        return (Icon.FromHandle(hIcon), hIcon);
    }

    private static void FillRoundedRect(Graphics g, Brush brush, float x, float y, float w, float h, float r)
    {
        float d = Math.Min(Math.Min(w, h), r * 2f);
        if (d <= 0.5f)
        {
            g.FillRectangle(brush, x, y, w, h);
            return;
        }
        using var path = new GraphicsPath();
        path.AddArc(x, y, d, d, 180f, 90f);
        path.AddArc(x + w - d, y, d, d, 270f, 90f);
        path.AddArc(x + w - d, y + h - d, d, d, 0f, 90f);
        path.AddArc(x, y + h - d, d, d, 90f, 90f);
        path.CloseFigure();
        g.FillPath(brush, path);
    }

    private static THUMBBUTTON CreateThumbButton(uint id, IntPtr hIcon, string tooltip)
    {
        return new THUMBBUTTON
        {
            dwMask = THB_ICON | THB_TOOLTIP | THB_FLAGS,
            iId = id,
            iBitmap = 0,
            hIcon = hIcon,
            szTip = tooltip,
            dwFlags = THBF_ENABLED
        };
    }

    private THUMBBUTTON[]? BuildAllThumbButtons()
    {
        EnsureTaskbarThumbIcons();
        var toggleIcon = _isPlaying ? _thumbIconPause : _thumbIconPlay;
        if (_thumbIconPrev == null || toggleIcon == null || _thumbIconNext == null) return null;

        return new[]
        {
            CreateThumbButton(THUMB_BTN_PREV, _thumbIconPrev.Handle, "上一首"),
            CreateThumbButton(THUMB_BTN_TOGGLE, toggleIcon.Handle, _isPlaying ? "暂停" : "播放"),
            CreateThumbButton(THUMB_BTN_NEXT, _thumbIconNext.Handle, "下一首")
        };
    }

    private void EnsureTaskbarThumbBarInitialized()
    {
        try
        {
            if (_isExiting || !IsHandleCreated) return;

            if (_taskbarList == null)
            {
                var instance = (ITaskbarList3)new TaskbarListComObject();
                int initHr = instance.HrInit();
                if (initHr < 0)
                {
                    try { Marshal.FinalReleaseComObject(instance); } catch { }
                    return;
                }
                _taskbarList = instance;
            }

            if (_thumbBarAdded) return;

            var buttons = BuildAllThumbButtons();
            if (buttons == null) return;

            int hr = _taskbarList.ThumbBarAddButtons(Handle, (uint)buttons.Length, buttons);
            if (hr >= 0)
            {
                _thumbBarAdded = true;
            }
        }
        catch
        {
        }
    }

    private void UpdateTaskbarThumbBarState()
    {
        try
        {
            if (_isExiting || !IsHandleCreated) return;
            if (!_thumbBarAdded || _taskbarList == null)
            {
                if (Visible)
                {
                    EnsureTaskbarThumbBarInitialized();
                }
                return;
            }

            EnsureTaskbarThumbIcons();
            var toggleIcon = _isPlaying ? _thumbIconPause : _thumbIconPlay;
            if (toggleIcon == null) return;

            var update = new[]
            {
                CreateThumbButton(THUMB_BTN_TOGGLE, toggleIcon.Handle, _isPlaying ? "暂停" : "播放")
            };
            _taskbarList.ThumbBarUpdateButtons(Handle, (uint)update.Length, update);
        }
        catch
        {
        }
    }

    private void RefreshTaskbarThumbIconsForDpi()
    {
        try
        {
            if (_isExiting || !IsHandleCreated) return;
            int targetSide = GetTargetThumbIconSide();
            if (targetSide == _thumbIconPixelSide) return;

            var oldPrev = _thumbIconPrev;
            var oldPlay = _thumbIconPlay;
            var oldPause = _thumbIconPause;
            var oldNext = _thumbIconNext;
            var oldHPrev = _hIconPrev;
            var oldHPlay = _hIconPlay;
            var oldHPause = _hIconPause;
            var oldHNext = _hIconNext;

            (_thumbIconPrev, _hIconPrev) = CreateThumbVectorIcon(ThumbGlyphKind.Prev, targetSide);
            (_thumbIconPlay, _hIconPlay) = CreateThumbVectorIcon(ThumbGlyphKind.Play, targetSide);
            (_thumbIconPause, _hIconPause) = CreateThumbVectorIcon(ThumbGlyphKind.Pause, targetSide);
            (_thumbIconNext, _hIconNext) = CreateThumbVectorIcon(ThumbGlyphKind.Next, targetSide);
            _thumbIconPixelSide = targetSide;

            if (_thumbBarAdded && _taskbarList != null)
            {
                var buttons = BuildAllThumbButtons();
                if (buttons != null)
                {
                    _taskbarList.ThumbBarUpdateButtons(Handle, (uint)buttons.Length, buttons);
                }
            }

            DestroySingleThumbIcon(oldPrev, oldHPrev);
            DestroySingleThumbIcon(oldPlay, oldHPlay);
            DestroySingleThumbIcon(oldPause, oldHPause);
            DestroySingleThumbIcon(oldNext, oldHNext);
        }
        catch
        {
        }
    }

    private void ReleaseTaskbarComObject()
    {
        var com = _taskbarList;
        _taskbarList = null;
        if (com != null)
        {
            try { Marshal.FinalReleaseComObject(com); } catch { }
        }
    }

    private void DisposeTaskbarThumbResources()
    {
        _thumbBarAdded = false;
        ReleaseTaskbarComObject();

        DestroySingleThumbIcon(_thumbIconPrev, _hIconPrev);
        DestroySingleThumbIcon(_thumbIconPlay, _hIconPlay);
        DestroySingleThumbIcon(_thumbIconPause, _hIconPause);
        DestroySingleThumbIcon(_thumbIconNext, _hIconNext);

        _thumbIconPrev = null;
        _thumbIconPlay = null;
        _thumbIconPause = null;
        _thumbIconNext = null;
        _hIconPrev = IntPtr.Zero;
        _hIconPlay = IntPtr.Zero;
        _hIconPause = IntPtr.Zero;
        _hIconNext = IntPtr.Zero;
        _thumbIconPixelSide = 0;
    }

    private async void OpenAndScanLocalFolder()
    {
        if (_isLocalDialogBusy) return;
        _isLocalDialogBusy = true;
        try
        {
            RestoreFromTray();
            using var dlg = new FolderBrowserDialog
            {
                Description = "选择包含本地音乐（MP3 / FLAC / WAV / M4A / OGG / AAC / OPUS / WMA）的文件夹",
                UseDescriptionForTitle = true,
                ShowNewFolderButton = false
            };
            if (dlg.ShowDialog(this) != DialogResult.OK || string.IsNullOrWhiteSpace(dlg.SelectedPath)) return;

            string folder;
            try { folder = Path.GetFullPath(dlg.SelectedPath); }
            catch { folder = dlg.SelectedPath; }

            var found = await Task.Run(() =>
            {
                var list = new List<LocalServer.LocalTrackItem>();
                try
                {
                    var enumOpts = new EnumerationOptions
                    {
                        RecurseSubdirectories = true,
                        IgnoreInaccessible = true
                    };
                    foreach (var file in Directory.EnumerateFiles(folder, "*.*", enumOpts))
                    {
                        if (!AudioExtensions.Contains(Path.GetExtension(file))) continue;
                        list.Add(_server.RegisterLocalTrack(file));
                        if (list.Count >= MaxLocalLibraryTracks) break;
                    }
                }
                catch
                {
                }
                return list;
            });

            if (found.Count == 0)
            {
                MessageBox.Show(
                    this,
                    "所选文件夹中未找到支持的音频文件（MP3 / FLAC / WAV / M4A / OGG / AAC / OPUS / WMA）。",
                    "未发现音频",
                    MessageBoxButtons.OK,
                    MessageBoxIcon.Information);
                return;
            }

            bool addedFolder = false;
            lock (_localSettingsLock)
            {
                if (!_settings.LocalFolders.Any(f => string.Equals(f, folder, StringComparison.OrdinalIgnoreCase)))
                {
                    _settings.LocalFolders.Add(folder);
                    addedFolder = true;
                }
            }
            if (addedFolder)
            {
                _settings.Save();
            }

            PushScannedTracksToWeb(found);
        }
        finally
        {
            _isLocalDialogBusy = false;
        }
    }

    private async void OpenAndPickLocalFiles()
    {
        if (_isLocalDialogBusy) return;
        _isLocalDialogBusy = true;
        try
        {
            RestoreFromTray();
            using var dlg = new OpenFileDialog
            {
                Title = "选择要导入的本地音频文件（可多选）",
                Filter = "音频文件 (*.mp3;*.flac;*.wav;*.m4a;*.ogg;*.aac;*.opus;*.wma)|*.mp3;*.flac;*.wav;*.m4a;*.ogg;*.aac;*.opus;*.wma|所有文件 (*.*)|*.*",
                Multiselect = true,
                CheckFileExists = true
            };
            if (dlg.ShowDialog(this) != DialogResult.OK || dlg.FileNames.Length == 0) return;

            var selected = dlg.FileNames.Take(MaxLocalLibraryTracks).ToArray();
            var found = await Task.Run(() =>
            {
                var list = new List<LocalServer.LocalTrackItem>(selected.Length);
                foreach (var file in selected)
                {
                    if (!AudioExtensions.Contains(Path.GetExtension(file)) || !File.Exists(file)) continue;
                    list.Add(_server.RegisterLocalTrack(file));
                }
                return list;
            });

            if (found.Count == 0) return;

            bool updatedFiles = false;
            lock (_localSettingsLock)
            {
                var existingSet = new HashSet<string>(_settings.LocalFiles, StringComparer.OrdinalIgnoreCase);
                foreach (var raw in selected)
                {
                    string full;
                    try { full = Path.GetFullPath(raw); } catch { continue; }
                    if (AudioExtensions.Contains(Path.GetExtension(full)) && File.Exists(full) && existingSet.Add(full))
                    {
                        _settings.LocalFiles.Add(full);
                        updatedFiles = true;
                    }
                }
                if (_settings.LocalFiles.Count > MaxLocalLibraryTracks)
                {
                    _settings.LocalFiles.RemoveRange(0, _settings.LocalFiles.Count - MaxLocalLibraryTracks);
                    updatedFiles = true;
                }
            }
            if (updatedFiles)
            {
                _settings.Save();
            }

            PushScannedTracksToWeb(found);
        }
        finally
        {
            _isLocalDialogBusy = false;
        }
    }

    public void RestoreFromTray()
    {
        if (InvokeRequired) { BeginInvoke(RestoreFromTray); return; }
        if (!Visible) Show();
        if (WindowState == FormWindowState.Minimized)
        {
            WindowState = _settings.WindowMaximized ? FormWindowState.Maximized : FormWindowState.Normal;
        }
        Activate();
        BringToFront();
    }

    private void ExitApplication()
    {
        _isExiting = true;
        SaveCurrentBounds();
        _trayIcon.Visible = false;
        _trayIcon.Dispose();
        _lyricForm.Close();
        _lyricForm.Dispose();
        Close();
    }

    private void SaveCurrentBounds()
    {
        if (_isFullscreen)
        {
            if (_preFullscreenWindowState == FormWindowState.Normal && _preFullscreenBounds.Width >= 390 && _preFullscreenBounds.Height >= 580)
            {
                _settings.WindowX = _preFullscreenBounds.X;
                _settings.WindowY = _preFullscreenBounds.Y;
                _settings.WindowWidth = _preFullscreenBounds.Width;
                _settings.WindowHeight = _preFullscreenBounds.Height;
                if (!_settings.IsMiniMode)
                {
                    _settings.StandardWidth = _preFullscreenBounds.Width;
                    _settings.StandardHeight = _preFullscreenBounds.Height;
                }
            }
            _settings.WindowMaximized = _preFullscreenWindowState == FormWindowState.Maximized;
            _settings.Save();
            return;
        }
        if (WindowState == FormWindowState.Normal)
        {
            _settings.WindowX = Left;
            _settings.WindowY = Top;
            _settings.WindowWidth = Width;
            _settings.WindowHeight = Height;
            if (!_settings.IsMiniMode)
            {
                _settings.StandardWidth = Width;
                _settings.StandardHeight = Height;
            }
        }
        _settings.WindowMaximized = WindowState == FormWindowState.Maximized;
        _settings.Save();
    }

    private void MainForm_Resize(object? sender, EventArgs e)
    {
        if (_isFullscreen || WindowState == FormWindowState.Maximized)
        {
            Padding = Padding.Empty;
        }
        else if (WindowState == FormWindowState.Normal)
        {
            Padding = NormalBorderPadding();
        }
        PushHostStateToWeb();
    }

    private void MainForm_Move(object? sender, EventArgs e)
    {
        if (!_isFullscreen && WindowState == FormWindowState.Normal)
        {
            MaximizedBounds = Screen.FromControl(this).WorkingArea;
        }
    }

    private void MainForm_FormClosing(object? sender, FormClosingEventArgs e)
    {
        if (!_isExiting && _settings.CloseToTray && e.CloseReason == CloseReason.UserClosing)
        {
            e.Cancel = true;
            SaveCurrentBounds();
            Hide();
            if (!_settings.ShownTrayHint)
            {
                _settings.ShownTrayHint = true;
                _settings.Save();
                _trayIcon.ShowBalloonTip(2500, "LGMP 已最小化到托盘", "音乐仍在后台播放，点击托盘图标恢复窗口，右键可退出。", ToolTipIcon.None);
            }
            return;
        }

        UnregisterGlobalHotkeys();
        DisposeTaskbarThumbResources();
        SaveCurrentBounds();
        _trayIcon.Visible = false;
    }

    protected override void WndProc(ref Message m)
    {
        if (WM_TASKBAR_BUTTON_CREATED != 0 && m.Msg == WM_TASKBAR_BUTTON_CREATED)
        {
            base.WndProc(ref m);
            try
            {
                _thumbBarAdded = false;
                ReleaseTaskbarComObject();
                EnsureTaskbarThumbBarInitialized();
            }
            catch
            {
            }
            return;
        }

        if (m.Msg == WM_COMMAND)
        {
            try
            {
                long wp = m.WParam.ToInt64();
                int notifyCode = (int)((wp >> 16) & 0xFFFF);
                uint btnId = (uint)(wp & 0xFFFF);
                if (notifyCode == THBN_CLICKED)
                {
                    switch (btnId)
                    {
                        case THUMB_BTN_PREV:
                            SendMediaAction("prev");
                            m.Result = IntPtr.Zero;
                            return;
                        case THUMB_BTN_TOGGLE:
                            SendMediaAction("toggle");
                            m.Result = IntPtr.Zero;
                            return;
                        case THUMB_BTN_NEXT:
                            SendMediaAction("next");
                            m.Result = IntPtr.Zero;
                            return;
                    }
                }
            }
            catch
            {
            }
        }

        if (m.Msg == WM_HOTKEY)
        {
            switch (m.WParam.ToInt32())
            {
                case HK_TOGGLE_PLAY:
                    SendMediaAction("toggle");
                    break;
                case HK_PREV_TRACK:
                    SendMediaAction("prev");
                    break;
                case HK_NEXT_TRACK:
                    SendMediaAction("next");
                    break;
                case HK_TOGGLE_LYRIC:
                    if (_lyricForm.Visible && _lyricForm.IsLocked)
                    {
                        _lyricForm.SetLocked(false);
                    }
                    else
                    {
                        SetDesktopLyricsVisible(!_lyricForm.Visible);
                    }
                    break;
            }
            return;
        }

        if (m.Msg == WM_NCHITTEST && WindowState == FormWindowState.Normal && !_isFullscreen)
        {
            base.WndProc(ref m);
            var pt = PointToClient(new Point((int)(m.LParam.ToInt64() & 0xFFFF), (int)((m.LParam.ToInt64() >> 16) & 0xFFFF)));
            int grip = (int)Math.Round(8 * DpiScale);
            bool left = pt.X <= grip;
            bool right = pt.X >= ClientSize.Width - grip;
            bool top = pt.Y <= grip;
            bool bottom = pt.Y >= ClientSize.Height - grip;

            if (top && left) m.Result = (IntPtr)HT_TOPLEFT;
            else if (top && right) m.Result = (IntPtr)HT_TOPRIGHT;
            else if (bottom && left) m.Result = (IntPtr)HT_BOTTOMLEFT;
            else if (bottom && right) m.Result = (IntPtr)HT_BOTTOMRIGHT;
            else if (left) m.Result = (IntPtr)HT_LEFT;
            else if (right) m.Result = (IntPtr)HT_RIGHT;
            else if (top) m.Result = (IntPtr)HT_TOP;
            else if (bottom) m.Result = (IntPtr)HT_BOTTOM;
            return;
        }

        base.WndProc(ref m);
    }
}
