#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=admin
PASS='REALPASSWORD'

mkdir -p jsonp_dump

echo "[1] Login"

LOGIN=$(curl -s \
"http://$IP/adminLogin?loginparam=%7B%22username%22%3A%22$USER%22%2C%22password%22%3A%22$PASS%22%7D" \
-H "X-Requested-With: XMLHttpRequest" \
-H "Accept: */*" \
--http1.1)

echo "$LOGIN" > jsonp_dump/login.txt

echo "$LOGIN"

TOKEN=$(echo "$LOGIN" | sed 's/.*<token>\([^<]*\).*/\1/')

echo
echo "TOKEN=$TOKEN"

if [ -z "$TOKEN" ]; then
 echo "NO TOKEN - stop"
 exit 1
fi


for F in sysinfo lan internetconn dashboard battery_level device_management_all
do

echo "==== $F ===="

URL="http://$IP/jsonp_$F"

curl \
--http1.1 \
-H "Cookie: token=$TOKEN" \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/html/main.html" \
-H "Accept: */*" \
-H "Connection: close" \
"$URL" \
-o "jsonp_dump/$F.raw"

echo "SIZE $(wc -c < jsonp_dump/$F.raw)"

head -c 300 "jsonp_dump/$F.raw"
echo
echo

done

