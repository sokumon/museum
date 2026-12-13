# 2014: what ran

Frappe `v4.9.2` and ERPNext `v4.15.4`, 31 December 2014.
WebNotes is now Frappe, an app framework, and ERPNext is an app on it, both installed into a **bench**: a virtualenv, `apps/`, `sites/`. MariaDB replaces MySQL. Celery with a Redis broker runs background jobs and the scheduler. In production, supervisor runs gunicorn and the Celery processes behind nginx.

| | Period (evidence) | Here | Status |
|---|---|---|---|
| OS | Ubuntu 12.04 precise (`.travis.yml`) | Ubuntu 12.04.5, apt from old-releases.ubuntu.com | authentic |
| Python | 2.7 (`.travis.yml`) | 2.7.3 (Ubuntu 12.04) in a virtualenv | authentic |
| Python modules | `requirements.txt`, unpinned | pinned to the last release before 31 Dec 2014 (`requirements.txt`); frappe's patched MySQLdb 1.2.5, as bench installed it | closest |
| Database | MariaDB 5.5 from MariaDB's repository (`.travis.yml`, bench `setup_frappe.sh`) | MariaDB 5.5.40 from archive.mariadb.org | authentic |
| Web/app server | gunicorn, 2 workers, `frappe.app:application` (bench `templates/supervisor.conf`) | gunicorn 19.1.1, the same command, on 127.0.0.1:9114 | authentic |
| Front server | nginx: `/assets` from disk, the rest to gunicorn with `X-Frappe-Site-Name` (bench `templates/nginx.conf`) | nginx 1.1.19 on 127.0.0.1:9014, the same rules | authentic |
| Jobs | Celery worker + Celery beat, Redis broker (`frappe/celery_app.py`, bench `supervisor.conf`) | celery 3.1.17, broker `redis://localhost:9115` | authentic |
| Cache | memcached on localhost:11211 (`frappe/__init__.py`) | memcached 1.4.13 on 127.0.0.1:9116 | patched: see below |
| Redis | broker only | Redis 2.2.12 (Ubuntu 12.04) on 127.0.0.1:9115 | authentic |
| Process manager | supervisor (bench `production_setup.py`) | supervisord in the foreground from `start.sh` | authentic |
| Build tool | `build.json` bundler (`frappe/build.py`) | as shipped, `frappe --build` | authentic |
| Realtime | none | none | authentic |
| Node | none | none | authentic |

## Changes from a 2014 install

- **Python modules pinned and fetched by curl.** Ubuntu 12.04's Python 2.7.3 has no TLS SNI, which PyPI now requires. `provision.sh` downloads each pinned sdist with curl and pip installs them with no index. The env is made with virtualenv 12.0.4 (December 2014): Ubuntu's own virtualenv is from 2012 and can't upgrade itself to setuptools 10.
- **MariaDB over http, pinned first.** apt on 12.04 can't do today's TLS, so the archive is read over http. MariaDB's packages are pinned above Ubuntu's newer `libmysqlclient18`, as MariaDB's install notes said.
- **One MariaDB per year.** MariaDB 5.5's `mysqld_safe` won't start if another `mysqld` uses the same pid file; years share a process table, so 2014's pid file is `mysqld-2014.pid`.
- **memcached port** (`patches/memcached-port.patch`). The code hard-codes `localhost:11211`, which 2012 uses. 2014 moves to 9116.
- **Under /2014/** (`nginx/years.conf`). 2014 writes absolute URLs: `/assets/…`, `/api/…`, `/desk`, `/files/`, server calls to `/`. nginx rewrites each pattern to `/2014/…`. No code patch.
- **Seed.** `seed/2014.py` runs 2014's setup wizard for Chronos Trading Co. (fiscal year 2014-2015), then saves items, prices, customers and five draft invoices with `frappe.get_doc`. 2014 numbers them `SINV-00001` to `SINV-00005`.

## A click, hop by hop

1. Browser → nginx `/2014/…` (prefix stripped, cookies scoped, absolute URLs rewritten).
2. → the year's nginx on `127.0.0.1:9014`: `/assets/…` straight from `sites/assets`, the rest to gunicorn with `X-Frappe-Site-Name: chronos`.
3. → gunicorn on `127.0.0.1:9114` → `frappe.app.application` → `frappe.handler` for calls, the website renderer for pages, `/desk` for the app.
4. Python → memcached on `127.0.0.1:9116`, MariaDB over `/var/run/mysqld/mysqld.sock`, database `chronos`.
5. Background jobs and the scheduler go through Redis on `127.0.0.1:9115` to the Celery worker and Celery beat.
