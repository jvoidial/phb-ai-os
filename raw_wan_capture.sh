#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
TOKEN=$(sed -n 's/.*<token>\(.*\)<\/token>.*/\1/p' final/login.txt)
AUTH=$(cat final/auth.txt)

echo "[+] Raw socket capture"

curl -v \
--http1.0 \
--no-buffer \
--ignore-content-length \
-H "Authorization: $AUTH" \
-H "Cookie: token=$TOKEN" \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/" \
-H "Accept: application/xml,text/xml,*/*" \
"http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=wan" \
--trace-ascii final/raw_trace.txt \
-o final/raw_body.bin || true

echo
echo "==== RESULT ===="
ls -lh final/raw_body.bin final/raw_trace.txt

echo
echo "==== TRACE RESPONSE ===="
grep -A30 "< HTTP" final/raw_trace.txt

echo
echo "==== BODY HEX ===="
xxd final/raw_body.bin | head -80

echo
echo "==== STRINGS ===="
strings final/raw_body.bin | head -80

