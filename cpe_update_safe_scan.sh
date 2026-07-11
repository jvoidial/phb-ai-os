#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

OUT="cpe_scan_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "=== LOGIN TOKEN ==="
curl --http1.0 -s \
"http://$IP/adminLogin?loginparam={\"username\":\"$USER\",\"password\":\"$PASS\"}" \
-o "$OUT/login.raw"

cat "$OUT/login.raw"

TOKEN=$(grep -o "<token>[^<]*" "$OUT/login.raw" | cut -d">" -f2)

echo
echo "TOKEN=$TOKEN"

echo
echo "=== DOWNLOAD UI FILES ==="

for f in \
js/ajax_calls.js \
js/settings.js \
js/config.js \
js/network.js
do
curl -s "http://$IP/$f" -o "$OUT/${f//\//_}"
done

echo
echo "=== FIND UPDATE INFO ==="

grep -RniE \
"checkNewVersion|downloadAddr|newVersion|upgrade|Action=Upload|file=upgrade|firmware|rom|bin|img" \
"$OUT"

echo
echo "=== TRY JSONP VERSION PATHS ==="

for x in checkNewVersion version sysinfo deviceinfo
do
curl --http1.0 -s \
"http://$IP/jsonp_$x" \
-o "$OUT/jsonp_$x.raw"

echo "--- $x ---"
strings "$OUT/jsonp_$x.raw" | head -50
done

echo
echo "DONE:"
echo "$OUT"

