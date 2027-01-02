using System.Windows;
using System.Windows.Input;
using System.Windows.Threading;
using NOX7.Launcher.Models;

namespace NOX7.Launcher.UI;

public partial class IntroWindow : Window
{
    readonly ManifestSettings _settings;
    readonly DispatcherTimer _clock;
    bool _ended;
    bool _idleVisible;

    public event Action? CueReached;
    public event Action? OpeningEnded;
    public event Action? SkipRequested;
    public event Action? EnterRequested;

    public IntroWindow(ManifestSettings settings)
    {
        InitializeComponent();
        _settings = settings;
        Film.Source = new Uri(settings.MediaPath(settings.Intro), UriKind.Absolute);
        IdleLoop.Source = new Uri(settings.MediaPath(settings.Idle), UriKind.Absolute);
        IdleLoop.IsMuted = true;
        Film.IsMuted = true;

        _clock = new DispatcherTimer { Interval = TimeSpan.FromMilliseconds(1000.0 / 60.0) };
        _clock.Tick += (_, _) => OnTick();
    }

    public void Begin()
    {
        Left = SystemParameters.VirtualScreenLeft;
        Top = SystemParameters.VirtualScreenTop;
        Width = SystemParameters.VirtualScreenWidth;
        Height = SystemParameters.VirtualScreenHeight;
        Show();
        Film.Position = TimeSpan.Zero;
        Film.Play();
        _clock.Start();
    }

    void OnTick()
    {
        if (_ended || Film.NaturalDuration.HasTimeSpan == false)
            return;
        var t = Film.Position.TotalSeconds;
        if (!_idleVisible && t >= _settings.Cue - 0.01)
            CueReached?.Invoke();
    }

    void Film_OnEnded(object sender, RoutedEventArgs e)
    {
        if (_ended) return;
        _ended = true;
        _clock.Stop();
        OpeningEnded?.Invoke();
    }

    public void ShowIdle()
    {
        _idleVisible = true;
        IdleLoop.Visibility = Visibility.Visible;
        IdleLoop.Position = TimeSpan.Zero;
        IdleLoop.Play();
        EnterPanel.Visibility = Visibility.Visible;
        StatusText.Text = "等待点击 ENTER";
    }

    void Idle_OnEnded(object sender, RoutedEventArgs e)
    {
        IdleLoop.Position = TimeSpan.Zero;
        IdleLoop.Play();
    }

    public void SetMessage(string text) => StatusText.Text = text;

    public void SetEnterVisible(bool visible) => EnterPanel.Visibility = visible ? Visibility.Visible : Visibility.Collapsed;

    void OnKeyDown(object sender, System.Windows.Input.KeyEventArgs e)
    {
        if (e.Key == Key.Escape && EnterPanel.Visibility == Visibility.Visible)
            SkipRequested?.Invoke();
        else if (e.Key == Key.Enter || e.Key == Key.Return)
            Enter_Click(sender, new MouseButtonEventArgs(Mouse.PrimaryDevice, 0, MouseButton.Left));
    }

    void OnMouseDown(object sender, MouseButtonEventArgs e)
    {
        if (!_idleVisible && !_ended)
            SkipRequested?.Invoke();
    }

    void Enter_Click(object sender, RoutedEventArgs e)
    {
        if (EnterPanel.Visibility != Visibility.Visible)
            return;
        EnterRequested?.Invoke();
    }

    public void CloseIntro()
    {
        _clock.Stop();
        Film.Stop();
        IdleLoop.Stop();
        Hide();
    }
}