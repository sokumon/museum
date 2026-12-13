# 2016: what ran

Frappe `v7.2.5` and ERPNext `v7.2.5`, 30 December 2016.
**RQ replaces Celery**: background jobs go to three RQ workers (default, short, long queues) and a `schedule` process enqueues the scheduled events. Every port now comes from `common_site_config.json`, socket.io's included. Node moves to 6, MariaDB to 10.1. ERPNext 7 adds domains (manufacturing, education, …) to the setup wizard.

| | Period (evidence) | Here | Status |
|---|---|---|---|
| OS | Ubuntu 14.04 trusty (`.travis.yml`) | Ubuntu 14.04.6 | authentic |
| Python | 2.7 (`.travis.yml`) | 2.7.6 in a virtualenv made by virtualenv 15.1.0 | authentic |
| Python modules | `requirements.txt`, unpinned | resolved by pip 9 as of 31 Dec 2016 (`lib/pypi-before.py`): rq 0.7.1, gunicorn 19.6.0, Werkzeug 0.11.15, cryptography 1.7.1 | authentic |
| Database | MariaDB 10.1 from MariaDB's repository for Ubuntu before 16.04 (bench `playbooks/develop/includes/mariadb_ubuntu.yml`) | MariaDB 10.1.20 from archive.mariadb.org, utf8mb4, Barracuda | authentic |
| Node | Node 6 from NodeSource `node_6.x` (bench `playbooks/develop/ubuntu.yml`) | Node 6.9.2 from nodejs.org | authentic |
| Realtime | `socketio.js`, npm-installed by bench's `setup_socketio` | the same, npm-resolved as of 31 Dec 2016 | authentic |
| Web/app server | gunicorn `--preload` (bench `config/templates/supervisor.conf`) | gunicorn, 2 workers, on 127.0.0.1:9116 | authentic |
| Jobs | RQ workers per queue + `schedule` (`frappe/utils/background_jobs.py`, bench `supervisor.conf`) | `frappe worker --queue default|short|long` and `frappe schedule` under supervisor | authentic |
| Redis | three: cache, queue, socketio (bench `config/templates/redis_*.conf`) | Redis 2.8.4 on 127.0.0.1:9216, 9316, 9416 | authentic |
| Front server | nginx: `/assets`, `/socket.io` to node, the rest to gunicorn (bench `nginx.conf`) | nginx 1.4.6 on 127.0.0.1:9016 | authentic |
| Process manager | supervisor (bench `setup production`) | supervisord in the foreground from `start.sh` | authentic |
| Build tool | `build.json` bundler + less (`frappe/build.py`) | as shipped, `bench build` | authentic |

## Changes from a 2016 install

- **Packages as of the date**, through `lib/pypi-before.py` and `lib/npm-before.py`, as in 2015; the 2016 virtualenv is fetched with curl because Ubuntu's pip 1.5 refuses http indexes.
- **socket.io on loopback** (`patches/socketio-loopback.patch`). `socketio.js` listens on every interface; the patch binds 127.0.0.1. Its port comes from config.
- **chfn skipped**, **per-year MariaDB pid file**, **npm uses Ubuntu's CA bundle**: as in 2015.
- **Under /2016/** (`nginx/years.conf`). The same rewrites as 2015. One difference: 2016's `get_base_url()` returns the bare origin, so nginx makes it return origin + `/2016`; everything built on it (the logo, printing, file links) then has the right path.
- **Seed.** `seed/2016.py` runs the setup wizard for Chronos Trading Co. (domain Manufacturing, fiscal year 2016-2017), then items, prices, customers and five draft invoices: `SINV-00001` to `SINV-00005`.

## A click, hop by hop

1. Browser → nginx `/2016/…` (prefix stripped, cookies scoped, absolute URLs rewritten).
2. → the year's nginx on `127.0.0.1:9016`: `/assets/…` from disk, `/socket.io/` to node on `127.0.0.1:9516`, the rest to gunicorn.
3. → gunicorn on `127.0.0.1:9116` → `frappe.app.application`.
4. Python → Redis cache `9216`, MariaDB over its socket; a background job is pushed to Redis `9316` and an RQ worker picks it up.
5. Realtime events go through Redis `9416` to node and on to the browser's WebSocket.
