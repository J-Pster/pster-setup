#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

"$SCRIPT_DIR/01-sysctl-and-zram.sh"
"$SCRIPT_DIR/02-fonts-and-wayland.sh"
"$SCRIPT_DIR/03-gnome-and-ux.sh"
"$SCRIPT_DIR/04-pipewire-and-journald.sh"

read -r -p "Apply GRUB (preempt=full, pcie_aspm.policy=performance) and /etc/fstab (noatime)? [y/N] " reply
if [[ "$reply" =~ ^[Yy]$ ]]; then
  "$SCRIPT_DIR/05-grub-and-nvme.sh"
else
  echo "Skipped 05-grub-and-nvme.sh."
fi

echo ""
echo "All selected optimizations applied! Running audit:"
"$SCRIPT_DIR/audit.sh"
