using System.Drawing;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Text.Json;
using Microsoft.Web.WebView2.Core;
using Microsoft.Web.WebView2.WinForms;

namespace LGMP.Desktop;

public sealed class MainForm : Form
{
    private const int WM_NCHITTEST = 0x0084;
    private const int WM_NCLBUTTONDOWN = 0x00A1;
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

    private const int DWMWA_WINDOW_CORNER_PREFERENCE = 33;
    private const int DWMWCP_ROUND = 2;

    private const uint MOD_ALT = 0x0001;
    private const uint MOD_CONTROL = 0x0002;
    private const uint MOD_NOREPEAT = 0x4000;

    private const int HK_TOGGLE_PLAY = 1001;
    private const int HK_PREV_TRACK = 1002;
    private const int HK_NEXT_TRACK = 1003;
    private const int HK_TOGGLE_LYRIC = 1004;

    [StructLayout(LayoutKind.Sequential)]
    private struct MARGINS { public int cxLeftWidth, cxRightWidth, cyTopHeight, cyBottomHeight; }

    [DllImport("user32.dll")]
    private static extern bool ReleaseCapture();

    [DllImport("user32.dll")]
    private static extern IntPtr SendMessage(IntPtr hWnd, int msg, IntPtr wParam, IntPtr lParam);

    [DllImport("dwmapi.dll")]
    private static extern int DwmSetWindowAttribute(IntPtr hwnd, int attr, ref int attrValue, int attrSize);

    [DllImport("dwmapi.dll")]
    private static extern int DwmExtendFrameIntoClientArea(IntPtr hWnd, ref MARGINS pMarInset);

    [DllImport("user32.dll")]
    private static extern bool RegisterHotKey(IntPtr hWnd, int id, uint fsModifiers, uint vk);

    [DllImport("user32.dll")]
    private static extern bool UnregisterHotKey(IntPtr hWnd, int id);

    private static readonly HashSet<string> AudioExtensions = new(StringComparer.OrdinalIgnoreCase)
    {
        ".mp3", ".flac", ".wav", ".m4a", ".ogg", ".aac", ".opus", ".wma"
    };

    private readonly LocalServer _server;
    private readonly DesktopSettings _settings;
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
    private string _curTitle = "";
    private string _curArtist = "";

    public MainForm(LocalServer server, DesktopSettings settings)
    {
        _server = server;
        _settings = settings;

        Text = "LGMP";
        Icon = LoadAppIcon();
        FormBorderStyle = FormBorderStyle.None;
        StartPosition = FormStartPosition.Manual;
        BackColor = Color.FromArgb(234, 236, 240);
        MinimumSize = new Size(390, 580);
        DoubleBuffered = true;
        Padding = new Padding(4, 3, 4, 4);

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

        // Floating desktop lyrics window
        _lyricForm = new DesktopLyricForm(_settings.LyricX, _settings.LyricY, _settings.DesktopLyricsLocked);
        _lyricForm.MediaActionRequested += act => SendMediaAction(act);
        _lyricForm.LockStateChanged += locked =>
        {
            _settings.DesktopLyricsLocked = locked;
            _settings.Save();
            SyncTrayMenuText();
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
            DefaultBackgroundColor = Color.White
        };
        Controls.Add(_webView);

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
        RegisterGlobalHotkeys();
    }

    private void ApplyWin11RoundedCorners()
    {
        try
        {
            int pref = DWMWCP_ROUND;
            DwmSetWindowAttribute(Handle, DWMWA_WINDOW_CORNER_PREFERENCE, ref pref, sizeof(int));
            var margins = new MARGINS { cxLeftWidth = 0, cxRightWidth = 0, cyTopHeight = 0, cyBottomHeight = 1 };
            DwmExtendFrameIntoClientArea(Handle, ref margins);
        }
        catch
        {
        }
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
                    if (WindowState == FormWindowState.Maximized)
                    {
                        RestoreFromMaximizedForDrag();
                    }
                    ReleaseCapture();
                    SendMessage(Handle, WM_NCLBUTTONDOWN, (IntPtr)HT_CAPTION, IntPtr.Zero);
                    break;
                case "minimize":
                    WindowState = FormWindowState.Minimized;
                    break;
                case "toggleMaximize":
                    ToggleMaximize();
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
        int p = (int)Math.Round(4 * DpiScale);
        return new Padding(p, Math.Max(3, p - 1), p, p);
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

    private void ToggleMiniMode()
    {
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

    private void OpenAndScanLocalFolder()
    {
        RestoreFromTray();
        using var dlg = new FolderBrowserDialog
        {
            Description = "选择包含本地音乐（MP3 / FLAC / WAV / M4A / OGG）的文件夹",
            UseDescriptionForTitle = true,
            ShowNewFolderButton = false
        };
        if (dlg.ShowDialog(this) != DialogResult.OK || string.IsNullOrWhiteSpace(dlg.SelectedPath)) return;

        var folder = dlg.SelectedPath;
        var found = new List<object>();
        try
        {
            foreach (var file in Directory.EnumerateFiles(folder, "*.*", SearchOption.AllDirectories))
            {
                if (!AudioExtensions.Contains(Path.GetExtension(file))) continue;
                var stem = Path.GetFileNameWithoutExtension(file);
                string artist = "本地音乐";
                string title = stem;
                int sep = stem.IndexOf(" - ", StringComparison.Ordinal);
                if (sep > 0 && sep + 3 < stem.Length)
                {
                    artist = stem[..sep].Trim();
                    title = stem[(sep + 3)..].Trim();
                }
                var url = _server.RegisterLocalFile(file);
                found.Add(new
                {
                    title,
                    artist,
                    duration = 0,
                    uri = url
                });
                if (found.Count >= 500) break;
            }
        }
        catch
        {
        }

        if (found.Count == 0)
        {
            MessageBox.Show(this, "所选文件夹中未找到支持的音频文件（MP3 / FLAC / WAV / M4A / OGG）。", "未发现音频", MessageBoxButtons.OK, MessageBoxIcon.Information);
            return;
        }

        var json = JsonSerializer.Serialize(found);
        var jsArg = JsonSerializer.Serialize(json);
        _ = _webView.CoreWebView2?.ExecuteScriptAsync($"window.onAndroidLocalTracksScanned && window.onAndroidLocalTracksScanned({jsArg});");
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
        if (WindowState == FormWindowState.Maximized)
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
        if (WindowState == FormWindowState.Normal)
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
        SaveCurrentBounds();
        _trayIcon.Visible = false;
    }

    protected override void WndProc(ref Message m)
    {
        if (m.Msg == WM_HOTKEY)
        {
            switch (m.WParam.ToInt32())
            {
                case HK_TOGGLE_PLAY: SendMediaAction("toggle"); break;
                case HK_PREV_TRACK: SendMediaAction("prev"); break;
                case HK_NEXT_TRACK: SendMediaAction("next"); break;
                case HK_TOGGLE_LYRIC: SetDesktopLyricsVisible(!_lyricForm.Visible); break;
            }
            return;
        }

        if (m.Msg == WM_NCHITTEST && WindowState == FormWindowState.Normal)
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
