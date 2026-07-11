#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=admin
PASS='REALPASSWORD'

mkdir -p router_dump

FILES="
sysinfo
internetconn
lan
dashboard
battery_level
device_management_all
device_info
basic_device_info
checkNewVersion
"

echo "=== DIGEST BROWSER PULL ==="

for F in $FILES
do
  TS=$(date +%s%3N)
  URL="http://$IP/xml_action.cgi?method=get&module=duster&file=${F}${TS}"

  echo
  echo "==== $F ===="
  echo "$URL"

  curl \
  --digest \
  -u "$USER:$PASS" \
  --http1.1 \
  -H "X-Requested-With: XMLHttpRequest" \
  -H "Referer: http://$IP/html/main.html" \
  -H "Accept: */*" \
  -H "Connection: close" \
  --raw \
  "$URL" \
  -o "router_dump/$F.raw" \
  -w "HTTP:%{http_code} SIZE:%{size_download}\n"

  strings "router_dump/$F.raw" | head -20

done

echo "DONE"
