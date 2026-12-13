# 2013: what ran

wnframework (frappe `v3.4.2`) and ERPNext (`v3.4.3`), 30–31 December 2013. The first tagged release.
CGI is gone: WebNotes is a Werkzeug WSGI app (`lib/webnotes/app.py`), one long-running server instead of a fresh Python per click. ERPNext now builds its database from code, has a setup wizard, and a public website at `/`.

| | Period (evidence) | Here | Status |
|---|---|---|---|
| OS | CentOS/RHEL/Fedora or Debian/Ubuntu (`app/install_erpnext.py`) | CentOS 6.10, yum from vault.centos.org | authentic |
| Python | 2.7+; the installer refuses older (`app/install_erpnext.py`) | 2.7.17 from Software Collections (`python27`) | closest: SCL had 2.7 for CentOS 6 from 2013; this is its last build |
| Python modules | pip, unpinned (`app/install_erpnext.py`, `lib/requirements.txt`) | pinned to the last release before 31 Dec 2013 (`requirements.txt`) | closest |
| MySQL driver | mysql-python (`lib/requirements.txt`) | python27-MySQL-python 1.2.3 (SCL package) | closest: see below |
| Database | MySQL (`app/install_erpnext.py`) | MySQL 5.1.73 | authentic |
| Web/app server | Werkzeug WSGI app; `wnf.py --serve` for development, gunicorn in production (inferred from `--reload_gunicorn` and the requirement) | gunicorn 18.0, 2 workers, on 127.0.0.1:9013; the app serves `public/` itself | authentic (gunicorn inferred) |
| Jobs | cron: `wnf.py --run_scheduler` every 3 minutes (`app/install_erpnext.py`) | the same line in `/etc/cron.d/erpnext`, crond started by `start.sh` | authentic |
| Cache | memcached on localhost:11211 (`lib/webnotes/__init__.py`) | memcached 1.4.4 on 127.0.0.1:9113 | patched: see below |
| Build tool | `build.json` bundler (`lib/webnotes/build.py`) | as shipped, run by the installer | authentic |
| Realtime | none | none | authentic |
| Node | none | none | authentic |
| Process manager | cron + gunicorn (inferred) | `start.sh`: memcached, mysqld_safe, crond, then gunicorn in the foreground | closest |

## Changes from a 2013 install

- **Python modules pinned.** The installer runs `pip install` with no versions; today that would fetch each module's last Python 2.7 release, years after 2013. `requirements.txt` pins each module to its last release before the tag, plus what they pull in. pip itself is the last release for Python 2.7 (20.3.4), only to reach today's PyPI.
- **MySQL-python from yum.** From pip, 1.2.4 downloads `distribute` over plain http (PyPI refuses it now) and 1.2.5 breaks the 2013 code (a single query argument is no longer accepted). The SCL package, 1.2.3, works, and an installed copy is what the installer's unpinned `pip install mysql-python` would have kept.
- **memcached port** (`patches/memcached-port.patch`). The code hard-codes `localhost:11211`, which 2012 uses. 2013 moves to 9113.
- **Under /2013/** (`nginx/years.conf`). The JavaScript sends server calls to the absolute URL `/`; nginx rewrites the three places to `/2013/`. No code patch.
- **Seed.** `seed/2013.py` runs 2013's own setup wizard (`setup_account`) for Chronos Trading Co. with fiscal year 2013-2014, then saves items, prices, customers and five draft invoices with `webnotes.bean`. 2013 numbers them `INV00001` to `INV00005`.

## A click, hop by hop

1. Browser → nginx `/2013/…` (prefix stripped, cookies scoped to `/2013/`, the JS's `/` calls rewritten).
2. nginx → gunicorn on `127.0.0.1:9013`, a sync worker that stays alive between requests.
3. gunicorn → `webnotes.app.application`: static files from `public/`, calls (`cmd=…`) to `webnotes.handler`, everything else to the website renderer.
4. Python → memcached on `127.0.0.1:9113`, and MySQL over the unix socket `/var/lib/mysql/mysql.sock`, database `erpnext`.
5. Every 3 minutes, cron runs `wnf.py --run_scheduler` for the scheduled jobs.
