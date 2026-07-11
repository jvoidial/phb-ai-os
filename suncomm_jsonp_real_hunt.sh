#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

OUT="suncomm_jsonp_real_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "=== LOGIN ==="

curl -s -G \
"http://$IP/adminLogin" \
--data-urlencode \
'loginparam={"username":"'"$USER"'","password":"'"$PASS"'"}' \
-H "Accept: */*" \
-H "X-Requested-With: XMLHttpRequest" \
-o "$OUT/login.txt"

cat "$OUT/login.txt"

TOKEN=$(grep -o '<token>[^<]*' "$OUT/login.txt" | cut -d'>' -f2)

echo
echo TOKEN=$TOKEN


echo "=== CHECK VERSION JSONP ==="

curl -s -G \
"http://$IP/checkNewVersion" \
--data-urlencode \
"callback=jsonp1" \
-H "Cookie: token=$TOKEN" \
-H "Referer: http://$IP/" \
-H "User-Agent: Mozilla/5.0" \
-H "Accept: */*" \
-o "$OUT/check.txt"

cat "$OUT/check.txt"


echo
echo "=== ONLINE UPDATE TEST ==="

curl -s -G \
"http://$IP/onlineUpdate" \
--data-urlencode \
'updateParam={"newVersion":"V1.0"}' \
--data-urlencode \
"callback=jsonp2" \
-H "Cookie: token=$TOKEN" \
-H "Referer: http://$IP/" \
-o "$OUT/update.txt"

cat "$OUT/update.txt"


echo
grep -iE "download|url|sha|version|state|firmware" "$OUT"/* || true

echo Saved $OUT

