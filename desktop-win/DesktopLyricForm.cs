using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.Drawing.Text;
using System.Runtime.InteropServices;

namespace LGMP.Desktop;

/// <summary>
/// Per-pixel alpha floating desktop lyrics bar (UpdateLayeredWindow) with Per-Monitor V2 DPI scaling,
/// dual-layer vector outline + vertical gradient 4-color themes, font scaling, & click-through lock toast.
/// </summary>
public sealed class DesktopLyricForm : Form
{
    private const int BaseWidth = 860;
    private const int BaseHeight = 124;
    private const float MinFontScale = 0.85f;
    private const float MaxFontScale = 1.35f;
    private const float FontScaleStep = 0.08f;

    private const int WS_EX_LAYERED = 0x00080000;
    private const int WS_EX_TRANSPARENT = 0x00000020;
    private const int WS_EX_TOOLWINDOW = 0x00000080;
    private const int WS_EX_NOACTIVATE = 0x08000000;
    private const int GWL_EXSTYLE = -20;
    private const byte AC_SRC_OVER = 0x00;
    private const byte AC_SRC_ALPHA = 0x01;
    private const int ULW_ALPHA = 0x02;

    [StructLayout(LayoutKind.Sequential)]
    private struct POINT { public int x, y; }

    [StructLayout(LayoutKind.Sequential)]
    private struct SIZE { public int cx, cy; }

    [StructLayout(LayoutKind.Sequential, Pack = 1)]
    private struct BLENDFUNCTION
    {
        public byte BlendOp;
        public byte BlendFlags;
        public byte SourceConstantAlpha;
        public byte AlphaFormat;
    }

    [DllImport("user32.dll", SetLastError = true)]
    private static extern bool UpdateLayeredWindow(IntPtr hwnd, IntPtr hdcDst, ref POINT pptDst, ref SIZE psize,
        IntPtr hdcSrc, ref POINT pptSrc, int crKey, ref BLENDFUNCTION pblend, int dwFlags);

    [DllImport("user32.dll")]
    private static extern IntPtr GetDC(IntPtr hWnd);

    [DllImport("user32.dll")]
    private static extern int ReleaseDC(IntPtr hWnd, IntPtr hDC);

    [DllImport("gdi32.dll")]
    private static extern IntPtr CreateCompatibleDC(IntPtr hDC);

    [DllImport("gdi32.dll")]
    private static extern bool DeleteDC(IntPtr hdc);

    [DllImport("gdi32.dll")]
    private static extern IntPtr SelectObject(IntPtr hDC, IntPtr hObject);

    [DllImport("gdi32.dll")]
    private static extern bool DeleteObject(IntPtr hObject);

    [DllImport("user32.dll")]
    private static extern int GetWindowLong(IntPtr hWnd, int nIndex);

    [DllImport("user32.dll")]
    private static extern int SetWindowLong(IntPtr hWnd, int nIndex, int dwNewLong);

    private readonly record struct LyricThemePalette(
        string Name,
        Color MainTop,
        Color MainBottom,
        Color OuterStroke,
        Color InnerStroke,
        Color SubTop,
        Color SubBottom,
        Color AccentDot);

    private static readonly LyricThemePalette[] Themes =
    {
        // 0: 冰晶纯白 (Crystal Pure White)
        new(
            "冰晶纯白",
            Color.FromArgb(255, 255, 255, 255),
            Color.FromArgb(255, 222, 233, 250),
            Color.FromArgb(148, 8, 12, 22),
            Color.FromArgb(232, 14, 18, 30),
            Color.FromArgb(245, 240, 245, 255),
            Color.FromArgb(230, 206, 216, 236),
            Color.FromArgb(255, 235, 242, 255)),

        // 1: 绯红流光 (Crimson Glow)
        new(
            "绯红流光",
            Color.FromArgb(255, 255, 232, 238),
            Color.FromArgb(255, 255, 84, 114),
            Color.FromArgb(158, 24, 4, 10),
            Color.FromArgb(236, 38, 6, 14),
            Color.FromArgb(245, 255, 226, 233),
            Color.FromArgb(230, 255, 166, 184),
            Color.FromArgb(255, 250, 35, 59)),

        // 2: 极光青蓝 (Aurora Cyan-Blue)
        new(
            "极光青蓝",
            Color.FromArgb(255, 234, 253, 255),
            Color.FromArgb(255, 56, 206, 248),
            Color.FromArgb(158, 4, 18, 30),
            Color.FromArgb(236, 6, 26, 42),
            Color.FromArgb(245, 220, 248, 255),
            Color.FromArgb(230, 150, 226, 250),
            Color.FromArgb(255, 34, 211, 238)),

        // 3: 鎏金琥珀 (Gilded Amber)
        new(
            "鎏金琥珀",
            Color.FromArgb(255, 255, 250, 226),
            Color.FromArgb(255, 251, 186, 36),
            Color.FromArgb(158, 28, 14, 2),
            Color.FromArgb(236, 42, 22, 4),
            Color.FromArgb(245, 255, 243, 212),
            Color.FromArgb(230, 246, 208, 132),
            Color.FromArgb(255, 251, 191, 36))
    };

    private string _mainLine = "LGMP · 正在等待播放";
    private string _subLine = "";
    private bool _isPlaying = false;
    private bool _isHover = false;
    private bool _isLocked = false;
    private bool _dragging = false;
    private Point _dragStartScreen;
    private Point _dragStartForm;
    private int _hoverBtnIndex = -1;

    private int _themeIndex = 0;
    private float _fontScale = 1.0f;
    private string _toastText = "";

    // Top hover control bar: ⏮, ▶/⏸, ⏭, A-, A+, 🎨, 🔒, ✕
    private readonly Rectangle[] _btnRects = new Rectangle[8];
    private readonly System.Windows.Forms.Timer _hoverWatchTimer;
    private readonly System.Windows.Forms.Timer _toastTimer;

    public event Action<string>? MediaActionRequested;
    public event Action<bool>? LockStateChanged;
    public event Action<int, float>? AppearanceChanged;
    public event Action? HideRequested;
    public event Action<int, int>? PositionChanged;

    public bool IsLocked => _isLocked;
    public int ThemeIndex => _themeIndex;
    public float FontScale => _fontScale;

    private float DpiScale => Math.Max(1.0f, DeviceDpi / 96.0f);

    public DesktopLyricForm(int savedX, int savedY, bool locked, int themeIndex = 0, float fontScale = 1.0f)
    {
        _themeIndex = Math.Clamp(themeIndex, 0, Themes.Length - 1);
        _fontScale = float.IsFinite(fontScale) ? Math.Clamp(fontScale, MinFontScale, MaxFontScale) : 1.0f;
        _isLocked = locked;

        FormBorderStyle = FormBorderStyle.None;
        ShowInTaskbar = false;
        TopMost = true;
        StartPosition = FormStartPosition.Manual;

        float scale = DpiScale;
        int initW = (int)Math.Round(BaseWidth * scale);
        int initH = (int)Math.Round(BaseHeight * scale);
        Size = new Size(initW, initH);

        var wa = Screen.PrimaryScreen?.WorkingArea ?? new Rectangle(0, 0, 1920, 1080);
        int x = savedX >= 0 ? Math.Clamp(savedX, wa.Left - 200, wa.Right - 160) : wa.Left + (wa.Width - Width) / 2;
        int y = savedY >= 0 ? Math.Clamp(savedY, wa.Top, wa.Bottom - Height) : wa.Bottom - Height - (int)Math.Round(28 * scale);
        if (!Screen.AllScreens.Any(s => s.WorkingArea.IntersectsWith(new Rectangle(x, y, Math.Min(Width, 240), Math.Min(Height, 60)))))
        {
            x = wa.Left + (wa.Width - Width) / 2;
            y = wa.Bottom - Height - (int)Math.Round(28 * scale);
        }
        Location = new Point(x, y);

        ComputeButtonRects();

        _hoverWatchTimer = new System.Windows.Forms.Timer { Interval = 90 };
        _hoverWatchTimer.Tick += (_, _) =>
        {
            if (_isLocked || _dragging || !Visible) return;
            var inside = Bounds.Contains(Cursor.Position);
            if (!inside && _isHover)
            {
                _isHover = false;
                _hoverBtnIndex = -1;
                RenderLayered();
            }
        };
        _hoverWatchTimer.Start();

        _toastTimer = new System.Windows.Forms.Timer { Interval = 2000 };
        _toastTimer.Tick += (_, _) =>
        {
            _toastTimer.Stop();
            if (!string.IsNullOrEmpty(_toastText))
            {
                _toastText = "";
                if (Visible) RenderLayered();
            }
        };
    }

    protected override CreateParams CreateParams
    {
        get
        {
            var cp = base.CreateParams;
            cp.ExStyle |= WS_EX_LAYERED | WS_EX_TOOLWINDOW | WS_EX_NOACTIVATE;
            if (_isLocked) cp.ExStyle |= WS_EX_TRANSPARENT;
            return cp;
        }
    }

    protected override bool ShowWithoutActivation => true;

    protected override void OnDpiChanged(DpiChangedEventArgs e)
    {
        base.OnDpiChanged(e);
        float scale = Math.Max(1.0f, e.DeviceDpiNew / 96.0f);
        int targetW = (int)Math.Round(BaseWidth * scale);
        int targetH = (int)Math.Round(BaseHeight * scale);
        int centerX = Left + Width / 2;
        var wa = Screen.FromControl(this).WorkingArea;
        int newX = Math.Clamp(centerX - targetW / 2, wa.Left - 160, wa.Right - 160);
        int newY = Math.Clamp(e.SuggestedRectangle.Top, wa.Top, Math.Max(wa.Top, wa.Bottom - targetH));

        Bounds = new Rectangle(newX, newY, targetW, targetH);
        ComputeButtonRects();
        if (Visible) RenderLayered();
    }

    private void ComputeButtonRects()
    {
        float scale = DpiScale;
        int btnW = (int)Math.Round(30 * scale);
        int btnH = (int)Math.Round(23 * scale);
        int gap = (int)Math.Round(7 * scale);
        int count = _btnRects.Length;
        int totalW = btnW * count + gap * (count - 1);
        int startX = (Width - totalW) / 2;
        int topY = (int)Math.Round(8 * scale);

        for (int i = 0; i < count; i++)
        {
            _btnRects[i] = new Rectangle(startX + i * (btnW + gap), topY, btnW, btnH);
        }
    }

    protected override void OnHandleCreated(EventArgs e)
    {
        base.OnHandleCreated(e);
        ApplyDpiSizeIfNeeded();
        ApplyLockStyle();
        RenderLayered();
    }

    private void ApplyDpiSizeIfNeeded()
    {
        float scale = DpiScale;
        int expectedW = (int)Math.Round(BaseWidth * scale);
        int expectedH = (int)Math.Round(BaseHeight * scale);
        if (Width != expectedW || Height != expectedH)
        {
            int centerX = Left + Width / 2;
            Size = new Size(expectedW, expectedH);
            Left = centerX - expectedW / 2;
            ComputeButtonRects();
        }
    }

    protected override void OnVisibleChanged(EventArgs e)
    {
        base.OnVisibleChanged(e);
        if (Visible)
        {
            ApplyDpiSizeIfNeeded();
            RenderLayered();
        }
    }

    private void ShowTransientToast(string text, int durationMs = 2000)
    {
        _toastTimer.Stop();
        _toastText = text;
        _toastTimer.Interval = durationMs;
        _toastTimer.Start();
    }

    public void SetLocked(bool locked)
    {
        if (_isLocked == locked) return;
        _isLocked = locked;
        if (_isLocked)
        {
            _isHover = false;
            _hoverBtnIndex = -1;
            _dragging = false;
            ShowTransientToast("已锁定穿透 · 按 Ctrl+Alt+L 解锁", 2000);
        }
        else
        {
            _toastTimer.Stop();
            _toastText = "";
        }
        ApplyLockStyle();
        RenderLayered();
        LockStateChanged?.Invoke(_isLocked);
    }

    private void ApplyLockStyle()
    {
        if (!IsHandleCreated) return;
        int style = GetWindowLong(Handle, GWL_EXSTYLE);
        if (_isLocked) style |= WS_EX_TRANSPARENT;
        else style &= ~WS_EX_TRANSPARENT;
        SetWindowLong(Handle, GWL_EXSTYLE, style);
    }

    public void UpdateLyric(string current, string next)
    {
        if (InvokeRequired)
        {
            BeginInvoke(() => UpdateLyric(current, next));
            return;
        }
        var c = (current ?? "").Trim();
        var n = (next ?? "").Trim();
        if (string.IsNullOrEmpty(c)) return;
        if (_mainLine == c && _subLine == n) return;
        _mainLine = c;
        _subLine = n;
        if (Visible) RenderLayered();
    }

    public void UpdateTrackFallback(string title, string artist, bool isPlaying)
    {
        if (InvokeRequired)
        {
            BeginInvoke(() => UpdateTrackFallback(title, artist, isPlaying));
            return;
        }
        bool changed = _isPlaying != isPlaying;
        _isPlaying = isPlaying;
        if (!string.IsNullOrWhiteSpace(title) && (_mainLine.StartsWith("LGMP") || string.IsNullOrWhiteSpace(_mainLine)))
        {
            _mainLine = title;
            _subLine = artist ?? "";
            changed = true;
        }
        if (changed && Visible) RenderLayered();
    }

    protected override void OnMouseEnter(EventArgs e)
    {
        base.OnMouseEnter(e);
        if (_isLocked) return;
        _isHover = true;
        RenderLayered();
    }

    protected override void OnMouseMove(MouseEventArgs e)
    {
        base.OnMouseMove(e);
        if (_isLocked) return;
        if (_dragging)
        {
            var cur = Cursor.Position;
            Location = new Point(_dragStartForm.X + (cur.X - _dragStartScreen.X), _dragStartForm.Y + (cur.Y - _dragStartScreen.Y));
            return;
        }
        int hit = -1;
        for (int i = 0; i < _btnRects.Length; i++)
        {
            if (_btnRects[i].Contains(e.Location)) { hit = i; break; }
        }
        if (!_isHover || hit != _hoverBtnIndex)
        {
            _isHover = true;
            _hoverBtnIndex = hit;
            Cursor = hit >= 0 ? Cursors.Hand : Cursors.SizeAll;
            RenderLayered();
        }
    }

    protected override void OnMouseDown(MouseEventArgs e)
    {
        base.OnMouseDown(e);
        if (_isLocked || e.Button != MouseButtons.Left) return;
        for (int i = 0; i < _btnRects.Length; i++)
        {
            if (_btnRects[i].Contains(e.Location))
            {
                HandleControlClick(i);
                return;
            }
        }
        _dragging = true;
        _dragStartScreen = Cursor.Position;
        _dragStartForm = Location;
    }

    protected override void OnMouseUp(MouseEventArgs e)
    {
        base.OnMouseUp(e);
        if (_dragging)
        {
            _dragging = false;
            PositionChanged?.Invoke(Location.X, Location.Y);
        }
    }

    private void AdjustFontScale(float delta)
    {
        float next = (float)Math.Round(Math.Clamp(_fontScale + delta, MinFontScale, MaxFontScale), 2);
        if (Math.Abs(next - _fontScale) < 0.005f) return;
        _fontScale = next;
        RenderLayered();
        AppearanceChanged?.Invoke(_themeIndex, _fontScale);
    }

    private void CycleTheme()
    {
        _themeIndex = (_themeIndex + 1) % Themes.Length;
        RenderLayered();
        AppearanceChanged?.Invoke(_themeIndex, _fontScale);
    }

    private void HandleControlClick(int idx)
    {
        switch (idx)
        {
            case 0: MediaActionRequested?.Invoke("prev"); break;
            case 1: MediaActionRequested?.Invoke("toggle"); break;
            case 2: MediaActionRequested?.Invoke("next"); break;
            case 3: AdjustFontScale(-FontScaleStep); break;
            case 4: AdjustFontScale(+FontScaleStep); break;
            case 5: CycleTheme(); break;
            case 6: SetLocked(true); break;
            case 7: HideRequested?.Invoke(); break;
        }
    }

    private static GraphicsPath CreateRoundedRect(Rectangle r, int radius)
    {
        int d = Math.Max(2, Math.Min(radius * 2, Math.Min(r.Width, r.Height)));
        var path = new GraphicsPath();
        path.AddArc(r.X, r.Y, d, d, 180, 90);
        path.AddArc(r.Right - d, r.Y, d, d, 270, 90);
        path.AddArc(r.Right - d, r.Bottom - d, d, d, 0, 90);
        path.AddArc(r.X, r.Bottom - d, d, d, 90, 90);
        path.CloseFigure();
        return path;
    }

    private static FontFamily ResolveLyricFontFamily()
    {
        try { return new FontFamily("Microsoft YaHei UI"); }
        catch
        {
            try { return new FontFamily("Microsoft YaHei"); }
            catch { return FontFamily.GenericSansSerif; }
        }
    }

    private static void DrawVectorOutlinedGradientText(
        Graphics g,
        string text,
        FontFamily family,
        FontStyle style,
        float emSizePx,
        RectangleF layoutRect,
        StringFormat sf,
        Color topColor,
        Color bottomColor,
        Color outerStrokeColor,
        float outerStrokeWidth,
        Color innerStrokeColor,
        float innerStrokeWidth)
    {
        if (string.IsNullOrWhiteSpace(text) || layoutRect.Width <= 4 || layoutRect.Height <= 4) return;

        using var path = new GraphicsPath();
        path.AddString(text, family, (int)style, emSizePx, layoutRect, sf);
        if (path.PointCount == 0) return;

        using (var outerPen = new Pen(outerStrokeColor, outerStrokeWidth) { LineJoin = LineJoin.Round })
        {
            g.DrawPath(outerPen, path);
        }
        using (var innerPen = new Pen(innerStrokeColor, innerStrokeWidth) { LineJoin = LineJoin.Round })
        {
            g.DrawPath(innerPen, path);
        }
        using (var gradBrush = new LinearGradientBrush(layoutRect, topColor, bottomColor, LinearGradientMode.Vertical))
        {
            gradBrush.WrapMode = WrapMode.TileFlipXY;
            g.FillPath(gradBrush, path);
        }
    }

    private void RenderLayered()
    {
        if (!IsHandleCreated || IsDisposed || Width <= 0 || Height <= 0) return;

        float scale = DpiScale;
        var theme = Themes[Math.Clamp(_themeIndex, 0, Themes.Length - 1)];

        using var bmp = new Bitmap(Width, Height, PixelFormat.Format32bppArgb);
        using (var g = Graphics.FromImage(bmp))
        {
            g.SmoothingMode = SmoothingMode.AntiAlias;
            g.InterpolationMode = InterpolationMode.HighQualityBicubic;
            g.PixelOffsetMode = PixelOffsetMode.HighQuality;
            g.TextRenderingHint = TextRenderingHint.AntiAliasGridFit;
            g.Clear(Color.Transparent);

            bool showBar = _isHover && !_isLocked;
            bool showToast = !string.IsNullOrEmpty(_toastText);

            // Hover translucent backdrop & 8 rounded top control buttons (⏮, ▶/⏸, ⏭, A-, A+, 🎨, 🔒, ✕)
            if (showBar)
            {
                int pad = Math.Max(2, (int)Math.Round(2 * scale));
                using var bgPath = CreateRoundedRect(
                    new Rectangle(pad, pad, Width - pad * 2 - 1, Height - pad * 2 - 1),
                    (int)Math.Round(18 * scale));
                using var bgBrush = new SolidBrush(Color.FromArgb(186, 15, 18, 26));
                using var borderPen = new Pen(Color.FromArgb(52, 255, 255, 255), Math.Max(1f, 1.0f * scale));
                g.FillPath(bgBrush, bgPath);
                g.DrawPath(borderPen, bgPath);

                // Subtle pill container behind the top button group
                var firstBtn = _btnRects[0];
                var lastBtn = _btnRects[^1];
                int pillPadX = (int)Math.Round(6 * scale);
                int pillPadY = (int)Math.Round(2 * scale);
                var stripRect = new Rectangle(
                    firstBtn.Left - pillPadX,
                    firstBtn.Top - pillPadY,
                    (lastBtn.Right - firstBtn.Left) + pillPadX * 2,
                    firstBtn.Height + pillPadY * 2);
                using (var stripPath = CreateRoundedRect(stripRect, (int)Math.Round(10 * scale)))
                using (var stripBrush = new SolidBrush(Color.FromArgb(48, 255, 255, 255)))
                {
                    g.FillPath(stripBrush, stripPath);
                }

                string[] glyphs = { "⏮", _isPlaying ? "⏸" : "▶", "⏭", "A-", "A+", "🎨", "🔒", "✕" };
                using var symFont = new Font("Segoe UI Symbol", 12.5f * scale, FontStyle.Regular, GraphicsUnit.Pixel);
                using var txtBtnFont = new Font("Segoe UI", 11.5f * scale, FontStyle.Bold, GraphicsUnit.Pixel);
                using var sfBtn = new StringFormat { Alignment = StringAlignment.Center, LineAlignment = StringAlignment.Center };

                for (int i = 0; i < _btnRects.Length; i++)
                {
                    var r = _btnRects[i];
                    bool hovered = _hoverBtnIndex == i;
                    using (var btnPath = CreateRoundedRect(r, (int)Math.Round(7 * scale)))
                    {
                        using var btnBg = new SolidBrush(hovered
                            ? (i == 7 ? Color.FromArgb(170, 235, 54, 72) : Color.FromArgb(76, 255, 255, 255))
                            : Color.FromArgb(18, 255, 255, 255));
                        g.FillPath(btnBg, btnPath);
                    }

                    bool isAtLimit = (i == 3 && _fontScale <= MinFontScale + 0.005f) ||
                                     (i == 4 && _fontScale >= MaxFontScale - 0.005f);
                    using var tb = new SolidBrush(Color.FromArgb(isAtLimit ? 115 : 242, 246, 248, 255));
                    var useFont = (i is 3 or 4) ? txtBtnFont : symFont;
                    g.DrawString(glyphs[i], useFont, tb, r, sfBtn);

                    // Active theme color indicator dot on the 🎨 button
                    if (i == 5)
                    {
                        float dotSize = 5.0f * scale;
                        using var dotBrush = new SolidBrush(theme.AccentDot);
                        g.FillEllipse(dotBrush, r.Right - dotSize - 2.5f * scale, r.Bottom - dotSize - 2.5f * scale, dotSize, dotSize);
                    }
                }
            }
            else if (showToast)
            {
                using var toastFont = new Font("Microsoft YaHei UI", 12.0f * scale, FontStyle.Regular, GraphicsUnit.Pixel);
                var measured = g.MeasureString(_toastText, toastFont);
                int tw = (int)Math.Ceiling(measured.Width + 26 * scale);
                int th = (int)Math.Round(24 * scale);
                var toastRect = new Rectangle((Width - tw) / 2, (int)Math.Round(6 * scale), tw, th);

                using var tp = CreateRoundedRect(toastRect, (int)Math.Round(12 * scale));
                using var tBg = new SolidBrush(Color.FromArgb(208, 16, 19, 28));
                using var tPen = new Pen(Color.FromArgb(68, 255, 255, 255), Math.Max(1f, 1.0f * scale));
                g.FillPath(tBg, tp);
                g.DrawPath(tPen, tp);

                using var sfToast = new StringFormat { Alignment = StringAlignment.Center, LineAlignment = StringAlignment.Center };
                using var tFg = new SolidBrush(Color.FromArgb(245, 245, 248, 255));
                g.DrawString(_toastText, toastFont, tFg, toastRect, sfToast);
            }

            // Lyric lines with soft dual-layer vector outline + vertical micro-gradient fill
            using var family = ResolveLyricFontFamily();
            using var sf = new StringFormat
            {
                Alignment = StringAlignment.Center,
                LineAlignment = StringAlignment.Center,
                Trimming = StringTrimming.EllipsisCharacter,
                FormatFlags = StringFormatFlags.NoWrap
            };

            bool hasTopStrip = showBar || showToast;
            float sideMargin = 18f * scale;
            float mainPx = 25.5f * scale * _fontScale;
            float subPx = 14.2f * scale * _fontScale;

            bool hasSub = !string.IsNullOrWhiteSpace(_subLine);
            float mainTop = hasTopStrip
                ? (hasSub ? 35f * scale : 44f * scale)
                : (hasSub ? 20f * scale : 34f * scale);
            float mainHeight = 52f * scale;
            var mainRect = new RectangleF(sideMargin, mainTop, Width - sideMargin * 2, mainHeight);

            DrawVectorOutlinedGradientText(
                g,
                _mainLine,
                family,
                FontStyle.Bold,
                mainPx,
                mainRect,
                sf,
                theme.MainTop,
                theme.MainBottom,
                theme.OuterStroke,
                5.2f * scale,
                theme.InnerStroke,
                2.35f * scale);

            if (hasSub)
            {
                float subTop = hasTopStrip ? 84f * scale : 74f * scale;
                float subHeight = 32f * scale;
                var subRect = new RectangleF(sideMargin + 10f * scale, subTop, Width - (sideMargin + 10f * scale) * 2, subHeight);

                DrawVectorOutlinedGradientText(
                    g,
                    _subLine,
                    family,
                    FontStyle.Regular,
                    subPx,
                    subRect,
                    sf,
                    theme.SubTop,
                    theme.SubBottom,
                    Color.FromArgb(132, 8, 10, 18),
                    3.6f * scale,
                    Color.FromArgb(212, 12, 15, 24),
                    1.7f * scale);
            }
        }

        IntPtr screenDc = GetDC(IntPtr.Zero);
        IntPtr memDc = CreateCompatibleDC(screenDc);
        IntPtr hBitmap = IntPtr.Zero;
        IntPtr oldBitmap = IntPtr.Zero;
        try
        {
            hBitmap = bmp.GetHbitmap(Color.FromArgb(0));
            oldBitmap = SelectObject(memDc, hBitmap);

            var size = new SIZE { cx = bmp.Width, cy = bmp.Height };
            var ptSource = new POINT { x = 0, y = 0 };
            var topPos = new POINT { x = Left, y = Top };
            var blend = new BLENDFUNCTION
            {
                BlendOp = AC_SRC_OVER,
                BlendFlags = 0,
                SourceConstantAlpha = 255,
                AlphaFormat = AC_SRC_ALPHA
            };
            UpdateLayeredWindow(Handle, screenDc, ref topPos, ref size, memDc, ref ptSource, 0, ref blend, ULW_ALPHA);
        }
        finally
        {
            if (hBitmap != IntPtr.Zero)
            {
                SelectObject(memDc, oldBitmap);
                DeleteObject(hBitmap);
            }
            DeleteDC(memDc);
            ReleaseDC(IntPtr.Zero, screenDc);
        }
    }

    protected override void Dispose(bool disposing)
    {
        if (disposing)
        {
            _hoverWatchTimer.Stop();
            _hoverWatchTimer.Dispose();
            _toastTimer.Stop();
            _toastTimer.Dispose();
        }
        base.Dispose(disposing);
    }
}
