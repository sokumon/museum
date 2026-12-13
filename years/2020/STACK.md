# 2020: what ran

Frappe `v12.13.0` (21 December 2020) and ERPNext `v12.16.2` (31 December 2020).
The last of version 12: the 2019 stack, a year of fixes later. ERPNext now carries Node packages of its own, the website moves to Bootstrap 4, and v12 pins several of its Python modules (gunicorn 19.10, Werkzeug 0.16.1).

| | Period (evidence) | Here | Status |
|---|---|---|---|
| OS | Ubuntu (CI); 18.04 was the usual production OS | Ubuntu 18.04.6 | closest: the release is inferred |
| Python | 3.6 and 2.7 (`.travis.yml`); bench's default `python3` | 3.6.9 in a virtualenv made by `virtualenv` 20 (bench `utils.py setup_env`), installed with Ubuntu's pip | authentic |
| Python modules | `requirements.txt`, partly pinned | resolved by pip 20.3 as of 31 Dec 2020 (`lib/pypi-before.py`): gunicorn 19.10.0, Werkzeug 0.16.1, PyMySQL 0.9.3, rq 0.12.0 | authentic |
| Database | MariaDB 10.3 (`.travis.yml`) | MariaDB 10.3.27 from archive.mariadb.org, on 127.0.0.1:9620 | authentic |
| Node | 10 (erpnext `.travis.yml`) | Node 10.23.0 from nodejs.org, yarn 1.22 | authentic |
| Node modules | `yarn install` in each app (bench `update_yarn_packages`) | frappe's and erpnext's, resolved as of 31 Dec 2020: rollup 1.4.1, vue 2.6.8, socket.io 2.2.0 | authentic |
| Build tool | rollup | as shipped, `bench build` | authentic |
| Web/app server | gunicorn `--preload` | gunicorn 19.10.0, 2 workers, on 127.0.0.1:9120 | authentic |
| Jobs | RQ workers (default, short, long) + `schedule` | the same, under supervisor | authentic |
| Redis | cache, queue, socketio | Redis 4.0.9 (Ubuntu 18.04) on 127.0.0.1:9220, 9320, 9420 | closest: Ubuntu's Redis |
| Realtime | `socketio.js` | node on 127.0.0.1:9520 | authentic |
| Front server | nginx | nginx 1.14.0 on 127.0.0.1:9020 | authentic |
| Process manager | supervisor | supervisord in the foreground from `start.sh` | authentic |

## Changes from a 2020 install

- **socket.io on loopback** (`patches/frappe-socketio-loopback.patch`).
- **Node packages for every app**: yarn runs in each app folder with a `package.json`, now erpnext's too.
- **The shop is set up in 2020** (`faketime '2020-06-08 09:00:00'`).
- **Builds stop only their own servers** (Redis by port), since years share a process table.
- **Packages as of the date**, MariaDB's archive trusted explicitly, chfn skipped, per-year MariaDB pid file: as in 2019.
- **Under /2020/** (`nginx/years.conf`). 2019's rewrites, including the fix that lets `frappe.client.get_js` load module code. 2020 also sends a `Link: … rel=preload` header with absolute `/assets/` paths; nginx drops it, since it's only a speed hint.
- **Seed.** `seed/2020.py`: the setup wizard's stages (fiscal year 2020-2021), then items, prices, customers and five draft invoices: `ACC-SINV-2020-00001` to `00005`.

## A click, hop by hop

1. Browser → nginx `/2020/…` (prefix stripped, cookies scoped, absolute URLs rewritten).
2. → the year's nginx on `127.0.0.1:9020`: `/assets/…` from disk, `/socket.io/` to node on `9520`, the rest to gunicorn on `9120`.
3. Python 3 → Redis cache `9220`; MariaDB over TCP on `127.0.0.1:9620`; jobs through Redis `9320` to RQ workers.
4. Realtime events: Python → Redis `9420` → node → the browser's WebSocket.
