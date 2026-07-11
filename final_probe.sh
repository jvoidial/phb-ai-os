#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=admin
PASS=REALPASSWORD

rm -f cjar hdr body

echo "[1] Get login cookie"
curl -s -c cjar \
"http://$IP/" \
-o /dev/null

echo "[2] Prime CGI"

curl -s \
-b cjar \
-c cjar \
-u "$USER:$PASS" \
--digest \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/" \
"http://$IP/xml_action.cgi?method=get&module=duster&file=wan" \
-D hdr \
-o body

echo "[3] Headers"
cat hdr

echo "[4] Files"
ls -l body

echo "[5] Body hex"
xxd body | head -80

echo "[6] Strings"
strings body | head -50

