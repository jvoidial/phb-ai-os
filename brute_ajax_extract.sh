#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=admin
PASS=REALPASSWORD

mkdir -p router_dump
rm -f router_dump/*

echo "[1] Save UI"
curl -s "http://$IP/" -o router_dump/index.html

echo "[2] Save JS"
curl -s "http://$IP/js/ajax_calls.js" -o router_dump/ajax_calls.js

echo "[3] Find endpoints"
grep -n "xml_action.cgi" router_dump/ajax_calls.js > router_dump/endpoints.txt

cat router_dump/endpoints.txt

echo "[4] Try GET wan"
curl -s \
-u "$USER:$PASS" \
--digest \
"http://$IP/xml_action.cgi?method=get&module=duster&file=wan" \
-o router_dump/get_wan

echo "[5] Try POST wan"

curl -s \
-u "$USER:$PASS" \
--digest \
-X POST \
-H "Content-Type: application/x-www-form-urlencoded" \
--data "method=get&module=duster&file=wan" \
"http://$IP/xml_action.cgi" \
-o router_dump/post_wan

echo "[6] Try command style"

curl -s \
-u "$USER:$PASS" \
--digest \
-X GET \
"http://$IP/xml_action.cgi?method=get&file=wan" \
-o router_dump/file_wan

echo "[7] Results"

ls -lh router_dump

for f in router_dump/*; do
 echo "==== $f ===="
 file "$f"
 strings "$f" | head -20
done
