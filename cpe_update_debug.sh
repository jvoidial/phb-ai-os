#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1

echo "=== PING ==="
ping -c 1 $IP

echo
echo "=== ROOT ==="
curl --http1.0 --raw -v \
"http://$IP/" 2>&1 | head -40

echo
echo "=== CHECK VERSION ENDPOINT NO AUTH ==="
curl --http1.0 --raw -v \
"http://$IP/xml_action.cgi?method=get&module=duster&file=checkNewVersion" \
-o debug_update.raw 2>&1

echo
echo "=== FILE ==="
ls -l debug_update.raw 2>/dev/null

if [ -f debug_update.raw ]; then
echo "=== CONTENT ==="
strings debug_update.raw | head -100
fi

