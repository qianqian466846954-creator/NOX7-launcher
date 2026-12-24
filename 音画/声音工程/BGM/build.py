"""121 BPM startup pulse. Standalone synthesis, no sample or recording inputs.
Run Python 3 with NumPy and SciPy in this directory to render music.wav.
"""
from pathlib import Path
import numpy as np
from scipy.interpolate import PchipInterpolator
from scipy.io import wavfile
from scipy import signal
rate=48000
start=485*1600
end=19*rate
beat=60/121
t=np.arange(end-start)/rate
a=t%beat
n=(t/beat).astype(int)
def step(x): return .5-.5*np.cos(np.pi*np.clip(x,0,1))
def env(x,p): return np.interp(x,p[::2],p[1::2])
# Each knot of this monotonic phase curve is a crest of the kick oscillator.
knots=np.array([.3,5.9,10.4,16,24,35.25,49.3,66.8,87.65,110.55,133.6,156.5,179.4,202.3,225.2,248.1,271,293.9,316.8,339.7])
phase=PchipInterpolator(knots,np.arange(len(knots)))(a*1000)
amp=env(a*1000,[0,0,3,.14,6,.62,10,.85,16,.95,24,1.02,35,1.025,50,1,67,.956,88,.9,110,.78,134,.66,158,.56,185,.455,220,.31,250,.17,290,0])
vol=np.array([.057,.108,.164,.2,.25,.294])[n]
kick=vol*amp*np.cos(2*np.pi*phase)
kick+=vol*.017*np.cos(4*np.pi*phase+.1)*amp
# Two evolving bass oscillators, filtered harmonics and stereo pulsations.
g=np.interp(t, [0,.3,.77,1.36,1.82,2.38,2.85],[.12,.205,.28,.52,.65,.79,.89])
duck=env(a,[0,0,.105,0,.13,.06,.195,.18,.225,.41,.255,.78,.32,.91,.36,.82,.397,1,.428,.98,.483,.89,beat,0])
p=(a+.002)%(beat/4)
shape=step((beat/4-p)/.006)*step(p/.013)*(.68+.32*np.exp(-p*24))*(1-.39*step((p-.082)/.04))
def osc(f,phase):
 return np.cos(2*np.pi*(t*f+phase))
sub=.17*g*duck*osc(43.65,.015)*(.57+.46*shape)
bass=env(t,[0,.19,.42,.21,.62,.14,.88,.47,.99,.6,1.23,.42,1.53,.21,1.88,.57,2,.72,2.3,.21,2.6,.3,2.84,.37])*duck*shape*.278*osc(86.0,.12)
mid=kick+sub+bass
side=0
for j,(f,level) in enumerate([(129.6,.068),(170.9,.061),(217.4,.056),(260.7,.014),(304.7,.058),(346.3,.008),(392,.042),(476.5,.018),(565,.009),(652,.009),(744,.006),(837,.004),(942,.003),(1088,.002)]):
 c=.91+.09*np.sin(2*np.pi*(t*.314+j*.18))
 h=level*g*duck*c*shape**(1.1+j*.17)
 if j>6:h*=step((t-.22)/1.1)
 mid+=h*(.82*osc(f,j*.227)+.39*osc(f+1.2,j*.176+.7))
 side+=h*(.64*osc(f-.68,.49-j*.241)+.25*osc(f+.54,j*.47))
# Very soft filtered breath on each 16th beat
rng=np.random.default_rng(121)
for i in range(2):
 noise=signal.sosfilt(signal.butter(2,[420,1480],btype='band',fs=rate,output='sos'),rng.normal(size=len(a)))
 z=noise*step((beat/4-p)/.006)*step(p/.007)*np.exp(-32*p)*g*duck*.032
 if i: side+=z
 else: mid+=z
out=np.zeros((end,2))
out[start:]=np.column_stack([mid+side,mid-side])*step(t[:,None]/.003)*step((t[-1]-t[:,None])/.048)
pcm=np.rint(out*(2**23-1)).astype(np.int32)
assert not np.any(pcm[:start]) and np.max(abs(out))<.96
import wave
with wave.open('music.wav','wb') as w:
 w.setparams((2,3,rate,end,'NONE','not compressed'))
 w.writeframes(pcm.astype('<i4').view('u1').reshape(-1,4)[:,:3].tobytes())
print('peak',20*np.log10(np.max(abs(out))))
