#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=admin
PASS=REALPASSWORD

mkdir -p jsdump
rm -f jsdump/*

echo "[1] Get challenge from /cgi path"

curl -s --http1.0 \
-D jsdump/challenge.txt \
"http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=wan" \
-o /dev/null || true

cat jsdump/challenge.txt

echo "[2] Make digest"

AUTH=$(python3 digest.py \
"$USER" \
"$PASS" \
GET \
/cgi/xml_action.cgi \
Highwmg \
718337c309eacc5dc1d2558936225417)

echo "$AUTH"

echo "[3] Request exact JS endpoint"

curl -v \
--http1.0 \
-H "Authorization: $AUTH" \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/" \
-H "Accept: application/xml,text/xml,*/*" \
"http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=wan" \
-o jsdump/wan.xml || true


echo "[4] Result"

ls -lh jsdump

file jsdump/wan.xml 2>/dev/null
xxd jsdump/wan.xml 2>/dev/null | head -60

