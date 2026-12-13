#!/bin/sh
# usage: proot/check.sh <year> [base-url]
# Fetches the year's health URL (years/<year>/health: a path and the text to
# expect) and says whether the text is there. The base URL defaults to the
# year's own port, http://127.0.0.1:90YY. From 2026 the server picks the site
# by the X-Frappe-Site-Name header; earlier years ignore it.
M=$(cd "$(dirname "$0")/.." && pwd)
Y=$1
URL=${2:-http://127.0.0.1:90${Y#20}}
read P TEXT < $M/years/$Y/health
if curl -s --max-time 30 -H "X-Frappe-Site-Name: chronos" "$URL$P" | grep -q "$TEXT"; then
    echo "$Y ok"
else
    echo "$Y FAIL ($URL$P has no \"$TEXT\")"; exit 1
fi
