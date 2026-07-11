#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=admin
PASS=REALPASSWORD

mkdir -p flow
rm -f flow/*

echo "[1] Get page"
curl -s -c flow/cookies.txt \
"http://$IP/" \
-o flow/index.html

echo "[2] Get JS"
curl -s \
-b flow/cookies.txt \
"http://$IP/js/ajax_calls.js" \
-o flow/ajax.js


echo "[3] Login API"

curl -v \
-b flow/cookies.txt \
-c flow/cookies.txt \
-X POST \
-H "Content-Type: application/x-www-form-urlencoded; charset=UTF-8" \
--data-urlencode "loginparam={\"username\":\"$USER\",\"password\":\"$PASS\"}" \
"http://$IP/adminLogin" \
-o flow/login.xml


echo "---- LOGIN RESULT ----"
cat flow/login.xml
echo


echo "[4] Extract token"
grep -o "loginkey[^<]*\|login_token[^<]*\|nonce[^<]*" flow/login.xml


echo "[5] Try WAN after login"

curl -v \
-b flow/cookies.txt \
-c flow/cookies.txt \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/" \
-H "Accept: application/xml,text/xml,*/*" \
"http://$IP/xml_action.cgi?method=get&module=duster&file=wan" \
-o flow/wan.xml


echo "---- WAN ----"
ls -lh flow
file flow/wan.xml 2>/dev/null
strings flow/wan.xml 2>/dev/null | head -50

