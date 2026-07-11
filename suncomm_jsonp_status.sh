#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

OUT="suncomm_status_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "=== JSONP LOGIN ==="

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
echo "=== DEVICE ==="

curl -s \
"http://$IP/jsonp_sysinfo" \
-o "$OUT/sysinfo.txt"

cat "$OUT/sysinfo.txt"

echo
echo "=== WAN ==="

curl -s \
"http://$IP/jsonp_wan" \
-o "$OUT/wan.txt"

cat "$OUT/wan.txt"

echo
echo "Saved $OUT"
