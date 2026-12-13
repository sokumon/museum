#!/bin/sh
# 2014: Frappe 4 and ERPNext 4 as a bench, on Ubuntu 12.04 with MariaDB 5.5.
# New since 2013: Frappe is an app framework and ERPNext an app on it; Celery
# with a Redis broker runs jobs; supervisor and nginx run production.
# Runs as root inside the Ubuntu 12.04 root filesystem, once, at build time.
set -e

PORT=${MUSEUM_PORT:-9014}
GUNICORN_PORT=9114
REDIS_PORT=9214
MEMCACHED_PORT=9314
FRAPPE=v4.9.2
ERPNEXT=v4.15.4
MARIADB=5.5.40
BENCH=/home/frappe/frappe-bench
STATE=/var/lib/museum/state
PRISTINE=/var/lib/museum/pristine
export DEBIAN_FRONTEND=noninteractive

# 1. Ubuntu 12.04 is end of life: point apt at old-releases. MariaDB 5.5
#    comes from MariaDB's own repository, as bench's setup_frappe.sh did;
#    its 2014 mirrors are gone, archive.mariadb.org keeps the same builds.
cat > /etc/apt/sources.list <<APT
deb http://old-releases.ubuntu.com/ubuntu precise main universe
deb http://old-releases.ubuntu.com/ubuntu precise-updates main universe
deb http://old-releases.ubuntu.com/ubuntu precise-security main universe
APT
echo "deb http://archive.mariadb.org/mariadb-$MARIADB/repo/ubuntu precise main" > /etc/apt/sources.list.d/mariadb.list
# Prefer MariaDB's packages over Ubuntu's newer libmysqlclient18, as
# MariaDB's install notes said to.
cat > /etc/apt/preferences.d/mariadb <<PIN
Package: *
Pin: origin archive.mariadb.org
Pin-Priority: 1000
PIN
apt-get update
apt-get install -y ca-certificates curl

# What bench's setup_frappe.sh installed on Ubuntu (minus postfix, ntp, vim,
# screen, htop: not needed here).
apt-get install -y --force-yes python-dev python-setuptools build-essential \
    memcached mariadb-server mariadb-common libmariadbclient-dev libxslt1.1 libxslt1-dev \
    redis-server libssl-dev nginx supervisor patch

# 2. Python modules. This Python can't reach PyPI (no TLS SNI), but curl
#    can: download each pinned sdist, then pip installs with no index.
mkdir -p /tmp/pkgs
for req in virtualenv==12.0.4 $(grep -o '^[A-Za-z].*==.*' /museum/requirements.txt); do
    name=${req%%==*}; version=${req##*==}
    url=$(curl -sS https://pypi.org/pypi/$name/$version/json | python -c '
import sys, json
files = json.load(sys.stdin)["urls"]
print [f["url"] for f in files if f["packagetype"] == "sdist"][0]')
    (cd /tmp/pkgs && curl -sSLO $url)
done
# frappe's own build of MySQLdb, as bench installed it.
(cd /tmp/pkgs && curl -sSL -o MySQL-python-1.2.5-patched.tar.gz https://github.com/frappe/MySQLdb1/archive/MySQLdb-1.2.5-patched.tar.gz)

# 3. The bench: env/, apps/, sites/, logs/, as bench init made them. The env
#    comes from virtualenv 12.0.4 (Dec 2014), which brings pip 6 and
#    setuptools 10; Ubuntu 12.04's own virtualenv is from 2012.
rm -rf $BENCH
mkdir -p $BENCH/apps $BENCH/sites $BENCH/logs $BENCH/config
cd $BENCH
tar xzf /tmp/pkgs/virtualenv-12.0.4.tar.gz -C /tmp
python /tmp/virtualenv-12.0.4/virtualenv.py env
env/bin/pip install --no-index --find-links=/tmp/pkgs /tmp/pkgs/MySQL-python-1.2.5-patched.tar.gz
env/bin/pip install --no-index --find-links=/tmp/pkgs -r /museum/requirements.txt

# 4. The apps, installed into env as bench's get_app did (pip install -e).
curl -sSL https://codeload.github.com/frappe/frappe/tar.gz/$FRAPPE | (mkdir apps/frappe && tar xz -C apps/frappe --strip-components=1)
curl -sSL https://codeload.github.com/frappe/erpnext/tar.gz/$ERPNEXT | (mkdir apps/erpnext && tar xz -C apps/erpnext --strip-components=1)
for p in /museum/patches/*.patch; do
    patch -p1 -d apps/frappe < $p
done
env/bin/pip install --no-index --no-deps -e apps/frappe -e apps/erpnext
printf 'frappe\nerpnext\n' > sites/apps.txt
cat > sites/common_site_config.json <<JSON
{
 "celery_broker": "redis://localhost:$REDIS_PORT",
 "auto_update": false
}
JSON

# 5. MariaDB: data in the state folder, no network, socket only.
#    The image's /etc/hosts is empty; MariaDB, Redis and memcached are all
#    reached as "localhost".
echo "127.0.0.1 localhost" > /etc/hosts
#    Years share one process table, and mysqld_safe won't start if it sees
#    another mysqld with the same pid file, so 2014's is its own.
cat > /etc/mysql/conf.d/museum.cnf <<CNF
[mysqld]
datadir=$STATE/mysql
skip-networking
pid-file=/var/run/mysqld/mysqld-2014.pid

[mysqld_safe]
skip-syslog
log-error=$STATE/mysqld.err
CNF
rm -rf $STATE $PRISTINE
mkdir -p $STATE /var/run/mysqld
chown mysql:mysql /var/run/mysqld
rm -f /var/run/mysqld/mysqld.sock
mysql_install_db --user=mysql --datadir=$STATE/mysql
chown -R mysql:mysql $STATE
mysqld_safe &
while [ ! -S /var/run/mysqld/mysqld.sock ]; do sleep 1; done
mysqladmin -u root password root
# If a later step fails, stop the servers so the build ends instead of hanging.
trap 'mysqladmin -u root -proot shutdown 2>/dev/null; pkill -f "memcached .*-p $MEMCACHED_PORT"; exit 1' EXIT

# 6. The site, as bench new-site did, then ERPNext on it, then the assets.
memcached -d -u memcache -l 127.0.0.1 -p $MEMCACHED_PORT -m 64
cd $BENCH/sites
../env/bin/frappe --install chronos chronos --root_password root --admin_password admin
../env/bin/frappe --use chronos
../env/bin/frappe chronos --install_app erpnext
../env/bin/frappe --build

# 7. The shop every year opens on: Chronos Trading Co. (seed/2014.py,
#    copied to /museum/seed.py by the runner).
../env/bin/python /museum/seed.py

mysqladmin -u root -proot shutdown
while [ -S /var/run/mysqld/mysqld.sock ]; do sleep 1; done
pkill -f "memcached .*-p $MEMCACHED_PORT" || true   # only this year's: years share a process table
trap - EXIT

# 8. Production, as bench setup production did: supervisor runs gunicorn,
#    the Celery worker and Celery beat; nginx serves assets and proxies.
cat > /etc/supervisor/conf.d/frappe.conf <<SUP
[program:frappe-web]
command=$BENCH/env/bin/gunicorn -b 127.0.0.1:$GUNICORN_PORT -w 2 -t 120 frappe.app:application
directory=$BENCH/sites
stdout_logfile=$BENCH/logs/web.log
stderr_logfile=$BENCH/logs/web.error.log

[program:frappe-worker]
command=$BENCH/env/bin/python -m frappe.celery_app worker
directory=$BENCH/sites
stdout_logfile=$BENCH/logs/worker.log
stderr_logfile=$BENCH/logs/worker.error.log

[program:frappe-workerbeat]
command=$BENCH/env/bin/python -m frappe.celery_app beat -s scheduler.schedule
directory=$BENCH/sites
stdout_logfile=$BENCH/logs/workerbeat.log
stderr_logfile=$BENCH/logs/workerbeat.error.log
SUP

rm -f /etc/nginx/sites-enabled/default
cat > /etc/nginx/conf.d/frappe.conf <<NGINX
upstream frappe {
    server 127.0.0.1:$GUNICORN_PORT fail_timeout=0;
}
server {
    listen 127.0.0.1:$PORT;
    root $BENCH/sites;
    client_max_body_size 4G;

    location /assets {
        try_files \$uri =404;
    }
    location / {
        try_files /chronos/public/\$uri @magic;
    }
    location @magic {
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Frappe-Site-Name chronos;
        proxy_set_header Host \$host;
        proxy_read_timeout 120;
        proxy_redirect off;
        proxy_pass http://frappe;
    }
}
NGINX

# Redis 2.2 (Ubuntu 12.04) takes its settings from a file, not arguments.
cat > /etc/redis/museum.conf <<REDIS
port $REDIS_PORT
bind 127.0.0.1
daemonize yes
dir /var/lib/redis
REDIS

# 9. Keep a clean copy. Reset is: replace state with pristine.
cp -a $STATE $PRISTINE
