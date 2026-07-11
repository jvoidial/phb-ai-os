#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

OUT="suncomm_ota_$(date +%Y%m%d_%H%M%S)"
mkdir -p $OUT

echo "=== LOGIN ==="

curl -s -G \
"http://$IP/adminLogin" \
--data-urlencode \
'loginparam={"username":"'"$USER"'","password":"'"$PASS"'"}' \
-o $OUT/login.txt

cat $OUT/login.txt

TOKEN=$(grep -o '<token>[^<]*' $OUT/login.txt | cut -d'>' -f2)

echo TOKEN=$TOKEN


echo
echo "=== JSONP CHECK ==="

for e in \
jsonp_checkNewVersion \
jsonp_getUploadValue \
checkNewVersion \
onlineUpdate
do

echo "--- $e ---"

curl -s \
-H "Cookie: token=$TOKEN" \
"http://$IP/$e" \
-o $OUT/$e.txt

cat $OUT/$e.txt

done


echo
echo "=== EXTRACT OTA ==="

grep -RniE \
"newVersion|downloadAddr|sha256|url|firmware|state" \
$OUT || true


echo "Saved $OUT"

