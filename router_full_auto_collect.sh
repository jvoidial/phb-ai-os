#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=admin
PASS='REALPASSWORD'

mkdir -p router_auto_full/js router_auto_full/out

echo "=== 1 MAIN PAGE ==="

curl -s \
"http://$IP/html/main.html" \
-o router_auto_full/main.html


echo "=== 2 FIND JS ==="

grep -oE 'src="[^"]+\.js"' router_auto_full/main.html \
| cut -d'"' -f2 > router_auto_full/js/list.txt


while read J
do
    [ -z "$J" ] && continue
    FILE=$(basename "$J")
    echo "GET $J"
    curl -s "http://$IP$J" \
    -o "router_auto_full/js/$FILE"
done < router_auto_full/js/list.txt


echo "=== 3 AUTH FLOW SEARCH ==="

grep -Rni \
"adminLogin\|loginKey\|loginkey\|token\|Authorization\|Digest\|xml_action" \
router_auto_full/js \
> router_auto_full/auth_hits.txt


cat router_auto_full/auth_hits.txt | head -100


echo "=== 4 LOGIN TEST ==="

PARAM=$(python3 - <<PY
import urllib.parse,json
print(urllib.parse.quote(json.dumps({
"username":"$USER",
"password":"$PASS"
})))
PY
)

curl -s -v \
-c router_auto_full/cookies.txt \
-b router_auto_full/cookies.txt \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/html/main.html" \
"http://$IP/adminLogin?loginparam=$PARAM" \
-o router_auto_full/out/login.txt \
2> router_auto_full/out/login_headers.txt


echo "=== LOGIN RESPONSE ==="
cat router_auto_full/out/login.txt


echo "=== COOKIES ==="
cat router_auto_full/cookies.txt


echo "=== 5 TEST CGI SESSION ==="

for F in sysinfo device_info lan wan internetconn
do

echo "---- $F ----"

curl -s \
-b router_auto_full/cookies.txt \
-H "X-Requested-With: XMLHttpRequest" \
"http://$IP/xml_action.cgi?method=get&module=duster&file=$F" \
-o "router_auto_full/out/$F.txt"

head -c 200 "router_auto_full/out/$F.txt"
echo

done


echo "=== DONE ==="
