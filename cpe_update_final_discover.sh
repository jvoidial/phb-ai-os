#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

OUT="suncomm_update_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "=== Get login token ==="

curl -s --http1.0 \
"http://$IP/adminLogin?loginparam={\"username\":\"$USER\",\"password\":\"$PASS\"}" \
-o "$OUT/login.txt"

cat "$OUT/login.txt"

TOKEN=$(grep -oP '(?<=<token>).*?(?=</token>)' "$OUT/login.txt")

echo
echo "TOKEN=$TOKEN"

echo
echo "=== Pull update check ==="

curl -s --http1.0 --raw \
-u "$USER:$PASS" \
"http://$IP/xml_action.cgi?method=get&module=duster&file=checkNewVersion" \
-o "$OUT/update.raw"

echo
echo "=== RAW UPDATE ==="
cat "$OUT/update.raw"

echo
echo "=== Extract ==="

grep -iE \
"newVersion|downloadAddr|sha256|version|url|firmware" \
"$OUT/update.raw"

echo
echo "=== Try JSONP onlineUpdate ==="

curl -s --http1.0 \
-u "$USER:$PASS" \
"http://$IP/onlineUpdate" \
-o "$OUT/online.raw"

cat "$OUT/online.raw"

echo
echo "Saved $OUT"

