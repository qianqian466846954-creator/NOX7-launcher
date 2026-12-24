#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
out="${1:-$PWD/本次构建}"
mkdir -p "$(dirname "$out")"
mkdir "$out" || { echo "请选择尚不存在的输出目录" >&2; exit 2; }
out="$(cd "$out" && pwd -P)"
mkdir -p "$out/Build"
clone() { /bin/cp -c "$1" "$2" 2>/dev/null || /bin/cp "$1" "$2"; }
nice -n 15 /usr/bin/swiftc -swift-version 5 -target arm64-apple-macosx14.0 -j 1 -import-objc-header Sources/VoiceRender.h Sources/*.swift Tests/Smoke.swift Tests/Trace.swift Tests/Bridge.swift -o "$out/Build/Ark"
package() {
    local bundle="$out/$1.app" suffix="$2" client="$3"
    mkdir -p "$bundle/Contents/MacOS"
    mkdir -p "$bundle/Contents/Resources/Media"
    if [[ "$3" == true ]]; then
        for file in Media/*.wav Media/*.png Media/*.mp4 Media/*.json; do clone "$file" "$bundle/Contents/Resources/$file"; done
        clone portrait.mov "$bundle/Contents/Resources/"
    fi
    cp "$4" "$bundle/Contents/MacOS/Ark.next"
    mv "$bundle/Contents/MacOS/Ark.next" "$bundle/Contents/MacOS/Ark"
    cat > "$bundle/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>local.ark.launcher.$suffix</string>
<key>CFBundleName</key><string>$1</string>
<key>CFBundleExecutable</key><string>Ark</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleVersion</key><string>1</string>
<key>CFBundleShortVersionString</key><string>0.7</string>
<key>LSMinimumSystemVersion</key><string>14.0</string>
<key>LSUIElement</key><true/>
<key>NSHighResolutionCapable</key><true/>
<key>ArkClient</key><$client/>
</dict></plist>
PLIST
    /usr/bin/plutil -lint "$bundle/Contents/Info.plist"
    /usr/bin/codesign --force --sign - "$bundle"
    /usr/bin/codesign --verify --strict "$bundle"
}
nice -n 15 swiftc -swift-version 5 -target arm64-apple-macosx14.0 Watch.swift -o "$out/Build/Watch"
package "方舟启动器_v07" client07 true "$out/Build/Ark"
package "方舟助手_仅监听_v07" watch07 false "$out/Build/Watch"
