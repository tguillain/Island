<p align="center">
  <img src=".github/readme/icon.png" width="128" alt="Island icon">
</p>

<h1 align="center">Island</h1>

<p align="center">
  <strong>A Dynamic Island for your MacBook's notch.</strong><br>
  Your music, your Claude Code sessions, your pull requests and your files, one hover away.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/macOS-14%2B-black?logo=apple" alt="macOS 14 or later">
  <img src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white" alt="Swift 6">
  <img src="https://img.shields.io/badge/SwiftUI-native-0A84FF" alt="Native SwiftUI">
</p>

<p align="center">
  <img src=".github/readme/music.png" width="640" alt="Island expanded under the notch, playing a track in Apple Music">
</p>

The notch is the most visible spot on your screen and it does nothing. Island turns it into a small, quiet control center: it stays the size of the notch until something happens, slides out to tell you, and opens on hover. Swipe sideways with two fingers to move between pages.

<p align="center">
  <img src=".github/readme/compact.png" width="640" alt="The closed island showing what needs you beside the notch, with other activities in small islands next to it">
</p>

## What it does

### Know when Claude Code needs you

Every Claude Code session shows up live: what it is running, what it waits for, when it finished. When Claude asks for permission, allow or deny right from the notch. When it finishes, the alert gives you the first lines of its answer, and a click brings back the app it runs in.

<table>
  <tr>
    <td><img src=".github/readme/claude-code.png" alt="Claude Code sessions: one waiting for permission, one running an edit, and a workflow at its second step"></td>
    <td><img src=".github/readme/permission.png" alt="A permission request for a Bash command with Deny and Allow buttons"></td>
  </tr>
</table>

### Move your pull requests forward

Your open pull requests and the reviews you owe, with CI status. Each row offers the next step: **Approve** a review, **Re-run** failed checks, or **Merge** once it is approved, with a confirming second click. Alerts tell you when CI fails or passes, or when someone asks for your review.

<p align="center">
  <img src=".github/readme/github.png" width="640" alt="Three pull requests with Re-run, Approve and Merge buttons">
</p>

### Control Apple Music

Artwork, a progress bar you can drag to seek, Favorites, shuffle and repeat, and a sound output menu with the Mac's outputs and AirPlay devices. The visualizer takes the color of the artwork.

### Volume, brightness, battery and AirPods

The volume, mute and brightness keys show their level beside the notch instead of the big macOS overlay. Hold Option and Shift for finer steps. Plugging in shows the charge, and the island warns you at 20 % and 10 %. When your AirPods or other Bluetooth headphones connect, the island shows their battery and their case's. If the island is already open, it stays open and shows the level in its corner.

<table>
  <tr>
    <td><img src=".github/readme/volume.png" alt="Volume level beside the notch"></td>
    <td><img src=".github/readme/charging.png" alt="Charging at 47 % beside the notch"></td>
  </tr>
</table>

<p align="center">
  <img src=".github/readme/airpods.png" width="640" alt="AirPods Pro connected, with the earbuds at 78 % and the case at 64 %">
</p>

### A shelf for your files

Start dragging files anywhere and the island opens with three targets: **Keep**, **AirDrop** and **Zip**. Files dropped together stay together as a stack you can drag back out, and stacks clear themselves after a delay you choose.

<p align="center">
  <img src=".github/readme/shelf.png" width="640" alt="The shelf holding three stacks of files">
</p>

### Never miss an alert

Alerts drop down from the notch and open what they announce: the Claude Code session, the pull request, or an Island update. The last 20 stay on the Alerts page, across restarts.

<table>
  <tr>
    <td><img src=".github/readme/alert.png" alt="An alert summarizing Claude's last answer"></td>
    <td><img src=".github/readme/alerts.png" alt="The Alerts page listing recent alerts"></td>
  </tr>
</table>

### Stays out of your way

- Native SwiftUI, with no Dock icon and nothing running in the cloud
- Picks the display with a notch, or the one you choose
- Opens from the keyboard with ⌃⌥I: ← and → change page, Return opens the latest alert, Esc closes it
- Light haptic feedback on Force Touch trackpads
- Updates itself from `main` with one click
- Every page can be reordered or turned off in **Settings**, and you choose which one opens first

## Install

Download `Island-<version>.zip` from the [latest release](https://github.com/tguillain/Island/releases/latest), unzip it and move **Island** to `/Applications`. Island isn't notarized by Apple, so macOS blocks the first launch: open **System Settings › Privacy & Security** and choose **Open Anyway** next to the message about Island. Then connect Claude Code as described below.

A release build checks GitHub Releases for a newer version every six hours. Click the alert, or **Update Now** in **Settings › General**: Island downloads the new version, checks that it is signed like the running copy, and restarts into it. This needs the [GitHub CLI](https://cli.github.com) signed in with `gh auth login` while the repository is private. To build from source and follow `main` instead, see below.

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

Island has no Dock icon. Right-click the island to open **Settings…** or to quit. Settings cover launch at login, hover and alert timing, which modules show, artwork lookup, Claude Code hook status and GitHub refresh.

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

Island holds the request until you choose Allow or Deny. With no answer before the wait set in Settings, with **Answer in Terminal** (or the app running the session), or when Island isn't running, Claude Code asks you as usual.

## Test

Each module in `Packages/` is a Swift package with its own tests. To run them without changing `xcode-select`, prefix the command with `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`.

```bash
for package in Packages/*/; do (cd "$package" && swift test); done
```

The images in this README are rendered from sample data by the app itself. To refresh them after a UI change:

```bash
scripts/readme-screenshots.sh
```

## Release

To publish a version, push `main`, then run the release script. It builds a universal Release app with that version, zips it, tags the commit and creates the GitHub release with the subjects of the commits since the previous release as its notes. Without `--publish`, it only builds the zip in `build/release`.

```bash
scripts/release.sh 0.2.0 --publish
```

## Privacy

For streamed tracks with no local artwork, Island sends the artist and album name to the public iTunes Search API to fetch the cover. GitHub data goes through your local `gh` session; Island stores no token.
