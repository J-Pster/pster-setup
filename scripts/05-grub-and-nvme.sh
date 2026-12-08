#!/usr/bin/env bash
set -euo pipefail

STAMP="$(date +%Y%m%d-%H%M%S)"

echo "[1/4] Adding noatime to ext4 entries in /etc/fstab (backup -> /etc/fstab.bak-$STAMP)..."
sudo cp /etc/fstab "/etc/fstab.bak-$STAMP"
sudo sed -i 's| / ext4 defaults | / ext4 defaults,noatime |; s| /boot ext4 defaults | /boot ext4 defaults,noatime |' /etc/fstab
sudo findmnt --verify --verbose
sudo systemctl daemon-reload
sudo mount -o remount,noatime / || true
sudo mount -o remount,noatime /boot || true

echo "[2/4] Adding NVMe dm-crypt flags (no-read-workqueue, no-write-workqueue, discard) to /etc/crypttab..."
if [ -f /etc/crypttab ] && ! grep -q 'no-read-workqueue' /etc/crypttab; then
  sudo cp /etc/crypttab "/etc/crypttab.bak-$STAMP"
  sudo sed -i 's|luks,fido2-device=auto|luks,fido2-device=auto,no-read-workqueue,no-write-workqueue,discard|' /etc/crypttab
  sudo dracut --force "/boot/initrd.img-$(uname -r)" "$(uname -r)"
fi

echo "[3/4] Reclaiming ext4 reserved blocks (5% -> 1%) on root filesystem..."
ROOT_DEV="$(findmnt -n -o SOURCE /)"
sudo tune2fs -m 1 "$ROOT_DEV" || true

echo "[4/4] Tuning GRUB (preempt=full, pcie_aspm.policy=performance) and trimming boot services..."
sudo cp /etc/default/grub "/etc/default/grub.bak-$STAMP"
for flag in "preempt=full" "pcie_aspm.policy=performance"; do
  if ! grep -q "$flag" /etc/default/grub; then
    sudo sed -i "s|^GRUB_CMDLINE_LINUX_DEFAULT=\"\(.*\)\"|GRUB_CMDLINE_LINUX_DEFAULT=\"\1 $flag\"|" /etc/default/grub
  fi
done
sudo systemctl disable kdump-tools.service 2>/dev/null || true
sudo systemctl disable NetworkManager-wait-online.service 2>/dev/null || true
if [ -f /etc/default/grub.d/kdump-tools.cfg ]; then
  sudo mv /etc/default/grub.d/kdump-tools.cfg /etc/default/grub.d/kdump-tools.cfg.disabled
fi
sudo update-grub

echo "Done: GRUB, fstab, crypttab+initrd, ext4 reserved blocks, and boot services updated. Reboot to activate."
