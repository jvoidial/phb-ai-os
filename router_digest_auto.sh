#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=admin
PASS='REALPASSWORD'

mkdir -p digest_auto

echo "=== 1 Get digest challenge ==="

curl -s -D digest_auto/head.txt \
-u "$USER:$PASS" \
"http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=sysinfo" \
-o digest_auto/body.txt

cat digest_auto/head.txt

echo
echo "=== 2 Test authenticated CGI ==="

curl -s \
-u "$USER:$PASS" \
"http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=sysinfo" \
-o digest_auto/sysinfo.txt

echo

grep -i "401\|Unauthorized" digest_auto/sysinfo.txt || echo "AUTH OK"

echo
echo "=== 3 Pull login with digest ==="

curl -s \
-u "$USER:$PASS" \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/html/main.html" \
-G \
--data-urlencode "loginparam={\"username\":\"$USER\",\"password\":\"$PASS\"}" \
"http://$IP/adminLogin" \
-o digest_auto/login.txt

cat digest_auto/login.txt

echo
echo "=== DONE ==="
