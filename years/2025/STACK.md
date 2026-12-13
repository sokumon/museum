# 2025: what ran

Frappe `v15.94.0` and ERPNext `v15.93.1`, 30 December 2025.
The last year of version 15. gunicorn now comes from **Frappe's own fork**, pinned by git commit in `pyproject.toml`, and the setup wizard records completion per app.

| | Period (evidence) | Here | Status |
|---|---|---|---|
| OS | `ubuntu-latest` in CI (24.04 by the date) | Ubuntu 22.04 | closest: MariaDB 10.6, which CI used, is not built for 24.04 |
| Python | 3.11 (erpnext CI), 3.10 (frappe CI); `requires-python >=3.10,<3.14` | 3.11.14 (9 Oct 2025), built from python.org's source | authentic |
| Python modules | `pyproject.toml`; gunicorn from `git+https://github.com/frappe/gunicorn@bb554053…` | resolved by pip as of 31 Dec 2025 (`lib/pypi-before.py`), gunicorn from that commit: Werkzeug 3.1.4, rq 1.15.1, redis 4.5.5, PyMySQL 1.1.1 | authentic |
| Database | MariaDB 10.6.24 (frappe CI `image: mariadb:10.6.24`) | MariaDB 10.6.24 from archive.mariadb.org, on 127.0.0.1:9625 | authentic |
| Node | 18 (CI `node-version: 18`) | Node 18.20.8 from nodejs.org, yarn 1.22.22 | authentic |
| Node modules | `yarn install` per app | resolved as of 31 Dec 2025: esbuild 0.14.54, vue 3.3.9, socket.io 4.7.2 | authentic |
| Build tool | esbuild | as shipped, `bench build` | authentic |
| Web/app server | gunicorn (Frappe's fork) `--preload` | 2 workers, on 127.0.0.1:9125 | authentic |
| Jobs | RQ workers (default, short, long) + `schedule` | the same, under supervisor | authentic |
| Redis | cache, queue, socketio | Redis 6.0.16 (Ubuntu 22.04) on 127.0.0.1:9225, 9325, 9425 | closest: Ubuntu's Redis |
| Realtime | `realtime/index.js` (socket.io 4, a namespace per site) | node on 127.0.0.1:9525 | authentic |
| Front server | nginx | nginx 1.18.0 on 127.0.0.1:9025 | authentic |
| Process manager | supervisor | supervisord in the foreground from `start.sh` | authentic |

## Changes from a 2025 install

- **Ubuntu 22.04 instead of 24.04**, for MariaDB 10.6; Python 3.11 built from source; git installed so pip can fetch gunicorn's fork.
- **Realtime on loopback** (`patches/frappe-realtime-loopback.patch`).
- **Fiscal years to 2035-2036**, made as ERPNext's daily job makes them, as in 2024.
- **A dependency conflict, as shipped.** Installing erpnext lifts python-dateutil to 2.9 past frappe's `~=2.8.2`; pip warns, and a 2025 bench install would have done the same. Left as it is.
- **MariaDB**, **the shop set up in 2025** (`faketime '2025-06-09 09:00:00'`) and **packages as of the date**: as in 2024.
- **Under /2025/** (`nginx/years.conf`). The same rewrites as 2024.
- **Seed.** `seed/2025.py` calls `setup_complete` as the wizard does: in this release it raises errors again and records each app's setup as complete, which running the stages by hand would skip. Five draft invoices: `ACC-SINV-2025-00001` to `00005`.

## A click, hop by hop

1. Browser → nginx `/2025/app/…` (prefix stripped, cookies scoped, absolute URLs rewritten).
2. → the year's nginx on `127.0.0.1:9025`: `/assets/…` from disk, `/socket.io/` to node on `9525`, the rest to gunicorn on `9125`.
3. Python 3.11 → Redis cache `9225`; MariaDB over TCP on `127.0.0.1:9625`; jobs through Redis `9325` to RQ workers.
4. Realtime events: Python → Redis `9425` → node, namespace `/chronos` → the browser's WebSocket.
