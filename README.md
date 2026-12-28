# NotchPomo

A sleek, native macOS Pomodoro timer by **Cadence Labs** that lives inside the MacBook notch — free, lightweight, zero Electron bloat, no Xcode required.

## Install (Free Release)

1. Download `NotchPomo-0.1.0.dmg` from Releases.
2. Open the DMG and drag **NotchPomo** into **Applications**.
3. On first launch (since the free release isn't Apple-notarized yet), **right-click → Open** on `NotchPomo.app` — or run:
   ```bash
   xattr -cr /Applications/NotchPomo.app
   ```
4. Hover over your MacBook notch to expand controls.

## Features (v0.1.0)

- **Notch-native presence**: Borderless, transparent floating `NSPanel` anchored to the top center of the built-in display using `NSScreen` safe area APIs (with a sleek top-center pill fallback on non-notch displays).
- **Zero camera occlusion**: Collapsed wings and expanded top header strictly flank the physical camera cutout.
- **Liquid spring expansion**: Hover or click to expand smoothly into the studio panel with a hero progress ring, sliding mode switcher, and monospaced countdown.
- **Drift-free timer**: `Date`-based end-time tracking across **Focus (25m)**, **Short (5m)**, and **Long (15m)** breaks so sleep/wake never breaks accuracy.
- **Minimal branding**: Glowing mini progress ring, `POMO` / live phase label, and **Cadence Labs** 3-bar pulse mark.
- **Zero Dock footprint**: Runs as an accessory app (`LSUIElement = true`).

## Build & Package From Source

Requires macOS 14+ and Swift Command Line Tools (Xcode is **not** required).

```bash
# Build & run locally
./scripts/build-app.sh
open dist/NotchPomo.app

# Build distributable release DMG + AppIcon.icns + SHA-256
./scripts/release.sh
```

## Roadmap

- Launch at login (`SMAppService`)
- Global keyboard shortcut (start/pause)
- Custom durations & daily focus history
- Notarized Developer ID builds & Sparkle auto-updates
