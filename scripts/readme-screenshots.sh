#!/bin/zsh
set -euo pipefail

cd "$(dirname "$0")/.."
output="$PWD/.github/readme"
mkdir -p "$output"
xcodebuild -project Island.xcodeproj -scheme Island -configuration Debug -destination 'generic/platform=macOS' -derivedDataPath build -quiet build
build/Build/Products/Debug/Island.app/Contents/MacOS/Island --readme-screenshots "$output"
"$(xcode-select -p)/../Applications/Icon Composer.app/Contents/Executables/ictool" Island/AppIcon.icon \
    --export-image --output-file "$output/icon.png" --platform macOS --rendition Default --width 256 --height 256 --scale 2 >/dev/null
echo "README images are in .github/readme."
