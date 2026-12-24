"""Apply the two approved whole takes at 48 kHz. Idempotent. Use in a working copy."""
from pathlib import Path
import numpy as np, av
root=Path(__file__).resolve().parents[2]
def decode(f):
 with av.open(str(f)) as m:
  a=av.AudioResampler(format='fltp',layout='stereo',rate=48000)
  return np.concatenate([s.to_ndarray() for f in [*m.decode(audio=0),None] for s in a.resample(f)],axis=1).T.astype(float)
def takes():
 for name,start,end in [('ID-confirmed-Nox-chime',233760,397680),('Welcome-home-Nox-full-take',794400,912000)]:
  x=decode(root/'声音工程/Voice/NOX'/(name+'.mp3'))
  assert len(x)>=end-start-1 and np.max(abs(x[end-start:]),initial=0)<.0002
  y=np.zeros((end-start,2));y[:len(x[:end-start])]=x[:end-start]
  y[:96]*=np.sin(np.linspace(0,np.pi/2,96))[:,None]**2
  y[-240:]*=np.cos(np.linspace(0,np.pi/2,240))[:,None]**2
  yield start,end,y
def update(voices,sheet):
 for start,end,y in takes():voices[start:end]=y
 for row in sheet:
  if row[0] in ('02','03','07'):
   row[1]={'02':'ID confirmed','03':'Nox','07':'Welcome home, Nox'}[row[0]]
   row[6:]=['NOX-2' if row[0]=='07' else 'NOX-1','','0']
def apply():
 p=root/'正片/音频/03_VO.wav';b=bytearray(p.read_bytes());pos=b.index(b'data')+8
 assert int.from_bytes(b[pos-4:pos],'little')==912000*6
 for start,end,y in takes():
  raw=np.rint(y*8388608).astype('<i4').view('u1').reshape(-1,4)[:,:3].tobytes()
  b[pos+start*6:pos+end*6]=raw
 p.write_bytes(b)
if __name__=='__main__':
 from score import write,peak
 apply();d=root/'正片/音频'
 mix=decode(d/'02_BGM_25s.wav')*1.15
 mix[:912000]+=decode(d/'01_SFX.wav')+decode(d/'03_VO.wav')
 print('4x True Peak',peak(mix))
 assert peak(mix)<-.8;write(d/'Mix_25s.wav',np.ascontiguousarray(mix))
