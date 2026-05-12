#!/usr/bin/env bash
# Silence the "No valid subscription" popup on Proxmox VE 8.x web UI.
# Idempotent: re-running is safe (it just no-ops if already patched).
#
# Source: countless forum threads since PVE 6. Updated for 8.x JS path.
#
# Documented at https://alonsite.es

set -euo pipefail

JS="/usr/share/javascript/proxmox-widget-toolkit/proxmoxlib.js"

if [[ ! -f "$JS" ]]; then
    echo "Error: $JS not found. Is this a Proxmox host?" >&2
    exit 1
fi

# Back up once
[[ ! -f "${JS}.bak" ]] && cp "$JS" "${JS}.bak"

# Patch: replace the "Active" check with a forced true
if grep -q "data.status.toLowerCase() !== 'active'" "$JS"; then
    sed -i.tmp "s/data.status.toLowerCase() !== 'active'/false/g" "$JS"
    rm -f "${JS}.tmp"
    echo "✓ Patched. Restart pveproxy: systemctl restart pveproxy"
else
    echo "Already patched (or PVE version changed)."
fi
