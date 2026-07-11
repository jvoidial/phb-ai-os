#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=admin
PASS='REALPASSWORD'

mkdir -p refresh

echo "[1] Login endpoint"

curl -v \
"http://$IP/adminLogin?loginparam={\"username\":\"$USER\",\"password\":\"$PASS\"}" \
-H "Authorization: $(echo -n GET:/cgi/xml_action.cgi | md5sum | cut -d' ' -f1)" \
-H "X-Requested-With: XMLHttpRequest" \
-o refresh/login.xml


echo "[2] Extract token"

cat refresh/login.xml

TOKEN=$(grep -o '<token>[^<]*' refresh/login.xml | sed 's/<token>//')

echo "TOKEN=$TOKEN"


echo "[3] Pull router states"

for F in sysinfo internetconn lan dashboard battery_level device_management_all; do

echo "==== $F ===="

curl \
-H "Cookie: token=$TOKEN" \
-H "X-Requested-With: XMLHttpRequest" \
-H "Accept: */*" \
--http1.1 \
--no-buffer \
"http://$IP/xml_action.cgi?method=get&module=duster&file=$F" \
-o "refresh/$F.bin"

ls -l "refresh/$F.bin"

done

echo DONE
