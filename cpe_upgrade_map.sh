#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
OUT="upgrade_map_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "=== Download all JS ==="

for f in \
js/ajax_calls.js \
js/settings.js \
js/network.js \
js/config.js
do
 curl -s "http://$IP/$f" -o "$OUT/${f//\//_}"
done

echo "=== Upgrade related strings ==="

grep -RniE \
"checkNewVersion|upgradeVersion|newVersion|firmware|software|rom|bin|img|Upload|Download|Action=Upload" \
"$OUT"

echo
echo "=== XML names used ==="

grep -RniE \
"xml_action.cgi|jsonp_|getVersionXML|execCommand|file=" \
"$OUT"

echo
echo "Saved:"
echo "$OUT"

