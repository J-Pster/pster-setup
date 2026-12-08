#!/usr/bin/env bash
set -euo pipefail

echo "=== OS / KERNEL / CPU / GPU ==="
grep -E "^PRETTY_NAME=" /etc/os-release || true
echo "Kernel: $(uname -r)"
echo "CPU driver: $(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_driver 2>/dev/null || echo unknown)"
echo "Power profile: $(powerprofilesctl get 2>/dev/null || echo unknown)"
command -v nvidia-smi >/dev/null && nvidia-smi --query-gpu=name,driver_version --format=csv,noheader || true

echo ""
echo "=== MEMORY / ZRAM / THP / NTSYNC ==="
swapon --show || true
echo "THP defrag: $(cat /sys/kernel/mm/transparent_hugepage/defrag 2>/dev/null || true)"
ls -la /dev/ntsync 2>/dev/null || echo "/dev/ntsync: missing"
echo "groups (audio/gaming): $(id "$USER" | grep -oE 'pipewire|gamemode' | sort -u | tr '\n' ' ')"
sysctl -n vm.swappiness vm.vfs_cache_pressure vm.page-cluster vm.watermark_boost_factor vm.compaction_proactiveness vm.dirty_background_bytes vm.dirty_bytes kernel.nmi_watchdog kernel.split_lock_mitigate net.ipv4.tcp_congestion_control net.ipv4.tcp_fastopen net.ipv4.tcp_mtu_probing net.core.rmem_max 2>/dev/null | paste -sd ' ' - | awk '{printf "swappiness=%s vfs_cache=%s page_cluster=%s wm_boost=%s compact=%s dirty_bg=%s dirty=%s nmi_wd=%s splitlock=%s tcp=%s fastopen=%s mtu_probe=%s rmem=%s\n", $1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13}'

echo ""
echo "=== MOUNTS / JOURNALD / PIPEWIRE / DOCKER ==="
findmnt -t ext4 -o TARGET,OPTIONS || true
journalctl --disk-usage 2>/dev/null || true
pw-metadata -n settings 2>/dev/null | grep -E "clock\.rate|allowed-rates" || true
docker info 2>/dev/null | grep -E "Logging Driver|Live Restore" || true

echo ""
echo "=== GNOME / FONTS / WAYLAND ==="
echo "antialiasing=$(gsettings get org.gnome.desktop.interface font-antialiasing 2>/dev/null || true) font-rendering=$(gsettings get org.gnome.desktop.interface font-rendering 2>/dev/null || true) monospace=$(gsettings get org.gnome.desktop.interface monospace-font-name 2>/dev/null || true)"
echo "mutter experimental=$(gsettings get org.gnome.mutter experimental-features 2>/dev/null || true)"
echo "keyboard delay=$(gsettings get org.gnome.desktop.peripherals.keyboard delay 2>/dev/null || true) interval=$(gsettings get org.gnome.desktop.peripherals.keyboard repeat-interval 2>/dev/null || true)"
echo "fc-match sans-serif: $(fc-match sans-serif 2>/dev/null || true)"
echo "fc-match monospace: $(fc-match monospace 2>/dev/null || true)"
echo "fc-match Calibri: $(fc-match Calibri 2>/dev/null || true)"
echo "fc-match Cambria: $(fc-match Cambria 2>/dev/null || true)"

echo ""
echo "=== GRUB CMDLINE ==="
grep "^GRUB_CMDLINE_LINUX_DEFAULT=" /etc/default/grub 2>/dev/null || true
