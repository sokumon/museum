# 2024: what ran

Frappe `v15.51.0` (24 December 2024) and ERPNext `v15.47.1` (26 December 2024).
Version 15 a year on: the 2023 stack with a year of releases, gunicorn 22, and a realtime server that can also listen on a unix socket. The desk now checks the fiscal year of today when it loads.

| | Period (evidence) | Here | Status |
|---|---|---|---|
| OS | `ubuntu-latest` in CI (24.04 by the date) | Ubuntu 22.04 | closest: MariaDB 10.6, which CI used, is not built for 24.04 |
| Python | 3.11 (erpnext CI `python-version: '3.11'`; `requires-python >=3.10,<3.13`) | 3.11.11 (3 Dec 2024), built from python.org's source | authentic |
| Python modules | `pyproject.toml` | resolved by pip as of 27 Dec 2024 (`lib/pypi-before.py`): gunicorn 22.0.0, Werkzeug 3.0.6, rq 1.15.1, redis 4.5.5, PyMySQL 1.1.1 | authentic |
| Database | MariaDB 10.6 (CI `image: mariadb:10.6`) | MariaDB 10.6.20 from archive.mariadb.org, on 127.0.0.1:9624 | authentic |
| Node | 18 (CI `node-version: 18`) | Node 18.20.5 from nodejs.org, yarn 1.22.22 | authentic |
| Node modules | `yarn install` per app | resolved as of 27 Dec 2024: esbuild 0.14.54, vue 3.3.9, socket.io 4.7.2 | authentic |
| Build tool | esbuild | as shipped, `bench build` | authentic |
| Web/app server | gunicorn `--preload` | gunicorn 22.0.0, 2 workers, on 127.0.0.1:9124 | authentic |
| Jobs | RQ workers (default, short, long) + `schedule` | the same, under supervisor | authentic |
| Redis | cache, queue, socketio | Redis 6.0.16 (Ubuntu 22.04) on 127.0.0.1:9224, 9324, 9424 | closest: Ubuntu's Redis |
| Realtime | `realtime/index.js` (socket.io 4, a namespace per site) | node on 127.0.0.1:9524 | authentic |
| Front server | nginx | nginx 1.18.0 on 127.0.0.1:9024 | authentic |
| Process manager | supervisor | supervisord in the foreground from `start.sh` | authentic |

## Changes from a 2024 install

- **Ubuntu 22.04 instead of 24.04**, for MariaDB 10.6 (see the table). Python 3.11 is built from source, as in 2023.
- **Realtime on loopback** (`patches/frappe-realtime-loopback.patch`): `server.listen` gets the host 127.0.0.1.
- **Fiscal years to 2035-2036.** The 2024 desk asks for the fiscal year containing today, and visitors come long after 2024. ERPNext's daily `auto_create_fiscal_year` job adds each next year as the last one ends; the seed runs that job's steps up to 2035-2036, marked auto-created.
- **MariaDB**, **the shop set up in 2024** (`faketime '2024-06-10 09:00:00'`) and **packages as of the date**: as in 2023.
- **Under /2024/** (`nginx/years.conf`). The same rewrites as 2023; the minified names didn't change.
- **Seed.** `seed/2024.py`: the setup wizard's stages (fiscal year 2024-2025), documents through `frappe.new_doc`, five draft invoices `ACC-SINV-2024-00001` to `00005`, then the later fiscal years.

## A click, hop by hop

1. Browser → nginx `/2024/app/…` (prefix stripped, cookies scoped, absolute URLs rewritten).
2. → the year's nginx on `127.0.0.1:9024`: `/assets/…` from disk, `/socket.io/` to node on `9524`, the rest to gunicorn on `9124`.
3. Python 3.11 → Redis cache `9224`; MariaDB over TCP on `127.0.0.1:9624`; jobs through Redis `9324` to RQ workers.
4. Realtime events: Python → Redis `9424` → node, namespace `/chronos` → the browser's WebSocket.
