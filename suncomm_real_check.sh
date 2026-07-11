#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

OUT="suncomm_real_check_$(date +%Y%m%d_%H%M%S)"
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


echo "=== CHECK XML CFG ==="

curl -s -G \
"http://$IP/xml_action.cgi" \
--data-urlencode "method=get" \
--data-urlencode "module=duster" \
--data-urlencode "file=checkNewVersion" \
-H "Cookie: token=$TOKEN" \
-H "Referer: http://$IP/" \
-H "User-Agent: Mozilla/5.0" \
-o $OUT/check.xml

cat $OUT/check.xml


echo
echo "=== UPDATE FIELDS ==="

grep -iE \
"version|download|sha|url|state|firmware|newVersion" \
$OUT/check.xml || true

