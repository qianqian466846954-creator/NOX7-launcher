import json,numpy as np,sys,csv
sys.path.insert(0,'../正片/工程')
from score import read
from pathlib import Path
a=read('../声音工程/Wait/Wait_121.wav').mean(1)
template=a[:3500]
samp=48000;b=samp*60/121;entry=424000
starts=[];peaks=[]
for j in range(18,42):
 est=round(b*j);left=est-1200
 hit=int(left+np.argmax(np.correlate(a[left:est+4700],template,'valid')))
 peak=int(hit+np.argmax(abs(a[hit:hit+3800])))
 print(j,est,hit,peak,peak-hit,round((peak-entry)/1600,3))
 starts.append(hit);peaks.append(peak)
# Continuous phase in 121 ticks per second; anchor the most rapid motion to the measured drum peak.
x=np.arange(721)/121;y=np.arange(180)*4/121;peakTime=(np.array(peaks[:12])-entry)/samp
def ease(x):
 k=np.array([-3,-2,-1,-.35,0,.5,1,2,4,6])
 v=np.array([0,.075,.26,.445,.56,.704,.80,.914,.983,1])
 m=np.array([0,.115,.23,.317,.33,.248,.155,.06,.017,0])
 j=np.clip(np.searchsorted(k,x)-1,0,len(k)-2)
 dt=k[j+1]-k[j];u=np.clip((x-k[j])/dt,0,1)
 return (1-u)**2*((1+2*u)*v[j]+u*dt*m[j])+u**2*((3-2*u)*v[j+1]+(u-1)*dt*m[j+1])
inc=np.tile([30,15,60,15],3)
deg=ease((x[:,None]-peakTime)*30)@inc
assert abs(deg[-1]-360)<1e-6 and np.min(np.diff(deg))>-1e-6
d=dict(fps=30.25,videoFrames=180,sampleRate=48000,entrySample=entry,periodNumerator=720,periodDenominator=121,periodSamples=720/121*samp,ticksPerSecond=121,ticksPerLoop=720,canvas=[3840,2160],sealRect=[75,837,420,420],center=[285,1047],sourceRotation=540,clockwise=True,degrees=deg.round(7).tolist(),beatStartSample=starts[:12],beatPeakSample=peaks[:12],beatTick=(peakTime*121).round(7).tolist(),stepDegrees=inc.tolist(),bgFadeSeconds=120/121)
Path('工程/pulse.json').write_text(json.dumps(d,indent=2))
score=np.array([[.80,.15,1.15,.4,1.35,0,.65,1.22,0,1.03,.48,1.52],[.2,1.05,.5,1.13,0,1.26,.18,1.5,.27,.91,1.05,.35],[1.35,0,.8,1,.65,.28,1.18,.85,1.2,0,.5,1.7]])
t=(y[:,None]-peakTime)*30
s=np.clip((t+3)/6,0,1)
spin=np.array([360,-360,720]);base=np.array([18,102,251])+spin*.17/179
rot=base+spin*(.17*y[:,None]*121/720+.83*((s*s*(3-2*s))@score.T)/score.sum(axis=1))
op=np.array([34,28,36])*(1+.33*(np.exp(-(t/2.2)**2)*(abs(t)<3.7))@score.T)
Path('工程/curves.json').write_text(json.dumps([rot.T.tolist(),op.T.tolist(),deg[::4].tolist()]))
with open('核验/鼓峰.csv','w') as f:
 w=csv.writer(f);w.writerow(['beat','onset','peak','seconds','seal velocity max tick','delta ms','delta degree'])
 for j in range(12):
  tk=int(round(peakTime[j]*121));mx=tk-4+np.argmax(np.gradient(deg)[tk-4:tk+5]);w.writerow([j+18,starts[j],peaks[j],peakTime[j],mx,round((mx/121-peakTime[j])*1000,3),inc[j]])
