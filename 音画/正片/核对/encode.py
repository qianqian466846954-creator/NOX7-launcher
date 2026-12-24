import av,sys,numpy as np
from pathlib import Path
from fractions import Fraction
def build(idle):
 name='BAILI_Idle_v04_4K' if idle else 'CODEX_BAILI_v04_4K'
 dst=Path('成片/'+name+'.mp4'); assert not dst.exists()
 source=Path('核对/clean.mov' if idle else '成片/'+name+'_ProRes422.mov')
 a=av.open(str(source));v=a.streams.video[0];v.thread_count=2
 assert v.frames==(180 if idle else 750)
 print('source',source,v.width,v.height,v.frames,v.average_rate)
 with av.open(str(dst),'w',options={'movflags':'+faststart'}) as out:
  st=out.add_stream('libx264',rate=30);st.width=3840;st.height=2160;st.pix_fmt='yuv420p';st.thread_count=4
  opt='colorprim=bt709:transfer=bt709:colormatrix=bt709:'
  if idle:st.options={'qp':'13','preset':'veryfast','x264-params':opt+'keyint=179:min-keyint=179:scenecut=0:bframes=0'}
  else:
   st.options={'crf':'13','preset':'veryfast','x264-params':opt+'keyint=60:min-keyint=10:aq-mode=3:aq-strength=0.8'}
   audio=out.add_stream('aac',rate=48000);audio.layout='stereo';audio.bit_rate=320000
   with av.open('音频/Mix_25s.wav') as s:
    for f in s.decode(audio=0):
     for p in audio.encode(f):out.mux(p)
    for p in audio.encode():out.mux(p)
  for i,f in enumerate(a.decode(video=0)):
   assert abs(f.time-i/30)<.00001
   b=f.reformat(format='yuv420p')
   if idle and i==0:first=b.to_ndarray().copy()
   if idle and i==179:
    diff=np.abs(first.astype('int16')-b.to_ndarray());print('loop source residual',np.mean(diff),diff.max());assert diff.mean()<.05
    b=av.VideoFrame.from_ndarray(first,format='yuv420p')
   b.pict_type=0;b.pts=i;b.time_base=Fraction(1,30)
   for p in st.encode(b):out.mux(p)
   if i%150==0: print('frame',i)
  for p in st.encode():out.mux(p)
 a.close();print('done',dst)
build(sys.argv[1]=='clean')
