#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1

echo "=== RAW RESPONSE ==="

curl --http1.0 \
-sS \
-D raw_headers.txt \
-o raw_body.bin \
"http://$IP/xml_action.cgi?Action=Upload&file=upgrade&command="

echo
echo "=== HEADERS ==="
cat raw_headers.txt

echo
echo "=== BODY HEX ==="
xxd -l 512 raw_body.bin

echo
echo "=== STRINGS ==="
strings raw_body.bin | grep -i "nonce\|realm\|digest\|gnonce\|auth"

