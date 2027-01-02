using System.Diagnostics;
using System.Windows;
using System.Windows.Interop;
using System.Windows.Threading;
using NOX7.Launcher.Models;
using NOX7.Launcher.Native;

namespace NOX7.Launcher.Services;

/// <summary>
/// Lightweight wallpaper: idle loop video aligned to the ChatGPT main window.
/// macOS portrait HEVC alpha (portrait.mov) is not decoded here; use idle.mp4 overlay.
/// </summary>
public sealed class WallOverlay : IDisposable
{
    readonly Window _panel = new()
    {
        WindowStyle = WindowStyle.None,
        AllowsTransparency = true,
        Background = System.Windows.Media.Brushes.Transparent,
        ShowInTaskbar = false,
        Topmost = true,
        IsHitTestVisible = false,
        ResizeMode = ResizeMode.NoResize
    };

    readonly System.Windows.Controls.MediaElement _video = new()
    {
        LoadedBehavior = System.Windows.Controls.MediaState.Manual,
        UnloadedBehavior = System.Windows.Controls.MediaState.Manual,
        Stretch = System.Windows.Media.Stretch.UniformToFill,
        IsMuted = true,
        Opacity = 0.17
    };

    readonly DispatcherTimer _timer;
    nint _tracked;
    int _valid;

    public bool Blocked { get; set; }
    public bool IsVisible => _panel.IsVisible;

    public WallOverlay(ManifestSettings settings)
    {
        var grid = new System.Windows.Controls.Grid();
        grid.Children.Add(_video);
        _panel.Content = grid;
        _video.Source = new Uri(settings.MediaPath(settings.Idle), UriKind.Absolute);
        _video.MediaEnded += (_, _) =>
        {
            _video.Position = TimeSpan.Zero;
            _video.Play();
        };

        _timer = new DispatcherTimer { Interval = TimeSpan.FromMilliseconds(250) };
        _timer.Tick += (_, _) => { /* position kept by media loop */ };
    }

    public void Tick(Process client, WindowsHostSettings host)
    {
        if (Blocked)
        {
            HideOverlay();
            return;
        }

        if (client.HasExited)
        {
            HideOverlay();
            return;
        }

        var fg = NativeMethods.GetForegroundWindow();
        NativeMethods.GetWindowThreadProcessId(fg, out var fgPid);
        if (fgPid != (uint)client.Id)
        {
            HideOverlay();
            return;
        }

        var candidate = WindowFinder.LocateMainWindow(client, host, requireForeground: true);
        if (candidate is null)
        {
            HideOverlay();
            return;
        }

        if (_tracked != candidate.Handle)
        {
            _tracked = candidate.Handle;
            _valid = 0;
        }

        var r = candidate.Rect;
        _panel.Left = r.X;
        _panel.Top = r.Y;
        _panel.Width = r.Width;
        _panel.Height = r.Height;

        if (!_panel.IsVisible)
        {
            _panel.Show();
            _video.Play();
        }

        _valid++;
        var helper = new WindowInteropHelper(_panel);
        NativeMethods.SetWindowPos(
            helper.Handle,
            candidate.Handle,
            (int)r.X,
            (int)r.Y,
            (int)r.Width,
            (int)r.Height,
            NativeMethods.SWP_NOACTIVATE | NativeMethods.SWP_SHOWWINDOW);
    }

    public void HideOverlay()
    {
        _valid = 0;
        if (_panel.IsVisible)
        {
            _video.Stop();
            _panel.Hide();
        }
    }

    public void Reset()
    {
        _tracked = 0;
        HideOverlay();
    }

    public void Dispose()
    {
        _timer.Stop();
        HideOverlay();
        _panel.Close();
    }
}