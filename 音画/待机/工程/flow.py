import json,numpy as np
from pathlib import Path
d=json.load(open('工程/pulse.json'))
def glide(k):
 if k>360:return 360-glide(720-k)
 return 360*(k-3 if k>=6 else k*k/12)/714
d['degrees']=[v*.84+glide(k)*.16 for k,v in enumerate(d['degrees'])]
d['source']='AE F749 · drum peaks · 16% continuous rotation'
assert all(b>a for a,b in zip(d['degrees'],d['degrees'][1:]))
for n in ['timing-flow']:Path('交付/'+n+'.json').write_text(json.dumps(d,indent=2))
Path('工程/flow.json').write_text(json.dumps(d['degrees'][::4]))
