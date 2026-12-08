#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "[1/2] Configuring PipeWire multi-rate (44.1 / 48 / 88.2 / 96 kHz)..."
mkdir -p "$HOME/.config/pipewire/pipewire.conf.d"
install -m 644 "$REPO_DIR/configs/10-rates.conf" "$HOME/.config/pipewire/pipewire.conf.d/10-rates.conf"
systemctl --user restart pipewire pipewire-pulse 2>/dev/null || true

echo "[2/2] Capping systemd-journald size to 200M..."
sudo mkdir -p /etc/systemd/journald.conf.d
sudo install -m 644 "$REPO_DIR/configs/journald-size.conf" /etc/systemd/journald.conf.d/size.conf
sudo journalctl --vacuum-size=200M

echo "Done: PipeWire multi-rate and journald cap applied."
