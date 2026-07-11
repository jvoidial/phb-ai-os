#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
mkdir -p capture

echo "[1] Download main page"
curl -s \
"http://$IP/html/main.html" \
-o capture/main.html

echo "[2] Find all JS"
grep -oE 'src="[^"]+\.js"' capture/main.html | cut -d'"' -f2 > capture/js.txt

while read J
do
    echo "GET $J"
    curl -s "http://$IP$J" -o "capture/$(basename $J)"
done < capture/js.txt


echo "[3] Find auth variables"

grep -Rni \
"Authrealm\|Gnonce\|nonce\|loginKey\|adminLogin\|getAuthHeader\|username1\|passwd1" \
capture/


echo "[4] Pull login with cookie jar"

curl -c capture/cookies.txt \
-s \
"http://$IP/adminLogin" \
-o capture/admin_empty.txt


echo "[5] Try login POST + GET"

curl -v \
-b capture/cookies.txt \
-c capture/cookies.txt \
-H "X-Requested-With: XMLHttpRequest" \
-H "Content-Type: application/x-www-form-urlencoded" \
--data "username=admin&password=REALPASSWORD" \
"http://$IP/adminLogin" \
-o capture/login_post.txt 2>capture/login_post_headers.txt


echo DONE
