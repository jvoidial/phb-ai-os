#!/data/data/com.termux/files/usr/bin/bash

USER=admin
PASS=REALPASSWORD
IP=192.168.0.1

echo "[1] Login token..."

LOGIN=$(curl -s \
-G "http://$IP/adminLogin" \
--data-urlencode "loginparam={\"username\":\"$USER\",\"password\":\"$PASS\"}")

TOKEN=$(echo "$LOGIN" | sed -n 's/.*<token>\(.*\)<\/token>.*/\1/p')

echo "TOKEN=$TOKEN"

echo "[2] Getting Digest challenge..."

CHAL=$(curl -s -D - \
-b "token=$TOKEN" \
"http://$IP/xml_action.cgi?method=get&module=duster&file=wan" \
-o /dev/null)

REALM=$(echo "$CHAL" | grep -i WWW-Authenticate | sed -n 's/.*realm="\([^"]*\)".*/\1/p')
NONCE=$(echo "$CHAL" | grep -i WWW-Authenticate | sed -n 's/.*nonce="\([^"]*\)".*/\1/p')

echo "realm=$REALM"
echo "nonce=$NONCE"

echo "[3] Generate digest..."

AUTH=$(python3 digest.py \
"$USER" \
"$PASS" \
GET \
/xml_action.cgi \
"$REALM" \
"$NONCE")

echo "[4] Dump WAN XML"

curl -s \
-H "Authorization: $AUTH" \
-b "token=$TOKEN" \
"http://$IP/xml_action.cgi?method=get&module=duster&file=wan" \
-o wan.xml

echo "[5] Result"

file wan.xml
head -c 500 wan.xml
echo

