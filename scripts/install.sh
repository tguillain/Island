#!/bin/zsh
set -euo pipefail

cd "$(dirname "$0")/.."
xcodebuild -project Island.xcodeproj -scheme Island -configuration Release -destination 'generic/platform=macOS' -derivedDataPath build -quiet build
osascript -e 'tell application id "com.tguillain.Island" to quit' 2>/dev/null || true
while pgrep -x Island >/dev/null; do sleep 0.2; done
# Swapped whole: a file left from an older version would break the signature.
staging="$(mktemp -d /Applications/.Island.XXXXXX)"
trap 'rm -rf "$staging"' EXIT
ditto build/Build/Products/Release/Island.app "$staging/Island.app"
codesign --verify --deep --strict "$staging/Island.app"
rm -rf /Applications/Island.app
mv "$staging/Island.app" /Applications/Island.app
defaults write com.tguillain.Island installedCommit "$(git rev-parse HEAD)"
open /Applications/Island.app
echo "Island is installed in /Applications and running."
