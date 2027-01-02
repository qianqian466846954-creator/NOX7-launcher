namespace NOX7.Launcher.Models;

/// <summary>Matches macOS Session.swift — only a new process or explicit command starts playback.</summary>
public sealed class LaunchSession
{
    public enum Request
    {
        Baseline,
        Appeared,
        Ended,
        Manual,
        Finish
    }

    public enum Effect
    {
        Start,
        Cancel,
        None
    }

    public int? Pid { get; private set; }
    public bool Playing { get; private set; }
    public int Generation { get; private set; }

    public Effect Handle(Request kind, int pid = 0)
    {
        switch (kind)
        {
            case Request.Baseline:
                if (Pid is null)
                    Pid = pid;
                return Effect.None;
            case Request.Appeared:
                if (Pid is not null)
                    return Effect.None;
                Pid = pid;
                if (Playing)
                    return Effect.None;
                break;
            case Request.Ended:
                if (Pid != pid)
                    return Effect.None;
                Pid = null;
                var cancel = Playing;
                Playing = false;
                return cancel ? Effect.Cancel : Effect.None;
            case Request.Manual:
                if (Playing)
                    return Effect.None;
                break;
            case Request.Finish:
                Playing = false;
                return Effect.None;
        }

        Generation++;
        Playing = true;
        return Effect.Start;
    }
}