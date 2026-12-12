# Year recipe

Every year is a folder in `years/<year>/` that follows this contract. The contract is what lets one recipe run identically under `systemd-nspawn` on the server and under Docker on a laptop.

## Files

| File | Required | Purpose |
|---|---|---|
| `base` | yes | One line: the period OS image, as an OCI reference (`centos:6`, `ubuntu:12.04`) or a debootstrap target (`debootstrap precise http://old-releases.ubuntu.com/ubuntu`). |
| `provision.sh` | yes | The recipe. Runs as root inside the root filesystem, once, at build time. |
| `start.sh` | yes | Runs inside the container at boot. Restores the writable state if needed, starts the year's processes in the foreground, period-style. |
| `setup.sh` | yes | Host side, nspawn runner. Builds `/var/lib/machines/museum-<year>`. Usually three lines calling `lib/`. |
| `Dockerfile` | yes | Docker runner. `FROM` the base, `COPY` the folder, `RUN provision.sh`, `CMD start.sh`. |
| `museum-<year>.nspawn` | yes | nspawn settings for the year. |
| `health` | yes | A path and a string: the year is awake when `GET http://127.0.0.1:90YY<path>` returns 200 and contains the string. |
| `patches/` | no | Patches against the period code. Each file starts with a comment saying why it exists. |
| `STACK.md` | yes | The plaque. See below. |

## The rules provision.sh follows

1. **Pinned everything.** Exact commits of frappe and erpnext, exact package versions where the period's package manager allows it. Period package mirrors move to archives (`vault.centos.org`, `old-releases.ubuntu.com`, `archive.debian.org`); point at the archive.
2. **Period first.** Install what the year actually used: Apache + mod_cgi in 2011, gunicorn + Werkzeug in 2014, `frappe.runner` in 2026. If a component can't be installed, use the closest version that can, and record it in `STACK.md` as a substitute.
3. **No network at run time.** Everything is fetched during provisioning. A sleeping year wakes without the internet.
4. **One port.** The year serves HTTP on `127.0.0.1:${MUSEUM_PORT}` (default `90YY`). Internal services (MySQL, Redis, memcached) listen on unix sockets or loopback ports that don't collide with other years when using host networking: `MUSEUM_PORT + 100` upward, or sockets under `/run/museum`.
5. **Writable state in one place.** Everything a visitor can change lives under `/var/lib/museum/state` (database files, site files, uploads). Provisioning ends by loading the seed and copying that directory to `/var/lib/museum/pristine`. Reset is: stop, replace `state` with `pristine`, start.
6. **Served under its path.** The year must work when reached as `/<year>/`. See [routing.md](routing.md) for what nginx does and what each year may need to patch.
7. **Idempotent.** Running `provision.sh` twice is safe.

## The two runners

### nspawn (server)

```
sudo years/2011/setup.sh        # fetch base → /var/lib/machines/museum-2011, run provision.sh inside
sudo machinectl start museum-2011
sudo machinectl poweroff museum-2011
```

- Rootfs from an OCI image is fetched without Docker: download and unpack the image layers (`skopeo` + `umoci`, or `lib/oci-fetch.sh`). Debootstrap targets use `debootstrap`.
- `museum-<year>.nspawn`: `[Exec] Boot=no`, `Parameters=/museum/start.sh`, `[Network] Private=no` (host networking: the v2 kernel has no veth or bridge), `[Files]` bind `/var/lib/museum/<year>` to the container's state directory so the host can reset it without entering the container.
- Memory and CPU limits come from the systemd unit drop-in (`MemoryMax=`, `CPUQuota=`), set by the curator.

### Docker Compose (laptop)

```
docker compose up 2011          # http://localhost:9011/
```

- Same `provision.sh` and `start.sh`. `compose.yaml` maps `90YY:90YY`.
- On Apple Silicon, pre-2017 bases are x86 only and run under emulation: slower, but they work.
- Reset is `docker compose down -v 2011 && docker compose up 2011`.

## STACK.md

The plaque shown on the year's "Under the hood" page. It lists, as a table: OS, Python, database, Node, web/app server, jobs, realtime, cache, build tool, process manager. Each row says **period** (what the year used, with the file in the period repo that proves it), **here** (what this recipe runs), and **status**: `authentic`, `closest` or `replica`. It ends with the request path, browser to database, hop by hop.

## Done means

- `setup.sh` from a clean machine builds the year with no manual steps.
- `health` passes within 60 seconds of `machinectl start`.
- Logging in as Administrator / admin works at `/<year>/` behind nginx.
- Creating an invoice, resetting, and visiting again shows the invoice gone.
- `docker compose up <year>` passes the same checks on a Mac.
