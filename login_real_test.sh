#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=admin
PASS='REALPASSWORD'

JSON=$(python3 - <<PY
import json,urllib.parse
print(urllib.parse.quote(json.dumps({
"username":"$USER",
"password":"$PASS"
})))
PY
)

echo "PARAM:"
echo "$JSON"

curl -v \
"http://$IP/adminLogin?loginparam=$JSON" \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/html/main.html" \
-H "User-Agent: Mozilla/5.0" \
-o login_fixed.txt

echo
cat login_fixed.txt
