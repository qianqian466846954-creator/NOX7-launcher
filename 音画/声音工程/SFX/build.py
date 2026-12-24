"""Python 3, numpy, scipy and ffmpeg.  Rebuild from the supplied scanner MP3 only."""
import numpy as np, scipy.signal as ss, subprocess as sp
from pathlib import Path
import csv
d=Path(__file__).resolve().parent
rng=np.random.default_rng(77485)
r=48000
def frames(t): return int(round(t*r))
def amp(db): return 10**(db/20)
def db(y): return 20*np.log10(np.abs(y)+1e-10)
def norm(y,db): return y*amp(db)/np.sqrt(np.mean(y*y))
def stereo(m,side=None):
 if side is None: side=np.zeros_like(m)
 return np.stack((m+side,m-side),axis=1)
def write(name,y):
 assert abs(y).max()<.99
 sp.run(['ffmpeg','-v','error','-y','-f','f32le','-ar','48000','-ac','2','-i','-','-c:a','pcm_s24le',str(d/(name+'.wav'))],input=y.astype('<f4').tobytes(),check=True)
def window(n,edge=.00025):
 return ss.windows.tukey(n,min(1,2*edge*r/n))
def put(arr,t,y):
 i=frames(t); arr[i:i+len(y)] += y
def track():return np.zeros((19*r,2))
def tone(arr,a,b,f,level,end=None,slope=0,pan=.09):
 t=np.arange(frames(b-a))/r
 if end==None:end=level
 env=10**(np.linspace(level,end,len(t))/20)*window(len(t),.00056)
 y=env*np.sin(2*np.pi*(f*t+.5*slope*t*t)+rng.random()*6.28)
 put(arr,a,stereo(y,y*pan))
def swish(arr,start,f,slope,level,ms,pan=.1):
 t=np.arange(-frames(ms*.003),frames(ms*.00144))/r
 env=np.exp(-.5*(t/(ms*.001))**2)*window(len(t),.0006)
 y=amp(level)*env*np.sin(2*np.pi*(f*t+slope*t*t/2)+.37)
 put(arr,start+t[0],stereo(y,y*pan))
def synth(n,profile):
 f=np.fft.rfftfreq(n,1/r)
 z=np.interp(f,*np.array(profile).T)
 return np.fft.irfft(np.fft.rfft(rng.normal(size=n))*amp(z),n)
L1,L2,typing,process,permission,welcome,follow=[track() for _ in range(7)]
# One low-level precursor, a very quick falling sweep and three switching tone banks.
for f,slope,l,pan in [(16000,-81000,-29,.12),(9630,-145000,-46,.21),(2150,-34000,-46,.23)]:
 swish(L1,3.05495,f,slope,l,.998,pan)
for f,slope,l,pan in [(9690,-154000,-15.1,.033),(5750,-92200,-37,.76),(1280,-18100,-45,.13),(13580,-205000,-45,.28)]:
 swish(L1,3.08242,f,slope,l,1.944,pan)
tone(L1,3.075,3.082,8400,-48)
tone(L1,3.0807,3.0946,7320,-35,-35)
tone(L1,3.085,3.103,9270,-50,-50,-158000)
tone(L1,3.094,3.1177,2354,-48,-50)
tone(L1,3.085,3.1177,10415,-52,-59)
for f,g in [(7120,-40),(10585,-42.5),(4917,-43.5),(14500,-51),(3588,-59)]:
 tone(L1,3.1174,3.1803,f,g,g-2.6)
for f,g in [(5792,-38),(4984,-53.5),(1638,-55),(3513,-56)]:
 tone(L1,3.149,3.2076,f,g,g-3.6)
swish(L1,3.155,13410,-66000,-37,2.24)
for f,g in [(5257,-41.5),(8561,-56),(13288,-56),(10490,-59)]:
 tone(L1,3.206,3.2488,f,g,g-5)
# Shared 55.125 ms pulse clock, resonances loosely spaced at 640 Hz.
glass=[(0,-90),(5900,-80),(6410,-18),(6650,-6),(7100,-9),(7600,-9),(8400,-12),(9020,-10),(10230,-16),(11570,-5),(12215,-6),(13700,-11),(14900,-13),(16100,-65),(24000,-90)]
act=[(0,-100),(3250,-80),(4000,-14),(4800,-9),(6200,-12),(7020,-11),(8240,-16),(9650,-10),(10540,-16),(11740,-11),(12600,-13),(13242,-6),(14300,-16),(15800,-11),(16500,-68),(24000,-90)]
def pulse(profile):
 n=frames(.016)
 t=np.arange(n)/r
 env=np.interp(t,[0,.0005,.0018,.003,.0055,.008,.011,.013,.016],[0,.07,1,.79,.86,.56,.28,.12,0])**1.2
 def particle():
  y=synth(n,profile)
  for freq,g in [(11570,.11),(12215,.09),(6645,.07),(8995,.07),(7280,.07)] if profile==glass else [(13242,.1),(9650,.04)]:
   y+=g*np.sin(2*np.pi*freq*t+rng.random()*6.28)
  return norm(y*env,0)
 return stereo(particle(),particle())
glassnote=pulse(glass)
def emit(arr,at,note,levels):
 for i,level in enumerate(levels):
  put(arr,at+.055125*i,note*amp(level))
emit(L2,3.96145,glassnote,[-46,-46.4,-46,-46.1])
# Separate mechanical snap over the four ticks.
snap=[(0,-24),(660,-26),(1300,-40),(2780,-14),(3500,-13),(4790,-13),(5420,-2),(6120,-11),(7980,-7),(9300,-11),(10750,-12),(11750,-3),(12100,-6),(13300,-19),(16300,-40),(24000,-78)]
def burst(arr,a,length,shape,rms,fade=.3,pan=-18):
 n=frames(length);t=np.arange(n)/n
 env=window(n,.00029)*np.exp(-t/fade)
 mid=norm(synth(n,shape)*env,rms)
 side=norm(synth(n,shape)*env,rms+pan)
 put(arr,a,stereo(mid,side))
burst(L2,3.927,.003,glass,-56)
burst(L2,3.9495,.042,[(0,-90),(2200,-32),(4810,-6),(5110,-7),(6970,-19),(11000,-14),(11700,-9),(13100,-18),(14300,-46),(24000,-90)],-53,1)
burst(L2,3.99,.004,snap,-49)
burst(L2,4.004,.013,snap,-36,.22)
burst(L2,4.009,.005,snap,-41,.19)
tone(L2,4.393,4.412,14794,-51,-48,0,-.99)
# Re-clock individual clicks only from the authorized original run.
source=d/'sfx-ticks-run.mp3'
if not source.exists():source=d.parent/'input'/source.name
run=np.frombuffer(sp.check_output(['ffmpeg','-v','error','-i',str(source),'-ac','1','-ar','48000','-f','f32le','-']),dtype='<f4').astype(float)
clicks=[]
for peak in [.028,.068,.109,.153,.197,.239,.284,.333,.373,.425]:
 y=run[frames(peak-.009):frames(peak+.018)].copy()
 y*=window(len(y),.002)
 clicks.append(y)
def scanner(times,levels):
 for i,(at,level) in enumerate(zip(times,levels)):
  y=clicks[i%10]
  z=ss.sosfilt(ss.butter(3,6200,fs=r,btype='highpass',output='sos'),y)
  rms=(np.max(np.convolve(z*z,np.ones(96)/96,'valid')))**.5
  put(typing,at-.009,stereo(y*amp(level)/rms))
scanner([.512,.552,.592,.636,.680,.722,.768,.816,.856,.908,.948,.988,1.032,1.076,1.118,1.164,1.212,1.252],[-25,-19,-19,-21,-22,-21,-18,-23,-19,-24,-19,-20,-22,-22,-21,-18,-24,-20])
scanner([5.038,5.086,5.134,5.188,5.240,5.292,5.346,5.406,5.454],[-25,-19,-22,-22,-24,-21,-20,-27,-33])
scanner([6.614,6.680,6.746,6.808,6.878],[-26,-26,-28,-29,-24])
scanner([7.046,7.114,7.178,7.242],[-28,-26,-30,-27])
scanner([8.292,8.358,8.424,8.488,8.556],[-35,-27,-29,-27,-23])
scanner([8.774,8.842,8.914,8.974,9.036,9.102,9.168,9.232,9.300],[-27,-22,-31,-28,-23,-27,-29,-28,-28])
# Processing and second bank with 55 ms stereo pulses.
tone(process,10.594,10.616,14794,-53,-52,0,-.99)
tone(process,10.649,10.672,14794,-46,-43,0,-.99)
active=pulse(act)
emit(process,10.7294,active,[-37,-37,-38,-36])
thin=pulse([(0,-100),(9300,-90),(10200,-12),(13100,-9),(14200,-9),(14900,-14),(16100,-60),(24000,-90)])
emit(process,10.931,thin,[-50,-51,-50,-52])
# Sparse muted return and rapid traversal under PERMISSION.
key=[(0,-80),(1000,-22),(2200,-13),(3520,-9),(6300,-4),(8940,-7),(12400,-21),(14800,-36),(24000,-80)]
burst(permission,13.291,.009,key,-27,.23)
for i,t in enumerate([13.350,13.404,13.452,13.506,13.570,13.636,13.685,13.735,13.765,13.815,13.854,13.887,13.916,13.942,13.978]):
 burst(permission,t-.0005,.005,key,[-39,-40,-40,-37,-35,-32,-39,-40,-38,-39,-41,-42,-44,-43,-45][i],.33)
# Welcome quartet. The remaining pulses are separated for editorial control.
emit(welcome,16.60695,glassnote,[-34.2,-34.5,-33.5,-34.5])
emit(follow,17.037,thin,[-55,-53])
emit(follow,17.166,active,[-50,-46,-47,-51])
emit(follow,17.554,pulse([(0,-100),(12000,-95),(12800,-20),(14800,-17),(15850,-1),(16350,-75),(24000,-95)]),[-47,-45,-45,-45])
# No additional trigger based on fricatives at 14.9 s or 18.9 s.
tracks=[('01_scan',typing,.49,9.33),('02_logo_a',L1,3.04,3.26),('03_logo_b',L2,3.92,4.43),('04_processing',process,10.58,11.125),('05_permission',permission,13.28,14.0),('06_welcome',welcome,16.6,16.80),('07_welcome_follow',follow,17.03,17.76)]
for name,Y,start,end in tracks:
 write(name,Y[frames(start):frames(end)])
 print(name,'peak',round(db(np.max(abs(Y))),2),'dBFS')
write('effects',sum(a[1] for a in tracks))
with open(d/'timing.csv','w',newline='',encoding='utf-8-sig') as f:
 o=csv.writer(f); o.writerow(['clip','start_s','start_sample_48k','end_s_exclusive','origin'])
 for name,Y,start,end in tracks:o.writerow([name+'.wav',start,frames(start),end,'sfx-ticks-run.mp3' if name=='01_scan' else 'synthesis'])
