#!/bin/sh
# Boot 2012: memcached and MySQL in the background, Apache in the foreground.
set -e

STATE=/var/lib/museum/state
PRISTINE=/var/lib/museum/pristine

# An empty state folder means a reset: start again from the clean copy.
if [ ! -d $STATE/mysql ]; then
    rm -rf $STATE
    cp -a $PRISTINE $STATE
fi

# memcached: the 2012 code connects to localhost:11211.
memcached -d -u memcached -l 127.0.0.1 -p 11211 -m 64

mysqld_safe &
while [ ! -S /var/lib/mysql/mysql.sock ]; do sleep 1; done

exec httpd -DFOREGROUND
