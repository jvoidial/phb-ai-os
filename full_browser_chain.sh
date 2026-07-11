#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=admin
PASS=REALPASSWORD

OUT=browser_chain
rm -rf $OUT
mkdir $OUT

echo "[1] Load main page"
curl -s -c $OUT/cookies.txt \
http://$IP/ \
-o $OUT/index.html

echo "[2] Login API"
curl -s \
-b $OUT/cookies.txt \
-c $OUT/cookies.txt \
-H "Content-Type: application/x-www-form-urlencoded; charset=UTF-8" \
--data-urlencode "loginparam={\"username\":\"$USER\",\"password\":\"$PASS\"}" \
http://$IP/adminLogin \
-o $OUT/login.txt

cat $OUT/login.txt

TOKEN=$(grep -o "<token>[^<]*" $OUT/login.txt | sed 's/<token>//')

echo "TOKEN=$TOKEN"

echo "[3] Load main.html like browser"

curl -s \
-b $OUT/cookies.txt \
-c $OUT/cookies.txt \
-H "Cookie: token=$TOKEN" \
http://$IP/html/main.html \
-o $OUT/main.html

echo "[4] Find startup calls"

grep -n "GetNetworkScanRetXml\|stone_getXMLCfg\|xml_action.cgi" \
$OUT/main.html \
router_dump/ajax.js \
> $OUT/start_calls.txt

cat $OUT/start_calls.txt


echo "[5] Trigger WAN with cache buster"

curl -s \
--digest \
-u "$USER:$PASS" \
-H "Cookie: token=$TOKEN" \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/html/main.html" \
-H "Accept: application/xml,text/xml,*/*" \
"http://$IP/xml_action.cgi?method=get&module=duster&file=wan$(date +%s)" \
-o $OUT/wan.bin \
--ignore-content-length


echo "[6] Result"

ls -lh $OUT

echo "HEX"
xxd $OUT/wan.bin | head

echo "STRINGS"
strings $OUT/wan.bin | head -50

