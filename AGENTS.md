# AGENTS.md — HoldQ

Zero-permission macOS quit protection (`⌘Q` quits only when held 1.0 s) in plain Swift + AppKit + Carbon `RegisterEventHotKey`. No Xcode project; `./build` compiles directly with `swiftc`.

A windowless edition with the same function, every setting a `holdq-cli` command and silent updates, is a separate repo (geragarazagh/holdq-cli, a copy of this source with window.swift cut out); a fix to the hot key or the HUD goes into both.

## Architecture

- `main.swift` — `holdTime` (1.0 s), layout-aware `quitKeyCode()`, Carbon `RegisterEventHotKey`, the HUD ring (`HUD`, a Core Animation fill) with a 120 Hz timer watching ⌘ and the deadline, `NSRunningApplication.terminate()`.
- `busy.swift` — whether the app under the hold keeps the Mac or the screen awake (`IOPMCopyAssertionsByProcess`, no permission): the sign then says it is busy.
- `cli.swift` — `holdq-cli` (`status`, `--keycode`, `--version`, `--help`). The running app answers `status` over a `CFMessagePort`: `active` means ⌘Q is registered now.
- `window.swift` — fixed 340 × 260 pt settings panel, Open at Login helper. `SMAppService` is called off the main thread only.
- `remote.swift` — remote desktops and virtual machines, by bundle id: while one is in front ⌘Q is let go and reaches it. No setting.
- `updates.swift` — Sparkle 2.10.1 updater.

## Build

- `./build` — builds ad-hoc signed `HoldQ.app` (`-target arm64-apple-macos13.0`). Works with Xcode Command Line Tools alone (`iconutil` fallback). Full Xcode is used for `Assets.car` (required when `SIGN_ID` is set).

## Invariants

- **Zero permissions**: uses Carbon `RegisterEventHotKey`, never a `CGEventTap` — needs no Accessibility or Input Monitoring. `CGEventSource.keyState` needs the latter: from the background it answers «up» for a key that is down.
- **A hold over HoldQ's own window closes the window**, it never quits HoldQ; the Quit button does.
- **Customizing locally**: change `holdTime` in `main.swift` (e.g. `0.7` or `1.5`), run `./build`, quit the running HoldQ, replace `/Applications/HoldQ.app`, open it. The next update (Sparkle or `brew upgrade`) brings the stock 1.0 s back: to keep the own one, set `SUEnableAutomaticChecks` to false in `build` and leave HoldQ out of `brew upgrade`. An ad-hoc build is not notarised and runs with library validation off.
