#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
PASS='REALPASSWORD'

mkdir -p fixed_dump

LOGIN=$(curl -s \
"http://$IP/adminLogin?loginparam={\"username\":\"admin\",\"password\":\"$PASS\"}" \
-H "X-Requested-With: XMLHttpRequest")

TOKEN=$(echo "$LOGIN" | grep -o '<token>[^<]*' | sed 's/<token>//')

echo "TOKEN=$TOKEN"

for F in sysinfo lan internetconn dashboard battery_level device_management_all; do

TS=$(date +%s%3N)

URL="http://$IP/xml_action.cgi?method=get&module=duster&file=${F}${TS}"

echo "==== $URL ===="

curl \
--http1.1 \
-H "Cookie: token=$TOKEN" \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/html/main.html" \
-H "Accept: */*" \
-H "Accept-Encoding: identity" \
-H "Connection: close" \
--raw \
--no-compressed \
"$URL" \
-o "fixed_dump/$F.bin"

echo "SIZE $(wc -c < fixed_dump/$F.bin)"

done
