# proxmox-homelab-snippets

Bash one-liners and short scripts for **Proxmox VE** home-lab management — the things I run from `ssh root@proxmox` while debugging at 11 PM, finally written down so I don't have to re-Google them.

Companion to **[alonsite.es/docs.html](https://alonsite.es/docs.html)** — tag `infra` covers the long-form articles.

## What's here

```
scripts/
├── lxc-create.sh          # Idempotent LXC creation with sensible defaults
├── lxc-bulk-snapshot.sh   # Snapshot all running LXC/VMs with timestamp
├── lxc-resize-disk.sh     # Grow LXC disk without rebooting
├── lxc-add-mount.sh       # Bind-mount host path into LXC (zfs/dataset-safe)
├── lxc-docker-enable.sh   # Enable nesting + keyctl for Docker inside LXC
├── pve-prune-templates.sh # Remove old LXC templates from local-template store
├── pve-fix-no-subscription.sh  # The classic — silences enterprise repo warning
└── pve-status.sh          # Quick health report: load, mem, disk, LXC count
```

## Why bash instead of Ansible?

These are **one-off** or **interactive** tasks where pulling up `ansible-playbook` is more friction than just `ssh root@pve && ./script.sh`. For declarative state management I use [proxmox-ansible-homelab](#) (separate repo).

## Quick examples

### Create an LXC in 10 seconds

```bash
./scripts/lxc-create.sh \
  --vmid 200 \
  --hostname my-service \
  --template debian-12 \
  --memory 2048 \
  --disk 16 \
  --ip 10.10.10.50/24
```

### Snapshot everything before a major Proxmox upgrade

```bash
./scripts/lxc-bulk-snapshot.sh "pre-upgrade-$(date +%Y%m%d)"
```

### Fix the "no valid subscription" popup forever

```bash
sudo ./scripts/pve-fix-no-subscription.sh
```

## Caveats

- These run as **root** on the Proxmox host. They modify storage, network, container state. Read each one before piping into bash.
- Tested on **Proxmox VE 8.x**. Some commands changed between PVE 7 and 8 — older versions may need tweaks.
- ZFS-aware where it matters, but examples assume the default storage layout.

## Related blog posts

- [Especificaciones del Servidor](https://alonsite.es/article.html?id=514)
- [Inventario Completo LXC / VMs](https://alonsite.es/article.html?id=517)
- [Gestión de Snapshots](https://alonsite.es/article.html?id=520)
- [Crear y configurar un LXC en Proxmox](https://alonsite.es/article.html?id=631)

## License

MIT.
