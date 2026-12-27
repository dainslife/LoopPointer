#!/bin/zsh
# LoopPointer.app을 이 폴더에 만든다.
set -euo pipefail
cd "${0:A:h}"
# 배포용(package)은 Apple Silicon과 Intel을 모두 지원하게 빌드한다.
arch=()
[[ "${1:-}" == package ]] && arch=(--arch arm64 --arch x86_64)
swift build -c release $arch
app=LoopPointer.app
rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp Resources/AppIcon.icns "$app/Contents/Resources/"
cp "$(swift build -c release $arch --show-bin-path)/LoopPointer" "$app/Contents/MacOS/"
# 빌드한 사람의 폴더 경로가 든 디버그 정보를 지운다.
strip -S -x "$app/Contents/MacOS/LoopPointer"
cat > "$app/Contents/Info.plist" <<'P'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>local.looppointer</string>
<key>CFBundleDevelopmentRegion</key><string>en</string>
<key>CFBundleName</key><string>LoopPointer</string>
<key>CFBundleExecutable</key><string>LoopPointer</string>
<key>CFBundleIconFile</key><string>AppIcon</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>0.3.0</string>
<key>CFBundleVersion</key><string>4</string>
<key>LSMinimumSystemVersion</key><string>13.0</string>
<key>LSUIElement</key><true/>
</dict></plist>
P
codesign --force --sign - "$app"
echo "완료: $PWD/$app"

# ./build.sh install : 응용 프로그램 폴더에 설치하고 다시 실행한다.
if [[ "${1:-}" == install ]]; then
  pkill -x LoopPointer || true
  sleep 0.5
  rm -rf "/Applications/$app"
  cp -R "$app" /Applications/
  open "/Applications/$app"
  echo "설치: /Applications/$app"
fi

# ./build.sh package : 배포용 LoopPointer.zip을 만든다.
if [[ "${1:-}" == package ]]; then
  rm -f LoopPointer.zip
  ditto -c -k --norsrc --noextattr --keepParent "$app" LoopPointer.zip
  echo "배포 파일: $PWD/LoopPointer.zip"
fi
