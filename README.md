# Island

A dynamic island for the MacBook notch. It sits under the notch, expands on hover, and pages between modules with a two-finger horizontal swipe.

- **Apple Music**: current track and artwork, a progress bar you can drag to seek, Favorites, shuffle and repeat, and a sound output menu with the Mac's outputs and Music's AirPlay devices. Visualizer and controls take the artwork's color.
- **Claude Code**: status of each session, with an alert when Claude needs your input or finishes.
- **GitHub**: your open pull requests with CI status, and the reviews requested from you. Each row offers the next step: approve a review request, re-run failed checks, or merge an approved pull request after a confirming second click.
- **Volume and brightness**: the volume, mute and brightness keys show their level in the island instead of the macOS overlay. Hold Option and Shift for finer steps.
- **Battery**: the charge level slides out of the notch when you plug in, and a warning shows at 20 % and 10 %.
- **Shelf**: start dragging files anywhere and drop them on Keep, AirDrop or Zip. Files dropped together stay together as a stack, and stacks clear themselves after a delay you choose.
- **Alerts**: the last 20 alerts, newest first, kept across restarts. Click one to act on it, like the alert itself.

## Requirements

- macOS 14 or later, ideally on a Mac with a notch
- Xcode 16 or later, selected as the active developer directory (`sudo xcode-select -s /Applications/Xcode.app`). The Command Line Tools alone can't run the tests.
- [GitHub CLI](https://cli.github.com), signed in with `gh auth login`, for the GitHub module

## Build and run

Open `Island.xcodeproj` in Xcode and run the `Island` scheme, or from the terminal:

```bash
xcodebuild -project Island.xcodeproj -scheme Island -configuration Debug -derivedDataPath build build
open build/Build/Products/Debug/Island.app
```

Island has no Dock icon. Right-click the island to open **Settings…** or to quit. Alerts open what they announce when clicked: the Claude Code session's app, the pull request, or the update. Settings cover launch at login, hover and alert timing, which modules show, artwork lookup, Claude Code hook status and GitHub refresh.

To install or update Island in `/Applications`, run the install script. It builds the Release configuration, quits the running copy, replaces it and starts the new one. Launch at login is turned on the first time Island runs, and keeps working across updates installed this way.

```bash
scripts/install.sh
```

The script records which commit it installed. Island then checks `main` on GitHub every six hours and shows an alert when new commits land. **Install Update** in the island's right-click menu, or **Update Now** in **Settings › General**, pulls `main` and runs the script again. It only does so when this checkout is on `main` with no local changes. The output goes to `~/Library/Logs/Island/update.log`.

On first use, macOS asks to let Island control Music. To take over the volume and brightness keys, Island also needs Accessibility access: use **Grant Access…** in **Settings › General**. Without it, volume changes still show in the island, next to the macOS overlay.

By default the app is signed ad hoc, and macOS forgets these permissions after each rebuild. To keep them, create a local signing certificate once; builds then sign with it:

```bash
scripts/create-signing-identity.sh
```

The script adds an "Island Local Signing" certificate to the login keychain and writes `Config/Signing.local.xcconfig`, which git ignores. The first build after it may ask to let `codesign` use the key: choose **Always Allow**.

## Connect Claude Code

Island listens for Claude Code hook events on `127.0.0.1:47823`. Add this command to the `SessionStart`, `UserPromptSubmit`, `PreToolUse`, `PostToolUse`, `Notification`, `Stop` and `SessionEnd` hooks in `~/.claude/settings.json`:

```bash
curl -s -m 1 -o /dev/null -X POST -H 'Content-Type: application/json' -H 'Expect:' -H "X-Island-Host: ${__CFBundleIdentifier:-$TERM_PROGRAM}" --data-binary @- http://127.0.0.1:47823/claude-code/events || true
```

For `PreToolUse` and `PostToolUse`, set the matcher to `*`. The `X-Island-Host` header tells Island which app runs the session, so clicking it in the island brings that app to the front. **Settings › Claude Code** shows whether the hooks are installed and up to date. When Island isn't running, the command fails silently in under a second.

To answer permission requests from the island, add this command to the `PermissionRequest` hook with the matcher `*` and a `timeout` of `360`:

```bash
curl -s -m 330 -X POST -H 'Content-Type: application/json' -H 'Expect:' -H "X-Island-Host: ${__CFBundleIdentifier:-$TERM_PROGRAM}" --data-binary @- http://127.0.0.1:47823/claude-code/permission || true
```

Island holds the request until you choose Allow or Deny. With no answer before the wait set in Settings, with **Answer in app**, or when Island isn't running, Claude Code asks you as usual.

## Test

Each module in `Packages/` is a Swift package with its own tests. To run them without changing `xcode-select`, prefix the command with `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`.

```bash
for package in Packages/*/; do (cd "$package" && swift test); done
```

## Privacy

For streamed tracks with no local artwork, Island sends the artist and album name to the public iTunes Search API to fetch the cover. GitHub data goes through your local `gh` session; Island stores no token.
