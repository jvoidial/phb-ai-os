#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1

echo "=== adminLogin raw ==="

curl -s -v \
"http://$IP/adminLogin?loginparam={\"username\":\"admin\",\"password\":\"REALPASSWORD\"}" \
-H "X-Requested-With: XMLHttpRequest" \
-H "Accept: */*" \
-H "Referer: http://$IP/html/main.html" \
-H "User-Agent: Mozilla/5.0" \
-H "Cookie: locale=en" \
-o login_raw.txt 2>&1

cat login_raw.txt

