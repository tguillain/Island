#!/bin/zsh
set -euo pipefail

cd "$(dirname "$0")/.."
xcodebuild -project Island.xcodeproj -scheme Island -configuration Release -destination 'generic/platform=macOS' -derivedDataPath build -quiet build
osascript -e 'tell application id "com.tguillain.Island" to quit' 2>/dev/null || true
while pgrep -x Island >/dev/null; do sleep 0.2; done
ditto build/Build/Products/Release/Island.app /Applications/Island.app
open /Applications/Island.app
echo "Island is installed in /Applications and running."
