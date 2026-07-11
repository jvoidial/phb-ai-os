#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1

TOKEN=$(sed -n 's/.*<token>\(.*\)<\/token>.*/\1/p' final/login.txt)
AUTH=$(cat final/auth.txt)

mkdir -p final2
rm -f final2/*

echo "[+] Pulling WAN with HTTP/1.1"

curl \
--http1.1 \
--raw \
--no-buffer \
--ignore-content-length \
--max-time 20 \
-H "Authorization: $AUTH" \
-H "Cookie: token=$TOKEN" \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/" \
-H "Accept: */*" \
"http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=wan" \
--dump-header final2/headers.txt \
--trace-ascii final2/trace.txt \
-o final2/wan.bin || true


echo "===== HEADERS ====="
cat final2/headers.txt

echo "===== FILE ====="
ls -lh final2/wan.bin

echo "===== HEX ====="
xxd final2/wan.bin | head -100

echo "===== STRINGS ====="
strings final2/wan.bin | head -100

