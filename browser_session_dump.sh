#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=admin
PASS=REALPASSWORD

rm -f jar.txt wan.xml hdr.txt

echo "[1] Load web UI and save cookies"
curl -s \
-c jar.txt \
"http://$IP/" \
-o index.html

echo "[2] Login with digest and keep cookies"

curl -s \
-c jar.txt \
-b jar.txt \
-u "$USER:$PASS" \
--digest \
"http://$IP/" \
-o /dev/null

echo "[3] AJAX GET exactly like JS"

curl -v \
-c jar.txt \
-b jar.txt \
-u "$USER:$PASS" \
--digest \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/" \
-H "Accept: application/xml,text/xml,*/*" \
"http://$IP/xml_action.cgi?method=get&module=duster&file=wan$(date +%s)" \
-D hdr.txt \
-o wan.xml \
--http1.1

echo
echo "==== RESULT ===="
cat hdr.txt

echo
ls -l wan.xml

echo
file wan.xml

echo
xxd wan.xml | head -80
