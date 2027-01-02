using NAudio.Wave;
using NOX7.Launcher.Models;

namespace NOX7.Launcher.Services;

/// <summary>Plays intro VO/SFX once and background music with loop region from loop.json.</summary>
public sealed class AudioEngine : IDisposable
{
    readonly ManifestSettings _settings;
    readonly LoopSpec _loop;
    readonly WaveOutEvent?[] _onceOut = new WaveOutEvent?[2];
    readonly AudioFileReader?[] _onceReaders = new AudioFileReader?[2];
    WaveOutEvent? _musicOut;
    AudioFileReader? _musicReader;
    bool _musicStarted;
    bool _disposed;

    public AudioEngine(ManifestSettings settings, bool muted)
    {
        _settings = settings;
        _loop = LoopSpec.Load(settings);
        if (muted)
            return;

        for (var i = 0; i < settings.Once.Length; i++)
        {
            var reader = new AudioFileReader(settings.MediaPath(settings.Once[i]));
            var waveOut = new WaveOutEvent();
            waveOut.Init(reader);
            _onceReaders[i] = reader;
            _onceOut[i] = waveOut;
        }

        _musicReader = new AudioFileReader(settings.MediaPath(settings.Music)) { Volume = (float)settings.Gain };
        _musicOut = new WaveOutEvent();
        _musicOut.Init(_musicReader);
    }

    public void PlayOnce()
    {
        foreach (var w in _onceOut)
            w?.Play();
    }

    public void StopOnce()
    {
        foreach (var w in _onceOut)
        {
            if (w is null) continue;
            w.Stop();
            w.Dispose();
        }

        for (var i = 0; i < _onceOut.Length; i++)
        {
            _onceOut[i] = null;
            _onceReaders[i]?.Dispose();
            _onceReaders[i] = null;
        }
    }

    public void StartMusic()
    {
        if (_musicStarted || _musicReader is null || _musicOut is null)
            return;
        _musicStarted = true;
        var offset = TimeSpan.FromSeconds(_loop.TimelineOffsetSamples / 48000.0);
        _musicReader.CurrentTime = offset;
        _musicOut.PlaybackStopped += OnMusicStopped;
        _musicOut.Play();
    }

    void OnMusicStopped(object? sender, StoppedEventArgs e)
    {
        if (_disposed || _musicReader is null || _musicOut is null)
            return;
        var loopStart = TimeSpan.FromSeconds(_loop.LoopStartSample / 48000.0);
        var loopEnd = TimeSpan.FromSeconds(_loop.LoopEndSampleExclusive / 48000.0);
        if (_musicReader.CurrentTime >= loopEnd)
            _musicReader.CurrentTime = loopStart;
        _musicOut.Play();
    }

    public void StopAll()
    {
        _musicOut?.Stop();
        StopOnce();
    }

    public void Dispose()
    {
        if (_disposed) return;
        _disposed = true;
        StopAll();
        _musicOut?.Dispose();
        _musicReader?.Dispose();
    }
}