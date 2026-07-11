#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
TOKEN="glFbnWYH1offS0Zf0NgbRKCwZnHUSly8"

mkdir -p real_cfg

FILES="
sysinfo
lan
timestatus
getPortInfo
qosLimitGet
macfilterslist
ipFilterGet
urlFilterGet
antiDdosGet
getWpsConfig
"

for F in $FILES
do
echo "==== $F ===="

curl \
--digest \
-u admin:REALPASSWORD \
-H "Cookie: token=$TOKEN" \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/html/main.html" \
-H "Accept: application/xml,text/xml,*/*" \
"http://$IP/xml_action.cgi?method=get&module=duster&file=$F" \
--ignore-content-length \
-o "real_cfg/$F.bin"

echo "SIZE $(stat -c %s real_cfg/$F.bin)"
strings "real_cfg/$F.bin" | head -30

done

echo DONE
