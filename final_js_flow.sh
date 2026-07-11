#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=admin
PASS=REALPASSWORD

OUT=jsflow
rm -rf $OUT
mkdir $OUT

echo "[1] Get JS list"

grep -o 'src="[^"]*\.js"' browser_chain/main.html \
| cut -d'"' -f2 > $OUT/jslist.txt

cat $OUT/jslist.txt


echo "[2] Download JS"

while read j
do
 curl -s http://$IP/$j -o "$OUT/$(basename $j)"
done < $OUT/jslist.txt


echo "[3] Find WAN + auth"

grep -Rni \
"GetNetworkScanRetXml\|xml_action.cgi\|DigestHeader\|getAuth" \
$OUT


echo "[4] Extract all CGI endpoints"

grep -Rho \
"xml_action.cgi[^\"']*" \
$OUT | sort -u


echo "[5] Try POST exact JS style"

TOKEN=$(grep -o "<token>[^<]*" browser_chain/login.txt | sed 's/<token>//')

curl -v \
-b browser_chain/cookies.txt \
-H "Cookie: token=$TOKEN" \
-H "Content-Type: application/x-www-form-urlencoded" \
-H "X-Requested-With: XMLHttpRequest" \
--data "method=get&module=duster&file=wan" \
http://$IP/xml_action.cgi \
-o $OUT/post_wan.bin \
--ignore-content-length || true


echo "[6] Result"

ls -lh $OUT

strings $OUT/post_wan.bin

