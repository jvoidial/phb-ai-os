#!/data/data/com.termux/files/usr/bin/bash

IP="192.168.0.1"
USER="admin"
PASS="REALPASSWORD"

rm -rf dump
mkdir dump

echo "[1] Loading UI session..."
curl -s \
-c dump/cookies.txt \
-b dump/cookies.txt \
"http://$IP/" \
-o dump/index.html

echo "[2] Downloading JS..."
curl -s \
-b dump/cookies.txt \
-c dump/cookies.txt \
"http://$IP/js/ajax_calls.js" \
-o dump/ajax_calls.js

echo "[3] Extracting WAN call..."
grep -n "GetNetworkScanRetXml\|file=wan" dump/ajax_calls.js

echo "[4] Running browser style request..."

curl --digest \
-u "$USER:$PASS" \
-b dump/cookies.txt \
-c dump/cookies.txt \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/" \
-H "Accept: application/xml,text/xml,*/*" \
--http1.1 \
--keepalive-time 5 \
--max-time 20 \
"http://$IP/xml_action.cgi?method=get&module=duster&file=wan$(date +%s)" \
-o dump/wan.out \
--trace-ascii dump/trace.txt || true

echo "[5] Results"
ls -lah dump

echo "---- strings ----"
strings dump/wan.out | head -100

echo "---- trace auth ----"
grep -i "Authorization\|WWW\|HTTP" dump/trace.txt | head -50

