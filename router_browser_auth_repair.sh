#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=admin
PASS='REALPASSWORD'

mkdir -p repair_dump

echo "=== 1 MAIN PAGE ==="
curl -s \
"http://$IP/html/main.html" \
-o repair_dump/main.html

grep -n "adminLogin\|loginKey\|token\|xml_action" repair_dump/main.html | head


echo
echo "=== 2 LOGIN RAW POST STYLE ==="

LOGINPARAM=$(python3 - <<PY
import urllib.parse,json
print(urllib.parse.quote(json.dumps({
"username":"$USER",
"password":"$PASS"
})))
PY
)

echo "$LOGINPARAM"


curl -s -D repair_dump/login_headers.txt \
"http://$IP/adminLogin?loginparam=$LOGINPARAM" \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/html/main.html" \
-H "User-Agent: Mozilla/5.0" \
-o repair_dump/login_body.txt


cat repair_dump/login_body.txt


echo
echo "=== 3 TOKEN SEARCH ==="

grep -Rni "token\|loginkey\|loginKey" repair_dump


echo
echo "=== 4 TRY XML WITHOUT CGI PREFIX ==="

curl -v \
"http://$IP/xml_action.cgi?method=get&module=duster&file=sysinfo" \
-o repair_dump/sysinfo.txt \
2>repair_dump/xml_debug.txt

grep "< HTTP" repair_dump/xml_debug.txt

cat repair_dump/sysinfo.txt 2>/dev/null


echo DONE
