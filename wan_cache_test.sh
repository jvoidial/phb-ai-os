#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
TOKEN="glFbnWYH1offS0Zf0NgbRKCwZnHUSly8"

for F in wan status network internet basic; do

echo "==== $F ===="

curl \
--digest \
-u admin:REALPASSWORD \
-H "Cookie: token=$TOKEN" \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/html/main.html" \
-H "Accept: application/xml,text/xml,*/*" \
"http://$IP/xml_action.cgi?method=get&module=duster&file=${F}$(date +%s%3N)" \
--ignore-content-length \
-o "cache_$F.bin"

ls -l cache_$F.bin
strings cache_$F.bin

done
