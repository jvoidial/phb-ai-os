#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
PASS='REALPASSWORD'

mkdir -p final_dump

echo "[1] Login"

curl -s \
"http://$IP/adminLogin?loginparam={\"username\":\"admin\",\"password\":\"$PASS\"}" \
-H "X-Requested-With: XMLHttpRequest" \
-o final_dump/login.txt

TOKEN=$(grep -o '<token>[^<]*' final_dump/login.txt | sed 's/<token>//')

echo "TOKEN=$TOKEN"

echo "[2] Pull using browser style"

FILES="
sysinfo
internetconn
lan
dashboard
battery_level
device_management_all
"

for F in $FILES
do
echo "==== $F ===="

curl \
--http1.0 \
--digest \
-u admin:$PASS \
-H "Cookie: token=$TOKEN" \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/html/main.html" \
-H "Accept: */*" \
-H "Connection: close" \
--raw \
--no-buffer \
--ignore-content-length \
"http://$IP/xml_action.cgi?method=get&file=$F" \
> final_dump/$F.raw

echo "SIZE:"
wc -c final_dump/$F.raw

echo "TEXT:"
strings final_dump/$F.raw | head -20

done

echo DONE
