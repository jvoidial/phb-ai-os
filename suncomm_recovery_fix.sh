#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

echo "=== SUNCOMM RECOVERY FIX ==="

echo "[1] LOGIN"
LOGIN=$(curl -s -c cookies.txt \
-d "username=$USER&password=$PASS" \
"http://$IP/login.cgi")

TOKEN=$(echo "$LOGIN" | grep -oP '(?<=<token>).*?(?=</token>)')

echo "TOKEN=$TOKEN"

echo "[2] FORCE REFRESH WAN SESSION"

curl -s -b cookies.txt \
"http://$IP/xml_action.cgi?method=set&module=internet&file=reset" \
> reset.txt

curl -s -b cookies.txt \
"http://$IP/xml_action.cgi?method=set&module=duster&file=wan_reconnect" \
> wan.txt

echo "[3] RESTART NETWORK STACK"

curl -s -b cookies.txt \
"http://$IP/xml_action.cgi?method=set&module=system&file=restartNetwork" \
> net.txt

echo "[4] CHECK STATUS AFTER RESET"

sleep 10

curl -s -b cookies.txt \
"http://$IP/xml_action.cgi?method=get&module=duster&file=internetconn"

echo
echo "DONE - WAIT 60 SECONDS FOR GREEN LIGHT"
