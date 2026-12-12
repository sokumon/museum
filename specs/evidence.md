# Frappe + ERPNext period tech stack, 2011-2026

All cells come from files in the repos at the snapshot named. "inferred" means the cell is a reasoned guess, and the reason is given. "n/a" means the component did not exist. "?" means the repos do not say (see section 3).

## 1. Table

| Year | Frappe / ERPNext | OS | Python | Database | Node | Web/app server | Jobs | Realtime | Redis | Build tool | Process manager |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 2011 | d9404210e4 to c7e018cb1 / c1e6e4c752 to 62dbf2778 | CentOS/Fedora (yum) | 2.x (docs mention 2.4 fallbacks) | MySQL (seed dump from MySQL 5.1.54 Percona) | n/a | Apache + mod_cgi (index.cgi, cgi-bin/) | none | none | no | compress.py (Jun), then custom py/build bundler (Dec) | Apache (httpd service) |
| 2012 | 00b25a6e4 / 6072a682b | CentOS/Fedora (yum) | 2.x | MySQL | n/a | Apache CGI (conf/apache.conf: ExecCGI, DirectoryIndex web.py) | none (cron, inferred) | none | no (memcached cache) | custom build.json bundler (webnotes.utils.bundlejs) | Apache (httpd) |
| 2013 | v3.4.2 / v3.4.3 | CentOS/RHEL/Fedora or Debian/Ubuntu (install_erpnext.py) | 2.7+ (installer refuses older) | MySQL (mysql-server via yum/apt) | n/a | Werkzeug WSGI app (webnotes/app.py). Dev: `wnf.py --serve` on :8000. Prod: gunicorn (inferred). | cron: `wnf.py --run_scheduler` every 3 min | none | no (memcached localhost:11211) | custom build.json bundler (webnotes/build.py, cssmin + JS minify) | cron + gunicorn (inferred) |
| 2014 | v4.9.2 / v4.15.4 | Ubuntu 12.04 precise (Travis) | 2.7 | MariaDB 5.5 (osuosl repo) | n/a | gunicorn (prod, inferred) / Werkzeug `frappe --serve` | Celery, Redis broker | none | yes: Celery broker redis://localhost. Cache still memcached :11211 | custom build.json bundler (frappe/build.py) | ? |
| 2015 | v6.16.4 / v6.15.1 | Ubuntu (Travis default; bench setup_frappe.sh) | 2.7 | MariaDB (Barracuda + utf8mb4 required) | yes, version ? | gunicorn / Werkzeug (`bench start`) | Celery (Redis broker) | socket.io via Node socketio.js (express + redis) | yes, 3: cache :11311, async broker :12311, Celery broker :6379 | custom build.json bundler + less | bench Procfile (`bench setup procfile`, `bench start`) |
| 2016 | v7.2.5 / v7.2.5 | Ubuntu 14.04 trusty | 2.7 | MariaDB (Barracuda + utf8mb4) | yes, version ? | gunicorn / Werkzeug | RQ (background_jobs.py, redis_queue) | socket.io via socketio.js (port 3000) | yes, 3: cache :11311, queue, socketio/async broker :12311 | custom build.json bundler + less | bench Procfile (`bench start`) |
| 2017 | v10.0.5 / v10.0.4 | Ubuntu 14.04 trusty | 2.7 | MariaDB (Barracuda + utf8mb4) | 7.10.0 (Travis nvm) | gunicorn / Werkzeug | RQ | socket.io ^2.0.1 | yes, 3 (cache, queue, socketio; inferred from config keys) | frappe/build.js (Node, babel + less) reading build.json | bench Procfile (`bench start`) |
| 2018 | v11.0.3 / v11.0.3 | Ubuntu 14.04 trusty | 2.7 and 3.6 | MariaDB (installer now handles 10.3+) | 8.10.0 | gunicorn / Werkzeug | RQ (rq==0.12.0) | socket.io ^2.0.4 | yes, 3 (inferred, as 2017) | rollup ^0.65 (Vue 2.5) | bench Procfile |
| 2019 | v12.1.0 / v12.3.1 | Ubuntu 14.04 trusty | 2.7 and 3.6 | MariaDB 10.3 (Postgres 9.5 also tested) | 8.10.0 (frappe) / 10 (erpnext) | gunicorn / Werkzeug | RQ 0.12.0 | socket.io ^2.0.4 | yes (Procfile has redis_socketio, plus cache/queue, inferred) | rollup ^1.2.2 (Vue 2.6) | bench Procfile (web, socketio, redis_socketio, watch, schedule) |
| 2020 | v12.13.0 / v12.16.2 | Ubuntu 14.04 trusty | 2.7 and 3.6 | MariaDB 10.3 | 8.10.0 / 10 | gunicorn 19.10.0 / Werkzeug 0.16.1 | RQ 0.12.0 | socket.io ^2.0.4 | yes (redis 2.10.6 client) | rollup ^1.2.2 | bench Procfile |
| 2021 | v13.17.1 / v13.17.0 | Ubuntu 18.04 bionic (GH Actions) | 3.7 in CI, `python_requires>=3.6`. **Python 2 dropped.** | MariaDB 10.3 | 14 (frappe) / 12 (erpnext) | gunicorn ~20.1 / Werkzeug 0.16 | RQ ~1.8 | socket.io ^2.4.0 | yes (redis ~3.5.3) | rollup ^1.2.2 | bench Procfile |
| 2022 | v14.21.0 / v14.11.1 | ubuntu-latest (Actions, 22.04 by date, inferred) | 3.10 (`requires-python>=3.10`) | MariaDB 10.6 (frappe CI) / 10.3 (erpnext CI) | 16 in CI, engines >=14 | gunicorn ~20.1 / Werkzeug ~2.2 | RQ ~1.11 | socket.io ^4.5.1 (socketio.js) | yes (redis ~3.5 + hiredis; Procfile redis_socketio) | esbuild ^0.14 (Vue 2.6) | bench Procfile |
| 2023 | v15.7.0 / v15.8.3 | ubuntu-latest (inferred 22.04) | 3.11 in CI, >=3.10 | MariaDB 10.6 (Postgres 12.4) | 18, engines >=18 | gunicorn ~21.2 / Werkzeug ~3.0 | RQ ~1.15 | socket.io ^4.7.1 (Node realtime/ folder) | yes (redis ~4.5) | esbuild ^0.14 (Vue 3.3) | bench Procfile |
| 2024 | v15.51.0 / v15.47.1 | ubuntu-latest (inferred 24.04) | 3.10 CI (3.11 erpnext), >=3.10,<3.13 | MariaDB 10.6 | 18 | gunicorn ~22.0 | RQ ~1.15 | socket.io ^4.7.1 (Node) | yes | esbuild ^0.14 | bench Procfile |
| 2025 | v15.94.0 / v15.93.1 | ubuntu-latest (inferred 24.04) | 3.10 CI (3.11 erpnext), >=3.10,<3.14 | MariaDB 10.6.24 | 18 | gunicorn (frappe fork, pinned git commit) / Werkzeug ~3.1 | RQ 1.15.1 | socket.io ^4.7.1 (Node) | yes | esbuild ^0.14 | bench Procfile |
| 2026 | v16.65.0 / v16.63.0 | ubuntu-latest (wkhtmltox jammy .deb) | 3.14 only (>=3.14,<3.15) | MariaDB 11.8 (Postgres 18, SQLite optional) | 24, engines >=24 | `python -m frappe.runner`: uvicorn + ASGI (frappe/asgi.py, WSGI app via a2wsgi). Legacy Procfile path (`bench serve` / gunicorn fork) still in CI. | RQ 2.6.1. Runner runs jobs as threads + scheduler thread. | python-socketio ~5.17, inside the runner (frappe/realtime). Node realtime/index.js still shipped. | yes (redis ~7.1 client; RQ needs it). CI installs redis-server. | esbuild ^0.14 (Vue 3.5) | systemd (runner supports socket activation) or bench Procfile (still in CI) |

## 2. Evidence per year

**2011.** Frappe d9404210e4: root `index.cgi`, `cgi-bin/`, `compress.py` (list of JS files to concatenate), `INSTALL.txt` (Python, MySQL, MySQL-Python, Apache, yum, simplejson "for Python 2.4 or lower"). Frappe c7e018cb1: `wnf.py` calls `py.build` (bundle.py, minify.py, version.py). ERPNext c1e6e4c752: `master.sql.gz` (MySQL 5.1.54 Percona dump), `INSTALL.txt`. ERPNext 62dbf2778: `index.cgi`, `cgi-bin/`.

**2012.** Frappe 00b25a6e4: `conf/apache.conf` (AddHandler cgi-script, ExecCGI, DirectoryIndex web.py), `wnf.py` rebuild() calls `webnotes.utils.bundlejs`, `public/build.json`, `webnotes/memc.py` (`import memcache`). ERPNext 6072a682b: `public/build.json`. The cron cell is inferred: the 2013 installer sets up cron and there is no job system in the 2012 tree.

**2013.** Frappe v3.4.2: `webnotes/app.py` is a Werkzeug `Request.application` WSGI app with a `serve(port=8000)` dev server. `wnf.py` has `--serve` and `--reload_gunicorn` (`killall -HUP gunicorn` after update). `requirements.txt` lists gunicorn, werkzeug, mysql-python, python-memcached. `webnotes/__init__.py` uses `MClient(['localhost:11211'])`. `webnotes/build.py` (build.json bundler, cssmin). `INSTALL.md` and `conf/apache.conf` still describe Apache CGI (DirectoryIndex web.py). ERPNext v3.4.3: `install_erpnext.py` needs Python 2.7+, supports redhat/centos/fedora (yum) and debian/ubuntu (apt), installs mysql-server and memcached, pip-installs gunicorn and werkzeug, sets cron `python2.7 lib/wnf.py --run_scheduler` (every 3 min) and `--backup`, and ends with "./lib/wnf.py --serve ... http://localhost:8000". There is no `web.py` and no CGI script in ERPNext v3.4.3 `public/` (only build.json, css, images, js). **Verdict: Apache CGI was dead by v3. The real path was the Werkzeug WSGI app: `wnf.py --serve` for dev/install, gunicorn in production.** The gunicorn part is inferred from `--reload_gunicorn` plus the requirement. No gunicorn or nginx config file is in either tree.

**2014.** Frappe v4.9.2: `.travis.yml` (python 2.7, MariaDB 5.5 from the osuosl repo for precise, wkhtmltox precise deb, `frappe --serve_test`). `requirements.txt` (gunicorn, werkzeug, mysql-python==1.2.5, celery, redis, python-memcached). `frappe/celery_app.py` (DEFAULT_CELERY_BROKER = "redis://localhost"). `frappe/__init__.py` cache() uses memcached at localhost:11211. `frappe/build.py`, `frappe/public/build.json`. ERPNext v4.15.4 `.travis.yml` is the same.

**2015.** Frappe v6.16.4: `.travis.yml` (python 2.7, bench `setup_frappe.sh`, `bench setup redis-cache`, `bench setup redis-async-broker`, `bench setup procfile --with-celery-broker`, `bench start`). `requirements.txt` (celery, redis, mysql-python 1.2.5, gunicorn). `frappe/celery_app.py` (broker and backend on redis). `frappe/__init__.py` cache() uses Redis `redis://localhost:11311`. `socketio.js` (express, socket.io, redis client on port 12311). `frappe/installer.py` check_if_ready_for_barracuda (MariaDB, Barracuda, utf8mb4). `frappe/public/less/`.

**2016.** Frappe v7.2.5: `.travis.yml` (dist trusty, python 2.7, bench `playbooks/install.py`, `bench start`). `frappe/utils/background_jobs.py` (rq Queue, redis_queue). `frappe/__init__.py` (cache on redis :11311). `socketio.js` (redis_socketio or redis_async_broker_port 12311, socketio_port 3000). No `celery_app.py`. `frappe/installer.py` Barracuda check.

**2017.** Frappe v10.0.5: `.travis.yml` (trusty, python 2.7, `nvm install v7.10.0`). `package.json` (socket.io ^2.0.1, express, redis, babel, less). `requirements.txt` (PyMySQL, rq, gunicorn, werkzeug). `frappe/build.py` runs `node ../apps/frappe/frappe/build.js --build` over each app's `public/build.json`.

**2018.** Frappe v11.0.3: `.travis.yml` (trusty, python 2.7 and 3.6, `nvm install v8.10.0`). `package.json` (rollup ^0.65, vue ^2.5.17, socket.io ^2.0.4, node-sass, less). `frappe/installer.py` checks the MariaDB minor version (<10.3 needs Barracuda settings).

**2019.** Frappe v12.1.0: `.travis.yml` (dist trusty, addons mariadb 10.3 and postgresql 9.5, matrix Python 3.6 MariaDB, 3.6 Postgres, Cypress, 2.7 MariaDB, `nvm install v8.10.0`, Procfile lines watch/schedule/socketio/redis_socketio, `bench start`). `requirements.txt` (gunicorn, PyMySQL, werkzeug, redis==2.10.6, rq==0.12.0, psycopg2). `package.json` (rollup ^1.2.2, vue ^2.6.8, socket.io ^2.0.4). ERPNext v12.3.1: `.travis.yml` (trusty, mariadb 10.3, python 2.7 and 3.6, `nvm install 10`).

**2020.** Frappe v12.13.0: `.travis.yml` (same matrix: trusty, MariaDB 10.3, Postgres 9.5, Py 3.6 and 2.7, nvm 8.10.0). `requirements.txt` (gunicorn==19.10.0, PyMySQL==0.9.3, redis==2.10.6, rq==0.12.0, Werkzeug==0.16.1). `package.json` (rollup ^1.2.2, socket.io ^2.0.4). ERPNext v12.16.2: `.travis.yml` (trusty, mariadb 10.3, Py 2.7 and 3.6, `nvm install 10`).

**2021.** Frappe v13.17.1: `.github/workflows/server-mariadb-tests.yml` (runs-on ubuntu-18.04, image mariadb:10.3, python-version 3.7, node-version 14). `setup.py` (`python_requires='>=3.6'`). `requirements.txt` (gunicorn~=20.1.0, PyMySQL~=1.0.2, redis~=3.5.3, rq~=1.8.0, Werkzeug~=0.16.1). `package.json` (socket.io ^2.4.0, vue ^2.6.11, rollup ^1.2.2). `.github/helper/install.sh` (bench init, Procfile watch/schedule/socketio/redis_socketio, `bench start`). ERPNext v13.17.0: `.github/workflows/server-tests.yml` (ubuntu-18.04, mariadb:10.3, python 3.7, node 12).

**2022.** Frappe v14.21.0: `.github/workflows/server-mariadb-tests.yml` (ubuntu-latest, mariadb:10.6, python '3.10', node 16). `pyproject.toml` (requires-python >=3.10, PyMySQL~=1.0.2, Werkzeug~=2.2.2, gunicorn~=20.1.0, redis~=3.5.3, hiredis, rq~=1.11.1). `package.json` (engines node >=14, socket.io ^4.5.1, vue 2.6.14, esbuild ^0.14.29). Root `esbuild/` folder. `.github/helper/install.sh` (Procfile incl. redis_socketio, `bench start`). ERPNext v14.11.1: `server-tests-mariadb.yml` (ubuntu-latest, mariadb:10.3, python 3.10, node 14).

**2023.** Frappe v15.7.0: `.github/workflows/server-tests.yml` (ubuntu-latest, mariadb:10.6, postgres:12.4, python 3.11, node 18). `pyproject.toml` (>=3.10, gunicorn~=21.2.0, Werkzeug~=3.0.1, redis~=4.5.5, rq~=1.15.1, PyMySQL==1.1.0). `package.json` (engines node >=18, socket.io ^4.7.1, vue ^3.3.0, esbuild). Root `realtime/` folder. `install.sh` (Procfile, `web: bench serve`). ERPNext v15.8.3: mariadb:10.6, python 3.11, node 18.

**2024.** Frappe v15.51.0: `server-tests.yml` (mariadb:10.6, postgres:12.4, python 3.10, node 18). `pyproject.toml` (>=3.10,<3.13, gunicorn~=22.0.0, rq~=1.15.1). `package.json` (node >=18). ERPNext v15.47.1: python 3.11, node 18, mariadb:10.6. `pyproject.toml` frappe >=15.40.4,<16.

**2025.** Frappe v15.94.0: `server-tests.yml` (mariadb:10.6.24, postgres:12.4, python 3.10, node 18). `pyproject.toml` (>=3.10,<3.14, gunicorn from git+https://github.com/frappe/gunicorn@bb55405..., Werkzeug~=3.1.4, rq==1.15.1). ERPNext v15.93.1: python 3.11, node 18, mariadb:10.6.

**2026.** Frappe v16.65.0: `.github/workflows/_base-server-tests.yml` (defaults python '3.14', node 24, images mariadb:11.8 and postgres:18.0, optional sqlite matrix). `.github/actions/setup/action.yml` (apt redis-server, mariadb-client, postgresql-client-18, wkhtmltox jammy deb, `uv tool install frappe-bench`, Procfile trimmed: watch, schedule, web `bench serve`, socketio, worker*). `pyproject.toml` (requires-python >=3.14,<3.15, PyMySQL==1.1.2, mysqlclient==2.2.7, Werkzeug==3.1.9, gunicorn from the frappe fork, redis~=7.1.0, rq==2.6.1, python-socketio~=5.17, python-engineio, uvicorn~=0.54, a2wsgi). `package.json` (engines node >=24, esbuild ^0.14.29, socket.io ^4.8.4, vue ^3.5.13). `frappe/runner.py`: "the web app, realtime, the jobs, and the scheduler in one process". It runs uvicorn on frappe.asgi, ThreadedWorker on RQ queues via get_redis_conn, a scheduler thread, defaults --host 127.0.0.1 --port 8000, and takes systemd socket activation (LISTEN_FDS). `frappe/asgi.py`: "ASGI entry point: uvicorn frappe.asgi:application", realtime on /socket.io/, WSGI app wrapped with a2wsgi. `frappe/realtime/server.py` (standalone Python Socket.IO server, `python -m frappe.realtime.server`). Root `realtime/index.js` (Node socket.io) is still present. ERPNext v16.63.0: `server-tests-mariadb.yml` uses the image `ghcr.io/frappe/erpnext-ci-mariadb:py3.14-node24-mariadb11.8`, and `pyproject.toml` has requires-python >=3.14 and frappe >=16.60.0,<17. **Confirmed: v16.65.0 has `python -m frappe.runner`, which replaces gunicorn + node socketio + separate worker/schedule processes with one uvicorn/ASGI process.** gunicorn (fork) and the Procfile path remain as the legacy or CI route.

**Milestones.**
- MySQL to MariaDB: v4 (2014, MariaDB 5.5 in Travis).
- Barracuda/utf8mb4 needed: v6 (2015).
- MariaDB 10.3 in CI: v12 (2019).
- MariaDB 10.6: frappe v14 (2022).
- MariaDB 11.8: v16 (2026).
- Python 3 added: v11 (2018).
- Python 2 dropped: v13 (2021, python_requires>=3.6).
- Python 3.10 minimum: v14.
- Python 3.14 only: v16.
- Node minimum: none declared until v14 (>=14), then v15 (>=18), then v16 (>=24).
- Memcached replaced by Redis cache: v6 (2015).
- Celery replaced by RQ: v7 (2016).
- mysql-python replaced by PyMySQL: v10.
- Build tool: build.json bundler (to 2016), then Node build.js (v10), rollup (v11 to v13), esbuild (v14 onward).

## 3. Undetermined cells

- 2011-2012 jobs: the trees show no job system. Cron is inferred from the 2013 installer.
- 2013 production server: gunicorn is inferred (requirement + `--reload_gunicorn`). No gunicorn/nginx/supervisor config is in the repos. Apache CGI docs are stale.
- 2013 process manager: none found. Cron + gunicorn is inferred.
- 2014 process manager: not in the repos. Bench, supervisor and nginx templates live in the separate frappe/bench repo, which was not examined.
- 2014 production gunicorn: inferred from requirements.txt only.
- 2015-2016 Node version: there is no package.json, .nvmrc or nvm line. bench installs Node.
- 2015-2016 socket.io version: no package.json in the repos.
- 2015-2018 exact MariaDB version: it is installed by the bench scripts and playbook, not pinned in these repos. It is MariaDB with Barracuda/utf8mb4. 10.x is inferred, and v11 code handles 10.3.
- 2015 OS release: Travis default image, no `dist:` key. Probably Ubuntu precise (inferred, as in 2014).
- 2015-2026 production process manager (supervisor/systemd) and nginx: these come from bench templates, which are not in these repos. Only the dev/CI Procfile + `bench start` is visible. For 2026 the systemd part is inferred from runner.py's socket-activation support.
- 2017-2026 exact Redis instance count: these come from the bench config. 3 (cache, queue, socketio) is inferred from config keys and Procfile names.
- 2022-2026 Ubuntu release: CI uses `ubuntu-latest`. The release is inferred from the date (and the jammy wkhtmltox deb in 2026).
- 2026 default production path: both `frappe.runner` and the Procfile (`bench serve`, Node socketio, workers) exist in the tree. Which one bench sets up by default is not visible here.
