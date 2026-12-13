#!/bin/sh
# Boot 2013: memcached, MySQL and cron in the background, gunicorn in the foreground.
set -e

PORT=${MUSEUM_PORT:-9013}
STATE=/var/lib/museum/state
PRISTINE=/var/lib/museum/pristine

# An empty state folder means a reset: start again from the clean copy.
if [ ! -d $STATE/mysql ]; then
    rm -rf $STATE
    cp -a $PRISTINE $STATE
fi

memcached -d -u memcached -l 127.0.0.1 -p 9113 -m 64

mysqld_safe &
while [ ! -S /var/lib/mysql/mysql.sock ]; do sleep 1; done

crond

# The WSGI app is lib/webnotes/app.py; it also serves public/.
. /opt/rh/python27/enable
cd /var/www/erpnext
export PYTHONPATH=lib:app:.
exec gunicorn -b 127.0.0.1:$PORT -w 2 webnotes.app:application
