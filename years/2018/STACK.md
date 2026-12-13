# 2018: what ran

Frappe `v11.0.3` and ERPNext `v11.0.3`, 26 September 2018.
Version 11 runs on Python 2.7 **and** 3.6, though bench still made Python 2 environments by default. Node packages now come from **yarn**, per app, and **rollup** builds the assets; Vue enters the desk. Documents get naming series with the year in them (`ACC-SINV-2018-00001`).

| | Period (evidence) | Here | Status |
|---|---|---|---|
| OS | Ubuntu 14.04 trusty (`.travis.yml`) | Ubuntu 14.04.6 | authentic |
| Python | 2.7 and 3.6 (`.travis.yml`); bench's default env was Python 2 | 2.7.6 in a virtualenv made by virtualenv 16.0.0 | authentic |
| Python modules | `requirements.txt`, unpinned | resolved by pip 10 as of 27 Sep 2018 (`lib/pypi-before.py`): PyMySQL 0.9.2, rq 0.12.0, gunicorn 19.9.0, Werkzeug 0.14.1 | authentic |
| Database | MariaDB 10.2, bench's playbook default (`playbooks/roles/mariadb/defaults/main.yml`) | MariaDB 10.2.17 from archive.mariadb.org, on 127.0.0.1:9618 | authentic |
| Node | 8 (bench `playbooks/roles/nodejs/defaults`), 8.10.0 in `.travis.yml` | Node 8.10.0 from nodejs.org, yarn 1.11 | authentic |
| Node modules | `yarn install` per app (bench `update_yarn_packages`) | the same, resolved as of 27 Sep 2018: rollup 0.65.0, vue 2.5.17, socket.io 2.0.4, node-sass 4.9.0 | authentic |
| Build tool | rollup (`package.json`: `node rollup/build.js`) | as shipped, `bench build` | authentic |
| Web/app server | gunicorn `--preload` (bench `supervisor.conf`) | gunicorn, 2 workers, on 127.0.0.1:9118 | authentic |
| Jobs | RQ workers (default, short, long) + `schedule` | the same, under supervisor | authentic |
| Redis | cache, queue, socketio | Redis 2.8.4 on 127.0.0.1:9218, 9318, 9418 | authentic |
| Realtime | `socketio.js` | node on 127.0.0.1:9518 | authentic |
| Front server | nginx (bench `nginx.conf`) | nginx 1.4.6 on 127.0.0.1:9018 | authentic |
| Process manager | supervisor | supervisord in the foreground from `start.sh` | authentic |

## Changes from a 2018 install

- **One ERPNext fix backported** (`patches/erpnext-account-super.patch`). v11.0.3 calls `super()` with no arguments in `account.py`, which is Python 3 only, so setting up a company on Python 2 fails. ERPNext fixed it an hour after the tag (12ec142a69, "fix(multiple): syntax and patch").
- **MariaDB port** (`patches/frappe-db-port.patch`) and **socket.io on loopback** (`patches/frappe-socketio-loopback.patch`), as in 2017. Patch names now say which app they apply to.
- **No MariaDB client headers.** MariaDB 10.2 renamed its development package; PyMySQL doesn't need it.
- **The shop is set up in 2018.** ERPNext's India setup looks for the fiscal year that contains today, so the seed runs under `faketime '2018-06-08 09:00:00'`, as it would have been set up then. Records carry 2018 timestamps.
- **Packages as of the date**, the 2018 virtualenv fetched with curl, chfn skipped, per-year MariaDB pid file: as in 2017.
- **Under /2018/** (`nginx/years.conf`). 2017's rewrites, in the spellings 2018's minified bundles use.
- **Seed.** `seed/2018.py` runs the setup wizard's stages directly (`setup_complete` would hide any error as "Failed to setup company"), then items with per-company defaults, prices, customers and five draft invoices: `ACC-SINV-2018-00001` to `00005`.

## A click, hop by hop

1. Browser → nginx `/2018/…` (prefix stripped, cookies scoped, absolute URLs rewritten).
2. → the year's nginx on `127.0.0.1:9018`: `/assets/…` from disk, `/socket.io/` to node on `9518`, the rest to gunicorn on `9118`.
3. Python → Redis cache `9218`; MariaDB over TCP on `127.0.0.1:9618`; jobs through Redis `9318` to RQ workers.
4. Realtime events: Python → Redis `9418` → node → the browser's WebSocket.
