namespace NOX7.Launcher.Models;

public enum FlowPhase
{
    Opening,
    Waiting,
    Entering,
    Live
}

public enum FlowEvent
{
    Cue,
    Skip,
    End,
    Enter,
    Retry,
    Arrived
}

public enum FlowAction
{
    StopOnce,
    Music,
    ShowIdle,
    Handoff,
    Restore,
    Finish
}

/// <summary>Port of Flow in Core.swift.</summary>
public sealed class FlowState
{
    public FlowPhase Phase { get; private set; } = FlowPhase.Opening;
    bool _hasMusic;

    public IReadOnlyList<FlowAction> Accept(FlowEvent ev)
    {
        var actions = new List<FlowAction>();
        switch (Phase, ev)
        {
            case (FlowPhase.Opening, FlowEvent.Cue) when !_hasMusic:
                _hasMusic = true;
                actions.Add(FlowAction.Music);
                break;
            case (FlowPhase.Opening, FlowEvent.Skip):
            case (FlowPhase.Opening, FlowEvent.End):
                Phase = FlowPhase.Waiting;
                actions.Add(FlowAction.StopOnce);
                if (!_hasMusic)
                    actions.Add(FlowAction.Music);
                _hasMusic = true;
                actions.Add(FlowAction.ShowIdle);
                break;
            case (FlowPhase.Waiting, FlowEvent.Enter):
                Phase = FlowPhase.Entering;
                actions.Add(FlowAction.Handoff);
                break;
            case (FlowPhase.Entering, FlowEvent.Retry):
                Phase = FlowPhase.Waiting;
                actions.Add(FlowAction.Restore);
                break;
            case (FlowPhase.Entering, FlowEvent.Arrived):
                Phase = FlowPhase.Live;
                actions.Add(FlowAction.Finish);
                break;
        }

        return actions;
    }

    public void Reset()
    {
        Phase = FlowPhase.Opening;
        _hasMusic = false;
    }
}