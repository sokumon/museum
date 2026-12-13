#!/bin/sh
# 2026: Frappe 16 and ERPNext 16 as a bench, on Ubuntu 24.04 with MariaDB
# 11.8, Python 3.14 and Node 24, as their CI ran. New since 2025: one
# process, "python -m frappe.runner", serves the web app (uvicorn, ASGI),
# realtime, the background jobs and the scheduler. No supervisor, no node
# realtime server.
# Runs as root inside the Ubuntu 24.04 root filesystem, once, at build time.
# Needs lib/pypi-before.py and lib/npm-before.py running on the host
# (build-time only), for Python and npm packages as of pypi-date.
set -e

PORT=${MUSEUM_PORT:-9026}
REDIS_CACHE_PORT=9226
REDIS_QUEUE_PORT=9326
MARIADB_PORT=9626
FRAPPE=v16.65.0
ERPNEXT=v16.63.0
MARIADB=11.8.10
NODE=24.24.0
PYTHON=3.14.11
PYPI=http://127.0.0.1:9900/simple/
NPM=http://127.0.0.1:9901/
BENCH=/home/frappe/frappe-bench
STATE=/var/lib/museum/state
PRISTINE=/var/lib/museum/pristine
export DEBIAN_FRONTEND=noninteractive

# 1. Ubuntu 24.04 packages, and MariaDB 11.8 (CI) from MariaDB's
#    repository (archive.mariadb.org keeps the builds), pinned above
#    Ubuntu's own. apt refuses unverified repositories; the signing key is
#    not in the image, so trust this one archive explicitly.
echo "deb [trusted=yes] http://archive.mariadb.org/mariadb-$MARIADB/repo/ubuntu noble main" > /etc/apt/sources.list.d/mariadb.list
cat > /etc/apt/preferences.d/mariadb <<PIN
Package: *
Pin: origin archive.mariadb.org
Pin-Priority: 1000
PIN
apt-get update
# Package scripts that add system users call chfn, which fails without a real
# root (PAM); it only sets the user's full name, so skip it.
ln -sf /bin/true /usr/bin/chfn
# CI installed redis-server and the MariaDB client; mysqlclient (a v16
# dependency) builds against the MariaDB client headers.
apt-get install -y build-essential pkg-config curl git patch faketime \
    mariadb-server mariadb-client libmariadb-dev redis-server \
    libssl-dev libffi-dev zlib1g-dev libbz2-dev libreadline-dev libsqlite3-dev \
    liblzma-dev uuid-dev libjpeg-dev libfreetype6-dev liblcms2-dev libwebp-dev

# 2. Node 24 (CI), from nodejs.org, and yarn.
curl -sSL https://nodejs.org/dist/v$NODE/node-v$NODE-linux-x64.tar.gz | tar xz -C /usr/local --strip-components=1

# 3. Python 3.14, as CI's setup-python gave it: Ubuntu 24.04's is 3.12, so
#    build the December 2026 release from python.org.
curl -sSL https://www.python.org/ftp/python/$PYTHON/Python-$PYTHON.tgz | tar xz -C /tmp
(cd /tmp/Python-$PYTHON && ./configure --prefix=/usr/local --with-ensurepip=install > /dev/null && make -j4 > /dev/null && make altinstall > /dev/null)

# 4. The bench: a Python 3.14 virtualenv, apps/, sites/, logs/, config/.
#    Every pip uses the date-limited index (plain http on loopback).
export PIP_INDEX_URL=$PYPI PIP_TRUSTED_HOST=127.0.0.1
rm -rf $BENCH
mkdir -p $BENCH/apps $BENCH/sites $BENCH/logs $BENCH/config
cd $BENCH
python3.14 -m pip install virtualenv
python3.14 -m virtualenv -p python3.14 env

# 5. The apps, installed in order; each pyproject.toml lists its modules.
curl -sSL https://codeload.github.com/frappe/frappe/tar.gz/$FRAPPE | (mkdir apps/frappe && tar xz -C apps/frappe --strip-components=1)
curl -sSL https://codeload.github.com/frappe/erpnext/tar.gz/$ERPNEXT | (mkdir apps/erpnext && tar xz -C apps/erpnext --strip-components=1)
env/bin/pip install -e apps/frappe
env/bin/pip install -e apps/erpnext
printf 'frappe\nerpnext\n' > sites/apps.txt

# 6. Node packages: yarn install in each app that has a package.json.
npm install -g --registry $NPM yarn
for app in apps/*; do
    if [ -f $app/package.json ]; then
        (cd $app && yarn install --registry $NPM)
    fi
done

# 7. Config: the Redis instances and every port. Realtime is served by the
#    runner itself, so socket.io's port is the runner's (the build reads it).
cat > sites/common_site_config.json <<JSON
{
 "redis_cache": "redis://localhost:$REDIS_CACHE_PORT",
 "redis_queue": "redis://localhost:$REDIS_QUEUE_PORT",
 "redis_socketio": "redis://localhost:$REDIS_QUEUE_PORT",
 "webserver_port": $PORT,
 "socketio_port": $PORT,
 "db_port": $MARIADB_PORT,
 "auto_update": false
}
JSON
cat > config/redis_cache.conf <<REDIS
port $REDIS_CACHE_PORT
bind 127.0.0.1
maxmemory 50mb
maxmemory-policy allkeys-lru
save ""
appendonly no
REDIS
cat > config/redis_queue.conf <<REDIS
port $REDIS_QUEUE_PORT
bind 127.0.0.1
dir $BENCH/config
REDIS

# 8. MariaDB: data in the state folder, on loopback at its own port. The
#    image's /etc/hosts is empty. From 10.4 root logs in by the caller's Unix
#    user over the socket, which a stand-in root (proot) can't pass, so root
#    gets a password login. The museum's settings are read last.
echo "127.0.0.1 localhost" > /etc/hosts
cat > /etc/mysql/mariadb.conf.d/99-museum.cnf <<CNF
[mysqld]
datadir=$STATE/mysql
bind-address=127.0.0.1
port=$MARIADB_PORT
pid-file=/var/run/mysqld/mysqld-2026.pid
character-set-client-handshake = FALSE
character-set-server = utf8mb4
collation-server = utf8mb4_unicode_ci

[mariadbd-safe]
skip-syslog
log-error=$STATE/mysqld.err
CNF
rm -rf $STATE $PRISTINE
mkdir -p $STATE /var/run/mysqld
chown mysql:mysql /var/run/mysqld
rm -f /var/run/mysqld/mysqld.sock
mariadb-install-db --user=mysql --datadir=$STATE/mysql --auth-root-authentication-method=normal
chown -R mysql:mysql $STATE
mariadbd-safe &
while [ ! -S /var/run/mysqld/mysqld.sock ]; do sleep 1; done
mariadb-admin -u root password root
# Stop only this year's servers on the way out: years share a process table.
stop_redis() { for p in $REDIS_CACHE_PORT $REDIS_QUEUE_PORT; do redis-cli -p $p shutdown nosave 2>/dev/null; done; }
trap '$FRAPPE_CMD flow-server stop 2>/dev/null; mariadb-admin -u root -proot shutdown 2>/dev/null; stop_redis; exit 1' EXIT

# 9. The site, ERPNext on it, the assets.
redis-server config/redis_cache.conf --daemonize yes
redis-server config/redis_queue.conf --daemonize yes
cd $BENCH/sites
FRAPPE_CMD="../env/bin/python -m frappe.utils.bench_helper frappe"
$FRAPPE_CMD new-site chronos --db-root-password root --admin-password admin
echo chronos > currentsite.txt
$FRAPPE_CMD --site chronos install-app erpnext
$FRAPPE_CMD build

# 10. The shop every year opens on: Chronos Trading Co. (seed/2026.py,
#     copied to /museum/seed.py by the runner), set up on a day in 2026.
faketime '2026-06-08 09:00:00' ../env/bin/python /museum/seed.py

# Frappe 16 starts its "flow" helper daemon on demand during setup. Stop it,
# or it outlives the build (and keeps the build's process tree open).
$FRAPPE_CMD flow-server stop

mariadb-admin -u root -proot shutdown
while [ -S /var/run/mysqld/mysqld.sock ]; do sleep 1; done
stop_redis
trap - EXIT

# 11. Keep a clean copy. Reset is: replace state with pristine.
cp -a $STATE $PRISTINE
