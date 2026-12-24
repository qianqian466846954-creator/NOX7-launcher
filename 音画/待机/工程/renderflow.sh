#!/bin/zsh
set -e
for comp in "$@"; do
  template='具有 Alpha 的高品质'
  if [[ "$comp" == WaitPlate ]]; then template='高品质'; fi
  a="./核验/$comp.mov"
  if test -f "$a";then continue;fi
  nice -n 12 '/Applications/Adobe After Effects 2027/aerender' -project "$PWD/工程/Flow.aep" -comp "$comp" -mfr ON 50 -mem_usage 25 45 -OMtemplate "$template" -output "$PWD/核验/$comp.mov" > "核验/$comp.log" 2>&1
  tail -6 "核验/$comp.log"
done
