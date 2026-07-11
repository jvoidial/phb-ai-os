#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

echo "=== DIGEST VERSION CHECK ==="

curl --http1.0 \
--digest \
-u "$USER:$PASS" \
-v \
"http://$IP/xml_action.cgi?method=get&module=duster&file=checkNewVersion" \
-o digest_version.raw

echo
echo "=== RESULT ==="
ls -l digest_version.raw
echo
strings digest_version.raw
