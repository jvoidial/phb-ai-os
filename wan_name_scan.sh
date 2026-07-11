#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1

TOKEN=$(grep -o "<token>[^<]*" final/login.txt | sed 's/<token>//')

for F in \
wan \
wan.xml \
wan_config \
wanInfo \
internet \
network \
duster \
status \
basic

do

echo "==== $F ===="

curl -s \
--digest \
-u admin:REALPASSWORD \
-H "Cookie: token=$TOKEN" \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/html/main.html" \
-H "Accept: application/xml,text/xml,*/*" \
"http://$IP/xml_action.cgi?method=get&module=duster&file=$F" \
-o "scan_$F.bin" \
--ignore-content-length

ls -l scan_$F.bin
strings scan_$F.bin | head

done
