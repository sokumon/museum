#!/bin/sh
# Boot 2018: MariaDB and nginx, then supervisor in the foreground running
# gunicorn, the scheduler, RQ workers, the three Redis instances and node.
set -e

STATE=/var/lib/museum/state
PRISTINE=/var/lib/museum/pristine

# An empty state folder means a reset: start again from the clean copy.
if [ ! -d $STATE/mysql ]; then
    rm -rf $STATE
    cp -a $PRISTINE $STATE
fi

mkdir -p /var/run/mysqld && chown mysql:mysql /var/run/mysqld
rm -f /var/run/mysqld/mysqld.sock
mysqld_safe &
while [ ! -S /var/run/mysqld/mysqld.sock ]; do sleep 1; done

nginx

exec supervisord -n -c /etc/supervisor/supervisord.conf
