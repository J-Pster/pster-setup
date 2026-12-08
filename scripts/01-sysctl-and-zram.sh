#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "[1/3] Installing systemd-zram-generator and gamemode..."
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y systemd-zram-generator gamemode

echo "[2/3] Installing sysctl configs..."
sudo install -m 644 "$REPO_DIR/configs/99-desktop-responsiveness.conf" /etc/sysctl.d/99-desktop-responsiveness.conf
sudo install -m 644 "$REPO_DIR/configs/99-bbr.conf" /etc/sysctl.d/99-bbr.conf
sudo install -m 644 "$REPO_DIR/configs/99-splitlock.conf" /etc/sysctl.d/99-splitlock.conf
sudo install -m 644 "$REPO_DIR/configs/60-dev-inotify.conf" /etc/sysctl.d/60-dev-inotify.conf
sudo sysctl --system >/dev/null

echo "[3/3] Configuring and starting ZRAM..."
sudo install -m 644 "$REPO_DIR/configs/zram-generator.conf" /etc/systemd/zram-generator.conf
sudo systemctl daemon-reload
sudo systemctl start systemd-zram-setup@zram0.service || true

echo "Done: sysctl + ZRAM + gamemode applied."
