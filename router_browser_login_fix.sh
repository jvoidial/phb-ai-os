#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=admin
PASS='REALPASSWORD'

mkdir -p fixed

echo "[1] Get loginKey"

curl -s \
"http://$IP/adminLogin" \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/html/main.html" \
-o fixed/loginKey.txt

cat fixed/loginKey.txt

KEY=$(grep -o '<loginKey>[^<]*' fixed/loginKey.txt | sed 's/<loginKey>//')

echo
echo "LOGINKEY=$KEY"

if [ -z "$KEY" ]; then
 echo "No loginKey received"
 exit
fi

HASH=$(echo -n "$USER$PASS" | md5sum | cut -d' ' -f1)

echo "HASH=$HASH"

echo "[2] Login"

curl -s \
"http://$IP/adminLogin?username=$USER&password=$HASH" \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/html/main.html" \
-o fixed/login_result.txt


cat fixed/login_result.txt

TOKEN=$(grep -o '<token>[^<]*' fixed/login_result.txt | sed 's/<token>//')

echo
echo "TOKEN=$TOKEN"

