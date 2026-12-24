"""Render relative to frame 0. 48 kHz, 30 fps, 19 s. Run in a project copy."""
from pathlib import Path
import numpy as np, subprocess as sp, csv, sys, os
from scipy import signal
os.chdir(Path(__file__).resolve().parent)
sys.path.insert(0,'Voice')
import terminal_voice as fx
F=48000
N=F*19
def n(t):return round(t*F)
def read(f,c=2,af='anull'):
 a=sp.check_output(['ffmpeg','-v','error','-i',str(f),'-ar',str(F),'-ac',str(c),'-af',af,'-f','f32le','-'])
 return np.frombuffer(a,dtype='<f4').reshape(-1,c).astype(float).squeeze()
def write(f,y):
 assert np.max(abs(y))<1 and np.all(np.isfinite(y)),f
 sp.run(['ffmpeg','-y','-v','error','-f','f32le','-ar',str(F),'-ac',str(y.shape[1] if y.ndim>1 else 1),'-i','-','-c:a','pcm_s24le',str(f)],input=y.astype('<f4').tobytes(),check=True)
def db(x):return 10**(x/20)
def dbfs(x):return 10*np.log10(np.mean(x*x)+1e-14)
def edge(x,d=.004):
 k=n(d)
 x[:k]*=np.sin(np.linspace(0,np.pi/2,k))**2
 x[-k:]*=np.cos(np.linspace(0,np.pi/2,k))**2
 return x
eq='highpass=f=90,equalizer=f=325:t=q:w=0.9:g=-1.4,equalizer=f=3400:t=q:w=0.9:g=1.1,treble=f=8600:g=1.6'
fx.F=F
lines=[('01','Access permission required',1.,2.98),('02','ID confirmed',4.87,6.12),('03','Nox',6.61,7.70),('04','Request received',8.29,9.51),('05','Start processing',10.60,11.92),('06a','Permission',13.25,14.06),('06b','authorized',14.17,15.07),('07','Welcome home, Nox',16.55,19.)]
voices=np.zeros((N,2))

with open('Voice/Edits.csv') as f: takes={row['key']:row['take'] for row in csv.DictReader(f)}
sheet=[]
for key,line,a,b in lines:
 if key in ('02','03','07'):
  sheet.append([key,line,a,b,n(a),n(b),'','',''])
  continue
 x=read('Voice/Edits/'+key+'.wav',1)
 status=takes[key]
 if len(x)>n(b-a):raise ValueError(f'{key} exceeds cue window')
 edge(x)
 dry='Voice/Dry/'+key+'.wav'
 write(dry,x)
 y=read(dry,1,eq)
 z=np.repeat(y[:,None],2,axis=1)
 z=np.pad(z,((0,n(.012)),(0,0)))
 # Retain the existing short stereo space while separating electronic return.
 w=fx.space(y)
 w*=np.linalg.norm(y)/np.linalg.norm(w[:len(y)].mean(1))
 h=fx.electronic(z.copy(),x)/32768-z
 w[:len(h)]+=h
 z+=h
 g=db((-20.3 if key=='07' else (-23.35 if key=='06a' else -23.6))-dbfs(w[:len(y)]))
 z*=g;w*=g
 if key=='06b':
  for arr in [w,z]:
   arr*=db(np.interp(np.arange(len(arr))/F,[0,.08,.185,.28],[-2.3,-2.3,.7,.7]))[:,None]
 write('Voice/FX/'+key+'.wav',z)
 write('Voice/Space/'+key+'.wav',w)
 i=n(a);L=min(N-i,len(w));voices[i:i+L]+=w[:L]
 sheet.append([key,line,a,b,n(a),n(b),status,round(len(x)/F,6),round(20*np.log10(g),3)])
voices[-n(.075):]*=np.cos(np.linspace(0,np.pi/2,n(.075)))[:,None]**2
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'正片/工程'))
from nox import update
update(voices,sheet)
with open('Cues.csv','w',encoding='utf-8-sig',newline='') as f:
 c=csv.writer(f); c.writerow(['key','line','in_s','limit_s','in_sample','limit_sample_excl','take','dry_s','FX_gain_dB']);c.writerows(sheet)
s=read('SFX/effects.wav')
m=read('BGM/music.wav')
assert s.shape==m.shape==voices.shape==(N,2) and not m[:485*1600].any()
# Give the repeated clicks headroom. Keep both logo hits and welcome timings intact.
s[:n(2.99)]*=db(-2.0)
s[n(4.55):n(10.4)]*=db(-3.0)
s[n(16.6):n(16.85)]*=db(1.5)
for name,track in [('01_SFX',s),('02_BGM',m),('03_VO',voices)]:
 write('Stems/'+name+'.wav',track)
mix=s+m+voices
print('Peak (4x)',20*np.log10(abs(signal.resample_poly(mix,4,1,axis=0)).max()))
write('Mix_19s.wav',mix)
sp.run(['ffmpeg','-y','-v','error','-i','Mix_19s.wav','-b:a','192k','Mix_19s.mp3'],check=True)

write('Wait/VO_SFX_19s.wav',s+voices)
intro=read('Wait/Wait_121.wav')
offset=485*1600
loop=380826
full=np.zeros((offset+len(intro)+n(4),2))
full[:N]=s+voices
full[offset:offset+len(intro)]+=intro
full[offset+len(intro):]+=intro[loop:loop+n(4)]
assert np.max(abs(full))<.94
full[-n(1):]*=np.cos(np.linspace(0,np.pi/2,n(1)))[:,None]**2
write('Wait/Mix_extended.wav',full)
for k,duration in [('Mix_25s',25),('Mix_loop',len(full)/F)]:
 sp.run(['ffmpeg','-y','-v','error','-i','Wait/Mix_extended.wav','-t',str(duration),'-af','afade=t=out:st=24.4:d=0.6' if duration==25 else 'anull','-b:a','192k','Wait/'+k+'.mp3'],check=True)
