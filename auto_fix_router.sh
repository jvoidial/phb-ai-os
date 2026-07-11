#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=admin
PASS=REALPASSWORD

OUT=auto_fix_dump
rm -rf $OUT
mkdir $OUT

echo "[1] Download UI"
curl -s http://$IP/ -o $OUT/index.html
curl -s http://$IP/js/ajax_calls.js -o $OUT/ajax.js

echo "[2] Login"
curl -s \
-H "Content-Type: application/x-www-form-urlencoded; charset=UTF-8" \
--data-urlencode "loginparam={\"username\":\"$USER\",\"password\":\"$PASS\"}" \
http://$IP/adminLogin \
-o $OUT/login.txt

TOKEN=$(grep -o "<token>[^<]*" $OUT/login.txt | sed 's/<token>//')

echo "TOKEN=$TOKEN"

echo "[3] Get digest challenge"
curl -s --http1.0 \
-D $OUT/challenge.txt \
http://$IP/cgi/xml_action.cgi \
-o /dev/null || true

cat $OUT/challenge.txt


REALM=$(grep -i "WWW-Authenticate" $OUT/challenge.txt | sed 's/.*realm="\([^"]*\)".*/\1/')
NONCE=$(grep -i "WWW-Authenticate" $OUT/challenge.txt | sed 's/.*nonce="\([^"]*\)".*/\1/')

[ -z "$REALM" ] && REALM="Highwmg"
[ -z "$NONCE" ] && NONCE="718337c309eacc5dc1d2558936225417"

echo "REALM=$REALM"
echo "NONCE=$NONCE"


echo "[4] Browser sequence scan"
grep -n "xml_action.cgi\|adminLogin\|GetNetworkScanRetXml" $OUT/ajax.js > $OUT/routes.txt
cat $OUT/routes.txt


echo "[5] Try all WAN paths"

for URL in \
"/xml_action.cgi?method=get&module=duster&file=wan" \
"/cgi/xml_action.cgi?method=get&module=duster&file=wan" \
"/xml_action.cgi?method=get&file=wan" \
"/cgi/xml_action.cgi?method=get&file=wan"

do

NAME=$(echo $URL | tr '/?=&' '_')

echo "TEST $URL"

curl -s \
--digest \
-u "$USER:$PASS" \
-H "Cookie: token=$TOKEN" \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/" \
-H "Accept: application/xml,text/xml,*/*" \
--ignore-content-length \
"http://$IP$URL" \
-o "$OUT/$NAME.bin"

ls -lh "$OUT/$NAME.bin"

done


echo "[6] Try browser POST"

curl -s \
-H "Cookie: token=$TOKEN" \
-H "Content-Type: application/x-www-form-urlencoded" \
--data "method=get&module=duster&file=wan" \
"http://$IP/xml_action.cgi" \
-o $OUT/post_wan.bin


echo "[7] Search results"

find $OUT -type f -size +0c -exec echo ==== {} ==== \; -exec strings {} \; | head -200


echo "DONE"
