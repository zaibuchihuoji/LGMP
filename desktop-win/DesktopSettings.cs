using System.Text.Json;

namespace LGMP.Desktop;

public sealed class DesktopSettings
{
    public int WindowX { get; set; } = -1;
    public int WindowY { get; set; } = -1;
    public int WindowWidth { get; set; } = 1240;
    public int WindowHeight { get; set; } = 780;
    public bool WindowMaximized { get; set; } = false;
    public bool IsMiniMode { get; set; } = false;
    public int StandardWidth { get; set; } = 1240;
    public int StandardHeight { get; set; } = 780;

    public bool DesktopLyricsVisible { get; set; } = false;
    public bool DesktopLyricsLocked { get; set; } = false;
    public int LyricX { get; set; } = -1;
    public int LyricY { get; set; } = -1;

    public bool CloseToTray { get; set; } = true;
    public bool ShownTrayHint { get; set; } = false;
    public List<string> LocalFolders { get; set; } = new();

    private static string SettingsDir =>
        Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "LGMP");

    public static string SettingsPath => Path.Combine(SettingsDir, "desktop_settings.json");

    public static string WebViewDataDir => Path.Combine(SettingsDir, "WebView2Data");

    public static DesktopSettings Load()
    {
        try
        {
            if (File.Exists(SettingsPath))
            {
                var json = File.ReadAllText(SettingsPath);
                var cfg = JsonSerializer.Deserialize<DesktopSettings>(json);
                if (cfg != null)
                {
                    cfg.WindowWidth = Math.Clamp(cfg.WindowWidth, 380, 3840);
                    cfg.WindowHeight = Math.Clamp(cfg.WindowHeight, 560, 2160);
                    cfg.StandardWidth = Math.Clamp(cfg.StandardWidth, 640, 3840);
                    cfg.StandardHeight = Math.Clamp(cfg.StandardHeight, 600, 2160);
                    return cfg;
                }
            }
        }
        catch
        {
        }
        return new DesktopSettings();
    }

    public void Save()
    {
        try
        {
            Directory.CreateDirectory(SettingsDir);
            var json = JsonSerializer.Serialize(this, new JsonSerializerOptions { WriteIndented = true });
            File.WriteAllText(SettingsPath, json);
        }
        catch
        {
        }
    }
}
