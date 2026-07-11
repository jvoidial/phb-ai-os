#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

OUT="cpe_update_collect_$(date +%Y%m%d_%H%M%S)"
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
echo "=== WEB FILE MAP ==="

for f in \
index.html \
js/ajax_calls.js \
js/settings.js \
ajax_calls.js \
settings.js

do
 curl -s "http://$IP/$f" -o "$OUT/$f"
done


echo
echo "=== DIGEST DATA ==="

grep -RniE \
"realm|nonce|Gnonce|GnCount|AuthQop|Digest" \
"$OUT" 2>/dev/null


echo
echo "=== UPGRADE REFERENCES ==="

grep -RniE \
"upgrade|firmware|checkNewVersion|upgradeVersion|Upload|Download|bin|img|rom" \
"$OUT" 2>/dev/null


echo
echo "=== SAFE CGI CHECK ==="

for x in \
sysinfo \
deviceinfo \
version \
status \
wan \
wifi \
checkNewVersion \
upgrade

do

echo "--- $x ---"

curl --http1.0 \
-s \
"http://$IP/xml_action.cgi?method=get&module=duster&file=$x" \
-b "token=$TOKEN" \
-o "$OUT/$x.raw"

wc -c "$OUT/$x.raw"

done


echo
echo "=== HEADERS ==="

curl --http1.0 -s -D "$OUT/root_headers.txt" \
"http://$IP/"

cat "$OUT/root_headers.txt"


echo
echo "DONE:"
echo "$OUT"

