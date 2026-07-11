#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1

mkdir -p upgrade_scan

echo "=== CHECK VERSION ==="

curl -s \
"http://$IP/xml_action.cgi?method=get&module=duster&file=checkNewVersion$(date +%s)000" \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/html/main.html" \
-o upgrade_scan/version.txt


cat upgrade_scan/version.txt


echo
echo "=== LOOK FOR UPLOAD PAGE ==="

for X in \
upgrade \
firmware \
checkNewVersion \
device_info \
basic_device_info
do

echo "---- $X ----"

curl -s \
"http://$IP/xml_action.cgi?method=get&module=duster&file=$X$(date +%s)000" \
-o "upgrade_scan/$X.txt"

head -c 300 "upgrade_scan/$X.txt"
echo

done

echo DONE
