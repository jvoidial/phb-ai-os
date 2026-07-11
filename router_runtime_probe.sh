#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

OUT="runtime_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

curl -s http://$IP/js/ajax_calls.js -o "$OUT/ajax.js"

echo "=== AUTH VARIABLES ==="

grep -n \
"Authrealm\|Gnonce\|AuthQop\|nonce\|adminLogin\|checkNewVersion\|Upload" \
"$OUT/ajax.js" | head -120


echo
echo "=== TRY CHECK VERSION EXACT ==="

TOKEN=$(curl -s \
"http://$IP/adminLogin?loginparam={\"username\":\"$USER\",\"password\":\"$PASS\"}" \
| grep -o "<token>[^<]*" | cut -d">" -f2)

echo "TOKEN=$TOKEN"

curl --http1.0 -i \
"http://$IP/xml_action.cgi?method=get&module=duster&file=checkNewVersion" \
-b "token=$TOKEN" \
-H "Accept: text/xml" \
--max-time 5


echo
echo "DONE $OUT"

