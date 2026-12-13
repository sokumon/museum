#!/bin/sh
# 2022: Frappe 14 and ERPNext 14 as a bench, on Ubuntu 22.04 with MariaDB
# 10.6, Python 3.10 and Node 16, as their CI ran. New since 2021: esbuild
# builds the assets, socket.io 4, and the apps declare their Python modules
# in pyproject.toml.
# Runs as root inside the Ubuntu 22.04 root filesystem, once, at build time.
# Needs lib/pypi-before.py and lib/npm-before.py running on the host
# (build-time only), for Python and npm packages as of pypi-date.
set -e

PORT=${MUSEUM_PORT:-9022}
GUNICORN_PORT=9122
REDIS_CACHE_PORT=9222
REDIS_QUEUE_PORT=9322
REDIS_SOCKETIO_PORT=9422
SOCKETIO_PORT=9522
MARIADB_PORT=9622
FRAPPE=v14.21.0
ERPNEXT=v14.11.1
PAYMENTS=7b2f57f357f6ad739559f45e8cd66490d38dbbee   # version-14, 30 Nov 2022
MARIADB=10.6.11
NODE=16.19.0
PYPI=http://127.0.0.1:9900/simple/
NPM=http://127.0.0.1:9901/
BENCH=/home/frappe/frappe-bench
STATE=/var/lib/museum/state
PRISTINE=/var/lib/museum/pristine
export DEBIAN_FRONTEND=noninteractive

# 1. Ubuntu 22.04 packages (Python 3.10 is its own), and MariaDB 10.6 (CI)
#    from MariaDB's repository (2022 mirrors are gone; archive.mariadb.org
#    keeps the builds), pinned above Ubuntu's own.
# apt refuses unverified repositories; the 2022 signing key is not
# in the image, so trust this one archive explicitly.
echo "deb [trusted=yes] http://archive.mariadb.org/mariadb-$MARIADB/repo/ubuntu jammy main" > /etc/apt/sources.list.d/mariadb.list
cat > /etc/apt/preferences.d/mariadb <<PIN
Package: *
Pin: origin archive.mariadb.org
Pin-Priority: 1000
PIN
apt-get update
# Package scripts that add system users call chfn, which fails without a real
# root (PAM); it only sets the user's full name, so skip it.
ln -sf /bin/true /usr/bin/chfn
# What bench's playbook installed on Ubuntu (minus postfix, ntp, vim,
# screen, htop, wkhtmltopdf), plus Pillow's and cryptography's libraries.
# No MariaDB client headers: PyMySQL is pure Python.
apt-get install -y --allow-unauthenticated python3-dev python3-setuptools python3-pip build-essential \
    mariadb-server mariadb-common libxslt1.1 libxslt1-dev \
    redis-server libssl-dev nginx supervisor curl patch \
    libjpeg8-dev zlib1g-dev libfreetype6-dev liblcms2-dev libwebp-dev libffi-dev faketime \
    gnupg pkg-config

# 2. Node 16 (frappe's GitHub Actions), from nodejs.org, and yarn.
curl -sSL https://nodejs.org/dist/v$NODE/node-v$NODE-linux-x64.tar.gz | tar xz -C /usr/local --strip-components=1

# 3. The bench, as bench init made it: a Python 3 virtualenv from that
#    year's virtualenv, apps/, sites/, logs/, config/. Every pip uses the
#    date-limited index (plain http on loopback, so mark it trusted).
export PIP_INDEX_URL=$PYPI PIP_TRUSTED_HOST=127.0.0.1
rm -rf $BENCH
mkdir -p $BENCH/apps $BENCH/sites $BENCH/logs $BENCH/config
cd $BENCH
# bench ran the virtualenv command (bench utils.py setup_env); install it
# with Ubuntu's pip, as of the date, then make the env.
pip3 install virtualenv
virtualenv -p python3.10 env

# 4. The apps.
curl -sSL https://codeload.github.com/frappe/frappe/tar.gz/$FRAPPE | (mkdir apps/frappe && tar xz -C apps/frappe --strip-components=1)
curl -sSL https://codeload.github.com/frappe/erpnext/tar.gz/$ERPNEXT | (mkdir apps/erpnext && tar xz -C apps/erpnext --strip-components=1)
# ERPNext 14 requires the payments app (required_apps in its hooks.py);
# bench fetched it with erpnext. Its version-14 branch as of the date.
curl -sSL https://codeload.github.com/frappe/payments/tar.gz/$PAYMENTS | (mkdir apps/payments && tar xz -C apps/payments --strip-components=1)
# Labelled fixes, each explained at the top of its file; the file name says
# which app it is for (frappe-*.patch, erpnext-*.patch).
for p in /museum/patches/*.patch; do
    app=$(basename $p | cut -d- -f1)
    patch -p1 -d apps/$app < $p
done
# In order, as bench's install_app did; each app's pyproject.toml lists
# its Python modules, resolved as of pypi-date.
env/bin/pip install -e apps/frappe
env/bin/pip install -e apps/payments
env/bin/pip install -e apps/erpnext
printf 'frappe\npayments\nerpnext\n' > sites/apps.txt

# 5. Node packages, as bench's update_yarn_packages did: yarn install in
#    each app that has a package.json (frappe and erpnext). node-sass
#    fetches its binary from GitHub; Ubuntu's CA bundle verifies it.
npm install -g --registry $NPM yarn
#    frappe's "prepare" script runs "snyk protect", which now needs a Snyk
#    account; for an app with it, install without scripts, then run every
#    dependency's own install scripts with npm rebuild. (Snyk's few patches
#    to dependencies are not applied.)
export NODE_EXTRA_CA_CERTS=/etc/ssl/certs/ca-certificates.crt
for app in apps/*; do
    if [ -f $app/package.json ]; then
        if grep -q '"snyk-protect"' $app/package.json; then
            (cd $app && yarn install --registry $NPM --ignore-scripts && npm rebuild)
        else
            (cd $app && yarn install --registry $NPM)
        fi
    fi
done

# 6. Config, as bench made it: three Redis instances and every port.
cat > sites/common_site_config.json <<JSON
{
 "redis_cache": "redis://localhost:$REDIS_CACHE_PORT",
 "redis_queue": "redis://localhost:$REDIS_QUEUE_PORT",
 "redis_socketio": "redis://localhost:$REDIS_SOCKETIO_PORT",
 "socketio_port": $SOCKETIO_PORT,
 "webserver_port": $GUNICORN_PORT,
 "db_port": $MARIADB_PORT,
 "auto_update": false
}
JSON
cat > config/redis_cache.conf <<REDIS
dbfilename redis_cache_dump.rdb
pidfile redis_cache.pid
port $REDIS_CACHE_PORT
bind 127.0.0.1
maxmemory 50mb
maxmemory-policy allkeys-lru
save ""
appendonly no
REDIS
cat > config/redis_queue.conf <<REDIS
dbfilename redis_queue.rdb
pidfile redis_queue.pid
port $REDIS_QUEUE_PORT
bind 127.0.0.1
REDIS
cat > config/redis_socketio.conf <<REDIS
dbfilename redis_socketio.rdb
pidfile redis_socketio.pid
port $REDIS_SOCKETIO_PORT
bind 127.0.0.1
REDIS

# 7. MariaDB: data in the state folder, on loopback at its own port (PyMySQL
#    always uses TCP). The image's /etc/hosts is empty. The pid file is per
#    year: mysqld_safe won't start next to another mysqld with the same one.
echo "127.0.0.1 localhost" > /etc/hosts
#    Written to mariadb.conf.d/99-*, read after the package's 50-server.cnf,
#    which would otherwise set the collation Frappe 14 refuses.
cat > /etc/mysql/mariadb.conf.d/99-museum.cnf <<CNF
[mysqld]
datadir=$STATE/mysql
bind-address=127.0.0.1
port=$MARIADB_PORT
pid-file=/var/run/mysqld/mysqld-2022.pid
character-set-client-handshake = FALSE
character-set-server = utf8mb4
collation-server = utf8mb4_unicode_ci

[mysql]
default-character-set = utf8mb4

[mysqld_safe]
skip-syslog
log-error=$STATE/mysqld.err
CNF
rm -rf $STATE $PRISTINE
mkdir -p $STATE /var/run/mysqld
chown mysql:mysql /var/run/mysqld
rm -f /var/run/mysqld/mysqld.sock
# From 10.4, root logs in by the caller's Unix user over the socket; under
# a stand-in root (proot) that check fails, so give root a password login.
mysql_install_db --user=mysql --datadir=$STATE/mysql --auth-root-authentication-method=normal
chown -R mysql:mysql $STATE
mysqld_safe &
while [ ! -S /var/run/mysqld/mysqld.sock ]; do sleep 1; done
mysqladmin -u root password root
# If a later step fails, stop the servers so the build ends instead of hanging.
# Stop only this year's servers: years share a process table.
stop_redis() { for p in $REDIS_CACHE_PORT $REDIS_QUEUE_PORT $REDIS_SOCKETIO_PORT; do redis-cli -p $p shutdown nosave 2>/dev/null; done; }
trap 'mysqladmin -u root -proot shutdown 2>/dev/null; stop_redis; exit 1' EXIT

# 8. The site, as bench new-site did, then ERPNext on it, then the assets.
redis-server config/redis_cache.conf --daemonize yes
redis-server config/redis_queue.conf --daemonize yes
redis-server config/redis_socketio.conf --daemonize yes
cd $BENCH/sites
FRAPPE_CMD="../env/bin/python -m frappe.utils.bench_helper frappe"
$FRAPPE_CMD new-site chronos --mariadb-root-password root --admin-password admin
echo chronos > currentsite.txt
$FRAPPE_CMD --site chronos install-app payments
$FRAPPE_CMD --site chronos install-app erpnext
$FRAPPE_CMD build

# 9. The shop every year opens on: Chronos Trading Co. (seed/2022.py,
#    copied to /museum/seed.py by the runner).
#    The shop is set up on a day in 2022, as it would have been: ERPNext's
#    India setup looks for the fiscal year that contains today.
faketime '2022-06-08 09:00:00' ../env/bin/python /museum/seed.py

mysqladmin -u root -proot shutdown
while [ -S /var/run/mysqld/mysqld.sock ]; do sleep 1; done
stop_redis
trap - EXIT

# 10. Production, as bench setup production did: supervisor runs gunicorn,
#     the scheduler, three RQ workers, the Redis instances and node
#     socketio; nginx serves assets, proxies /socket.io and the rest.
cat > /etc/supervisor/conf.d/frappe.conf <<SUP
[program:frappe-web]
command=$BENCH/env/bin/gunicorn -b 127.0.0.1:$GUNICORN_PORT -w 2 -t 120 frappe.app:application --preload
directory=$BENCH/sites
stdout_logfile=$BENCH/logs/web.log
stderr_logfile=$BENCH/logs/web.error.log

[program:frappe-schedule]
command=$BENCH/env/bin/python -m frappe.utils.bench_helper frappe schedule
directory=$BENCH/sites
stdout_logfile=$BENCH/logs/schedule.log
stderr_logfile=$BENCH/logs/schedule.error.log

[program:frappe-default-worker]
command=$BENCH/env/bin/python -m frappe.utils.bench_helper frappe worker --queue default
directory=$BENCH/sites
stdout_logfile=$BENCH/logs/worker.log
stderr_logfile=$BENCH/logs/worker.error.log

[program:frappe-short-worker]
command=$BENCH/env/bin/python -m frappe.utils.bench_helper frappe worker --queue short
directory=$BENCH/sites
stdout_logfile=$BENCH/logs/worker.log
stderr_logfile=$BENCH/logs/worker.error.log

[program:frappe-long-worker]
command=$BENCH/env/bin/python -m frappe.utils.bench_helper frappe worker --queue long
directory=$BENCH/sites
stdout_logfile=$BENCH/logs/worker.log
stderr_logfile=$BENCH/logs/worker.error.log

[program:redis-cache]
command=redis-server $BENCH/config/redis_cache.conf
directory=$BENCH/sites

[program:redis-queue]
command=redis-server $BENCH/config/redis_queue.conf
directory=$BENCH/sites

[program:redis-socketio]
command=redis-server $BENCH/config/redis_socketio.conf
directory=$BENCH/sites

[program:node-socketio]
command=/usr/local/bin/node $BENCH/apps/frappe/socketio.js
directory=$BENCH
stdout_logfile=$BENCH/logs/node-socketio.log
stderr_logfile=$BENCH/logs/node-socketio.error.log
SUP

rm -f /etc/nginx/sites-enabled/default
cat > /etc/nginx/conf.d/frappe.conf <<NGINX
upstream frappe {
    server 127.0.0.1:$GUNICORN_PORT fail_timeout=0;
}
upstream socketio-server {
    server 127.0.0.1:$SOCKETIO_PORT fail_timeout=0;
}
server {
    listen 127.0.0.1:$PORT;
    root $BENCH/sites;
    client_max_body_size 4G;

    location /assets {
        try_files \$uri =404;
    }
    location /socket.io {
        proxy_pass http://socketio-server;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header X-Frappe-Site-Name chronos;
        proxy_set_header Origin \$scheme://\$http_host;
        proxy_set_header Host \$host;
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

# 11. Keep a clean copy. Reset is: replace state with pristine.
cp -a $STATE $PRISTINE
