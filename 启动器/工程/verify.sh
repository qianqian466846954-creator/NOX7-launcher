#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
out="${1:-$PWD/本次构建}"
python3 Tools/Check.py
/usr/bin/shasum -a 256 -c Assets.sha256
bash build.sh "$out"
out="$(cd "$out" && pwd -P)"
app="$out/方舟启动器_v07.app"
codesign --verify --strict "$app"
codesign --verify --strict "$out/方舟助手_仅监听_v07.app"
for file in Media/*.wav Media/*.png Media/*.mp4 Media/*.json; do cmp "$file" "$app/Contents/Resources/$file";done
cmp portrait.mov "$app/Contents/Resources/portrait.mov"
mkdir -p "$out/Records"
nice -n 15 swiftc Sources/Session.swift Tests/SessionTests.swift -o "$out/Build/Sessions"
"$out/Build/Sessions" | tee "$out/Records/sessions.log"
run() {
    local report="$out/Records/$1.log"
    shift
    nice -n 10 "$app/Contents/MacOS/Ark" --self-test "$@" >"$report" 2>&1
    tail -5 "$report"
    grep -q '^PASS' "$report"
}
nice -n 15 swiftc Sources/Core.swift Tests/State.swift -o "$out/Build/State"
"$out/Build/State" | tee "$out/Records/flow.log"
# macOS Foundation uses DARWIN_USER_TEMP_DIR, ignoring an overridden TMPDIR.
scratch="$(getconf DARWIN_USER_TEMP_DIR)"
touch "$out/Build/begin-check"
run bridge --bridge-check
run full
run phrase --skip-line
run late --skip-last
for mode in early natural phrase late; do
   name="local.ark.launcher.client07.$mode.csv"
   [[ "$scratch/$name" -nt "$out/Build/begin-check" ]] || { echo "Missing fresh trace $name"; exit 1; }
   cp "$scratch/$name" "$out/Records/$name"
done
python3 Tests/Clocks.py "$out/Records" | tee "$out/Records/clock.log"
