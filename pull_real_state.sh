#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
TOKEN="glFbnWYH1offS0Zf0NgbRKCwZnHUSly8"

mkdir -p state_pull

for F in sysinfo internetconn lan dashboard device_management_all battery_level; do

echo "====== $F ======"

curl \
--digest \
-u admin:REALPASSWORD \
-H "Cookie: token=$TOKEN" \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/html/main.html" \
-H "Accept: */*" \
"http://$IP/xml_action.cgi?method=get&module=duster&file=$F" \
--ignore-content-length \
--raw \
-o "state_pull/$F.bin"

ls -l "state_pull/$F.bin"

echo "---"
xxd -l 200 "state_pull/$F.bin"

done
