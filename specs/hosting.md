# Hosting

## Frappe Cloud v2

The museum is built and run on a Frappe Cloud v2 VM. Development happens on the VM itself: clone this repository there, build years there, run the curator there. There is no separate build machine.

What the v2 VM looks like, and what follows from it:

| Fact | Consequence |
|---|---|
| Firecracker microVM, modern kernel built without loadable modules | No bridge, veth, netfilter or overlayfs. **Docker cannot start.** Years run under `systemd-nspawn` with host networking. |
| Namespaces and cgroups v2 present | nspawn isolation and per-year memory and CPU limits work. |
| ext4 root filesystem | No btrfs snapshots. Reset copies only each year's small `state` directory from `pristine`. |
| vsyscall page present | Old glibc (CentOS 6) should run. 2011 confirms it. |
| Root access | Needed for nspawn and the curator. |
| Shared with other workloads | Years bind to loopback only; the curator caps memory and CPU per year. |

Host requirements: `systemd-container`, `debootstrap`, `skopeo` and `umoci` (or the bundled OCI fetcher), `nginx`, Python 3 for the curator.

Sizing: 4 vCPU and 15 GB comfortably holds the app plus 4 awake years. Disk is roughly 1–3 GB per year's rootfs, about 40 GB for all sixteen.

## Getting started on the VM

```
git clone https://github.com/sokumon/museum && cd museum
sudo ./bootstrap.sh            # install host requirements, nginx config, curator unit
sudo years/2011/setup.sh       # build 2011
sudo machinectl start museum-2011
curl -s localhost:9011/ | grep ERPNext
```

## On a Mac or a Linux laptop

Docker (OrbStack or Docker Desktop) brings its own Linux kernel, so the Docker runner works there: `docker compose up 2011`. Same recipe as the server. Pre-2017 years run under x86 emulation on Apple Silicon.
