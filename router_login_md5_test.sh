#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=admin
PASS='REALPASSWORD'

HASH=$(printf "%s%s" "$USER" "$PASS" | md5sum | cut -d' ' -f1)

echo "MD5=$HASH"

PARAM=$(python3 - <<PY
import urllib.parse,json
print(urllib.parse.quote(json.dumps({
"username":"$USER",
"password":"$HASH"
})))
PY
)

echo "PARAM=$PARAM"

curl -v \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/html/main.html" \
"http://$IP/adminLogin?loginparam=$PARAM"

