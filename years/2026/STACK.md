# 2026: what ran

Frappe `v16.65.0` and ERPNext `v16.63.0`, 9 December 2026.
Version 16 runs on Python 3.14, Node 24 and MariaDB 11.8. One process, `python -m frappe.runner`, serves the web app over ASGI (uvicorn), realtime, background jobs and the scheduler. There is no supervisor, no gunicorn and no node realtime server. The desk moves from `/app` to **`/desk`** and opens on app icons.

| | Period (evidence) | Here | Status |
|---|---|---|---|
| OS | `ubuntu-latest` in CI (24.04 by the date) | Ubuntu 24.04.5 | authentic |
| Python | 3.14 (CI `python-version: '3.14'`; `requires-python >=3.14,<3.15`) | 3.14.11, built from python.org's source: Ubuntu 24.04 packages 3.12 | authentic |
| Python modules | `pyproject.toml` | resolved by pip as of 10 Dec 2026 (`lib/pypi-before.py`): uvicorn 0.54.0, starlette 1.10.0, python-socketio 5.17.0, Werkzeug 3.1.9, rq 2.6.1, redis 7.1.1, mysqlclient 2.2.7 | authentic |
| Database | MariaDB 11.8 (CI `image: mariadb:11.8`) | MariaDB 11.8.10 from archive.mariadb.org, on 127.0.0.1:9626 | authentic |
| Node | 24 (CI `node-version: 24`), for the build only | Node 24.24.0 from nodejs.org, yarn 1.22.22 | authentic |
| Node modules | `yarn install` per app | resolved as of 10 Dec 2026: esbuild 0.14.54, vue 3.5.43, socket.io-client 4.8.4 | authentic |
| Build tool | esbuild | as shipped, `frappe build` | authentic |
| Web/app server, realtime, jobs | `frappe.runner` (uvicorn, ASGI) | one process on 127.0.0.1:9026 | authentic |
| Redis | cache, queue (and realtime) | Redis 7.0.15 (Ubuntu 24.04) on 127.0.0.1:9226, 9326 | closest: Ubuntu's Redis |
| Front server | none inside the year; the runner sends `/assets` itself | `FRAPPE_SERVE_ASSETS=1` | authentic |
| Process manager | the runner | in the foreground from `start.sh` | authentic |

## Changes from a 2026 install

- **Python built from source**, as in 2023–2025.
- **No patches.** The runner takes a `--host`, so it listens on loopback as shipped.
- **The flow daemon stopped after setup.** Frappe 16 starts its `flow` helper server on demand during setup, and it would outlive the build. The recipe ends it with `flow-server stop`.
- **MariaDB** as in 2022–2025: root logs in with a password, and the museum's settings are in `mariadb.conf.d/99-museum.cnf`.
- **`socketio_port` set to the runner's port.** The build reads it, and realtime is served on the same port.
- **The shop is set up in 2026** (`faketime '2026-06-08 09:00:00'`), with fiscal years to 2035-2036 as in 2024.
- **Packages as of the date** (`pypi-date` 2026-12-10).
- **Under /2026/** (`nginx/years.conf`). The same rewrites as 2025, in this build's minified names, plus:
  - `text/javascript` added to the rewritten types. The runner sends JavaScript with that type, not `application/javascript`.
  - `X-Frappe-Site-Name: chronos` added. The runner picks the site from that header, not from `currentsite.txt`.
- **Seed.** `seed/2026.py` calls `setup_complete` as the wizard does. Five draft invoices: `ACC-SINV-2026-00001` to `00005`.
- **Left as shipped.** On a new shop the home page's Bank Balance chart answers 417 and asks for a bank account.

## A click, hop by hop

1. Browser → nginx `/2026/desk/…` (prefix stripped, cookies scoped, absolute URLs rewritten, site named in a header).
2. → `frappe.runner` on `127.0.0.1:9026`: `/assets/…` from disk, `/socket.io/` and everything else in the same process.
3. Python 3.14 → Redis cache `9226`; MariaDB over TCP on `127.0.0.1:9626`; jobs through Redis `9326`, run in the same process.
4. Realtime events: in-process → namespace `/chronos` → the browser's WebSocket.
