import av,sys,numpy as np,os
from pathlib import Path
from fractions import Fraction
fps=Fraction(121,4);tb=1/fps
def make(src,name,n,mp4):
 dst=Path('交付/'+name);temp=Path('核验/'+name)
 with av.open('核验/'+src+'.mov') as a,av.open(str(temp),'w',options={'movflags':'+faststart','video_track_timescale':'12100','movie_timescale':'12100'}) as out:
  v=a.streams.video[0];v.thread_count=2
  print(src,v.frames,v.format.name,v.width,v.height)
  assert v.frames==n
  if mp4:
   st=out.add_stream('libx264',rate=fps);st.width=v.width;st.height=v.height;st.pix_fmt='yuv420p';st.thread_count=5
   st.options={'qp':'13','preset':'veryfast','x264-params':'keyint=180:min-keyint=180:scenecut=0:bframes=0:colorprim=bt709:transfer=bt709:colormatrix=bt709'}
   for i,f in enumerate(a.decode(video=0)):
    fr=f.reformat(format='yuv420p');fr.pict_type=0;fr.pts=i;fr.time_base=tb
    for p in st.encode(fr):out.mux(p)
   for p in st.encode():out.mux(p)
  else:
   st=out.add_stream_from_template(v,opaque=True);st.codec_context.codec_tag='ap4h';st.time_base=Fraction(1,12100)
   for i,p in enumerate(a.demux(v)):
    if p.pts==None:continue
    p.stream=st;p.time_base=Fraction(1,12100);p.pts=p.dts=i*400;p.duration=400;out.mux(p)
 with av.open(str(temp)) as chk:
  v=chk.streams.video[0];print(name,v.frames,v.duration,v.time_base,v.average_rate,v.format.name,v.duration*v.time_base)
  assert v.frames==n and v.average_rate==fps and v.duration*v.time_base==tb*n
  if not mp4:assert v.format.name=="yuva444p12le" and v.codec_context.codec_tag=="ap4h"
  assert len(chk.streams.audio)==0
  for j,p in enumerate(chk.demux(v)):
   if p.pts!=None:assert p.pts*p.time_base==j*tb
 os.replace(temp,dst)
names={'PairFlow':'combined.mov','LogoFlow':'seal.mov','WaitPlate':'idle.mp4','DNAPlate':'dna.mov','LogoLoop':'seal.mov','IDLE_02_Portrait_ALPHA':'portrait.mov','PortraitSeal':'combined.mov'}
for name in sys.argv[1:]:make(name,names[name],48 if name=='DNAPlate' else 180,name=='WaitPlate')
