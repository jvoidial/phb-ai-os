#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=admin
PASS=REALPASSWORD

rm -f jar.txt wan.xml hdr.txt

echo "[1] Prime browser session"
curl -s \
-c jar.txt \
"http://$IP/" \
-o /dev/null

echo "[2] Exact JS URL"

curl -v \
--digest \
-u "$USER:$PASS" \
-c jar.txt \
-b jar.txt \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/" \
-H "Accept: application/xml,text/xml,*/*" \
"http://$IP/xml_action.cgi?method=get&module=duster&file=wan" \
--http1.0 \
--ignore-content-length \
-D hdr.txt \
-o wan.xml

echo "===="
cat hdr.txt

echo "FILE:"
ls -l wan.xml

echo "HEX:"
xxd wan.xml | head -80
