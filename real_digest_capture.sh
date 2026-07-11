#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=admin
PASS=REALPASSWORD

echo "[1] Get fresh challenge"

curl -s --http1.0 \
-D challenge.txt \
"http://$IP/xml_action.cgi?method=get&module=duster&file=wan" \
-o /dev/null || true

cat challenge.txt

REALM=$(grep -oi 'realm="[^"]*"' challenge.txt | cut -d'"' -f2)
NONCE=$(grep -oi 'nonce="[^"]*"' challenge.txt | cut -d'"' -f2)

echo "REALM=$REALM"
echo "NONCE=$NONCE"

if [ -z "$REALM" ]; then
 echo "No challenge found - using router defaults"
 REALM=Highwmg
 NONCE=718337c309eacc5dc1d2558936225417
fi

echo "[2] Build digest"

AUTH=$(python3 digest.py \
"$USER" \
"$PASS" \
GET \
/cgi/xml_action.cgi \
"$REALM" \
"$NONCE")

echo "$AUTH"

echo "[3] Fetch"

curl -s \
-H "Authorization: $AUTH" \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/" \
"http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=wan" \
--http1.0 \
-o wan.xml || true

echo "[4]"

ls -l wan.xml 2>/dev/null
file wan.xml 2>/dev/null
xxd wan.xml 2>/dev/null | head -60

