#!/usr/bin/env bash
set -euo pipefail

STAMP="$(date +%Y%m%d-%H%M%S)"

echo "[1/2] Adding noatime to ext4 entries in /etc/fstab (backup -> /etc/fstab.bak-$STAMP)..."
sudo cp /etc/fstab "/etc/fstab.bak-$STAMP"
sudo sed -i 's| / ext4 defaults | / ext4 defaults,noatime |; s| /boot ext4 defaults | /boot ext4 defaults,noatime |' /etc/fstab
sudo findmnt --verify --verbose
sudo systemctl daemon-reload
sudo mount -o remount,noatime / || true
sudo mount -o remount,noatime /boot || true

echo "[2/2] Adding preempt=full and pcie_aspm.policy=performance to GRUB (backup -> /etc/default/grub.bak-$STAMP)..."
sudo cp /etc/default/grub "/etc/default/grub.bak-$STAMP"
for flag in "preempt=full" "pcie_aspm.policy=performance"; do
  if ! grep -q "$flag" /etc/default/grub; then
    sudo sed -i "s|^GRUB_CMDLINE_LINUX_DEFAULT=\"\(.*\)\"|GRUB_CMDLINE_LINUX_DEFAULT=\"\1 $flag\"|" /etc/default/grub
  fi
done
sudo update-grub

echo "Done: GRUB and fstab updated. Reboot to activate kernel flags."
