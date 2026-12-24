---
name: holdq
description: "Checks HoldQ's quit-protection status and active ⌘Q keycode via holdq-cli, or customizes the hold duration from source. Use when inspecting HoldQ status, checking keycode mapping, or changing HoldQ's hold time."
license: MIT
compatibility: "Apple silicon Mac with HoldQ installed (brew install geragarazagh/tap/holdq or /Applications/HoldQ.app)."
---

# HoldQ

Inspects HoldQ (`holdq-cli`) status, mapped `⌘Q` keycode, and supports local customization (such as changing `holdTime`).

## Locate the CLI

Try `holdq-cli --help`; if it is not found (HoldQ installed from the disk image), read the version with the second line and run the third only when it allows. Use `--help`, never `--version`, and read the app's version from its Info.plist before running its binary: HoldQ before 0.3 has no command line at all, so it takes every flag (`--help` and `--version` alike) as a plain start and opens its window instead of failing.

```sh
holdq-cli --help
defaults read /Applications/HoldQ.app/Contents/Info CFBundleShortVersionString
/Applications/HoldQ.app/Contents/MacOS/HoldQ --help
```

If `holdq-cli --help` lists `login`, `start`, `stop` and `update`, it is HoldQ's CLI edition (no window, github.com/geragarazagh/holdq-cli, its own skill `holdq-cli`): `status` and `--keycode` answer the same, and its other commands replace this app's window.

`holdq-cli` exists only in versions that have the command line, so it is safe to try first. Run the third line only if the second prints 0.3 or newer; if it prints an older version, tell the user once to update HoldQ (Check for Updates… in its window, shown when the app is opened again, or `brew upgrade --cask geragarazagh/tap/holdq`) and stop. If none works, tell the user how to install it (`brew install geragarazagh/tap/holdq`) and stop.

## Common tasks

Without the `holdq-cli` name, the same words go to `/Applications/HoldQ.app/Contents/MacOS/HoldQ`.

1. **Check status**:
   ```sh
   holdq-cli status --json
   ```
   `active: true` means the running app holds ⌘Q back now; `running: true` with `active: false` means it runs and protects nothing: `letGo: true` on purpose, because a remote desktop or a virtual machine is in front and ⌘Q goes to it, else `error` is macOS's reason; `active: null` means it did not answer within 3 s.
2. **Print the mapped `⌘Q` virtual keycode** (layout-aware):
   ```sh
   holdq-cli --keycode
   ```

## Customizing & rebuilding from source

Clone `https://github.com/geragarazagh/holdq`, read `AGENTS.md`, edit `holdTime` in `main.swift`, and run `./build` (requires only Xcode Command Line Tools for ad-hoc builds). Then quit HoldQ, replace `/Applications/HoldQ.app` and open it. Tell the user before: the next update brings the stock 1.0 s back (`AGENTS.md` says how to keep the own one), and an ad-hoc build is not notarised.
