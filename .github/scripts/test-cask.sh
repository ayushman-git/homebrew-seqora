#!/usr/bin/env bash
# Lints, audits, installs and zaps the Seqora cask the way a user would.
# Runs on an Apple Silicon macOS runner or an x86_64 Linux runner with this
# tap set up by Homebrew/actions/setup-homebrew.
set -euo pipefail

CASK=ayushman-git/seqora/seqora

brew style --cask "$CASK"
brew audit --cask --strict --online "$CASK"

brew install --cask "$CASK"

if [[ "$(uname -s)" == Linux ]]; then
  APPIMAGE=$HOME/Applications/Seqora.AppImage
  DESKTOP_ENTRY=${XDG_DATA_HOME:-$HOME/.local/share}/applications/Seqora.desktop

  expected=$(brew info --cask --json=v2 "$CASK" | jq -r '.casks[0].sha256')
  installed=$(sha256sum "$APPIMAGE" | cut -d ' ' -f 1)
  if [[ "$installed" != "$expected" ]]; then
    echo "::error::$APPIMAGE hashes to $installed, but the cask says $expected."
    exit 1
  fi
  [[ -x "$APPIMAGE" ]] || { echo "::error::$APPIMAGE is not executable."; exit 1; }
  grep -Fqx "Exec=env DESKTOPINTEGRATION=1 $APPIMAGE %U" "$DESKTOP_ENTRY"

  brew uninstall --cask --zap "$CASK"
  for path in "$APPIMAGE" "$DESKTOP_ENTRY"; do
    if [[ -e "$path" ]]; then
      echo "::error::$path is still there after uninstalling."
      exit 1
    fi
  done
  exit 0
fi

APP=/Applications/Seqora.app

expected=$(brew info --cask --json=v2 "$CASK" | jq -r '.casks[0].version')
installed=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$APP/Contents/Info.plist")
if [[ "$installed" != "$expected" ]]; then
  echo "::error::Installed Seqora.app is $installed, but the cask says $expected."
  exit 1
fi

# Homebrew disables casks that fail Gatekeeper, so check it here first.
spctl --assess --type execute --verbose=2 "$APP"
xcrun stapler validate "$APP"

brew uninstall --cask --zap "$CASK"
if [[ -e "$APP" ]]; then
  echo "::error::$APP is still there after uninstalling."
  exit 1
fi
