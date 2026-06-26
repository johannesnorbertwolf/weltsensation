# Weltsensation

A German tournament organizer for a one-off family/friends **Plakoto** event, built on
top of the [Tavli](https://github.com/johannesnorbertwolf/tavli) game (included here as a
git submodule).

- **Round robin → finale.** Everyone plays everyone once; the two strongest play a finale.
- **TavTav plays too.** The on-device AI ("TavTav") is a regular ranked player — its
  matches are played in-app and recorded automatically; human-vs-human results are entered
  by hand. Every result is freely overwritable.
- **Multi-iPad sync.** Up to three iPads on the same Wi-Fi keep the standings in sync,
  serverless, over MultipeerConnectivity (entity-level last-writer-wins merge). Live game
  boards are not synced — only recorded results.
- **iPad, German, no login.** The shell is German regardless of the device language; there
  is no password gate.

## How it's put together

The base game — the `TavliEngine` Swift package, the board/game UI, and the trained value
network — lives in the **`tavli`** repo, pulled in as the `tavli/` **submodule**. This repo
adds only the tournament layer:

- `ios/WeltsensationKit` — the tournament model, multi-iPad sync, and the per-game save
  store (pure Swift, `swift test`-covered; depends on `TavliEngine`).
- `ios/Weltsensation` — the Xcode app: the `@main` entry, the German strings, and the
  tournament views. Its base game screens come straight from the submodule.

## Build & run

Requires Xcode, [xcodegen](https://github.com/yonaskolb/XcodeGen), and
[uv](https://github.com/astral-sh/uv) (for the one-time Core ML model generation).

```bash
git clone --recurse-submodules https://github.com/johannesnorbertwolf/weltsensation
cd weltsensation
bash ios/Weltsensation/setup.sh      # generates the model from the submodule, runs xcodegen, opens Xcode
```

Already cloned without submodules? `git submodule update --init --recursive` first.

Run the tournament-logic tests:

```bash
cd ios/WeltsensationKit && swift test
```

## Updating the base game

```bash
git -C tavli pull origin main
git add tavli && git commit -m "Bump tavli submodule"
```
