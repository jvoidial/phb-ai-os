#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=admin
PASS=REALPASSWORD

echo "[1] Login"

curl -s \
-G "http://$IP/adminLogin" \
--data-urlencode "loginparam={\"username\":\"$USER\",\"password\":\"$PASS\"}" \
-o login.txt

TOKEN=$(grep -o "<token>[^<]*" login.txt | cut -d">" -f2)

echo "TOKEN=$TOKEN"

echo "[2] XML dump"

curl -s \
--digest \
-u "$USER:$PASS" \
-b "token=$TOKEN" \
-c cookies.txt \
"http://$IP/xml_action.cgi?method=get&module=duster&file=wan" \
-o wan.xml

echo "[3]"

ls -l wan.xml
file wan.xml
head -c 300 wan.xml

