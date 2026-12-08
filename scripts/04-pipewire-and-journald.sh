#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "[1/3] Configuring PipeWire multi-rate (44.1 / 48 / 88.2 / 96 kHz)..."
mkdir -p "$HOME/.config/pipewire/pipewire.conf.d"
install -m 644 "$REPO_DIR/configs/10-rates.conf" "$HOME/.config/pipewire/pipewire.conf.d/10-rates.conf"

echo "[2/3] Disabling WirePlumber 5s idle suspend (zero wake-up pops/clicks)..."
mkdir -p "$HOME/.config/wireplumber/wireplumber.conf.d"
install -m 644 "$REPO_DIR/configs/52-disable-suspend.conf" "$HOME/.config/wireplumber/wireplumber.conf.d/52-disable-suspend.conf"
systemctl --user restart pipewire pipewire-pulse wireplumber 2>/dev/null || true

echo "[3/3] Capping systemd-journald size to 200M..."
sudo mkdir -p /etc/systemd/journald.conf.d
sudo install -m 644 "$REPO_DIR/configs/journald-size.conf" /etc/systemd/journald.conf.d/size.conf
sudo journalctl --vacuum-size=200M

echo "Done: PipeWire multi-rate, WirePlumber no-suspend, and journald cap applied."
