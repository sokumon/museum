#!/bin/sh
# usage: proot/build.sh <year>
# Builds a year from nothing:
# 1. If $MUSEUM_RUN/m<year> doesn't exist, fetch the image named in
#    years/<year>/base from Docker Hub and unpack it there.
# 2. If the year has a pypi-date, run the date-limited PyPI and npm indexes
#    (lib/pypi-before.py, lib/npm-before.py) for the length of the build.
# 3. Run years/<year>/provision.sh inside, in a transient systemd unit, so a
#    failed or timed-out build leaves no processes behind.
# Output goes to $MUSEUM_RUN/provision<year>.log. Needs sudo (set SUDO to
# change how it is called).
set -e
M=$(cd "$(dirname "$0")/.." && pwd)
R=${MUSEUM_RUN:-$M/run}
SUDO=${SUDO:-sudo}
Y=$1

if [ ! -d $R/m$Y ]; then
    BASE=$(cat $M/years/$Y/base)                 # e.g. ubuntu:24.04
    IMG=$R/img-$(echo $BASE | tr -d ':.')         # e.g. run/img-ubuntu2404
    [ -d $IMG ] || $M/lib/fetch-image.sh ${BASE%:*} ${BASE#*:} $IMG
    $M/lib/unpack-image.sh $IMG $R/m$Y
fi

$SUDO systemctl stop museum-pypi museum-npm 2>/dev/null || true
if [ -f $M/years/$Y/pypi-date ]; then
    D=$(cat $M/years/$Y/pypi-date)
    $SUDO systemd-run --unit=museum-pypi --uid=$(id -un) --collect /usr/bin/python3 $M/lib/pypi-before.py $D 9900
    $SUDO systemd-run --unit=museum-npm --uid=$(id -un) --collect /usr/bin/python3 $M/lib/npm-before.py $D 9901
    sleep 2
fi

set +e
$SUDO systemd-run --unit=museum-build-$Y --uid=$(id -un) --wait --collect \
    -p RuntimeMaxSec=3600 \
    --setenv=PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin \
    --setenv=MUSEUM_RUN=$R \
    /bin/sh -c "$M/proot/run.sh $Y /bin/sh /museum/provision.sh > $R/provision$Y.log 2>&1"
STATUS=$?
$SUDO systemctl stop museum-pypi museum-npm 2>/dev/null
tail -n 12 $R/provision$Y.log
echo "exit=$STATUS"
exit $STATUS
