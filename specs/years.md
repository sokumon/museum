# The sixteen exhibits

Each year is the last stable release of Frappe and ERPNext from that year; 2011 is the first commits. The stack columns come from the period repositories (CI configs, requirements, installers). "inferred" marks a reasoned guess; `?` marks what the repos do not say. The file-by-file evidence is in [evidence.md](evidence.md); each year's `STACK.md` carries its own.

| Year | frappe / erpnext | OS | Python | Database | Node | Web/app server | Jobs | Cache, realtime |
|---|---|---|---|---|---|---|---|---|
| 2011 | first commits `d9404210e4` / `c1e6e4c752` | CentOS 6 (`centos:6`) | 2 (period: 2.4–2.6) | MySQL 5.1 | — | Apache httpd 2.2 + mod_cgi | — | none |
| 2012 | `00b25a6e4` / `6072a682b` | CentOS 6 | 2 | MySQL 5.1 | — | Apache httpd 2.2 + mod_cgi | cron (inferred) | memcached |
| 2013 | v3.4.2 / v3.4.3 | CentOS 6 | 2.7 | MySQL 5.1 | — | Werkzeug WSGI, gunicorn (inferred) | cron every 3 min | memcached |
| 2014 | v4.9.2 / v4.15.4 | Ubuntu 12.04 | 2.7 | MariaDB 5.5 | — | gunicorn + Werkzeug | Celery (Redis broker) | memcached + Redis |
| 2015 | v6.16.4 / v6.15.1 | Ubuntu 14.04 (inferred) | 2.7 | MariaDB 10.0 (inferred) | yes, version ? | gunicorn, bench Procfile | Celery | 3 Redis + Node socket.io |
| 2016 | v7.2.5 / v7.2.5 | Ubuntu 14.04 | 2.7 | MariaDB 10.0 (inferred) | yes, version ? | gunicorn, bench Procfile | RQ | 3 Redis + Node socket.io |
| 2017 | v10.0.5 / v10.0.4 | Ubuntu 14.04 | 2.7 | MariaDB 10.1 (inferred) | 7.10 | gunicorn, bench Procfile | RQ | 3 Redis + Node socket.io |
| 2018 | v11.0.3 / v11.0.3 | Ubuntu 14.04 | 2.7 and 3.6 | MariaDB 10.3 | 8.10 | gunicorn, bench Procfile | RQ 0.12 | 3 Redis + Node socket.io |
| 2019 | v12.1.0 / v12.3.1 | Ubuntu 14.04 | 2.7 and 3.6 | MariaDB 10.3 | 10 | gunicorn, bench Procfile | RQ 0.12 | Redis + Node socket.io |
| 2020 | v12.13.0 / v12.16.2 | Ubuntu 18.04 (inferred) | 2.7 and 3.6 | MariaDB 10.3 | 10 | gunicorn 19.10 | RQ 0.12 | Redis + Node socket.io |
| 2021 | v13.17.1 / v13.17.0 | Ubuntu 18.04 | 3.7 | MariaDB 10.3 | 14 | gunicorn 20.1 | RQ 1.8 | Redis + Node socket.io |
| 2022 | v14.21.0 / v14.11.1 | Ubuntu 22.04 (inferred) | 3.10 | MariaDB 10.6 | 16 | gunicorn 20.1 | RQ 1.11 | Redis + Node socket.io 4 |
| 2023 | v15.7.0 / v15.8.3 | Ubuntu 22.04 (inferred) | 3.11 | MariaDB 10.6 | 18 | gunicorn 21.2 | RQ 1.15 | Redis + Node socket.io 4 |
| 2024 | v15.51.0 / v15.47.1 | Ubuntu 24.04 (inferred) | 3.11 | MariaDB 10.6 | 18 | gunicorn 22 | RQ 1.15 | Redis + Node socket.io 4 |
| 2025 | v15.94.0 / v15.93.1 | Ubuntu 24.04 (inferred) | 3.11 | MariaDB 10.6 | 18 | gunicorn (frappe fork) | RQ 1.15 | Redis + Node socket.io 4 |
| 2026 | v16.65.0 / v16.63.0 | Ubuntu 24.04 | 3.14 | MariaDB 11.8 | 24 | `python -m frappe.runner` (uvicorn + ASGI) | RQ 2.6 as threads in the runner | Redis; realtime in the runner |

## Turning points

- **2011–2012:** Apache CGI. Every click starts a fresh Python. No jobs, no cache.
- **2013:** CGI is gone; WebNotes becomes a Werkzeug WSGI app. First tagged release (v3).
- **2014:** Frappe becomes an app framework and ERPNext an app on it. MariaDB and Celery arrive.
- **2015:** bench and the Procfile; realtime through a Node socket.io server; three Redis instances.
- **2016:** RQ replaces Celery.
- **2018–2021:** Python 2 and 3 side by side, then Python 2 dropped in v13 (2021).
- **2022:** esbuild replaces rollup.
- **2026:** one process, `frappe.runner`, runs web, realtime, jobs and the scheduler.

## Open questions

- Exact MariaDB versions for 2015–2017 and Node versions for 2015–2016: the repos do not pin them. Decide from distro defaults of the period and label as inferred.
- Production server and process manager for 2013–2014: the repos only imply gunicorn. The bench repo's playbooks of the period may settle it.
- Ubuntu release for 2022–2025: CI used `ubuntu-latest`. Use the LTS current at each release date.
- Very old system libraries (CentOS 6, glibc 2.12) on a modern kernel: expected to work, but 2011 is the test. If they don't, step to the closest base that runs and label it.
