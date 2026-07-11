#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=admin
PASS='REALPASSWORD'

mkdir -p jsonp_dump

echo "[1] Login"

LOGIN=$(curl -s \
"http://$IP/adminLogin?loginparam={\"username\":\"$USER\",\"password\":\"$PASS\"}" \
-H "X-Requested-With: XMLHttpRequest")

echo "$LOGIN" > jsonp_dump/login.txt

TOKEN=$(echo "$LOGIN" | grep -o '<token>[^<]*' | sed 's/<token>//')

echo "TOKEN=$TOKEN"

echo "[2] Pull browser JSONP endpoints"

for F in sysinfo lan internetconn dashboard battery_level device_management_all
do

echo "==== $F ===="

curl \
--http1.1 \
-H "Cookie: token=$TOKEN" \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/html/main.html" \
-H "Accept: */*" \
-H "Connection: close" \
--ignore-content-length \
--raw \
"http://$IP/jsonp_$F" \
-o "jsonp_dump/$F.raw"

echo SIZE:
wc -c "jsonp_dump/$F.raw"

strings "jsonp_dump/$F.raw" | head -20

done

echo DONE
