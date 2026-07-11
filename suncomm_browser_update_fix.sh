#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
OUT="suncomm_browser_fix_$(date +%Y%m%d_%H%M%S)"

mkdir -p "$OUT"

echo "[1] Download UI"

curl -s "http://$IP/js_ajax_calls.js" -o "$OUT/js_ajax_calls.js"
curl -s "http://$IP/js_settings.js" -o "$OUT/js_settings.js"

echo "[2] Find digest builder"

grep -n -A70 "function getAuthHeader" "$OUT/js_ajax_calls.js"

echo
echo "[3] Find update"

grep -n -A50 -B20 \
"checkNewVersion\|onlineUpdate\|Action=Upload\|file=upgrade" \
"$OUT"/*.js

echo
echo "Saved:"
echo "$OUT"
