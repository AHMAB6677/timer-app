# TimerApp — iOS countdown timer

A simple, good-looking countdown timer for iPhone/iPad, written in SwiftUI.
Built remotely with GitHub Actions (macOS runner) — no Mac needed on your side.

## What's here

| Path | Purpose |
|------|---------|
| `project.yml` | XcodeGen manifest — CI generates `TimerApp.xcodeproj` from this |
| `TimerApp/` | SwiftUI sources (app, timer model, UI) + asset catalog |
| `.github/workflows/ios-build.yml` | Builds the IPA on a macOS runner, uploads as artifact |

## Build an IPA (from Windows/Linux)

1. Download `builder.exe` (from [ios-builder releases](https://github.com/MobAI-App/ios-builder/releases))
2. Authenticate:
   ```bash
   builder auth github
   ```
3. Create a **public** GitHub repo (public repos get free macOS runners).
4. Push this folder to it (add a `origin` remote, push `main`).
5. In this folder run:
   ```bash
   builder init      # writes builder.json, detects your repo from git remote
   builder ios build # triggers the build, downloads the IPA to ./dist/
   ```

The IPA is **unsigned** — install it on your iPhone with
[AltStore](https://altstore.io) or [Sideloadly](https://sideloadly.io)
(free re-signing with an Apple ID; apps last 7 days).

## App features

- Countdown presets: 1 / 3 / 5 / 10 / 15 / 25 / 45 minutes
- Start / Pause / Reset
- Circular progress dial with gradient ring
- Haptic + sound + alert when the timer finishes
- Keeps the screen awake while running
