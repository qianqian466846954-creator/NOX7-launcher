import av,os,wave,numpy as np,shutil,csv,json
from pathlib import Path
from fractions import Fraction
src=Path('../声音工程')
d=Path('音频')
def read(f):
 with av.open(str(f)) as c:
  st=c.streams.audio[0];assert st.rate==48000 and st.channels==2
  r=av.audio.resampler.AudioResampler(format='fltp',layout='stereo',rate=48000)
  return np.concatenate([a.to_ndarray() for f in c.decode(audio=0) for a in r.resample(f)],axis=1).T.astype(np.float64)
def write(f,s):
 assert abs(s).max()<1
 with wave.open(str(f),'wb')as w:
  w.setparams((2,3,48000,len(s),'NONE','not compressed'))
  w.writeframes(np.rint(s*2**23).astype('<i4').view('u1').reshape(-1,4)[:,:3].tobytes())
def peak(arr):
 v=abs(arr).max()
 for j in [.25,.5,.75]:
  x=np.arange(-16,17)+j
  k=np.sinc(x)*np.kaiser(len(x),8);k/=k.sum()
  v=max(v,*[np.max(np.abs(np.convolve(s,k,mode='same'))) for s in arr.T])
 return 20*np.log10(v)
if __name__=='__main__':
 N=750*1600;off=485*1600
 s=np.zeros((N,2));v=s.copy();m=s.copy()
 for f,a in [('01_SFX.wav',s),('03_VO.wav',v)]:
  shutil.copyfile(src/'Stems'/f,d/f);a[:912000]=read(d/f)
 old=read(src/'Stems/02_BGM.wav')
 wait=read(src/'Wait/Wait_121.wav')
 cut=912000-off-2304
 print('Music source before v02 fade: max deviation',abs(wait[:cut]-old[off:off+cut]).max(),'correlation',np.corrcoef(wait[:cut,0],old[off:off+cut,0])[0,1])
 m[off:]=wait[:N-off];m[-24000:]*=np.cos(np.linspace(0,np.pi/2,24000))[:,None]**2
 print('BGM old and extended last 48ms max level',abs(old[-480:]).max(),abs(m[911520:912000]).max())
 write(d/'02_BGM_25s.wav',m)
 ref=s+v+read(d/'02_BGM_25s.wav')*1.15;write(d/'Mix_25s.wav',ref)
 print('peak dBTP x4',peak(ref),'gain',20*np.log10(1.15))
 kicks=[]
 with open('核对/配乐重拍.csv','w',encoding='utf-8-sig') as f:
  w=csv.writer(f);w.writerow(['拍序','实测起音采样','绝对帧','鼓峰采样','帧','峰值dB','起音误差ms'])
  template=wait[:3500].mean(1)
  for i in range(18):
   expected=round(48000*60*i/121)
   t0=max(0,expected-1400)
   z=wait[t0:expected+5000].mean(1)
   start=int(t0+np.argmax(np.correlate(z,template,'valid')))
   high=int(start+np.argmax(abs(wait[start:start+3800].mean(1))))
   hit=round((off+high)/1600);kicks.append(hit)
   row=[i,start+off,round((off+start)/1600,3),high+off,hit,round(20*np.log10(abs(wait[high].mean())),2),round((start-expected)/48,2)]
   print(row);w.writerow(row)
 Path('工程/beats.json').write_text(json.dumps(kicks))
 with wave.open('核对/beat.wav','wb') as w:
  w.setparams((1,2,24000,0,'NONE','not compressed'));w.writeframes(np.rint(60000*m[off::2].mean(1)).astype('<i2').tobytes())
