# The proot runner

The spec's runners are `systemd-nspawn` (server) and Docker Compose (laptop). Both need root, or a Docker daemon. This runner needs neither: [proot](https://proot-me.github.io/) gives each year its own root filesystem as an ordinary user, and systemd keeps it running. The museum's public copy runs this way.

The year recipes don't change. `provision.sh` and `start.sh` run inside the rootfs exactly as they would under nspawn.

## Setting up a host

Requirements: Linux x86-64, systemd, nginx, curl, python3, sudo. For a public link, also cloudflared.

```
(cd frontend && npm ci && npm run build)   # the front door, served by nginx
sudo proot/install.sh $USER      # proot, the systemd units, the nginx site
proot/build.sh 2011              # about 5 to 60 minutes per year
sudo systemctl enable --now museum@2011
proot/check.sh 2011              # "2011 ok"
sudo systemctl enable --now museum-tunnel   # optional public link
journalctl -u museum-tunnel | grep trycloudflare.com
```

Then open `http://<host>/`.

nginx reads the front door straight from this checkout, as its own user (usually `www-data`). If the checkout is in a home folder closed to other users, `install.sh` stops and says so. `chmod o+x ~` lets nginx pass through the folder without being able to list it.

## The scripts

| File | What it does |
|---|---|
| `run.sh <year> <cmd…>` | Runs a command inside the year's rootfs, with `years/<year>` at `/museum` and the year's seed at `/museum/seed.*`. |
| `build.sh <year>` | Fetches and unpacks the `base` image if the rootfs is missing (`lib/fetch-image.sh`, `lib/unpack-image.sh`). Starts the date-limited package indexes. Runs `provision.sh` inside a transient systemd unit with a one-hour limit. |
| `check.sh <year> [url]` | Fetches the year's `health` URL and looks for its text. |
| `reset.sh <year>` | Stop, empty the state folder, start. `start.sh` copies the pristine state back. |
| `install.sh <user>` | Downloads proot. Installs `museum@.service`, `museum-tunnel.service` and `nginx/site.conf`, with this checkout's paths filled in. |

Root filesystems, images and build logs go in `$MUSEUM_RUN`, which defaults to `run/` in this repo (git ignores it). The sixteen years take about 50 GB.

`build.sh` and `reset.sh` call `sudo` for `systemctl` and `systemd-run`. Set `SUDO` to call it another way, for example `SUDO="sudo -A"` with an askpass helper.

## Ports

Year `20YY` answers on `90YY`. 2011–2013 add only memcached: 2012's on 11211, 2013's on 9113. From 2014 a year's other services sit 100 ports apart, all on 127.0.0.1:

| Port | Service |
|---|---|
| 91YY | app server |
| 92YY | Redis cache (or memcached) |
| 93YY | Redis queue |
| 94YY | Redis socketio |
| 95YY | realtime (node) |
| 96YY | MariaDB |

Years run side by side and share the host's process table. A recipe stops only its own servers, by port, never by name.
