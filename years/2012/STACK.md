# 2012: what ran

wnframework (frappe `00b25a6e4`) and ERPNext (`6072a682b`), late 2012.
Still CGI under Apache: every request starts a fresh Python for `web.py` (pages) or `server.py` (calls).
New since 2011: ERPNext is the site and the framework sits in `lib/`; `wnf.py --build` bundles the JS and CSS; the desk has its icon grid; memcached caches between requests.

| | Period (evidence) | Here | Status |
|---|---|---|---|
| OS | CentOS/Fedora with yum (`lib/INSTALL.md`) | CentOS 6.10, yum from vault.centos.org | authentic |
| Python | 2.x (`lib/INSTALL.md`) | 2.6.6 (CentOS 6 system Python) | authentic |
| MySQL driver | MySQL-python (`lib/INSTALL.md`) | MySQL-python 1.2.3 | authentic |
| Database | MySQL | MySQL 5.1.73 | authentic |
| Web server | Apache + mod_cgi (`lib/conf/apache.conf`: ExecCGI, DirectoryIndex web.py) | httpd 2.2.15 + mod_cgi + mod_rewrite | authentic |
| Cache | memcached on localhost:11211 (`lib/webnotes/__init__.py`, `lib/webnotes/memc.py`) | memcached 1.4.4, python-memcached | authentic |
| Templates | jinja2 (`app/website/utils.py`) | python-jinja2 2.2.1 | authentic |
| Build tool | `build.json` bundler (`lib/webnotes/utils/bundlejs.py`) | as shipped, `wnf.py --build` | authentic |
| Jobs | none in the tree (cron inferred from the 2013 installer) | none | closest |
| Realtime | none | none | authentic |
| Node | none | none | authentic |
| Process manager | Apache (httpd service) | `start.sh`: memcached, mysqld_safe, then httpd in the foreground | closest |

## Changes from a 2012 install

- **Installer:** `wnf.py --install` asks for the MySQL root password on a terminal. `provision.sh` calls the same `Installer` with the password given.
- **Update:** `master.sql` is older than the code. After the install, `wnf.py --patch_sync` runs the pending patches and syncs the tables, as the README's update step does.
- **Apache rewrites:** the rules in `lib/conf/apache.conf` assume the site sits in a sub-folder; at the web root they send `js/` and `css/` to `web.py`. Replaced with rules that keep the intent: existing files are served, any other page name goes to `web.py?page=`.
- **Libraries from EPEL:** jinja2, markdown2, requests, feedparser come from the EPEL 6 archive. Not installed: pygeoip (optional) and termcolor (developer command only).
- **Seed:** Chronos Trading Co. from `seed/2012.sql`. The invoices are drafts.

No patches to the period code.

memcached listens on 127.0.0.1:11211, which the code hard-codes. 2013 also uses memcached, so the two can't be awake together without a change there.

## A click, hop by hop

1. Browser → nginx `/2012/…` (prefix stripped, cookies scoped to `/2012/`).
2. nginx → Apache httpd on `127.0.0.1:9012`.
3. Apache → `app.html` and the bundled `js/all-app.min.js` as static files; calls go to `server.py`, a new Python 2.6 process.
4. `server.py` → `webnotes.handler` → the method named in `cmd`.
5. Python → memcached on `127.0.0.1:11211`, and MySQL over the unix socket `/var/lib/mysql/mysql.sock`, database `erpnext`.
6. Python prints JSON to Apache and exits.
