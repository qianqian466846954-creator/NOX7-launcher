"""Rebuild the Codex terminal voice. Python 3, NumPy, SciPy, FFmpeg.
python terminal_voice.py input.wav out.wav
Optional original cue mix for Codex only:
python terminal_voice.py input.wav out.wav --ticks sfx-ticks-run.mp3 --confirm
Use dry input with its original leading and trailing silence. Cue times are
relative to the dry file start. No time stretching or speech synthesis.
"""
import argparse
import subprocess
from pathlib import Path
import tempfile
import numpy as np
from scipy.io import wavfile
from scipy import signal as s

F = 44100
def n(t):
    return round(F*t)

def decode(path, temp, eq=None):
    args = ['ffmpeg','-v','error','-y','-i',str(path),'-ar',str(F),'-ac','1']
    if eq:
        args += ['-af',eq,'-c:a','pcm_f32le']
    else:
        args += ['-c:a','pcm_s16le']
    subprocess.run(args+[str(temp)],check=True)
    return wavfile.read(temp)[1]

def space(x):
    rng = np.random.default_rng(71)
    t = np.arange(n(.81))/F
    def ir():
        h = rng.normal(size=len(t))*np.exp(-6.908*t/.70)*(1-np.exp(-t/.009))
        h /= np.linalg.norm(h)
        for delay,amp in [(0,.25),(.011,.18),(.019,.15),(.032,.12)]:
            h[n(delay)] += amp
        return h
    common = ir()
    def channel():
        h = s.sosfilt(s.butter(2,[370,11400],fs=F,btype='bandpass',output='sos'),common*.78+ir()*.63)
        wet = s.fftconvolve(x,np.pad(h,(n(.042),0)))
        return np.pad(x,(0,len(wet)-len(x)))+wet*.153*np.linalg.norm(x)/np.linalg.norm(wet)
    y = np.stack([channel(),channel()],axis=1)
    y *= 10**(-1.35/20)/np.max(abs(s.resample_poly(y,4,1,axis=0)))
    return np.rint(y*32767)/32768

def electronic(y,x):
    # This send starts from the pre-EQ dry file, without peak normalization.
    v = s.sosfilt(s.butter(2,[390,4900],fs=F,btype='bandpass',output='sos'),x)
    a = s.hilbert(v)
    t = np.arange(len(x))/F
    h = np.real(a*np.exp(2j*np.pi*114*t))*.78+.52*v+.22*np.real(a*a)/(abs(a)+.035)
    for c,d in enumerate([.006,.009]):
        y[n(d):n(d)+len(x),c] += .093*h*np.linalg.norm(x)/np.linalg.norm(h)
    return np.rint(y*32768)

def chime(y,start):
    for at,hz,amp,decay,pan in [(start,987.77,.083,.049,-.09),(start+.086,1479.98,.094,.083,.09)]:
        t = np.arange(n(.62))/F
        p = 2*np.pi*hz*t
        a = amp*(1-np.exp(-t/.003))*np.exp(-t/decay)*(np.sin(p)+.18*np.exp(-t/.03)*np.sin(2*p)+.09*np.sin(p*.5))
        y[n(at):n(at)+len(a)] += np.stack([a*np.sqrt(1-pan),a*np.sqrt(1+pan)],axis=1)
    return np.rint(y*32768)/32768

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('source',type=Path)
    parser.add_argument('output',type=Path)
    parser.add_argument('--ticks',type=Path,help='Optional local click-run audio, starts at 115 ms')
    parser.add_argument('--confirm',action='store_true',help='Optional double tone 30 ms after dry file end')
    args = parser.parse_args()
    if args.output.exists():
        parser.error('Choose a new output filename.')
    with tempfile.TemporaryDirectory() as folder:
        tmp = Path(folder)
        raw = tmp/'raw.wav'
        x = decode(args.source,raw)/32768.
        if not len(x) or not np.any(x):
            parser.error('Empty or silent input.')
        eq = 'highpass=f=90,equalizer=f=325:t=q:w=0.9:g=-1.4,equalizer=f=3400:t=q:w=0.9:g=1.1,treble=f=8600:g=1.6'
        y = space(decode(raw,tmp/'eq.wav',eq))
        if args.confirm:
            y = chime(y,len(x)/F+.03)
        pcm = electronic(y,x)
        if args.ticks:
            tick = decode(args.ticks,tmp/'ticks.wav')
            j = n(.115)
            if j+len(tick)>len(pcm):
                pcm = np.pad(pcm,((0,j+len(tick)-len(pcm)),(0,0)))
            pcm[j:j+len(tick)] += tick[:,None]*.85
            pcm = np.rint(pcm)
        peak = np.max(abs(s.resample_poly(pcm/32768.,4,1,axis=0)))
        if not np.isfinite(peak):
            parser.error('Invalid audio.')
        # Safety trim only if a different input needs extra headroom.
        if peak>10**(-1/20):
            gain = 10**(-1/20)/peak
            print('Safety trim dB',20*np.log10(gain))
            pcm = np.rint(pcm*gain)
        wavfile.write(args.output,F,pcm.astype('int16'))

if __name__ == '__main__':
    main()
