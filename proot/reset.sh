#!/bin/sh
# usage: proot/reset.sh <year>
# Resets a year to the day it was built: stop it, empty its state folder, and
# start it. start.sh sees the empty state and copies the pristine one in.
# Needs sudo (set SUDO to change how it is called).
set -e
M=$(cd "$(dirname "$0")/.." && pwd)
R=${MUSEUM_RUN:-$M/run}
SUDO=${SUDO:-sudo}
Y=$1
$SUDO systemctl stop museum@$Y
while systemctl is-active -q museum@$Y; do sleep 1; done
chmod -R u+w $R/m$Y/var/lib/museum/state
rm -rf $R/m$Y/var/lib/museum/state
$SUDO systemctl reset-failed museum@$Y 2>/dev/null || true
$SUDO systemctl start museum@$Y
for i in $(seq 1 60); do $M/proot/check.sh $Y >/dev/null && break; sleep 1; done
$M/proot/check.sh $Y
