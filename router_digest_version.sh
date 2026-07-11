#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=admin
PASS='REALPASSWORD'

mkdir -p upgrade_scan

echo "=== VERSION ==="

curl -s \
--digest \
-u "$USER:$PASS" \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/html/main.html" \
"http://$IP/xml_action.cgi?method=get&module=duster&file=checkNewVersion$(date +%s)000" \
-o upgrade_scan/version.txt

echo "SIZE:"
wc -c upgrade_scan/version.txt

echo "DATA:"
cat upgrade_scan/version.txt


echo
echo "=== DEVICE INFO ==="

curl -s \
--digest \
-u "$USER:$PASS" \
-H "X-Requested-With: XMLHttpRequest" \
"http://$IP/xml_action.cgi?method=get&module=duster&file=device_info$(date +%s)000" \
-o upgrade_scan/device.txt

wc -c upgrade_scan/device.txt
cat upgrade_scan/device.txt

