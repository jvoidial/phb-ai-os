#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1

curl -v \
"http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=sysinfo" \
-o /dev/null 2>&1 | tee challenge.txt

echo
echo "==== AUTH ===="
grep -i "WWW-Authenticate" challenge.txt
