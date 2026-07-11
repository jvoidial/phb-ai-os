#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

OUT="suncomm_flow_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "[1] Get token"
curl -s \
"http://$IP/adminLogin?loginparam={\"username\":\"$USER\",\"password\":\"$PASS\"}" \
-o "$OUT/login.raw"

TOKEN=$(grep -o '<token>[^<]*' "$OUT/login.raw" | sed 's/<token>//')

echo "TOKEN=$TOKEN"

echo "[2] Pull update check using Digest"

curl --digest \
-u "$USER:$PASS" \
-s \
"http://$IP/xml_action.cgi?method=get&module=duster&file=checkNewVersion" \
-o "$OUT/check.raw"

echo "[3] RAW"
cat "$OUT/check.raw"

echo
echo "[4] Extract"
grep -iE "newVersion|downloadAddr|sha256|version|url" "$OUT/check.raw"

echo
echo "Saved $OUT"
