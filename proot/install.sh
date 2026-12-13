#!/bin/sh
# usage: sudo proot/install.sh <user>
# Sets up this host to run the museum with proot:
# - proot itself, in $MUSEUM_RUN/bin (default: run/ in this repo)
# - systemd units: museum@<year> runs a year as <user>; museum-tunnel gives
#   a public link (needs cloudflared on PATH, or set CLOUDFLARED)
# - the nginx site: the front door at /, every year under /<year>/ on port 80
#   (build the front door first: cd frontend && npm ci && npm run build)
# Fills this checkout's paths into proot/*.service and nginx/site.conf.
set -e
M=$(cd "$(dirname "$0")/.." && pwd)
R=${MUSEUM_RUN:-$M/run}
U=${1:?usage: install.sh <user>}
CF=${CLOUDFLARED:-$(command -v cloudflared || echo /usr/local/bin/cloudflared)}

if [ ! -x $R/bin/proot ]; then
    install -d -o $U $R $R/bin
    curl -sSL https://proot.gitlab.io/proot/bin/proot -o $R/bin/proot
    chmod +x $R/bin/proot; chown $U $R/bin/proot
fi

for f in museum@.service museum-tunnel.service; do
    sed -e "s|@USER@|$U|g" -e "s|@MUSEUM@|$M|g" -e "s|@RUN@|$R|g" -e "s|@CLOUDFLARED@|$CF|g" \
        $M/proot/$f > /etc/systemd/system/$f
done
systemctl daemon-reload

# nginx serves the front door straight from this checkout, as its own user.
# A home folder is often closed to other users (mode 750), which nginx then
# reports as 500 "Permission denied". Stop here with the fix instead.
W=$(sed -n 's/^user \([^ ;]*\).*/\1/p' /etc/nginx/nginx.conf); W=${W:-www-data}
if ! su -s /bin/sh $W -c "test -r $M/frontend/dist/index.html"; then
    echo "nginx (user $W) can't read $M/frontend/dist/index.html." >&2
    echo "Build it (cd frontend && npm ci && npm run build), and let $W pass through" >&2
    echo "the folders above it, e.g.: chmod o+x ~$U" >&2
    exit 1
fi

sed -e "s|@MUSEUM@|$M|g" $M/nginx/site.conf > /etc/nginx/sites-available/museum
ln -sf /etc/nginx/sites-available/museum /etc/nginx/sites-enabled/museum
# years.conf includes it by this name, for the island on every year (nginx/inside.conf).
ln -sf $M/nginx/inside.conf /etc/nginx/museum-inside.conf
nginx -t
systemctl reload nginx
