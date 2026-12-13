#!/bin/sh
# Boot 2026: MariaDB and the two Redis instances, then frappe.runner in the
# foreground: web (uvicorn), realtime, jobs and scheduler in one process.
set -e

PORT=${MUSEUM_PORT:-9026}
STATE=/var/lib/museum/state
PRISTINE=/var/lib/museum/pristine
BENCH=/home/frappe/frappe-bench

# An empty state folder means a reset: start again from the clean copy.
if [ ! -d $STATE/mysql ]; then
    rm -rf $STATE
    cp -a $PRISTINE $STATE
fi

mkdir -p /var/run/mysqld && chown mysql:mysql /var/run/mysqld
rm -f /var/run/mysqld/mysqld.sock
mariadbd-safe &
while [ ! -S /var/run/mysqld/mysqld.sock ]; do sleep 1; done

redis-server $BENCH/config/redis_cache.conf --daemonize yes
redis-server $BENCH/config/redis_queue.conf --daemonize yes

# No proxy inside the year, so the runner sends /assets and /files itself.
cd $BENCH/sites
export FRAPPE_SERVE_ASSETS=1
exec ../env/bin/python -m frappe.runner --host 127.0.0.1 --port $PORT
