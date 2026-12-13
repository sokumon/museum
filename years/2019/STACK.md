# 2019: what ran

Frappe `v12.1.0` and ERPNext `v12.3.1`, 20 December 2019.
**Python 3** is now bench's default (Python 2.7 still supported), Frappe reads the MariaDB port from config, and the desk becomes a page of **module cards**. Node moves to 10, MariaDB to 10.3, and Postgres support appears (not used here).

| | Period (evidence) | Here | Status |
|---|---|---|---|
| OS | Ubuntu 14.04 trusty in CI (`.travis.yml`), with Travis's own Python 3.6 | Ubuntu 18.04.6, whose system Python is 3.6 | closest: 14.04 has no Python 3.6; 18.04 was the usual production OS in late 2019 |
| Python | 3.6 and 2.7 (`.travis.yml`); bench's default `python3` (bench `utils.py setup_env`) | 3.6.9 in a virtualenv made by virtualenv 16.7.9 | authentic |
| Python modules | `requirements.txt`, partly pinned | resolved by pip 19 as of 20 Dec 2019 (`lib/pypi-before.py`): PyMySQL 0.9.3, rq 0.12.0, gunicorn 20.0.4, Werkzeug 0.16.0 | authentic |
| Database | MariaDB 10.3 (`.travis.yml` addons) | MariaDB 10.3.21 from archive.mariadb.org, on 127.0.0.1:9619 | authentic |
| Node | 10 (erpnext `.travis.yml`; frappe's still installs 8.10) | Node 10.18.0 from nodejs.org, yarn 1.21 | authentic |
| Node modules | `yarn install` per app | resolved as of 20 Dec 2019: rollup 1.4.1, vue 2.6.8, socket.io 2.2.0 | authentic |
| Build tool | rollup (`rollup/build.js`) | as shipped, `bench build` | authentic |
| Web/app server | gunicorn `--preload` (bench `supervisor.conf`) | gunicorn 20.0.4, 2 workers, on 127.0.0.1:9119 | authentic |
| Jobs | RQ workers (default, short, long) + `schedule` | the same, under supervisor | authentic |
| Redis | cache, queue, socketio | Redis 4.0.9 (Ubuntu 18.04) on 127.0.0.1:9219, 9319, 9419 | closest: Ubuntu's Redis |
| Realtime | `socketio.js` | node on 127.0.0.1:9519 | authentic |
| Front server | nginx (bench `nginx.conf`) | nginx 1.14.0 on 127.0.0.1:9019 | authentic |
| Process manager | supervisor | supervisord in the foreground from `start.sh` | authentic |

## Changes from a 2019 install

- **Ubuntu 18.04 instead of 14.04**, for Python 3.6 (see the table).
- **socket.io on loopback** (`patches/frappe-socketio-loopback.patch`). The MariaDB port patch of 2017–2018 is no longer needed: v12 reads `db_port`.
- **MariaDB's archive trusted explicitly.** apt on 18.04 refuses unverified repositories, and the 2019 signing key isn't in the image.
- **The shop is set up in 2019** (`faketime '2019-06-10 09:00:00'`), as in 2018.
- **Packages as of the date**, chfn skipped, per-year MariaDB pid file: as before. The virtualenv is fetched with curl; 18.04 has no pip for Python 3.
- **Under /2019/** (`nginx/years.conf`). The same rewrites as 2018.
- **Seed.** `seed/2019.py`, now Python 3: the setup wizard's stages, then items, prices, customers and five draft invoices: `ACC-SINV-2019-00001` to `00005`.

## A click, hop by hop

1. Browser → nginx `/2019/…` (prefix stripped, cookies scoped, absolute URLs rewritten).
2. → the year's nginx on `127.0.0.1:9019`: `/assets/…` from disk, `/socket.io/` to node on `9519`, the rest to gunicorn on `9119`.
3. Python 3 → Redis cache `9219`; MariaDB over TCP on `127.0.0.1:9619`; jobs through Redis `9319` to RQ workers.
4. Realtime events: Python → Redis `9419` → node → the browser's WebSocket.
