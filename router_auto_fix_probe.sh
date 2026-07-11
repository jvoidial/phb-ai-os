#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2
OUT="fixed_probe_$(date +%Y%m%d_%H%M%S)"

mkdir -p "$OUT"

echo "=== LOGIN ==="

curl --http1.0 --raw -s \
"http://$IP/adminLogin?loginparam={\"username\":\"$USER\",\"password\":\"$PASS\"}" \
-o "$OUT/login.raw"

cat "$OUT/login.raw"

TOKEN=$(grep -o "<token>[^<]*" "$OUT/login.raw" | cut -d">" -f2)

echo
echo "TOKEN=$TOKEN"

echo
echo "=== GET REAL 401 RAW ==="

curl --http1.0 --raw -s \
-D "$OUT/401_headers.txt" \
-o "$OUT/401_body.bin" \
"http://$IP/xml_action.cgi?Action=Upload&file=upgrade&command="

cat "$OUT/401_headers.txt"

echo
echo "=== BODY STRINGS ==="

strings "$OUT/401_body.bin" 2>/dev/null | \
grep -Ei "nonce|realm|digest|gnonce|auth"

echo
echo "=== JS AUTH INFO ==="

grep -Rni \
"Authrealm\|Gnonce\|nonce\|AuthQop" \
digest_extract_* 2>/dev/null | head -60

echo
echo "=== SAFE ENDPOINT CHECK ==="

for x in sysinfo wan wifi version checkNewVersion device status
do
 echo "--- $x ---"

 curl --http1.0 --raw -s \
"http://$IP/xml_action.cgi?method=get&module=duster&file=$x" \
-b "token=$TOKEN" \
-o "$OUT/$x.bin"

 strings "$OUT/$x.bin" | head -20

done

echo
echo "DONE $OUT"
