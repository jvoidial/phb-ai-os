#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
OUT="firmware_inventory_$(date +%Y%m%d_%H%M%S)"

mkdir -p "$OUT"

echo "=== DOWNLOAD JS ==="

for f in \
js/ajax_calls.js \
js/settings.js \
js/config.js \
js/network.js \
js/menu.js
do
curl -s "http://$IP/$f" -o "$OUT/${f//\//_}"
done

echo "=== SEARCH ==="

grep -RniE \
"software|firmware|version|checkNewVersion|upgrade|upgradeVersion|download|url|server|rom|bin|img|file" \
"$OUT" 2>/dev/null

echo
echo "=== PAGE LIST ==="

grep -RniE \
"cgi|xml_action|login.cgi|Upload|Download" \
"$OUT" 2>/dev/null

echo
echo "=== DONE ==="
echo "$OUT"

