#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "[1/5] Installing fonts (Inter, Carlito, Caladea) and NVIDIA VA-API driver..."
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y \
  fonts-inter fonts-inter-variable \
  fonts-crosextra-carlito fonts-crosextra-caladea \
  nvidia-vaapi-driver

echo "[2/5] Installing fontconfig and systemd user environment.d configs..."
mkdir -p "$HOME/.config/fontconfig" "$HOME/.config/environment.d"
install -m 644 "$REPO_DIR/configs/fonts.conf" "$HOME/.config/fontconfig/fonts.conf"
install -m 644 "$REPO_DIR/configs/90-font-rendering.conf" "$HOME/.config/environment.d/90-font-rendering.conf"
install -m 644 "$REPO_DIR/configs/95-wayland-gpu.conf" "$HOME/.config/environment.d/95-wayland-gpu.conf"
fc-cache -f

echo "[3/5] Applying GNOME font rendering settings..."
gsettings set org.gnome.desktop.interface font-antialiasing 'grayscale'
gsettings set org.gnome.desktop.interface font-hinting 'slight'
gsettings set org.gnome.desktop.interface font-name 'Inter 10'
gsettings set org.gnome.desktop.interface document-font-name 'Inter 10'
if fc-list : family | grep -qi "JetBrainsMono Nerd Font"; then
  gsettings set org.gnome.desktop.interface monospace-font-name 'JetBrainsMono Nerd Font 10'
fi

echo "[4/5] Configuring Brave for native Wayland + Smooth Scrolling (if installed)..."
if [ -f /usr/share/applications/brave-browser.desktop ]; then
  mkdir -p "$HOME/.local/share/applications"
  cp /usr/share/applications/brave-browser.desktop "$HOME/.local/share/applications/brave-browser.desktop"
  sed -i 's|^Exec=/usr/bin/brave-browser-stable|Exec=/usr/bin/brave-browser-stable --ozone-platform-hint=auto --enable-features=SmoothScrolling|' \
    "$HOME/.local/share/applications/brave-browser.desktop"
  update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true
fi

echo "[5/5] Applying Flatpak overrides (if installed)..."
if command -v flatpak >/dev/null 2>&1; then
  flatpak override --user --filesystem=xdg-config/fontconfig:ro --env=ELECTRON_OZONE_PLATFORM_HINT=auto
fi

echo "Done: fonts, Wayland, VA-API, Brave, and Flatpak configured."
