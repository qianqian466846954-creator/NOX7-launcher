using System.Windows;
using System.Windows.Threading;

namespace NOX7.Launcher.Services;

/// <summary>1.32s smooth morph matching macOS Morph.swift.</summary>
public sealed class MorphAnimator
{
    public const double Duration = 1.32;

    public Rect Origin { get; private set; }
    public Rect Target { get; set; }
    public double StartTime { get; private set; }
    public double EndTime { get; private set; } = Duration;

    public MorphAnimator(Rect origin, Rect target)
    {
        Origin = origin;
        Target = target;
    }

    public static double Smooth(double value)
    {
        var x = Math.Clamp(value, 0, 1);
        return Math.Clamp(x * x * x * (10 + x * (-15 + 6 * x)), 0, 1);
    }

    public static Rect Blend(Rect a, Rect b, double t)
    {
        if (t <= 0) return a;
        if (t >= 1) return b;
        return new Rect(
            a.X + (b.X - a.X) * t,
            a.Y + (b.Y - a.Y) * t,
            a.Width + (b.Width - a.Width) * t,
            a.Height + (b.Height - a.Height) * t);
    }

    public Rect FrameAt(double elapsed)
    {
        var span = Math.Max(0.001, EndTime - StartTime);
        var t = Smooth((elapsed - StartTime) / span);
        return Blend(Origin, Target, t);
    }

    public void Retarget(Rect next, double at)
    {
        if (next == Target)
            return;
        Origin = FrameAt(at);
        Target = next;
        StartTime = at;
        EndTime = Math.Max(EndTime, at + 0.28);
    }

    public void Run(Rect target, Action<Rect> onStep, Action onComplete)
    {
        Origin = Origin.Width > 0 ? Origin : target;
        Target = target;
        StartTime = 0;
        EndTime = Duration;
        var sw = System.Diagnostics.Stopwatch.StartNew();
        var timer = new DispatcherTimer { Interval = TimeSpan.FromMilliseconds(1000.0 / 60.0) };
        timer.Tick += (_, _) =>
        {
            var t = sw.Elapsed.TotalSeconds;
            onStep(FrameAt(t));
            if (t >= EndTime)
            {
                timer.Stop();
                onComplete();
            }
        };
        timer.Start();
    }
}