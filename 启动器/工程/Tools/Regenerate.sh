#!/bin/bash
# Recreate the static title holdout and logo key map in a new folder.
set -euo pipefail
cd "$(dirname "$0")/.."
work="${1:-$PWD/重制衔接层}"
mkdir "$work"
work="$(cd "$work" && pwd -P)"
mkdir "$work/Media"
cp Media/type.png "$work/Media/"
nice -n 15 swiftc -O -suppress-warnings Tools/Plates.swift -o "$work/Plates"
(cd "$work" && ./Plates)
python3 - "$work/Media/seal-phase.json" <<'PY'
import json,sys
from pathlib import Path
d=json.loads(Path('交付/timing-flow.json').read_bytes())
angles=d['degrees']
assert len(angles)==721 and angles[0]==0 and angles[-1]==360
assert all(0<=y-x<620/121 for x,y in zip(angles,angles[1:]))
Path(sys.argv[1]).write_text(json.dumps(dict(degrees=angles,samples=d['periodSamples'],source='交付/timing-flow.json')))
PY
for name in hold.png seal-phase.json; do
 if cmp -s "$work/Media/$name" "Media/$name";then echo "MATCH $name";else echo "CHANGED $name";fi
done
