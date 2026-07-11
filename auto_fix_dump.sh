#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=admin
PASS=REALPASSWORD

echo "[1] Getting token..."

LOGIN=$(curl -s \
-G "http://$IP/adminLogin" \
--data-urlencode "loginparam={\"username\":\"$USER\",\"password\":\"$PASS\"}")

TOKEN=$(echo "$LOGIN" | sed -n 's/.*<token>\(.*\)<\/token>.*/\1/p')

echo "TOKEN=$TOKEN"

echo "[2] Getting router challenge..."

rm -f hdr.txt

curl -s -D hdr.txt \
-b "token=$TOKEN" \
"http://$IP/xml_action.cgi?method=get&module=duster&file=wan" \
-o /dev/null

cat hdr.txt | grep -i auth

REALM=$(grep -i WWW-Authenticate hdr.txt | sed -n 's/.*realm="\([^"]*\)".*/\1/p')
NONCE=$(grep -i WWW-Authenticate hdr.txt | sed -n 's/.*nonce="\([^"]*\)".*/\1/p')

# fallback from router firmware
[ -z "$REALM" ] && REALM="Highwmg"
[ -z "$NONCE" ] && NONCE=$(date +%s)

echo "REALM=$REALM"
echo "NONCE=$NONCE"

echo "[3] Building digest..."

AUTH=$(python3 digest.py \
"$USER" \
"$PASS" \
GET \
/xml_action.cgi \
"$REALM" \
"$NONCE")

echo "$AUTH"

echo "[4] Requesting XML..."

curl -v \
-H "Authorization: $AUTH" \
-b "token=$TOKEN" \
"http://$IP/xml_action.cgi?method=get&module=duster&file=wan" \
--http1.0 \
--raw \
-o wan.xml

echo "[5] Check"

ls -l wan.xml

file wan.xml

xxd wan.xml | head -40

