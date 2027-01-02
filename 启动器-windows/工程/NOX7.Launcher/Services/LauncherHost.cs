using System.Diagnostics;
using System.Windows;
using System.Windows.Threading;
using NOX7.Launcher.Models;
using NOX7.Launcher.UI;

namespace NOX7.Launcher.Services;

public sealed class LauncherHost : IDisposable
{
    readonly bool _watchOnly;
    readonly ManifestSettings _settings;
    readonly WindowsHostSettings _host;
    readonly LaunchSession _session = new();
    readonly FlowState _flow = new();
    readonly TrayHost _tray;
    readonly DispatcherTimer _poll;

    IntroWindow? _intro;
    AudioEngine? _audio;
    Process? _client;
    bool _ambiguous;
    WallOverlay? _wall;
    Rect _frameBeforeEntry;
    WindowCandidate? _lastTarget;
    int _stableSamples;
    Guid _handoffToken;

    public LauncherHost(bool watchOnly)
    {
        _watchOnly = watchOnly;
        _settings = ManifestSettings.Load();
        _host = WindowsHostSettings.Load();
        _tray = new TrayHost();
        _tray.PlayRequested += () => BeginMovie(manual: true);
        _tray.CancelRequested += CancelMovie;
        _tray.QuitRequested += () => System.Windows.Application.Current.Shutdown();
        _tray.ToggleWallRequested += ToggleWall;

        _poll = new DispatcherTimer { Interval = TimeSpan.FromMilliseconds(250) };
        _poll.Tick += (_, _) => Poll();
        _poll.Start();

        Refresh(baseline: true);
        _tray.SetStatus(_watchOnly ? "已监听 · 等待 ChatGPT 启动" : "方舟 Windows v07");
        if (!_watchOnly)
            BeginMovie(manual: true);
    }

    void Poll()
    {
        if (_session.Playing)
            return;

        Refresh();
        if (_ambiguous)
        {
            _wall?.HideOverlay();
            _tray.SetStatus("等待唯一的 ChatGPT 进程");
            return;
        }

        if (_client is null || _client.HasExited)
        {
            _wall?.HideOverlay();
            _tray.SetStatus("已监听 · 等待 ChatGPT 启动");
            return;
        }

        if (_wall is not null && !_wall.Blocked)
            _wall.Tick(_client, _host);
        _tray.SetStatus(_wall?.IsVisible == true ? "壁纸已开启" : "已监听 · 等待 ChatGPT 主窗口");
    }

    void Refresh(bool baseline = false)
    {
        var matches = _host.ProcessNames
            .SelectMany(n => Process.GetProcessesByName(n))
            .Where(p => !p.HasExited)
            .ToList();
        _ambiguous = matches.Count > 1;
        if (_ambiguous || matches.Count == 0)
        {
            if (_client is { HasExited: false })
                Departed(_client.Id);
            _client = null;
            return;
        }

        var target = matches[0];
        if (_client is not null && _client.Id != target.Id && !_client.HasExited)
            Departed(_client.Id);
        _client = target;
        var action = _session.Handle(
            baseline ? LaunchSession.Request.Baseline : LaunchSession.Request.Appeared,
            target.Id);
        if (action == LaunchSession.Effect.Start)
            BeginMovie(manual: false);
    }

    void Departed(int pid)
    {
        if (_session.Handle(LaunchSession.Request.Ended, pid) == LaunchSession.Effect.Cancel)
            CancelMovie();
        _client = null;
        _wall?.Reset();
        _tray.SetStatus("等待下次启动 ChatGPT");
    }

    void BeginMovie(bool manual)
    {
        if (manual && _session.Handle(LaunchSession.Request.Manual) != LaunchSession.Effect.Start)
            return;

        ReleaseMovie();
        _flow.Reset();
        _tray.SetStatus("开场播放中");

        try
        {
            _audio = new AudioEngine(_settings, muted: false);
            _intro = new IntroWindow(_settings);
            _intro.CueReached += () => Act(FlowEvent.Cue);
            _intro.OpeningEnded += () => Act(FlowEvent.End);
            _intro.SkipRequested += () => Act(FlowEvent.Skip);
            _intro.EnterRequested += () => Act(FlowEvent.Enter);
            _intro.Begin();
            _audio.PlayOnce();
        }
        catch (Exception ex)
        {
            System.Windows.MessageBox.Show(ex.Message, "方舟无法继续播放", MessageBoxButton.OK, MessageBoxImage.Error);
            ReleaseMovie();
        }
    }

    void Act(FlowEvent ev)
    {
        if (!_session.Playing)
            return;

        foreach (var action in _flow.Accept(ev))
        {
            switch (action)
            {
                case FlowAction.StopOnce:
                    _audio?.StopOnce();
                    break;
                case FlowAction.Music:
                    _audio?.StartMusic();
                    break;
                case FlowAction.ShowIdle:
                    _intro?.ShowIdle();
                    _tray.SetStatus("等待点击 ENTER");
                    break;
                case FlowAction.Handoff:
                    _tray.SetStatus("正在连接 ChatGPT");
                    _frameBeforeEntry = _intro != null
                        ? new Rect(_intro.Left, _intro.Top, _intro.Width, _intro.Height)
                        : Rect.Empty;
                    _handoffToken = Guid.NewGuid();
                    _ = HandoffAsync(_handoffToken);
                    break;
                case FlowAction.Restore:
                    _intro?.SetMessage("窗口未就绪。请确认已打开 ChatGPT 主窗口，再点 ENTER 重试，或按 Esc 返回。");
                    _intro?.SetEnterVisible(true);
                    _tray.SetStatus("窗口未就绪 · 可重试");
                    break;
                case FlowAction.Finish:
                    FinishClient();
                    break;
            }
        }
    }

    async Task HandoffAsync(Guid token)
    {
        if (_client is null || _client.HasExited)
        {
            if (!WindowFinder.TryLaunchOfficial(_host))
            {
                Act(FlowEvent.Retry);
                return;
            }

            for (var i = 0; i < 80; i++)
            {
                await Task.Delay(150);
                if (token != _handoffToken)
                    return;
                _client = WindowFinder.FindClientProcess(_host);
                if (_client is not null)
                    break;
            }
        }

        if (_client is null)
        {
            Act(FlowEvent.Retry);
            return;
        }

        for (var attempt = 0; attempt < 180; attempt++)
        {
            if (token != _handoffToken || _flow.Phase != FlowPhase.Entering)
                return;
            var candidate = WindowFinder.LocateMainWindow(_client, _host, requireForeground: false);
            if (Sample(candidate))
                return;
            await Task.Delay(60);
        }

        Act(FlowEvent.Retry);
    }

    bool Sample(WindowCandidate? target)
    {
        if (_flow.Phase != FlowPhase.Entering || _intro is null)
            return false;

        if (target is not null && _lastTarget?.Handle == target.Handle && _lastTarget.Rect == target.Rect)
        {
            _stableSamples++;
            if (_stableSamples >= 2)
            {
                ShrinkTo(target.Rect);
                return true;
            }
        }
        else
            _stableSamples = 0;

        _lastTarget = target;
        return false;
    }

    void ShrinkTo(Rect target)
    {
        var origin = new Rect(_intro!.Left, _intro.Top, _intro.Width, _intro.Height);
        var morph = new MorphAnimator(origin, target);
        morph.Run(target, rect =>
        {
            _intro.Left = rect.X;
            _intro.Top = rect.Y;
            _intro.Width = rect.Width;
            _intro.Height = rect.Height;
        }, () => Act(FlowEvent.Arrived));
    }

    void FinishClient()
    {
        _audio?.StopAll();
        _ = _session.Handle(LaunchSession.Request.Finish);
        _intro?.CloseIntro();
        ReleaseMovie(keepWall: true);
        if (_client is not null && !_client.HasExited)
        {
            _wall ??= new WallOverlay(_settings);
            _wall.Tick(_client, _host);
        }
        _tray.SetStatus("壁纸已开启");
    }

    void CancelMovie()
    {
        if (!_session.Playing)
            return;
        _ = _session.Handle(LaunchSession.Request.Finish);
        ReleaseMovie();
        _tray.SetStatus("已取消开场");
    }

    void ReleaseMovie(bool keepWall = false)
    {
        _intro?.CloseIntro();
        _intro = null;
        _audio?.Dispose();
        _audio = null;
        _lastTarget = null;
        _stableSamples = 0;
        if (!keepWall)
            _wall?.Reset();
    }

    void ToggleWall()
    {
        _wall ??= new WallOverlay(_settings);
        _wall.Blocked = !_wall.Blocked;
        _wall.Reset();
    }

    public void Dispose()
    {
        _poll.Stop();
        ReleaseMovie();
        _wall?.Dispose();
        _tray.Dispose();
    }
}