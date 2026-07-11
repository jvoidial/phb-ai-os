#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

OUT="suncomm_fix_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "=== GET JS ==="

curl -s http://$IP/js_ajax_calls.js -o $OUT/js_ajax_calls.js

echo "=== Extract Digest code ==="

grep -n -A80 "function getAuthHeader" $OUT/js_ajax_calls.js


echo
echo "=== Get WWW Authenticate raw ==="

python3 - <<PY
import socket

s=socket.socket()
s.connect(("192.168.0.1",80))

req="""GET /xml_action.cgi?method=get&module=duster&file=checkNewVersion HTTP/1.0
Host: 192.168.0.1

"""

s.send(req.encode())

data=s.recv(4096).decode(errors="ignore")

print(data)
PY

echo
echo "=== Done ==="
echo $OUT

