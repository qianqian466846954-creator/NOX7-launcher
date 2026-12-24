from PIL import Image
import numpy as np
from pathlib import Path
for dest,src in [('type','type_source'),('seal','seal_source'),('dna','dnaCut')]:
 p=Path('核验/'+src+'.png')
 f=Image.open(p)
 q=np.array(f)
 # Convert AE's associated samples to PNG straight alpha
 for c in range(3):
  q[:,:,c]=np.clip(((q[:,:,c].astype('int32')*255+q[:,:,3]//2)//np.maximum(q[:,:,3],1)),0,255)
 Image.fromarray(q).save('交付/'+dest+'.png')
 print(dest,q.shape,q[:,:,3].max())
