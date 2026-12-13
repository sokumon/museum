# 2015: what ran

Frappe `v6.16.4` and ERPNext `v6.15.1`, 31 December 2015.
Still a bench with supervisor, gunicorn, Celery and nginx, as in 2014. New: **realtime**, through a Node socket.io server fed by Redis, and **three Redis instances** (cache, async broker, Celery broker) instead of memcached. The desk is the 2015 redesign, and the command line moved to click (`bench --site … new-site`).

| | Period (evidence) | Here | Status |
|---|---|---|---|
| OS | Ubuntu (bench `install_scripts/setup_frappe.sh`; Travis default) | Ubuntu 14.04.6 | closest: the release is inferred |
| Python | 2.7 (`.travis.yml`) | 2.7.6 (Ubuntu 14.04) in a virtualenv made by virtualenv 13.1.2 | authentic |
| Python modules | `requirements.txt`, unpinned | resolved by pip 7 against PyPI as of 31 Dec 2015 (`lib/pypi-before.py`); frappe's patched MySQLdb 1.2.5 and its pdfkit fork at the commit of that date | authentic |
| Database | MariaDB 10.0 from MariaDB's repository (bench `setup_frappe.sh`), Barracuda + utf8mb4 (`frappe/installer.py`) | MariaDB 10.0.23 from archive.mariadb.org, utf8mb4, Barracuda | authentic |
| Node | Node 0.12 from NodeSource's `setup_0.12` (bench `setup_frappe.sh`) | Node 0.12.9 from nodejs.org | authentic |
| Realtime | `socketio.js` (express + socket.io + redis), npm-installed by bench's `setup_socketio` | the same, npm-resolved as of 31 Dec 2015 (`lib/npm-before.py`): socket.io 1.3.7, express 4.13.3 | authentic |
| Web/app server | gunicorn, 2 workers (bench `templates/supervisor.conf`) | gunicorn on 127.0.0.1:9115 | authentic |
| Front server | nginx: `/assets` from disk, `/socket.io` to node, the rest to gunicorn (bench `templates/nginx.conf`) | nginx 1.4.6 on 127.0.0.1:9015, the same rules | authentic |
| Jobs | Celery worker + beat (`frappe/celery_app.py`, bench `supervisor.conf`) | the same; broker Redis on 127.0.0.1:9415 | authentic |
| Cache | Redis, `cache_redis_server` (`frappe/__init__.py`, bench `templates/redis_cache.conf`) | Redis 2.8.4 on 127.0.0.1:9215 | authentic |
| Async broker | Redis, `async_redis_server` (`frappe/async.py`, bench `templates/redis_async_broker.conf`) | Redis 2.8.4 on 127.0.0.1:9315 | authentic |
| Process manager | supervisor (bench `production_setup.py`) | supervisord in the foreground from `start.sh` | authentic |
| Build tool | `build.json` bundler + less (`frappe/build.py`) | as shipped, `bench build` | authentic |

## Changes from a 2015 install

- **Packages as of the date.** pip and npm resolve against indexes that show only what was published before 31 Dec 2015 (`lib/pypi-before.py`, `lib/npm-before.py`), over plain http on loopback, because Python 2.7.6 and Node 0.12 can't do today's TLS. Ubuntu 14.04's pip 1.5 won't use an http index at all, so the 2015 virtualenv is fetched with curl and its pip 7 does the rest.
- **One dependency from GitHub.** socket.io's client pulls xmlhttprequest from a GitHub tarball; npm uses Ubuntu's CA bundle for it, because Node 0.12's own can't verify GitHub today.
- **socket.io ports** (`patches/socketio-ports.patch`). `socketio.js` hard-codes port 3000 and Redis 12311 and listens on every interface. 2015 uses 9515 and 9315, on loopback.
- **chfn skipped.** Package scripts that add the mysql and redis users call `chfn`, which fails without a real root; it only sets a full name.
- **One MariaDB per year.** As in 2014, the pid file is per year.
- **Under /2015/** (`nginx/years.conf`). The same kind of absolute URLs as 2014 in more spellings, plus socket.io: nginx rewrites them to `/2015/`, routes `/2015/socket.io/` with the WebSocket upgrade, and tells the socket.io client its path. Code built on `get_base_url()` already includes `/2015` and is left alone. No code patch.
- **Seed.** `seed/2015.py` runs the setup wizard (`setup_complete`) for Chronos Trading Co. (fiscal year 2015-2016), then saves items, prices, customers and five draft invoices with `frappe.get_doc`: `SINV-00001` to `SINV-00005`.

## A click, hop by hop

1. Browser → nginx `/2015/…` (prefix stripped, cookies scoped, absolute URLs rewritten).
2. → the year's nginx on `127.0.0.1:9015`: `/assets/…` from disk, `/socket.io/` to node on `127.0.0.1:9515`, the rest to gunicorn with `X-Frappe-Site-Name: chronos`.
3. → gunicorn on `127.0.0.1:9115` → `frappe.app.application`.
4. Python → Redis cache on `9215`, MariaDB over `/var/run/mysqld/mysqld.sock`, database `chronos`; background jobs through Redis `9415` to Celery.
5. When a document changes, Python publishes to Redis `9315`; node picks it up and pushes it to the browser over the open WebSocket.
