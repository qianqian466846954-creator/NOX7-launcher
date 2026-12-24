from pathlib import Path
import csv, statistics as stats, json, math
import sys
d=Path(sys.argv[1])
config=json.loads(Path('Media/manifest.json').read_text())
prefix="local.ark.launcher.client07."
duration=config['frames']/config['fps']
def quantile(a):
    return round(stats.median(a),2), round(sorted(a)[int(.95*len(a))],2),round(max(a),2)
for mode in ['natural','early','phrase','late']:
    file=d/(prefix+mode+'.csv')
    assert file.is_file(),file
    rows=list(csv.DictReader(file.open()))
    waiting=[x for x in rows if x['phase']=='waiting']
    print(mode,len(rows),"samples, final host time",round(float(rows[-1]["host_s"]),5))
    assert waiting and all(x["enter"]=="true" and float(x["title"])==1 and float(x["code"])>0 for x in waiting)
    print("waiting layers with neither player ready",sum(x["opening_ready"]=="false" and x["idle_ready"]=="false" for x in waiting))
    if mode!="natural": continue
    assert float(rows[-1]['host_s'])>60 and int(rows[-1]['loops'])>=6
    print("First waiting callback",waiting[0])
    good=[x for x in rows if float(x['host_s'])>config['musicFrame']/config['fps']+0.3]
    errors=[abs(float(x['projected_s'])-float(x["host_s"])+config['musicFrame']/config['fps'])*1000 for x in good]
    print("Audio render clock extrapolated vs host median/P95/max (ms)",quantile(errors))
    print("HUD circular phase median/P95/max (ms) per loop")
    for k in range(int(rows[-1]["loops"])+1):
        v=[abs(float(x["phase_error_ms"])) for x in waiting if int(x["loops"])==k]
        print(k,quantile(v))
    allerrors=[abs(float(x["phase_error_ms"])) for x in waiting]
    print("All waiting",quantile(allerrors))
    print("First/last loop boundary host times",[round(float(x["host_s"]),5) for x,y in zip(waiting[1:],waiting) if int(x["loops"])>int(y["loops"])])
    assert quantile(allerrors)[1]<65 and max(allerrors)<180
    assert not any(x["opening_ready"]=="false" and x["idle_ready"]=="false" for x in waiting)
print("PASS clock, HUD phase and wait layers")
