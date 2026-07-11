#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
OUT="suncomm_js_$(date +%Y%m%d_%H%M%S)"

mkdir -p "$OUT"

echo "=== GET JS ==="

curl -s \
"http://$IP/js/ajax_calls.js" \
-o "$OUT/ajax_calls.js"

curl -s \
"http://$IP/js/settings.js" \
-o "$OUT/settings.js"

echo
echo "=== FILES ==="
ls -l "$OUT"

echo
echo "=== AUTH ==="

grep -n -A60 -B10 \
"function getAuthHeader\|Authrealm\|nonce\|Digest" \
"$OUT"/*.js

echo
echo "=== UPDATE ==="

grep -n -A40 -B10 \
"checkNewVersion\|onlineUpdate\|Action=Upload" \
"$OUT"/*.js

echo
echo "Saved $OUT"

