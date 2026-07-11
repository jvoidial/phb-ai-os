#!/data/data/com.termux/files/usr/bin/bash

IP="192.168.0.1"
USER="$1"
PASS="$2"

OUT="cpe_full_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "=== CPE AUTO UPDATE FINDER ==="

echo "[1] Grab router files"

for f in js/ajax_calls.js js/settings.js js/config.js
do
curl -s "http://$IP/$f" -o "$OUT/${f//\//_}"
done


echo "[2] Extract update engine"

grep -RniE \
"getAuthHeader|checkNewVersion|downloadAddr|sha256sum|onlineUpdate|xml_action" \
"$OUT" > "$OUT/update_map.txt"

cat "$OUT/update_map.txt"


echo "[3] Login token"

LOGIN=$(curl -s \
"http://$IP/adminLogin?loginparam={\"username\":\"$USER\",\"password\":\"$PASS\"}")

echo "$LOGIN" > "$OUT/login.raw"

TOKEN=$(echo "$LOGIN" | grep -oP '(?<=<token>).*?(?=</token>)')

echo "TOKEN=$TOKEN"


echo "[4] Try update manifest"

curl --http1.0 -s \
"http://$IP/xml_action.cgi?method=get&module=duster&file=checkNewVersion" \
-o "$OUT/checkNewVersion.raw"


echo "[5] Extract update data"

strings "$OUT/checkNewVersion.raw" | \
grep -iE \
"state|newVersion|downloadAddr|sha256|version|url" \
> "$OUT/update_data.txt"


cat "$OUT/update_data.txt"


echo
echo "Saved:"
echo "$OUT"

