#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

OUT="suncomm_v2_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "=== STEP 1 LOGIN ==="

curl -s \
-c "$OUT/cookies.txt" \
-d "username=$USER&password=$PASS" \
"http://$IP/xml_action.cgi?method=login" \
-o "$OUT/login.txt"

cat "$OUT/login.txt"


echo
echo "=== STEP 2 TOKEN ==="

TOKEN=$(grep -o '<token>[^<]*' "$OUT/login.txt" | cut -d'>' -f2)

echo "TOKEN=$TOKEN"

if [ -n "$TOKEN" ]; then
 echo "token=$TOKEN" >> "$OUT/cookies.txt"
fi


echo
echo "=== STEP 3 DOWNLOAD JS AUTH ==="

curl -s http://$IP/js/ajax_calls.js \
-o "$OUT/ajax_calls.js"

grep -n -A40 "function doLogin" "$OUT/ajax_calls.js"


echo
echo "=== STEP 4 FIRMWARE CHECK ==="

curl --digest \
-u "$USER:$PASS" \
-b "$OUT/cookies.txt" \
-c "$OUT/cookies.txt" \
-H "X-Requested-With: XMLHttpRequest" \
"http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=checkNewVersion" \
-v \
-o "$OUT/check.xml" 2>"$OUT/curl.log"


echo
echo "=== RAW RESULT ==="

cat "$OUT/check.xml" 2>/dev/null || echo "No XML"


echo
echo "=== UPDATE DATA ==="

grep -iE \
"version|download|url|sha|firmware|newVersion|state" \
"$OUT/check.xml" 2>/dev/null || true


echo
echo "=== DONE ==="
echo "$OUT"

