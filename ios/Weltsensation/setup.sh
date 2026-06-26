#!/usr/bin/env bash
# One-command setup for the Weltsensation Xcode project:
#   1. ensure the tavli submodule is checked out
#   2. ensure a Python venv in the submodule (creates it with uv if missing)
#   3. ensure the bundled Core ML model exists (generated into the submodule's
#      Resources from its tracked gold model — the app references it from there)
#   4. ensure xcodegen is installed
#   5. generate Weltsensation.xcodeproj from project.yml
#   6. resolve Swift Package dependencies
#   7. open Weltsensation.xcodeproj in Xcode
#
# Run from anywhere:
#   bash ios/Weltsensation/setup.sh                # generate the model only if missing
#   bash ios/Weltsensation/setup.sh --force-model  # always regenerate the model
#   bash ios/Weltsensation/setup.sh --no-open      # skip opening Xcode (CI/build checks)
set -euo pipefail
cd "$(dirname "$0")"
HERE="$(pwd)"                       # …/ios/Weltsensation
REPO="$(cd ../.. && pwd)"           # weltsensation repo root
SUB="$REPO/tavli"                   # the tavli submodule
VENV="$SUB/.venv"
MODEL="$SUB/ios/TavliApp/TavliApp/Resources/PlakotoValue.mlpackage"

FORCE_MODEL=false
OPEN=true
for arg in "$@"; do
  [ "$arg" = "--force-model" ] && FORCE_MODEL=true
  [ "$arg" = "--no-open" ] && OPEN=false
done

# ── 1. Submodule ──────────────────────────────────────────────────────────────
if [ ! -f "$SUB/ios/scripts/convert_to_coreml.py" ]; then
  echo "→ Initialising the tavli submodule…"
  ( cd "$REPO" && git submodule update --init --recursive )
fi

# ── 2. Python venv (in the submodule) ─────────────────────────────────────────
if [ ! -x "$VENV/bin/python" ]; then
  echo "→ Creating Python venv at $VENV…"
  if command -v uv &>/dev/null; then
    uv venv "$VENV" --python 3.11
    uv pip install --python "$VENV/bin/python" torch numpy coremltools
  else
    echo "ERROR: uv not found. Install it (brew install uv) or create the venv manually:"
    echo "  python3.11 -m venv $VENV"
    echo "  $VENV/bin/pip install torch numpy coremltools"
    exit 1
  fi
else
  echo "→ Python venv present."
fi
PY="$VENV/bin/python"

# ── 3. Core ML model ──────────────────────────────────────────────────────────
# Generated (gitignored) from the submodule's tracked gold model. Without it the
# app silently falls back to random AI moves, so generate it before the project.
if [ "$FORCE_MODEL" = true ] || [ ! -f "$MODEL/Manifest.json" ]; then
  echo "→ Generating Core ML model (PlakotoValue.mlpackage) from the tavli submodule…"
  ( cd "$SUB" && PYTHONPATH=. "$PY" ios/scripts/convert_to_coreml.py )
else
  echo "→ Core ML model present (pass --force-model to regenerate)."
fi

# ── 4. xcodegen ───────────────────────────────────────────────────────────────
echo "→ Checking xcodegen…"
if ! command -v xcodegen &>/dev/null; then
  echo "  Installing xcodegen via Homebrew…"
  if ! command -v brew &>/dev/null; then
    echo "ERROR: Homebrew not found. Install it from https://brew.sh then re-run this script."
    exit 1
  fi
  brew install xcodegen
fi

# ── 5. Generate project ───────────────────────────────────────────────────────
cd "$HERE"
echo "→ Generating Weltsensation.xcodeproj…"
xcodegen generate

echo "→ Resolving Swift Package dependencies…"
xcodebuild -resolvePackageDependencies -project Weltsensation.xcodeproj

# ── 6. Open in Xcode ──────────────────────────────────────────────────────────
if [ "$OPEN" = true ]; then
  echo "→ Opening Weltsensation.xcodeproj…"
  open Weltsensation.xcodeproj
else
  echo "→ Done (skipped opening Xcode)."
fi
