# 2021: what ran

Frappe `v13.17.1` (23 December 2021) and ERPNext `v13.17.0` (21 December 2021).
Version 13 drops Python 2 and rebuilds the desk: real URLs under **`/app`** instead of `/desk#…`, workspaces with a sidebar, and a new look. ERPNext adds India's GST fields to a company set up in India, and brings pandas along.

| | Period (evidence) | Here | Status |
|---|---|---|---|
| OS | Ubuntu 18.04 (`.github/workflows/server-mariadb-tests.yml`: `runs-on: ubuntu-18.04`) | Ubuntu 18.04.6 | authentic |
| Python | 3.7 in CI, `python_requires>=3.6`; Python 2 dropped | 3.7.5 (Ubuntu's `python3.7`) in a virtualenv | authentic |
| Python modules | `requirements.txt` (~= pins) | resolved by pip as of 23 Dec 2021 (`lib/pypi-before.py`): gunicorn 20.1.0, PyMySQL 1.0.2, rq 1.8.1, redis 3.5.3, Werkzeug 0.16.1, pandas 1.1.5 | authentic |
| Database | MariaDB 10.3 (CI `image: mariadb:10.3`) | MariaDB 10.3.32 from archive.mariadb.org, on 127.0.0.1:9621 | authentic |
| Node | 14 (CI `node-version: '14'`) | Node 14.18.2 from nodejs.org, yarn 1.22.17 | authentic |
| Node modules | `yarn install` per app | resolved as of 23 Dec 2021: rollup 1.4.1, vue 2.6.11, socket.io 2.4.1 | authentic |
| Build tool | rollup | as shipped, `bench build` | authentic |
| Web/app server | gunicorn `--preload` | gunicorn 20.1.0, 2 workers, on 127.0.0.1:9121 | authentic |
| Jobs | RQ workers (default, short, long) + `schedule` | the same, under supervisor | authentic |
| Redis | cache, queue, socketio | Redis 4.0.9 (Ubuntu 18.04) on 127.0.0.1:9221, 9321, 9421 | closest: Ubuntu's Redis |
| Realtime | `socketio.js` | node on 127.0.0.1:9521 | authentic |
| Front server | nginx | nginx 1.14.0 on 127.0.0.1:9021 | authentic |
| Process manager | supervisor | supervisord in the foreground from `start.sh` | authentic |

## Changes from a 2021 install

- **Snyk skipped.** frappe's `package.json` runs `snyk protect` on install, which now needs a Snyk account. Frappe's Node packages are installed with `--ignore-scripts`, then `npm rebuild` runs each dependency's own install scripts. Snyk's few patches to dependencies are not applied.
- **socket.io on loopback** (`patches/frappe-socketio-loopback.patch`).
- **The shop is set up in 2021** (`faketime '2021-06-08 09:00:00'`).
- **Packages as of the date.** The npm index now caps "latest" at today's major line: yarn publishes 2.x under its name but its "latest" stayed 1.x, and a 2.x yarn would not have built 2021.
- **Under /2021/** (`nginx/years.conf`). 2020's rewrites, plus the `/app` router: the URLs it builds (`"/app/…"`) get the prefix, and where it reads the address (`strip_prefix`, `is_app_route`, `get_route_from_arguments`) it drops `/2021` first. Route segments like `/view/` or `/new` are left alone.
- **Seed.** `seed/2021.py` creates documents with `frappe.new_doc`, as a form does, so India's GST custom fields start at their defaults (ERPNext 13 reads `item.gst_hsn_code` directly). Five draft invoices: `SINV-21-00001` to `00005`, numbered by the GST series.

## A click, hop by hop

1. Browser → nginx `/2021/app/…` (prefix stripped, cookies scoped, absolute URLs rewritten).
2. → the year's nginx on `127.0.0.1:9021`: `/assets/…` from disk, `/socket.io/` to node on `9521`, the rest to gunicorn on `9121`.
3. Python 3.7 → Redis cache `9221`; MariaDB over TCP on `127.0.0.1:9621`; jobs through Redis `9321` to RQ workers.
4. Realtime events: Python → Redis `9421` → node → the browser's WebSocket.
