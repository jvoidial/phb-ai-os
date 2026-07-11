#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

OUT="suncomm_patch_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "=== SUNCOMM FULL PATCH ==="

echo "[1] Pull web files"

for f in \
js/ajax_calls.js \
js/settings.js \
../js/ajax_calls.js \
../js/settings.js
do
    name=$(echo $f | tr '/' '_')
    curl -s "http://$IP/$f" -o "$OUT/$name"
done


echo "[2] Locate digest engine"

grep -R -n \
"getAuthHeader\|hex_md5\|Authrealm\|nonce\|Digest" \
"$OUT" > "$OUT/digest.txt"

cat "$OUT/digest.txt"


echo "[3] Find update API"

grep -R -n \
"checkNewVersion\|onlineUpdate\|downloadAddr\|sha256sum" \
"$OUT" > "$OUT/update.txt"

cat "$OUT/update.txt"


echo "[4] Raw auth probe"

python3 <<PY > "$OUT/auth.raw"
import socket

s=socket.socket()
s.connect(("$IP",80))

req="GET /cgi/xml_action.cgi HTTP/1.0\r\nHost: $IP\r\n\r\n"

s.send(req.encode())

print(s.recv(8192).decode(errors="ignore"))
PY

cat "$OUT/auth.raw"


echo
echo "Saved:"
echo "$OUT"

