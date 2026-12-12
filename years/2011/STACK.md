# 2011: what ran

WebNotes (frappe `d9404210e4`) and ERPNext (`c1e6e4c752`), both from 8 June 2011.
The whole ERP is a folder of CGI scripts: every click runs `index.cgi`, which starts a fresh Python, talks to MySQL, prints a page and exits.

| | Period (evidence) | Here | Status |
|---|---|---|---|
| OS | CentOS/Fedora with yum (`INSTALL.txt`) | CentOS 6.10, yum from vault.centos.org | closest: CentOS 5 images are harder to find; CentOS 6 is still 2011 |
| Python | 2.x, with 2.4 fallbacks (`INSTALL.txt`) | 2.6.6 (CentOS 6 system Python) | authentic |
| MySQL driver | MySQL-python (`INSTALL.txt`) | MySQL-python 1.2.3 | authentic |
| Database | MySQL; ERPNext's `master.sql.gz` was dumped from 5.1.54 Percona | MySQL 5.1.73 | authentic |
| Web server | Apache + mod_cgi (`index.cgi`, `cgi-bin/`, `INSTALL.txt`) | httpd 2.2.15 + mod_cgi | authentic |
| Build tool | `compress.py` concatenates JS | as shipped (`js/wnf.compressed.js`) | authentic |
| Jobs | none | none | authentic |
| Cache | none | none | authentic |
| Realtime | none | none | authentic |
| Node | none | none | authentic |
| Process manager | Apache (httpd service) | `start.sh`: mysqld_safe, then httpd in the foreground | closest |

## Changes from a 2011 install

- **Installer:** the period `install.py` restores `master.sql` and then re-imports the Core module, which fails on linked records. `provision.sh` runs the installer's other steps by hand: create the user and database, restore, recreate `__DocTypeCache`, set the Administrator password.
- **Seed:** Chronos Trading Co. is added from `seed/2011.sql`. The invoices are drafts.

No patches to the period code.

## A click, hop by hop

1. Browser → nginx `/2011/…` (prefix stripped, cookies scoped to `/2011/`).
2. nginx → Apache httpd on `127.0.0.1:9011`.
3. Apache → forks `index.cgi`, a new Python 2.6 process.
4. `index.cgi` → `webnotes.handler` (AJAX, `cmd=…`) or `webnotes.widgets.page_body` (a page).
5. Python → MySQL over the unix socket `/var/lib/mysql/mysql.sock`, database `erpnext`.
6. Python prints the response to Apache and exits.
