#!/usr/bin/env bash
set -euo pipefail

echo "[1/4] Setting desktop power profile to performance..."
if command -v powerprofilesctl >/dev/null 2>&1; then
  powerprofilesctl set performance || true
fi

echo "[2/4] Tuning keyboard repeat and Alt+Tab workspace behavior..."
gsettings set org.gnome.desktop.peripherals.keyboard delay 230
gsettings set org.gnome.desktop.peripherals.keyboard repeat-interval 20
gsettings set org.gnome.shell.app-switcher current-workspace-only true

echo "[3/4] Enabling automatic cleanup for trash and temp files (30 days)..."
gsettings set org.gnome.desktop.privacy remove-old-temp-files true
gsettings set org.gnome.desktop.privacy remove-old-trash-files true
gsettings set org.gnome.desktop.privacy old-files-age 30

echo "[4/4] Tuning GNOME extensions (Vitals polling + disabling slow search providers)..."
if dconf list /org/gnome/shell/extensions/vitals/ >/dev/null 2>&1; then
  dconf write /org/gnome/shell/extensions/vitals/update-time 4
fi
gnome-extensions disable snapd-search-provider@canonical.com 2>/dev/null || true
gnome-extensions disable web-search-provider@ubuntu.com 2>/dev/null || true

echo "Done: GNOME & UX tuning applied."
