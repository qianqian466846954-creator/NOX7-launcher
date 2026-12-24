from pathlib import Path
from scipy.io import wavfile as w
import numpy as np,csv,os
os.chdir(Path(__file__).resolve().parent)
def read(p):
 r,a=w.read(p)
 assert r==48000 and a.dtype==np.int32
 return a.astype(float)/2**31
s,m,v=[read(p) for p in sorted(Path('Stems').glob('*.wav'))]
mix=read('Mix_19s.wav')
assert all(x.shape==(912000,2) for x in [mix,s,m,v])
assert not np.any(m[:776000])
error=np.max(abs(mix-(s+m+v)))
print('sum error',error)
assert error<4e-7
vo=read('Wait/VO_SFX_19s.wav')
assert np.max(abs(vo-v-s))<3e-7
u=read('Wait/Wait_121.wav')
full=read('Wait/Mix_extended.wav')
assert not u[-1].any() and not u[380826].any()
assert np.max(abs(full[:776000]-vo[:776000]))<3e-7
assert np.max(abs(full[776000:912000]-vo[776000:]-u[:136000]))<3e-7
assert np.max(abs(full[912000:776000+len(u)]-u[136000:]))<3e-7
assert np.max(abs(full[776000+len(u):776000+len(u)+144000]-u[380826:524826]))<3e-7
print('loop at', (776000+len(u))/48000)
for row in csv.DictReader(open('Cues.csv',encoding='utf-8-sig')):
 k=row['key'];i=int(row['in_sample']);j=int(row['limit_sample_excl'])
 if row['take'].startswith('NOX-'):
  assert np.max(abs(v[i:j]))>.02
  print(k,row['take'],'full take',i/48000,j/48000)
  continue
 dry=read('Voice/Dry/'+k+'.wav')
 assert i+len(dry)<=j and np.max(abs(v[i:j]))>.08
 assert len(read('Voice/Space/'+k+'.wav'))>=len(dry)
 print(k,'dry',i/48000,(i+len(dry))/48000, 'peak dBFS',round(20*np.log10(np.max(abs(v[i:j]))),2))
print('PASS')
