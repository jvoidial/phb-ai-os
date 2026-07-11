#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1

TOKEN=$(sed -n 's/.*<token>\(.*\)<\/token>.*/\1/p' final/login.txt)

AUTH=$(cat final/auth.txt)

echo "[+] Downloading WAN XML"

curl \
--ignore-content-length \
-H "Authorization: $AUTH" \
-H "Cookie: token=$TOKEN" \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/" \
-H "Accept: application/xml,text/xml,*/*" \
"http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=wan" \
-o final/wan.xml \
--silent

echo "[+] Result"

ls -lh final/wan.xml

echo "---- FILE ----"
file final/wan.xml

echo "---- XML ----"
cat final/wan.xml

