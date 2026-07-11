#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=admin
PASS='REALPASSWORD'

HASH=$(printf "%s%s" "$USER" "$PASS" | md5sum | cut -d' ' -f1)

echo "=== POST raw JSON ==="
curl -v \
-X POST \
-H "Content-Type: application/json" \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/html/main.html" \
-d "{\"username\":\"$USER\",\"password\":\"$HASH\"}" \
"http://$IP/adminLogin"

echo
echo "=== POST form ==="

curl -v \
-X POST \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/html/main.html" \
--data "username=$USER&password=$HASH" \
"http://$IP/adminLogin"

echo
echo "=== POST loginparam ==="

curl -v \
-X POST \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/html/main.html" \
--data-urlencode "loginparam={\"username\":\"$USER\",\"password\":\"$HASH\"}" \
"http://$IP/adminLogin"

