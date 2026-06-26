# CLAUDE.md

Guidance for Claude Code working in this repo.

## What this is

**Weltsensation** — a German tournament organizer iOS app for a one-off family/friends
event, built on top of the **Tavli** Plakoto game. Round robin → finale; the AI
("TavTav") plays as a regular ranked player; up to 3 iPads sync standings over the local
network (serverless MultipeerConnectivity). There is **no password gate**.

The base game (engine, board/game UI, the trained value network) is the **`tavli`
repo, included here as a git submodule**. This repo owns only the tournament-specific
layer on top of it.

## Layout

```
weltsensation/
├── tavli/                      submodule → github.com/johannesnorbertwolf/tavli @ main
│                                 (TavliEngine SwiftPM package, base app Views/Resources,
│                                  the trained gold model + convert_to_coreml.py)
└── ios/
    ├── WeltsensationKit/       SwiftPM package: tournament logic + sync + per-game store
    │                             (pure, `swift test`-covered; depends on TavliEngine)
    └── Weltsensation/          the Xcode app (xcodegen)
        ├── project.yml         globs base app sources from the submodule + the overlay
        ├── setup.sh            generate Core ML model from the submodule, xcodegen, open
        └── Weltsensation/      overlay: App.swift (@main → AppRoot), Info.plist,
                                  Localizable.xcstrings (German), Tournament/ (views + model)
```

The app target is assembled from **two source roots**: the base app's `Views/`,
`AppSettings.swift` and `Resources/` come straight from the submodule
(`tavli/ios/TavliApp/TavliApp`), and the tournament overlay (`@main` entry, the German
string catalog, `Info.plist`, and `Tournament/`) is local. The base `App.swift`,
`Info.plist` and `Localizable.xcstrings` are excluded from the submodule glob so the
local overlay wins (see `ios/Weltsensation/project.yml`).

## Build

```bash
git submodule update --init --recursive   # first checkout
bash ios/Weltsensation/setup.sh            # gen model from submodule, xcodegen, open Xcode
bash ios/Weltsensation/setup.sh --no-open  # CI/build checks (skip launching Xcode)
```

Tests (tournament logic):
```bash
cd ios/WeltsensationKit && swift test
```

Build check (no signing):
```bash
xcodebuild -project ios/Weltsensation/Weltsensation.xcodeproj -scheme Weltsensation \
  -destination 'generic/platform=iOS Simulator' build
```

## Working here

- **Tournament detail** lives in `ios/Weltsensation/Weltsensation/Tournament/CLAUDE.md`
  (the views/model + the `WeltsensationKit` logic). Read it before touching the
  tournament.
- **Adding/removing app source files** requires re-running `setup.sh` so xcodegen
  re-globs (the `.xcodeproj` is generated, not committed).
- **Don't edit the base game here** — it's the submodule. Changes to the engine, board,
  or game chrome belong in the `tavli` repo; bump the submodule pointer afterward.
- **Updating the base game:** `git -C tavli pull origin main`, rebuild, then commit the
  submodule bump in this repo.
- The generated Core ML model is gitignored (recreate via `setup.sh`).
