# 2023: what ran

Frappe `v15.7.0` (27 December 2023) and ERPNext `v15.8.3` (28 December 2023).
Version 15 moves to Python 3.11, Node 18 and Vue 3, gives the desk the "espresso" design and a first-login tour, and splits the realtime server into its own folder with one socket.io **namespace per site**.

| | Period (evidence) | Here | Status |
|---|---|---|---|
| OS | `ubuntu-latest` in CI (22.04 by the date) | Ubuntu 22.04 | closest: the release is inferred |
| Python | 3.11 (CI `python-version: '3.11'`, `requires-python >=3.10`) | 3.11.7 (4 Dec 2023), built from python.org's source: Ubuntu 22.04 only packages a 3.11 release candidate | authentic |
| Python modules | `pyproject.toml` | resolved by pip as of 28 Dec 2023 (`lib/pypi-before.py`): gunicorn 21.2.0, Werkzeug 3.0.1, rq 1.15.1, redis 4.5.5, PyMySQL 1.1.0 | authentic |
| Database | MariaDB 10.6 (CI `image: mariadb:10.6`) | MariaDB 10.6.16 from archive.mariadb.org, on 127.0.0.1:9623 | authentic |
| Node | 18 (CI `node-version: 18`) | Node 18.19.0 from nodejs.org, yarn 1.22.21 | authentic |
| Node modules | `yarn install` per app | resolved as of 28 Dec 2023: esbuild 0.14.54, vue 3.3.9, socket.io 4.7.2 | authentic |
| Build tool | esbuild | as shipped, `bench build` | authentic |
| Web/app server | gunicorn `--preload` | gunicorn 21.2.0, 2 workers, on 127.0.0.1:9123 | authentic |
| Jobs | RQ workers (default, short, long) + `schedule` | the same, under supervisor | authentic |
| Redis | cache, queue, socketio | Redis 6.0.16 (Ubuntu 22.04) on 127.0.0.1:9223, 9323, 9423 | closest: Ubuntu's Redis |
| Realtime | `realtime/index.js` (socket.io 4, a namespace per site) | node on 127.0.0.1:9523 | authentic |
| Front server | nginx | nginx 1.18.0 on 127.0.0.1:9023 | authentic |
| Process manager | supervisor | supervisord in the foreground from `start.sh` | authentic |

## Changes from a 2023 install

- **Python built from source.** CI's setup-python gave a final 3.11; Ubuntu 22.04's package is 3.11.0rc1, so the recipe builds 3.11.7 into `/usr/local`.
- **Realtime on loopback** (`patches/frappe-realtime-loopback.patch`). `realtime/index.js` calls `io.listen(port)` on every interface; the patch attaches socket.io to an http server on 127.0.0.1.
- **MariaDB** as in 2022: root with a password login, settings in `mariadb.conf.d/99-museum.cnf`.
- **The shop is set up in 2023** (`faketime '2023-06-08 09:00:00'`). ERPNext 15 no longer requires the payments app.
- **Under /2023/** (`nginx/years.conf`). 2022's rewrites, plus `` `/assets/ `` in template literals (the icon sprites). socket.io now connects to `<origin>/<site>`, the site being a namespace, so only its `path` is changed, in the desk and website bundles alike.
- **Seed.** `seed/2023.py`: the setup wizard's stages (fiscal year 2023-2024), then documents through `frappe.new_doc`. Five draft invoices: `ACC-SINV-2023-00001` to `00005`.

## A click, hop by hop

1. Browser → nginx `/2023/app/…` (prefix stripped, cookies scoped, absolute URLs rewritten).
2. → the year's nginx on `127.0.0.1:9023`: `/assets/…` from disk, `/socket.io/` to node on `9523`, the rest to gunicorn on `9123`.
3. Python 3.11 → Redis cache `9223`; MariaDB over TCP on `127.0.0.1:9623`; jobs through Redis `9323` to RQ workers.
4. Realtime events: Python → Redis `9423` → node, namespace `/chronos` → the browser's WebSocket.
