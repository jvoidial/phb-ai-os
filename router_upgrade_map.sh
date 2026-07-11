#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
OUT="upgrade_map_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

curl -s http://$IP/js/ajax_calls.js -o "$OUT/ajax.js"

echo "=== UPGRADE FUNCTION CONTEXT ==="

grep -n -A80 -B20 \
"file=upgrade" \
"$OUT/ajax.js"

echo
echo "=== GNONCE CONTEXT ==="

grep -n -A50 -B20 \
"Gnonce" \
"$OUT/ajax.js"

echo
echo "=== CGI HEAD TEST ==="

curl --http1.0 -i \
"http://$IP/xml_action.cgi?Action=Upload&file=upgrade&command=" \
| head -30

echo
echo "DONE $OUT"

