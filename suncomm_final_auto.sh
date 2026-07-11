#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

OUT="suncomm_final_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "=== LOGIN (REAL JS PATH) ==="

PARAM="{\"username\":\"$USER\",\"password\":\"$PASS\"}"

curl -s \
-G \
"http://$IP/adminLogin" \
--data-urlencode "loginparam=$PARAM" \
-o "$OUT/login.json"

cat "$OUT/login.json"


echo
echo "=== TOKEN ==="

TOKEN=$(grep -o '<token>[^<]*' "$OUT/login.json" | cut -d'>' -f2)

echo "TOKEN=$TOKEN"


echo
echo "=== SAVE COOKIE ==="

echo "token=$TOKEN" > "$OUT/cookies.txt"


echo
echo "=== GET VERSION ==="


curl -s \
-b "$OUT/cookies.txt" \
"http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=checkNewVersion" \
-o "$OUT/check.xml"


echo
echo "=== RESULT ==="

cat "$OUT/check.xml"


echo
echo "=== UPDATE FIELDS ==="

grep -iE \
"version|downloadAddr|sha256sum|firmware|newVersion|state" \
"$OUT/check.xml" || true


echo
echo "Saved $OUT"

