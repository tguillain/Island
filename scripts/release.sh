#!/bin/zsh
set -euo pipefail

usage() {
    echo "Usage: scripts/release.sh <version> [--publish]" >&2
    echo "Builds Island <version> into build/release. With --publish, tags the commit and creates the GitHub release." >&2
    exit 64
}

[[ $# -ge 1 && "$1" =~ '^[0-9]+\.[0-9]+\.[0-9]+$' ]] || usage
version="$1"
publish="${2:-}"
[[ -z "$publish" || "$publish" == "--publish" ]] || usage

cd "$(dirname "$0")/.."
tag="v$version"
archive="build/release/Island-$version.zip"

if [[ "$publish" == "--publish" ]]; then
    [[ "$(git rev-parse --abbrev-ref HEAD)" == "main" ]] || { echo "Release from main." >&2; exit 1; }
    [[ -z "$(git status --porcelain)" ]] || { echo "Commit or stash local changes first." >&2; exit 1; }
    git fetch --quiet origin main
    [[ "$(git rev-parse HEAD)" == "$(git rev-parse origin/main)" ]] || { echo "Push main before releasing." >&2; exit 1; }
    ! git rev-parse -q --verify "refs/tags/$tag" >/dev/null || { echo "$tag already exists." >&2; exit 1; }
fi

xcodebuild -project Island.xcodeproj -scheme Island -configuration Release \
    -destination 'generic/platform=macOS' -derivedDataPath build -quiet \
    MARKETING_VERSION="$version" CURRENT_PROJECT_VERSION="$(git rev-list --count HEAD)" build
mkdir -p build/release
rm -f "$archive"
ditto -c -k --norsrc --keepParent build/Build/Products/Release/Island.app "$archive"
echo "Built $archive"

notes="build/release/notes-$version.md"
previous="$(git describe --tags --abbrev=0 HEAD 2>/dev/null || true)"
{
    echo "## Changes"
    echo
    git log --reverse --no-merges --format='- %s' "${previous:+$previous..}HEAD"
} > "$notes"
echo "Wrote $notes"

if [[ "$publish" == "--publish" ]]; then
    git tag -a "$tag" -m "Island $version"
    git push --quiet origin "refs/tags/$tag"
    gh release create "$tag" "$archive" --title "Island $version" --notes-file "$notes"
fi
