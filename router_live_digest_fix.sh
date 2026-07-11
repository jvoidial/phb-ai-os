#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

OUT="live_fix_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "=== LOGIN ==="

curl -s \
"http://$IP/adminLogin?loginparam={\"username\":\"$USER\",\"password\":\"$PASS\"}" \
-o "$OUT/login.txt"

cat "$OUT/login.txt"

TOKEN=$(grep -o "<token>[^<]*" "$OUT/login.txt" | cut -d">" -f2)

echo
echo "TOKEN=$TOKEN"

echo
echo "=== DOWNLOAD JS ==="

curl -s \
"http://$IP/js/ajax_calls.js" \
-o "$OUT/ajax_calls.js"

grep -n \
"Authrealm\|Gnonce\|nonce\|AuthQop\|GnCount" \
"$OUT/ajax_calls.js" | head -40


echo
echo "=== TRY SESSION CGI ==="

curl --http1.0 \
-i \
"http://$IP/xml_action.cgi?method=get&module=duster&file=sysinfo" \
-b "token=$TOKEN" \
-o "$OUT/sysinfo.raw"

head -30 "$OUT/sysinfo.raw"


echo
echo "=== CHECK UPGRADE ENDPOINT ONLY ==="

curl --http1.0 \
-i \
"http://$IP/xml_action.cgi?Action=Upload&file=upgrade&command=" \
-b "token=$TOKEN" \
-o "$OUT/upgrade.raw"

head -30 "$OUT/upgrade.raw"


echo
echo "DONE $OUT"
