#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

OUT="suncomm_last_$(date +%Y%m%d_%H%M%S)"
mkdir -p $OUT

echo "=== PULL ALL JS ==="

for f in ajax_calls.js settings.js config.js network.js; do
 curl -s http://$IP/js/$f -o $OUT/$f
done

echo "=== FIND REQUEST BUILDERS ==="

grep -RniE \
"stone_getXMLCfg|checkNewVersion|getUploadValue|onlineUpdate|LOCAL_HOST_IP|xml_action|module=duster" \
$OUT


echo
echo "=== LOGIN TOKEN ==="

curl -s -G \
"http://$IP/adminLogin" \
--data-urlencode \
'loginparam={"username":"'"$USER"'","password":"'"$PASS"'"}' \
-o $OUT/login.txt

cat $OUT/login.txt

TOKEN=$(grep -o '<token>[^<]*' $OUT/login.txt | cut -d'>' -f2)

echo TOKEN=$TOKEN


echo
echo "=== TRY JSONP CFG VARIANTS ==="

for x in \
"checkNewVersion" \
"getUploadValue" \
"upgrade" \
"firmware" \
"version"; do

echo "--- $x ---"

curl -s -G \
"http://$IP/xml_action.cgi" \
--data-urlencode method=get \
--data-urlencode module=duster \
--data-urlencode file=$x \
-H "Cookie: token=$TOKEN" \
-H "Referer: http://$IP/" \
-o $OUT/$x.txt

cat $OUT/$x.txt

done


echo
echo "=== DONE ==="
echo $OUT

