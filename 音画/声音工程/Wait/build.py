"""121 BPM startup pulse. Standalone synthesis, no sample or recording inputs.
Run Python 3 with NumPy and SciPy in this directory to render Wait_121.wav.
"""
from pathlib import Path
import numpy as np
from scipy.interpolate import PchipInterpolator
from scipy.io import wavfile
from scipy import signal
rate=48000
start=0
beat=60/121
intro=round(16*beat*rate)
length=round(64*beat*rate)
end=intro+length
early=19*rate-485*1600
t=np.arange(end-start)/rate
a=t%beat
# Phase locked cycle of 16 bars. Let the beat clock hit sample zero exactly.
a[intro:]=(np.arange(length)*64/length%1)*beat
n=(t/beat).astype(int)
n[intro:]=16+np.floor(np.arange(length)*64/length).astype(int)
b=n+a/beat
def step(x): return .5-.5*np.cos(np.pi*np.clip(x,0,1))
def env(x,p): return np.interp(x,p[::2],p[1::2])
# Each knot of this monotonic phase curve is a crest of the kick oscillator.
knots=np.array([.3,5.9,10.4,16,24,35.25,49.3,66.8,87.65,110.55,133.6,156.5,179.4,202.3,225.2,248.1,271,293.9,316.8,339.7])
phase=PchipInterpolator(knots,np.arange(len(knots)))(a*1000)
amp=env(a*1000,[0,0,3,.14,6,.62,10,.85,16,.95,24,1.02,35,1.025,50,1,67,.956,88,.9,110,.78,134,.66,158,.56,185,.455,220,.31,250,.17,290,0])
vol=np.array([.057,.108,.164,.2,.25,.294])[np.minimum(n,5)]
vol[n>=6]=(.291-.059*step((n[n>=6]-6)/10))*(1+.033*np.cos(2*np.pi*n[n>=6]/4)+.027*np.sin(2*np.pi*n[n>=6]/32))
kick=vol*amp*np.cos(2*np.pi*phase)
kick+=vol*.017*np.cos(4*np.pi*phase+.1)*amp
# Two evolving bass oscillators, filtered harmonics and stereo pulsations.
g=np.interp(t, [0,.3,.77,1.36,1.82,2.38,2.85],[.12,.205,.28,.52,.65,.79,.89])
breathe=step((b-6)/10)
g*=1+breathe*(-.19+.092*np.cos(2*np.pi*b/16)+.076*np.sin(2*np.pi*b/64))
duck=env(a,[0,0,.105,0,.13,.06,.195,.18,.225,.41,.255,.78,.32,.91,.36,.82,.397,1,.428,.98,.483,.89,beat,0])
p=(a+.002)%(beat/4)
shape=step((beat/4-p)/.006)*step(p/.013)*(.68+.32*np.exp(-p*24))*(1-.39*step((p-.082)/.04))
def osc(f,phase):
 return np.cos(2*np.pi*(t*f+phase))
sub=.17*g*duck*osc(43.65,.015)*(.57+.46*shape)
bass=env(t,[0,.19,.42,.21,.62,.14,.88,.47,.99,.6,1.23,.42,1.53,.21,1.88,.57,2,.72,2.3,.21,2.6,.3,2.84,.37])*duck*shape*.278*osc(86.0,.12)
bass*=1+step((b-6)/2)*(.17*np.sin(.25*np.pi*b)+.19*np.sin(.0625*np.pi*b))
mid=kick+sub+bass
side=0
for j,(f,level) in enumerate([(129.6,.068),(170.9,.061),(217.4,.056),(260.7,.014),(304.7,.058),(346.3,.008),(392,.042),(476.5,.018),(565,.009),(652,.009),(744,.006),(837,.004),(942,.003),(1088,.002)]):
 c=.91+.09*np.sin(2*np.pi*(t*.314+j*.18))
 h=level*g*duck*c*shape**(1.1+j*.17)
 h*=1+step((b-6)/6)*(.18*np.cos(2*np.pi*b/8+2.1*j)+.11*np.sin(2*np.pi*b/32-j*.6))
 if j>6:h*=step((t-.22)/1.1)
 mid+=h*(.82*osc(f,j*.227)+.39*osc(f+1.2,j*.176+.7))
 side+=h*(.64*osc(f-.68,.49-j*.241)+.25*osc(f+.54,j*.47))
# Very soft filtered breath on each 16th beat
rng=np.random.default_rng(121)
streams=rng.normal(size=(2,early))
for i in range(2):
 noise=signal.sosfilt(signal.butter(2,[420,1480],btype='band',fs=rate,output='sos'),np.r_[streams[i],rng.normal(size=end-early)])
 z=noise*step((beat/4-p)/.006)*step(p/.007)*np.exp(-32*p)*g*duck*.032
 if i: side+=z
 else: mid+=z
# Slowly move a quiet, filtered stereo layer through F and C partials.
# The layer tapers to zero for the loop splice. No clicks or speech triggers.
glow=step((b-7)/6)*step((80-b)/6)*(1-step((b-14)/2)+step((b-16)/4))
for j,(hz,lv) in enumerate([(174.61,.009),(261.63,.006),(349.23,.003),(523.25,.002),(698.46,.001)]):
 v=glow*lv*(.48+.36*np.sin(2*np.pi*b/32-j)+.12*np.sin(2*np.pi*b/8))*(.32+.68*duck)
 mid+=v*osc(hz,j*.47)
 side+=v*.6*osc(hz+.22,j*.72)
out=np.zeros((end,2))
out[start:]=np.column_stack([mid+side,mid-side])*step(t[:,None]/.003)*step((t[-1]-t[:,None])/.001)
out[intro-48:intro]*=step(np.linspace(1,0,48))[:,None]
pcm=np.rint(out*(2**23-1)).astype(np.int32)
assert not np.any(pcm[:start]) and np.max(abs(out))<.96
import wave
with wave.open('Wait_121.wav','wb') as w:
 w.setparams((2,3,rate,end,'NONE','not compressed'))
 w.writeframes(pcm.astype('<i4').view('u1').reshape(-1,4)[:,:3].tobytes())
print('peak',20*np.log10(np.max(abs(out))))

import json
info=dict(sampleRate=rate,enterFrame=485,framerate=30,timelineOffsetSamples=776000,loopStartSample=intro,loopEndSampleExclusive=end,loopStart=intro/rate,loopEnd=end/rate,bpm=121)
Path('loop.json').write_text(json.dumps(info,indent=2)+'\n')
print(info)
