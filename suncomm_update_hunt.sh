#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2
OUT="suncomm_hunt_$(date +%Y%m%d_%H%M%S)"

mkdir -p "$OUT"

echo "=== LOGIN TOKEN ==="

curl -s \
"http://$IP/adminLogin?loginparam={\"username\":\"$USER\",\"password\":\"$PASS\"}" \
-o "$OUT/login.raw"

TOKEN=$(grep -oP '(?<=<token>).*?(?=</token>)' "$OUT/login.raw")

echo "TOKEN=$TOKEN"


echo
echo "=== CHECK VERSION WITH DIGEST ==="

curl --digest \
-u "$USER:$PASS" \
--http1.0 \
-s \
-D "$OUT/headers.txt" \
"http://$IP/xml_action.cgi?method=get&module=duster&file=checkNewVersion" \
-o "$OUT/version.raw"

echo "saved version.raw"

echo
echo "=== VERSION DATA ==="

cat "$OUT/version.raw"

echo
echo "=== STRINGS ==="

strings "$OUT/version.raw" | grep -iE \
"version|download|url|addr|sha|firmware|bin|img"


echo
echo "=== TRY ONLINE UPDATE ENDPOINT ==="

curl --digest \
-u "$USER:$PASS" \
--http1.0 \
-s \
"http://$IP/onlineUpdate" \
-o "$OUT/online.raw"

cat "$OUT/online.raw"

echo
echo "DONE $OUT"

