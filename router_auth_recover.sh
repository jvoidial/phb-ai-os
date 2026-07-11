#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=admin
PASS='REALPASSWORD'

mkdir -p recover

echo "[1] Pull login page"

curl -s \
"http://$IP/html/main.html" \
-o recover/main.html


echo "[2] Find auth code"

grep -Rni \
"getAuthHeader\|loginKey\|adminLogin\|Gnonce\|Authrealm\|nonce" \
recover browser_auto 2>/dev/null | head -80


echo
echo "[3] Test JSONP login correctly"

TS=$(date +%s%3N)

LOGIN=$(curl -s \
"http://$IP/adminLogin?loginparam=%7B%22username%22%3A%22$USER%22%2C%22password%22%3A%22$PASS%22%7D&callback=jsonp$TS" \
-H "X-Requested-With: XMLHttpRequest" \
-H "User-Agent: Mozilla/5.0")

echo "$LOGIN" > recover/login.jsonp

cat recover/login.jsonp


echo
echo "[4] Look for token"

grep -o "token[^<]*" recover/login.jsonp


echo
echo "[5] Check session cookies"

curl -c recover/cookies.txt \
-s \
"http://$IP/" >/dev/null

cat recover/cookies.txt


echo DONE
