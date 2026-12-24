from pathlib import Path
import csv, json, math, subprocess, re
root=Path(__file__).resolve().parents[1]
media=root/'Media'
read=lambda file:json.loads(file.read_bytes())
s=read(media/'manifest.json')
b=read(media/'loop.json')
curve=read(media/'seal-phase.json')
source=read(root/'交付/timing-flow.json')
assert len(curve['degrees'])==721 and source['degrees']==curve['degrees']
assert curve['degrees'][0]==0 and curve['degrees'][-1]==360
assert all(0 <= y-x < 620/121 for x,y in zip(curve['degrees'],curve['degrees'][1:]))
assert math.isclose(curve['samples'],48000*720/121) and curve['samples']==source['periodSamples']
assert s['epoch']==s['phase']==source['entrySample']==424000
assert s['idleFrames']==180 and s['idleFPS']==source['fps']==30.25
assert b['sampleRate']==48000 and b['framerate']==s['fps']==30 and b['bpm']==121
assert b['enterFrame']==s['musicFrame']==485 and b['timelineOffsetSamples']==776000
assert (s['frames']-s['musicFrame'])*48000/s['fps']==s['phase']
assert b['loopStartSample']==380826 and b['loopEndSampleExclusive']==1904132
assert s['gain']==1.15 and s['once']==['03_VO.wav','01_SFX.wav'] and s['music']=='Wait_121.wav'
voice=[]
for row in csv.DictReader((root/'交付/Cues.csv').open(encoding='utf-8-sig')):
    if row['key']=='06b':voice[-1][1]=int(row['limit_sample_excl'])
    else:voice.append([int(row['in_sample']),int(row['limit_sample_excl'])])
assert voice==s['voiceWindows'] and len(voice)==7
for name in [*s['once'],s['music']]:
    info=subprocess.check_output(['/usr/bin/afinfo',str(media/name)],text=True)
    frames=int(re.search(r'audio packets:\s+(\d+)',info)[1])
    print(name,frames,'frames')
    assert re.search(r'2 ch,\s+48000 Hz, lpcm .*24-bit',info)
    assert frames==(1904132 if name==s['music'] else 912000)
print('PASS validated timing, 721 angular samples, loop marks, PCM and 7 VO windows')
