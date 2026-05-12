#!/usr/bin/env bash
# Quick Proxmox host health report. Run on the host.

set -euo pipefail

bold() { printf '\033[1m%s\033[0m\n' "$1"; }
divider() { printf -- '─%.0s' {1..60}; echo; }

bold "Proxmox host status — $(hostname) — $(date)"
divider

echo "Uptime:       $(uptime -p)"
echo "Load:         $(awk '{print $1", "$2", "$3}' /proc/loadavg)"
echo "Kernel:       $(uname -r)"
divider

bold "Memory"
free -h | head -2 | awk '{printf "%-14s %s\n", $1, $2" "$3" used / "$7" avail"}'
divider

bold "Disk usage (root + ZFS pools)"
df -h / 2>/dev/null | awk 'NR==2 {printf "%-14s %s\n", "root /:", $3" / "$2" ("$5")"}'
if command -v zpool >/dev/null; then
    zpool list -H -o name,capacity,free | awk '{printf "%-14s %s used, %s free\n", "zpool "$1":", $2, $3}'
fi
divider

bold "Containers / VMs"
running_lxc=$(pct list 2>/dev/null | awk 'NR>1 && $2=="running"' | wc -l)
stopped_lxc=$(pct list 2>/dev/null | awk 'NR>1 && $2=="stopped"' | wc -l)
running_vm=$(qm list 2>/dev/null | awk 'NR>1 && $3=="running"' | wc -l)
echo "LXC running:  $running_lxc"
echo "LXC stopped:  $stopped_lxc"
echo "VM running:   $running_vm"
divider

bold "Top 5 LXC by memory"
for vmid in $(pct list | awk 'NR>1 && $2=="running" {print $1}'); do
    mem_used=$(pct exec "$vmid" -- awk '/^MemTotal:/ {t=$2} /^MemAvailable:/ {a=$2} END {print (t-a)/1024}' /proc/meminfo 2>/dev/null || echo 0)
    name=$(pct config "$vmid" | awk -F': ' '/^hostname:/ {print $2}')
    printf "%-6s %-25s %.0f MB\n" "$vmid" "$name" "$mem_used"
done | sort -k3 -n -r | head -5
divider

bold "Failed services"
systemctl --failed --no-pager --no-legend | head -10 || echo "none"
