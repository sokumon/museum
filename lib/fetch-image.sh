#!/bin/sh
# usage: fetch-image.sh <repo> <tag> <out-dir>
# Downloads an amd64 image from Docker Hub and saves its layers as layer-N.tgz.
set -e
REPO=$1; TAG=$2; OUT=$3
mkdir -p $OUT
TOK=$(curl -s "https://auth.docker.io/token?service=registry.docker.io&scope=repository:library/$REPO:pull" | python3 -c 'import sys,json;print(json.load(sys.stdin)["token"])')
H="Authorization: Bearer $TOK"
M=$(curl -s -H "$H" -H "Accept: application/vnd.docker.distribution.manifest.list.v2+json" -H "Accept: application/vnd.oci.image.index.v1+json" -H "Accept: application/vnd.docker.distribution.manifest.v2+json" https://registry-1.docker.io/v2/library/$REPO/manifests/$TAG)
D=$(echo "$M" | python3 -c '
import sys, json
m = json.load(sys.stdin)
if "manifests" in m:
    print([x["digest"] for x in m["manifests"] if x.get("platform", {}).get("architecture") == "amd64"][0])
else:
    print("")')
[ -n "$D" ] && M=$(curl -s -H "$H" -H "Accept: application/vnd.docker.distribution.manifest.v2+json" -H "Accept: application/vnd.oci.image.manifest.v1+json" https://registry-1.docker.io/v2/library/$REPO/manifests/$D)
i=0
for d in $(echo "$M" | python3 -c 'import sys,json; print(" ".join(l["digest"] for l in json.load(sys.stdin)["layers"]))'); do
    curl -sL -H "$H" https://registry-1.docker.io/v2/library/$REPO/blobs/$d -o $OUT/layer-$i.tgz
    i=$((i+1))
done
echo "$i layers in $OUT"
