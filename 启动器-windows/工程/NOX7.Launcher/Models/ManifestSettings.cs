using System.IO;
using System.Text.Json;
using System.Text.Json.Serialization;

namespace NOX7.Launcher.Models;

public sealed class ManifestSettings
{
    public bool Fixture { get; init; }
    public string Intro { get; init; } = "intro.mp4";
    public string Idle { get; init; } = "idle.mp4";
    public string[] Once { get; init; } = [];
    public string Music { get; init; } = "Wait_121.wav";
    public int[][] VoiceWindows { get; init; } = [];
    public string? LoopSpec { get; init; }
    public int Frames { get; init; }
    public int IdleFrames { get; init; }
    public double Gain { get; init; }
    public int Phase { get; init; }
    public double BeatPeriodSamples { get; init; }
    public double Epoch { get; init; }
    public double? IdleFPS { get; init; }
    public int Fps { get; init; }
    public int MusicFrame { get; init; }
    public string Gravity { get; init; } = "fit";
    public double WallOpacity { get; init; }
    public string ClientID { get; init; } = "com.openai.codex";
    public bool ExperimentalUnderlay { get; init; }

    [JsonIgnore]
    public double Duration => Frames / (double)Fps;

    [JsonIgnore]
    public double Cue => MusicFrame / (double)Fps;

    public static string MediaDirectory =>
        Path.Combine(AppContext.BaseDirectory, "Media");

    public static ManifestSettings Load(string mediaDir = "")
    {
        mediaDir = string.IsNullOrEmpty(mediaDir) ? MediaDirectory : mediaDir;
        var path = Path.Combine(mediaDir, "manifest.json");
        if (!File.Exists(path))
            throw new InvalidOperationException("找不到 Media/manifest.json");

        var settings = JsonSerializer.Deserialize<ManifestSettings>(
            File.ReadAllText(path),
            new JsonSerializerOptions { PropertyNameCaseInsensitive = true })
            ?? throw new InvalidOperationException("manifest.json 无法解析");

        Validate(settings, mediaDir);
        return settings;
    }

    static void Validate(ManifestSettings s, string mediaDir)
    {
        if (s.Fps is < 1 or > 240 || s.MusicFrame < 0 || s.Cue >= s.Duration)
            throw new InvalidOperationException("检查 fps、musicFrame、duration");
        if (!new[] { "fit", "fill" }.Contains(s.Gravity))
            throw new InvalidOperationException("gravity 须为 fit 或 fill");
        if (s.WallOpacity is < 0 or > 0.35)
            throw new InvalidOperationException("wallOpacity 超出范围");

        foreach (var name in new[] { s.Intro, s.Idle, s.Music }.Concat(s.Once))
        {
            var file = Path.GetFullPath(Path.Combine(mediaDir, name));
            var root = Path.GetFullPath(mediaDir + Path.DirectorySeparatorChar);
            if (!file.StartsWith(root, StringComparison.OrdinalIgnoreCase) || !File.Exists(file))
                throw new InvalidOperationException("找不到媒体 " + name);
        }
    }

    public string MediaPath(string name) => Path.Combine(MediaDirectory, name);
}

public sealed class WindowsHostSettings
{
    public string[] ProcessNames { get; init; } = ["ChatGPT"];
    public string[] LaunchCandidates { get; init; } = [];
    public int MainWindowMinWidth { get; init; } = 650;
    public int MainWindowMinHeight { get; init; } = 475;

    public static WindowsHostSettings Load()
    {
        var path = Path.Combine(AppContext.BaseDirectory, "windows.json");
        if (!File.Exists(path))
            return new WindowsHostSettings();
        return JsonSerializer.Deserialize<WindowsHostSettings>(
            File.ReadAllText(path),
            new JsonSerializerOptions { PropertyNameCaseInsensitive = true })
            ?? new WindowsHostSettings();
    }

    public IEnumerable<string> ResolvedLaunchPaths()
    {
        foreach (var raw in LaunchCandidates)
        {
            var expanded = Environment.ExpandEnvironmentVariables(raw);
            if (File.Exists(expanded))
                yield return expanded;
        }
    }
}

public sealed class LoopSpec
{
    public int SampleRate { get; init; } = 48000;
    public int EnterFrame { get; init; }
    public int TimelineOffsetSamples { get; init; }
    public int LoopStartSample { get; init; }
    public int LoopEndSampleExclusive { get; init; }

    public static LoopSpec Load(ManifestSettings s)
    {
        var path = Path.Combine(ManifestSettings.MediaDirectory, s.LoopSpec ?? "loop.json");
        return JsonSerializer.Deserialize<LoopSpec>(File.ReadAllText(path))
            ?? throw new InvalidOperationException("loop.json 无法解析");
    }
}