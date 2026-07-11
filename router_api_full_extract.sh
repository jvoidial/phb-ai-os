#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
OUT="router_api_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "=== DOWNLOAD AUTH JS ==="

curl -s http://$IP/js/ajax_calls.js \
-o "$OUT/ajax_calls.js"

echo

echo "=== LOGIN FUNCTION ==="

grep -n -A80 \
"function doLogin" \
"$OUT/ajax_calls.js"

echo

echo "=== AUTH HEADER ==="

grep -n -A60 \
"function getAuthHeader" \
"$OUT/ajax_calls.js"

echo

echo "=== TRY LOGIN XML ==="

read -p "Username: " USER
read -s -p "Password: " PASS
echo

curl -s \
-X POST \
"http://$IP/xml_action.cgi?method=get&module=duster&file=login" \
-H "Content-Type: application/json" \
-d "{\"username\":\"$USER\",\"password\":\"$PASS\"}" \
-o "$OUT/login_reply.txt"

cat "$OUT/login_reply.txt"

echo

echo "=== DONE ==="
echo "$OUT"
