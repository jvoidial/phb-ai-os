#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

OUT="safe_net_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "=== LOGIN ==="

curl -s -G \
"http://$IP/adminLogin" \
--data-urlencode \
'loginparam={"username":"'"$USER"'","password":"'"$PASS"'"}' \
-o "$OUT/login.txt"

cat "$OUT/login.txt"

TOKEN=$(grep -o '<token>[^<]*' "$OUT/login.txt" | cut -d'>' -f2)

echo
echo "TOKEN=$TOKEN"

echo
echo "=== SYSINFO ==="

curl -s \
-H "Cookie: token=$TOKEN" \
"http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=sysinfo" \
-o "$OUT/sysinfo.xml"

cat "$OUT/sysinfo.xml"

echo
echo "=== WAN ==="

curl -s \
-H "Cookie: token=$TOKEN" \
"http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=wan" \
-o "$OUT/wan.xml"

cat "$OUT/wan.xml"

echo
echo "Saved $OUT"
