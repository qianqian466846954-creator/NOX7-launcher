#!/bin/zsh
set -e
for key in main clean alpha;do
case $key in
main) name='00   CODEX  ·  BAILI    /    UHD   30p'; template='高品质'; dest="成片/CODEX_BAILI_v04_4K_ProRes422.mov";;
clean) name='IDLE_01_Clean_Loop'; template='高品质'; dest='核对/clean.mov';;
alpha) name='IDLE_02_Portrait_ALPHA'; template='具有 Alpha 的高品质'; dest='成片/BAILI_Idle_v04_4K_Alpha4444.mov';;
esac
if test -f "$dest";then continue;fi
nice -n 10 "/Applications/Adobe After Effects 2027/aerender" -project "$PWD/工程/CODEX_BAILI_v04.aep" -comp "$name" -mfr ON 50 -mem_usage 25 45 -OMtemplate "$template" -output "$PWD/$dest" > "核对/$key.log" 2>&1; tail -7 "核对/$key.log"
done
