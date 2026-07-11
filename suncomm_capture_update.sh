#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

OUT="suncomm_capture_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "=== Download JS ==="

curl -s "http://$IP/js_ajax_calls.js" -o "$OUT/js_ajax_calls.js"
curl -s "http://$IP/js_settings.js" -o "$OUT/js_settings.js"

echo
echo "=== Update functions ==="

grep -n -A40 -B10 \
"checkNewVersion\|onlineUpdate\|Action=Upload\|file=upgrade" \
"$OUT"/*.js > "$OUT/update_logic.txt"

cat "$OUT/update_logic.txt"

echo
echo "=== Done ==="
echo "$OUT"

