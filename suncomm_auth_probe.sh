#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1

echo "=== PROBE ==="

curl --http1.0 -i \
"http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=checkNewVersion" \
-o auth_probe.txt

echo
cat auth_probe.txt

