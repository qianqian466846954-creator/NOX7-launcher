using System.Windows;
using NOX7.Launcher.Services;

namespace NOX7.Launcher;

public partial class App : System.Windows.Application
{
    static Mutex? _mutex;
    LauncherHost? _host;

    protected override void OnStartup(StartupEventArgs e)
    {
        var args = e.Args;
        var watchOnly = args.Contains("--watch", StringComparer.OrdinalIgnoreCase);
        var test = args.Contains("--self-test", StringComparer.OrdinalIgnoreCase);

        if (!test)
        {
            _mutex = new Mutex(true, @"Global\local.ark.launcher.client07.lock", out var owned);
            if (!owned)
            {
                Shutdown();
                return;
            }
        }

        VisualTreeHelperDpi.Scale = GetDpiScale();

        _host = new LauncherHost(watchOnly);
        Exit += (_, _) =>
        {
            _host?.Dispose();
            _mutex?.ReleaseMutex();
        };
        base.OnStartup(e);
    }

    static double GetDpiScale()
    {
        using var g = System.Drawing.Graphics.FromHwnd(nint.Zero);
        return g.DpiX / 96.0;
    }
}