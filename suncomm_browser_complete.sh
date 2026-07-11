#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

OUT="suncomm_complete_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "=== LOGIN ==="

PARAM="{\"username\":\"$USER\",\"password\":\"$PASS\"}"

curl -s -G \
"http://$IP/adminLogin" \
--data-urlencode "loginparam=$PARAM" \
-o "$OUT/login.txt"

cat "$OUT/login.txt"

TOKEN=$(grep -o '<token>[^<]*' "$OUT/login.txt" | cut -d'>' -f2)

echo "TOKEN=$TOKEN"


echo
echo "=== GET 401 CHALLENGE ==="

curl -i --http1.0 \
"http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=checkNewVersion" \
-o "$OUT/401.txt"

cat "$OUT/401.txt"

REALM=$(grep -i "WWW-Authenticate" "$OUT/401.txt" | sed -n 's/.*realm="\([^"]*\)".*/\1/p')
NONCE=$(grep -i "WWW-Authenticate" "$OUT/401.txt" | sed -n 's/.*nonce="\([^"]*\)".*/\1/p')

echo "REALM=$REALM"
echo "NONCE=$NONCE"


echo
echo "=== DIGEST REQUEST ==="

curl --digest \
-u "$USER:$PASS" \
-H "Cookie: token=$TOKEN" \
"http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=checkNewVersion" \
-v \
-o "$OUT/check.xml" 2>"$OUT/debug.txt"


echo
echo "=== RESULT ==="

cat "$OUT/check.xml" 2>/dev/null || echo "No response file"


echo
echo "=== FOUND ==="

grep -iE \
"version|download|url|sha|firmware|state|newVersion" \
"$OUT/check.xml" 2>/dev/null || true

echo "Saved $OUT"

