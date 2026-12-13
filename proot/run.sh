#!/bin/sh
# usage: proot/run.sh <year> <command...>
# Runs a command inside the year's root filesystem with proot, a stand-in for
# systemd-nspawn on a host without root. years/<year> is mounted at /museum,
# and seed/<year>.sql (or .py) at /museum/seed.sql (or .py).
# Root filesystems live in $MUSEUM_RUN (default: run/ in this repo).
set -e
M=$(cd "$(dirname "$0")/.." && pwd)
R=${MUSEUM_RUN:-$M/run}
Y=$1; shift
SEED=$(ls $M/seed/$Y.*)
exec $R/bin/proot -0 -r $R/m$Y -b /dev -b /proc -b /sys \
    -b $M/years/$Y:/museum -b $SEED:/museum/seed.${SEED##*.} -w / "$@"
