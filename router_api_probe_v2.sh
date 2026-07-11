#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

OUT="api_probe_$(date +%Y%m%d_%H%M%S)"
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
echo "=== CGI MATRIX ==="

for x in \
sysinfo \
wan \
wifi \
upgrade \
checkNewVersion \
version \
device \
status

do

echo
echo "### $x"

curl --http1.0 -i \
"http://$IP/xml_action.cgi?method=get&module=duster&file=$x" \
-b "token=$TOKEN" \
--max-time 5 \
-o "$OUT/$x.txt"

head -20 "$OUT/$x.txt"

done

echo
echo "=== FIRMWARE JS SEARCH ==="

grep -Rni \
"checkNewVersion\|upgradeVersion\|firmwareUrl\|downloadUrl\|bin" \
digest_extract_* \
2>/dev/null | head -80

echo
echo "DONE $OUT"

