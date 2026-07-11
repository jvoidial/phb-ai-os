#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=admin
PASS=REALPASSWORD

rm -f hdr1 hdr2 wan.xml

echo "[1] Get challenge"

curl -s \
-D hdr1 \
"http://$IP/xml_action.cgi?method=get&module=duster&file=wan" \
-o /dev/null || true

cat hdr1

REALM=$(grep -i WWW-Authenticate hdr1 | sed -n 's/.*realm="\([^"]*\)".*/\1/p')
NONCE=$(grep -i WWW-Authenticate hdr1 | sed -n 's/.*nonce="\([^"]*\)".*/\1/p')

echo "REALM=$REALM"
echo "NONCE=$NONCE"

echo "[2] Build digest"

AUTH=$(python3 digest.py \
"$USER" \
"$PASS" \
GET \
/xml_action.cgi \
"$REALM" \
"$NONCE")

echo "$AUTH"

echo "[3] Request"

curl -s \
-H "Authorization: $AUTH" \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/" \
-H "Accept: application/xml,text/xml,*/*" \
"http://$IP/xml_action.cgi?method=get&module=duster&file=wan" \
--http1.0 \
--ignore-content-length \
-o wan.xml || true

echo "[4] Result"

ls -l wan.xml 2>/dev/null

if [ -f wan.xml ]; then
    xxd wan.xml | head -80
fi
