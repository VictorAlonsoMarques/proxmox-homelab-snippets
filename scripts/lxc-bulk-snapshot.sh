#!/usr/bin/env bash
# Snapshot every running LXC and VM with a single label.
# Usage: ./lxc-bulk-snapshot.sh "pre-upgrade-20260512"

set -euo pipefail

LABEL="${1:-snap-$(date +%Y%m%d-%H%M)}"

# Sanitize label (Proxmox doesn't accept spaces or weird chars)
LABEL="$(echo "$LABEL" | tr -c '[:alnum:]_-' '-')"

echo "Snapshot label: $LABEL"
echo

# LXC containers
for vmid in $(pct list | awk 'NR>1 && $2=="running" {print $1}'); do
    name=$(pct config "$vmid" | awk -F': ' '/^hostname:/ {print $2}')
    echo "→ LXC $vmid ($name)"
    pct snapshot "$vmid" "$LABEL" --description "Bulk snapshot $LABEL" || echo "  ⚠ failed"
done

# QEMU VMs
for vmid in $(qm list 2>/dev/null | awk 'NR>1 && $3=="running" {print $1}'); do
    name=$(qm config "$vmid" | awk -F': ' '/^name:/ {print $2}')
    echo "→ VM $vmid ($name)"
    qm snapshot "$vmid" "$LABEL" --description "Bulk snapshot $LABEL" || echo "  ⚠ failed"
done

echo
echo "Done. To list:   pct listsnapshot <vmid>"
echo "To rollback:     pct rollback <vmid> $LABEL"
