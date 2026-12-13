#!/bin/sh
# usage: unpack-image.sh <layers-dir> <rootfs-dir>
# Applies layer-0.tgz, layer-1.tgz, ... in order, honouring whiteouts
# (.wh.<name> deletes <name>; .wh..wh..opq empties the folder).
set -e
L=$1; ROOT=$2
mkdir -p $ROOT
i=0
while [ -f $L/layer-$i.tgz ]; do
    for wh in $(tar -tzf $L/layer-$i.tgz | grep '\.wh\.' || true); do
        dir=$(dirname "$wh"); base=$(basename "$wh")
        if [ "$base" = ".wh..wh..opq" ]; then
            find "$ROOT/$dir" -mindepth 1 -maxdepth 1 -exec rm -rf {} + 2>/dev/null || true
        else
            rm -rf "$ROOT/$dir/${base#.wh.}"
        fi
    done
    tar -xzf $L/layer-$i.tgz -C $ROOT --exclude='dev/*' --exclude='*.wh.*'
    i=$((i+1))
done
cp -f --remove-destination /etc/resolv.conf $ROOT/etc/resolv.conf
echo "unpacked $i layers into $ROOT"
