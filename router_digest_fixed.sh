#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=admin
PASS='REALPASSWORD'

mkdir -p router_dump

echo "=== DIGEST AUTO ==="

for F in sysinfo internetconn lan dashboard battery_level device_management_all device_info checkNewVersion
do

URL="http://$IP/xml_action.cgi?method=get&module=duster&file=$F$(date +%s%3N)"

echo
echo "==== $F ===="

curl -v \
--digest \
-u "$USER:$PASS" \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/html/main.html" \
-H "User-Agent: Mozilla/5.0" \
-H "Accept: */*" \
--http1.0 \
"$URL" \
-o "router_dump/$F.raw" 2>"router_dump/$F.headers"

echo "HTTP:"
grep "< HTTP" router_dump/$F.headers | tail -1

echo "SIZE:"
wc -c "router_dump/$F.raw"

strings "router_dump/$F.raw" | head -20

done

echo DONE
