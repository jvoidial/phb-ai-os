#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=admin
PASS='REALPASSWORD'

mkdir -p upgrade_scan

URL="http://$IP/xml_action.cgi?method=get&module=duster&file=device_info$(date +%s)000"

echo "URL=$URL"
echo

echo "=== CURL DIGEST ==="

curl -v \
--digest \
-u "$USER:$PASS" \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/html/main.html" \
"$URL" \
-o upgrade_scan/device.txt

echo
echo "EXIT=$?"

ls -la upgrade_scan

echo
echo "=== RAW ==="
[ -f upgrade_scan/device.txt ] && cat upgrade_scan/device.txt


echo
echo "=== BUSYBOX WGET ==="

busybox wget \
-S \
--user="$USER" \
--password="$PASS" \
-O upgrade_scan/wget.txt \
"$URL" 2> upgrade_scan/wget_headers.txt

cat upgrade_scan/wget_headers.txt

