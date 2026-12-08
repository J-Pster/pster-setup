#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "[1/6] Installing systemd-zram-generator, gamemode, mangohud, mold, sccache..."
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y \
  systemd-zram-generator gamemode mangohud mold sccache

echo "[2/6] Installing sysctl configs..."
sudo install -m 644 "$REPO_DIR/configs/99-desktop-responsiveness.conf" /etc/sysctl.d/99-desktop-responsiveness.conf
sudo install -m 644 "$REPO_DIR/configs/99-bbr.conf" /etc/sysctl.d/99-bbr.conf
sudo install -m 644 "$REPO_DIR/configs/99-splitlock.conf" /etc/sysctl.d/99-splitlock.conf
sudo install -m 644 "$REPO_DIR/configs/60-dev-inotify.conf" /etc/sysctl.d/60-dev-inotify.conf
sudo sysctl --system >/dev/null

echo "[3/6] Configuring ZRAM and THP defrag (defer+madvise)..."
sudo install -m 644 "$REPO_DIR/configs/zram-generator.conf" /etc/systemd/zram-generator.conf
sudo install -m 644 "$REPO_DIR/configs/99-thp-defrag.conf" /etc/tmpfiles.d/99-thp-defrag.conf
sudo systemd-tmpfiles --create /etc/tmpfiles.d/99-thp-defrag.conf
sudo systemctl daemon-reload
sudo systemctl start systemd-zram-setup@zram0.service || true

echo "[4/6] Enabling Kernel 7.0 ntsync module + udev rule + user groups..."
echo "ntsync" | sudo tee /etc/modules-load.d/ntsync.conf >/dev/null
sudo install -m 644 "$REPO_DIR/configs/99-ntsync.rules" /etc/udev/rules.d/99-ntsync.rules
sudo modprobe ntsync || true
sudo udevadm control --reload-rules
sudo udevadm trigger /dev/ntsync 2>/dev/null || true
sudo usermod -aG pipewire,gamemode "$USER"

echo "[5/6] Configuring Git, Rust (mold + sccache), and Node heap..."
git config --global feature.manyFiles true
git config --global fetch.parallel 0
git config --global fetch.writeCommitGraph true
mkdir -p "$HOME/.cargo" "$HOME/.config/environment.d"
install -m 644 "$REPO_DIR/configs/cargo-config.toml" "$HOME/.cargo/config.toml"
install -m 644 "$REPO_DIR/configs/96-dev-perf.conf" "$HOME/.config/environment.d/96-dev-perf.conf"

echo "[6/6] Configuring Docker daemon (log rotation, live-restore, MTU 1420, /24 pools)..."
if command -v docker >/dev/null 2>&1; then
  [ -f /etc/docker/daemon.json ] && sudo cp /etc/docker/daemon.json "/etc/docker/daemon.json.bak-$(date +%Y%m%d)"
  sudo install -m 644 "$REPO_DIR/configs/docker-daemon.json" /etc/docker/daemon.json
  sudo systemctl restart docker || true
fi

echo "Done: sysctl, ZRAM, THP, ntsync, groups, Git, Rust, Node, and Docker applied."
