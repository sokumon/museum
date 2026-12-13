# 2022: what ran

Frappe `v14.21.0` and ERPNext `v14.11.1`, 27 December 2022.
Version 14 moves to Python 3.10 and MariaDB 10.6, builds its assets with **esbuild**, upgrades realtime to socket.io 4, and declares Python modules in `pyproject.toml`. ERPNext 14 splits payment gateways out into a separate **payments** app, which it requires. Forms get tabs.

| | Period (evidence) | Here | Status |
|---|---|---|---|
| OS | `ubuntu-latest` in CI (22.04 by the date) | Ubuntu 22.04 | closest: the release is inferred |
| Python | 3.10 (`pyproject.toml` `requires-python >=3.10`, CI `python-version: '3.10'`) | 3.10.12 (Ubuntu's) in a virtualenv made by virtualenv 20.17 | authentic |
| Python modules | `pyproject.toml` (~= pins) | resolved by pip as of 27 Dec 2022 (`lib/pypi-before.py`): gunicorn 20.1.0, Werkzeug 2.2.2, rq 1.11.1, redis 3.5.3, PyMySQL 1.0.2 | authentic |
| Database | MariaDB 10.6 (CI `image: mariadb:10.6`) | MariaDB 10.6.11 from archive.mariadb.org, on 127.0.0.1:9622 | authentic |
| Node | 16 (CI `node-version: 16`) | Node 16.19.0 from nodejs.org, yarn 1.22.19 | authentic |
| Node modules | `yarn install` per app | resolved as of 27 Dec 2022: esbuild 0.14.29, vue 2.6.14, socket.io 4.5.1 | authentic |
| Build tool | esbuild (`package.json`: `node esbuild --production`) | as shipped, `bench build` | authentic |
| Apps | frappe, erpnext, and payments (`required_apps` in erpnext's `hooks.py`) | payments at its `version-14` commit of 30 Nov 2022 | authentic |
| Web/app server | gunicorn `--preload` | gunicorn 20.1.0, 2 workers, on 127.0.0.1:9122 | authentic |
| Jobs | RQ workers (default, short, long) + `schedule` | the same, under supervisor | authentic |
| Redis | cache, queue, socketio | Redis 6.0.16 (Ubuntu 22.04) on 127.0.0.1:9222, 9322, 9422 | closest: Ubuntu's Redis |
| Realtime | `socketio.js`, socket.io 4 | node on 127.0.0.1:9522 | authentic |
| Front server | nginx | nginx 1.18.0 on 127.0.0.1:9022 | authentic |
| Process manager | supervisor | supervisord in the foreground from `start.sh` | authentic |

## Changes from a 2022 install

- **socket.io on loopback** (`patches/frappe-socketio-loopback.patch`). v14's `socketio.js` hands its port to socket.io, which listens on every interface; the patch gives socket.io an http server listening on 127.0.0.1.
- **MariaDB root logs in with a password.** From 10.4 root authenticates by the caller's Unix user over the socket, which a stand-in root (proot) can't pass.
- **MariaDB settings read last.** Ubuntu's `mariadb.conf.d/50-server.cnf` sets a collation Frappe 14 refuses; the museum's settings live in `99-museum.cnf`. The InnoDB file-format options of earlier years are gone from 10.6.
- **Snyk skipped**, as in 2021.
- **The shop is set up in 2022** (`faketime '2022-06-08 09:00:00'`).
- **Under /2022/** (`nginx/years.conf`). 2021's rewrites in esbuild's spellings, plus `/app/` in template literals and single quotes, and the website bundle's own copy of the socket.io client.
- **Seed.** `seed/2022.py`: the setup wizard's stages (fiscal year 2022-2023), then documents through `frappe.new_doc`. Five draft invoices: `ACC-SINV-2022-00001` to `00005`.

## A click, hop by hop

1. Browser → nginx `/2022/app/…` (prefix stripped, cookies scoped, absolute URLs rewritten).
2. → the year's nginx on `127.0.0.1:9022`: `/assets/…` from disk, `/socket.io/` to node on `9522`, the rest to gunicorn on `9122`.
3. Python 3.10 → Redis cache `9222`; MariaDB over TCP on `127.0.0.1:9622`; jobs through Redis `9322` to RQ workers.
4. Realtime events: Python → Redis `9422` → node (socket.io 4) → the browser's WebSocket.
