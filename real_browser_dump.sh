#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=admin
PASS=REALPASSWORD

rm -f cookies.txt wan.xml headers.txt

echo "[1] First browser-style request"

curl -v \
-c cookies.txt \
-b cookies.txt \
-u "$USER:$PASS" \
--digest \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/" \
-H "Accept: application/xml,text/xml,*/*" \
"http://$IP/xml_action.cgi?method=get&module=duster&file=wan$(date +%s%3N)" \
--http1.1 \
--no-buffer \
-D headers.txt \
-o wan.xml

echo "[2] Result"
ls -l wan.xml
file wan.xml
echo "----"
xxd wan.xml | head -60

