#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1

echo "=== TRIGGER UPLOAD AUTH CHALLENGE ==="

curl --http1.0 -i \
"http://$IP/xml_action.cgi?Action=Upload&file=upgrade&command=test" \
-H "Content-Type: application/octet-stream" \
--data-binary "" \
| tee gnonce_reply.txt

echo
echo "=== EXTRACT ==="

grep -i "nonce\|realm\|qop\|digest" gnonce_reply.txt

