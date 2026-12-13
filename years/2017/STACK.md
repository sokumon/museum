# 2017: what ran

Frappe `v10.0.5` and ERPNext `v10.0.4`, 28 December 2017.
The stack of 2016 with three changes underneath: **PyMySQL** (pure Python) replaces MySQLdb, assets are **built by Node** (babel, less) from npm packages installed in the bench, and socket.io moves to 2.0. The desk's home is now a grid of document icons, and the setup wizard runs in stages and takes several domains.

| | Period (evidence) | Here | Status |
|---|---|---|---|
| OS | Ubuntu 14.04 trusty (`.travis.yml`) | Ubuntu 14.04.6 | authentic |
| Python | 2.7 (`.travis.yml`) | 2.7.6 in a virtualenv made by virtualenv 15.1.0 | authentic |
| Python modules | `requirements.txt`, unpinned | resolved by pip 9 as of 31 Dec 2017 (`lib/pypi-before.py`): PyMySQL 0.8.0, rq 0.9.2, gunicorn 19.7.1, Werkzeug 0.13, ipython 5.5.0 | authentic |
| Database | MariaDB 10.1 from MariaDB's repository (bench `playbooks/prerequisites/roles/mariadb`) | MariaDB 10.1.30 from archive.mariadb.org, utf8mb4, Barracuda | closest: version inferred for 2017 |
| Node | 7.10.0 (`.travis.yml`; bench's playbook still installed `node_6.x`) | Node 7.10.0 from nodejs.org | authentic |
| Node modules | apps' `package.json` merged and `npm install`ed by bench (`update_npm_packages`) | the same, npm-resolved as of 31 Dec 2017: socket.io 2.0.4, express 4.16.2, babel-core 6.26.0, less 2.7.3 | authentic |
| Build tool | `frappe/build.js` (Node, babel + less) reading `build.json` | as shipped, `bench build` | authentic |
| Web/app server | gunicorn `--preload` (bench `supervisor.conf`) | gunicorn, 2 workers, on 127.0.0.1:9117 | authentic |
| Jobs | RQ workers (default, short, long) + `schedule` | the same, under supervisor | authentic |
| Redis | cache, queue, socketio | Redis 2.8.4 on 127.0.0.1:9217, 9317, 9417 | authentic |
| Realtime | `socketio.js` | node on 127.0.0.1:9517 | authentic |
| Front server | nginx (bench `nginx.conf`) | nginx 1.4.6 on 127.0.0.1:9017 | authentic |
| Process manager | supervisor | supervisord in the foreground from `start.sh` | authentic |

## Changes from a 2017 install

- **MariaDB port** (`patches/db-port.patch`). PyMySQL always connects over TCP, and Frappe 10 hard-codes port 3306, which every later year would also want. The patch reads `db_port` from the config, as Frappe 11 does; MariaDB listens on 127.0.0.1:9617.
- **socket.io on loopback** (`patches/socketio-loopback.patch`).
- **chromedriver's download skipped.** It is a test dependency in frappe's `package.json`; its install script fetches a browser driver.
- **Packages as of the date**, the 2017 virtualenv fetched with curl, chfn skipped, per-year MariaDB pid file: as in 2016. The PyPI index now passes on each file's Python requirement, as PyPI does, so pip 9 picks ipython 5 (Python 2) rather than 6.
- **Under /2017/** (`nginx/years.conf`). The 2016 rewrites in the spacing babel writes, plus: app icons arrive as paths in JSON and are used as they are, instead of being prefixed a second time by `get_full_url`.
- **Seed.** `seed/2017.py` runs the staged setup wizard (domains: Manufacturing; fiscal year 2017-2018) and checks it reports `ok`, then items, prices, customers and five draft invoices: `SINV-00001` to `SINV-00005`.

## A click, hop by hop

1. Browser → nginx `/2017/…` (prefix stripped, cookies scoped, absolute URLs rewritten).
2. → the year's nginx on `127.0.0.1:9017`: `/assets/…` from disk, `/socket.io/` to node on `9517`, the rest to gunicorn on `9117`.
3. Python → Redis cache `9217`; MariaDB over TCP on `127.0.0.1:9617` (PyMySQL); jobs through Redis `9317` to RQ workers.
4. Realtime events: Python → Redis `9417` → node → the browser's WebSocket.
