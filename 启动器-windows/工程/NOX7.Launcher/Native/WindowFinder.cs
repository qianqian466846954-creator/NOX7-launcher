using System.Diagnostics;
using System.Text;
using System.Windows;
using NOX7.Launcher.Models;
using NOX7.Launcher.Native;

namespace NOX7.Launcher.Services;

public sealed record WindowCandidate(nint Handle, Rect Rect, string Title);

public static class WindowFinder
{
    public static Process? FindClientProcess(WindowsHostSettings host)
    {
        foreach (var name in host.ProcessNames)
        {
            var procs = Process.GetProcessesByName(name);
            if (procs.Length == 1)
                return procs[0];
            if (procs.Length > 1)
                return null;
        }

        return null;
    }

    public static WindowCandidate? LocateMainWindow(Process process, WindowsHostSettings host, bool requireForeground)
    {
        if (process.HasExited)
            return null;

        var dpi = VisualTreeHelperDpi.Scale;
        var candidates = new List<WindowCandidate>();
        var fg = NativeMethods.GetForegroundWindow();
        uint pid = (uint)process.Id;

        NativeMethods.EnumWindows((hWnd, _) =>
        {
            NativeMethods.GetWindowThreadProcessId(hWnd, out var owner);
            if (owner != pid || !NativeMethods.IsWindowVisible(hWnd))
                return true;

            var style = NativeMethods.GetWindowLong(hWnd, NativeMethods.GWL_STYLE);
            if ((style & NativeMethods.WS_VISIBLE) == 0)
                return true;

            var ex = NativeMethods.GetWindowLong(hWnd, NativeMethods.GWL_EXSTYLE);
            if ((ex & NativeMethods.WS_EX_TOOLWINDOW) != 0 && (ex & NativeMethods.WS_EX_APPWINDOW) == 0)
                return true;

            if (!NativeMethods.GetWindowRect(hWnd, out var rect))
                return true;
            if (rect.Width < host.MainWindowMinWidth || rect.Height < host.MainWindowMinHeight)
                return true;

            var len = NativeMethods.GetWindowTextLength(hWnd);
            var sb = new StringBuilder(len + 1);
            _ = NativeMethods.GetWindowText(hWnd, sb, sb.Capacity);
            candidates.Add(new WindowCandidate(hWnd, rect.ToWpfRect(dpi), sb.ToString()));
            return true;
        }, 0);

        if (candidates.Count == 0)
            return null;

        candidates.Sort((a, b) => (b.Rect.Width * b.Rect.Height).CompareTo(a.Rect.Width * a.Rect.Height));
        var front = candidates[0];
        if (requireForeground && fg != front.Handle && fg != 0)
        {
            NativeMethods.GetWindowThreadProcessId(fg, out var fgPid);
            if (fgPid != pid)
                return null;
            var fgMatch = candidates.Find(c => c.Handle == fg);
            if (fgMatch is not null)
                front = fgMatch;
        }

        return front;
    }

    public static Rect DemoFrame(Rect workArea)
    {
        var width = Math.Min(1320, workArea.Width * 0.82);
        var height = Math.Min(860, workArea.Height * 0.84);
        return new Rect(
            workArea.X + (workArea.Width - width) / 2,
            workArea.Y + (workArea.Height - height) / 2,
            width,
            height);
    }

    public static bool TryLaunchOfficial(WindowsHostSettings host)
    {
        foreach (var path in host.ResolvedLaunchPaths())
        {
            try
            {
                Process.Start(new ProcessStartInfo(path) { UseShellExecute = true });
                return true;
            }
            catch
            {
                // try next candidate
            }
        }

        return false;
    }
}

internal static class VisualTreeHelperDpi
{
    public static double Scale { get; set; } = 1.0;
}