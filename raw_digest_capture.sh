#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1

mkdir -p raw

echo "[1] raw 401 capture"

busybox wget \
-S \
-O raw/out.txt \
"http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=sysinfo" \
2> raw/headers.txt

echo "==== HEADERS ===="
cat raw/headers.txt

echo
echo "==== BODY ===="
cat raw/out.txt

