#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1

echo "=== adminLogin empty ==="

curl -s \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/html/main.html" \
"http://$IP/adminLogin" \
-o flow1.txt

cat flow1.txt


echo
echo "=== search downloaded JS ==="

grep -Rni \
"adminLogin\|loginKey\|loginkey\|md5\|passwd1\|username1" \
. 2>/dev/null | head -100

