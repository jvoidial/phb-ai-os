#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=admin
PASS=REALPASSWORD

REALM="Highwmg"
NONCE="718337c309eacc5dc1d2558936225417"

echo "[1] Making correct digest"

AUTH=$(python3 digest.py \
"$USER" \
"$PASS" \
GET \
/cgi/xml_action.cgi \
"$REALM" \
"$NONCE")

echo "$AUTH"

echo "[2] Request with /cgi path"

curl -v \
-H "Authorization: $AUTH" \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/" \
-H "Accept: application/xml,text/xml,*/*" \
"http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=wan" \
--http1.0 \
--ignore-content-length \
-o wan.xml || true

echo "[3] Check"

ls -l wan.xml 2>/dev/null

if [ -f wan.xml ]; then
 file wan.xml
 xxd wan.xml | head -80
fi

