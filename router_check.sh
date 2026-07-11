#!/bin/sh

ROUTER="http://192.168.0.1"
USER="admin"
PASS="admin"

echo "[+] Logging in..."

RESP=$(curl -sG "$ROUTER/adminLogin" \
--data-urlencode "loginparam={\"username\":\"$USER\",\"password\":\"$PASS\"}")

echo "$RESP"

TOKEN=$(echo "$RESP" | sed 's/.*<token>\(.*\)<\/token>.*/\1/')

if [ -z "$TOKEN" ]; then
    echo "[-] No token found"
    exit 1
fi

echo "[+] Token acquired"

echo "[+] Checking main page..."
curl -s \
-b "token=$TOKEN" \
"$ROUTER/html/main.html" \
-o main.html

echo "[+] Checking version endpoint..."
curl --ignore-content-length -s \
-b "token=$TOKEN" \
"$ROUTER/xml_action.cgi?method=get&module=duster&file=version" \
-o version.bin

echo "[+] Saved version.bin"
echo "[+] Done"
