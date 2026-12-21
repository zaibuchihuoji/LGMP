using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.Drawing.Text;
using System.Runtime.InteropServices;

namespace LGMP.Desktop;

/// <summary>
/// Per-pixel alpha floating desktop lyrics bar (UpdateLayeredWindow) with hover controls & click-through lock.
/// </summary>
public sealed class DesktopLyricForm : Form
{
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

    private string _mainLine = "LGMP · 正在等待播放";
    private string _subLine = "";
    private bool _isPlaying = false;
    private bool _isHover = false;
    private bool _isLocked = false;
    private bool _dragging = false;
    private Point _dragStartScreen;
    private Point _dragStartForm;
    private int _hoverBtnIndex = -1;

    private readonly Rectangle[] _btnRects = new Rectangle[5];
    private readonly System.Windows.Forms.Timer _hoverWatchTimer;

    public event Action<string>? MediaActionRequested;
    public event Action<bool>? LockStateChanged;
    public event Action? HideRequested;
    public event Action<int, int>? PositionChanged;

    public bool IsLocked => _isLocked;

    public DesktopLyricForm(int savedX, int savedY, bool locked)
    {
        FormBorderStyle = FormBorderStyle.None;
        ShowInTaskbar = false;
        TopMost = true;
        StartPosition = FormStartPosition.Manual;
        Size = new Size(760, 114);

        var wa = Screen.PrimaryScreen?.WorkingArea ?? new Rectangle(0, 0, 1920, 1080);
        int x = savedX >= 0 ? Math.Clamp(savedX, wa.Left - 200, wa.Right - 160) : wa.Left + (wa.Width - Width) / 2;
        int y = savedY >= 0 ? Math.Clamp(savedY, wa.Top, wa.Bottom - Height) : wa.Bottom - Height - 28;
        Location = new Point(x, y);

        _isLocked = locked;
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

    private void ComputeButtonRects()
    {
        // 5 centered top pill controls: Prev, Play/Pause, Next, Lock, Close
        int btnW = 28;
        int btnH = 22;
        int gap = 8;
        int totalW = btnW * 5 + gap * 4;
        int startX = (Width - totalW) / 2;
        int topY = 9;
        for (int i = 0; i < 5; i++)
        {
            _btnRects[i] = new Rectangle(startX + i * (btnW + gap), topY, btnW, btnH);
        }
    }

    protected override void OnHandleCreated(EventArgs e)
    {
        base.OnHandleCreated(e);
        ApplyLockStyle();
        RenderLayered();
    }

    protected override void OnVisibleChanged(EventArgs e)
    {
        base.OnVisibleChanged(e);
        if (Visible) RenderLayered();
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

    private void HandleControlClick(int idx)
    {
        switch (idx)
        {
            case 0: MediaActionRequested?.Invoke("prev"); break;
            case 1: MediaActionRequested?.Invoke("toggle"); break;
            case 2: MediaActionRequested?.Invoke("next"); break;
            case 3: SetLocked(true); break;
            case 4: HideRequested?.Invoke(); break;
        }
    }

    private static GraphicsPath CreateRoundedRect(Rectangle r, int radius)
    {
        int d = radius * 2;
        var path = new GraphicsPath();
        path.AddArc(r.X, r.Y, d, d, 180, 90);
        path.AddArc(r.Right - d, r.Y, d, d, 270, 90);
        path.AddArc(r.Right - d, r.Bottom - d, d, d, 0, 90);
        path.AddArc(r.X, r.Bottom - d, d, d, 90, 90);
        path.CloseFigure();
        return path;
    }

    private void RenderLayered()
    {
        if (!IsHandleCreated || IsDisposed) return;

        using var bmp = new Bitmap(Width, Height, PixelFormat.Format32bppArgb);
        using (var g = Graphics.FromImage(bmp))
        {
            g.SmoothingMode = SmoothingMode.AntiAlias;
            g.TextRenderingHint = TextRenderingHint.AntiAliasGridFit;
            g.Clear(Color.Transparent);

            // Hover pill backdrop
            if (_isHover && !_isLocked)
            {
                using var bgPath = CreateRoundedRect(new Rectangle(2, 2, Width - 5, Height - 5), 18);
                using var bgBrush = new SolidBrush(Color.FromArgb(182, 16, 18, 24));
                using var borderPen = new Pen(Color.FromArgb(46, 255, 255, 255), 1f);
                g.FillPath(bgBrush, bgPath);
                g.DrawPath(borderPen, bgPath);

                // Minimal hover controls
                string[] glyphs = { "⏮", _isPlaying ? "⏸" : "▶", "⏭", "🔒", "✕" };
                using var btnFont = new Font("Segoe UI Symbol", 9.5f, FontStyle.Regular, GraphicsUnit.Point);
                var sfBtn = new StringFormat { Alignment = StringAlignment.Center, LineAlignment = StringAlignment.Center };
                for (int i = 0; i < 5; i++)
                {
                    if (_hoverBtnIndex == i)
                    {
                        using var hp = CreateRoundedRect(_btnRects[i], 6);
                        using var hb = new SolidBrush(Color.FromArgb(55, 255, 255, 255));
                        g.FillPath(hb, hp);
                    }
                    using var tb = new SolidBrush(Color.FromArgb(230, 245, 246, 250));
                    g.DrawString(glyphs[i], btnFont, tb, _btnRects[i], sfBtn);
                }
            }

            // Main lyric line with soft dark outline/shadow for contrast on ANY wallpaper
            using var mainFont = new Font("Microsoft YaHei UI", 19.5f, FontStyle.Bold, GraphicsUnit.Point);
            using var subFont = new Font("Microsoft YaHei UI", 10.5f, FontStyle.Regular, GraphicsUnit.Point);
            var sf = new StringFormat
            {
                Alignment = StringAlignment.Center,
                LineAlignment = StringAlignment.Center,
                Trimming = StringTrimming.EllipsisCharacter,
                FormatFlags = StringFormatFlags.NoWrap
            };

            var mainRect = new RectangleF(16, _isHover ? 34 : 26, Width - 32, 44);
            var subRect = new RectangleF(24, _isHover ? 76 : 70, Width - 48, 26);

            // Soft multi-offset shadow so white lyric text pops cleanly even on bright white windows
            using (var shadowBrush = new SolidBrush(Color.FromArgb(148, 0, 0, 0)))
            {
                g.DrawString(_mainLine, mainFont, shadowBrush, new RectangleF(mainRect.X, mainRect.Y + 2.0f, mainRect.Width, mainRect.Height), sf);
                g.DrawString(_mainLine, mainFont, shadowBrush, new RectangleF(mainRect.X + 1.2f, mainRect.Y + 1.2f, mainRect.Width, mainRect.Height), sf);
                g.DrawString(_mainLine, mainFont, shadowBrush, new RectangleF(mainRect.X - 1.2f, mainRect.Y + 1.2f, mainRect.Width, mainRect.Height), sf);
            }
            using (var whiteBrush = new SolidBrush(Color.FromArgb(250, 255, 255, 255)))
            {
                g.DrawString(_mainLine, mainFont, whiteBrush, mainRect, sf);
            }

            if (!string.IsNullOrWhiteSpace(_subLine))
            {
                using var subShadow = new SolidBrush(Color.FromArgb(135, 0, 0, 0));
                g.DrawString(_subLine, subFont, subShadow, new RectangleF(subRect.X, subRect.Y + 1.3f, subRect.Width, subRect.Height), sf);
                using var subBrush = new SolidBrush(Color.FromArgb(215, 232, 236, 245));
                g.DrawString(_subLine, subFont, subBrush, subRect, sf);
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
        }
        base.Dispose(disposing);
    }
}
