#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
TOKEN="glFbnWYH1offS0Zf0NgbRKCwZnHUSly8"

mkdir -p router_dump

echo "[1] Pull sysinfo like browser"

curl \
--digest \
-u admin:REALPASSWORD \
-H "Cookie: token=$TOKEN" \
-H "User-Agent: Mozilla/5.0" \
-H "Accept: */*" \
-H "Accept-Language: en-US,en;q=0.9" \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/html/main.html" \
-H "Connection: close" \
--ignore-content-length \
--raw \
-v \
"http://$IP/xml_action.cgi?method=get&file=sysinfo" \
-o router_dump/sysinfo.raw

echo "[2] Files"
ls -la router_dump

echo "[3] Strings"
strings router_dump/sysinfo.raw | head -100

