using System.Threading;

namespace LGMP.Desktop;

internal static class Program
{
    private const string MutexName = "Global\\LGMP_Desktop_SingleInstance_v1";
    private const string WakeEventName = "Global\\LGMP_Desktop_WakeEvent_v1";

    [STAThread]
    private static void Main()
    {
        using var mutex = new Mutex(true, MutexName, out bool isNew);
        if (!isNew)
        {
            try
            {
                using var wake = EventWaitHandle.OpenExisting(WakeEventName);
                wake.Set();
            }
            catch
            {
            }
            return;
        }

        ApplicationConfiguration.Initialize();

        var settings = DesktopSettings.Load();
        using var server = new LocalServer();
        using var mainForm = new MainForm(server, settings);

        using var wakeHandle = new EventWaitHandle(false, EventResetMode.AutoReset, WakeEventName);
        var wakeCts = new CancellationTokenSource();
        _ = Task.Run(() =>
        {
            while (!wakeCts.IsCancellationRequested)
            {
                if (wakeHandle.WaitOne(500))
                {
                    try { mainForm.RestoreFromTray(); } catch { }
                }
            }
        });

        try
        {
            Application.Run(mainForm);
        }
        finally
        {
            wakeCts.Cancel();
            wakeHandle.Set();
        }
    }
}
