#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=admin
PASS='REALPASSWORD'

mkdir -p recover

echo "[1] Browser style login"

JSON=$(python3 - <<PY
import urllib.parse,json
print(urllib.parse.quote(json.dumps({
"username":"$USER",
"password":"$PASS"
})))
PY
)

echo "LOGIN PARAM:"
echo "$JSON"

curl -s \
"http://$IP/adminLogin?loginparam=$JSON" \
-H "User-Agent: Mozilla/5.0" \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/html/main.html" \
-H "Accept: */*" \
-o recover/login.txt


cat recover/login.txt

TOKEN=$(grep -o '<token>[^<]*' recover/login.txt | sed 's/<token>//')

echo
echo "TOKEN=$TOKEN"

if [ -z "$TOKEN" ]; then
 echo "NO TOKEN - login rejected"
 exit 1
fi


echo "[2] Pull router data"

for F in sysinfo wan lan internetconn dashboard device_management_all battery_level
do

echo "==== $F ===="

curl \
--digest \
-u "$USER:$PASS" \
-H "Cookie: token=$TOKEN" \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/html/main.html" \
-H "User-Agent: Mozilla/5.0" \
"http://$IP/xml_action.cgi?method=get&module=duster&file=$F" \
-o "recover/$F.bin" \
-s

ls -l "recover/$F.bin"

done

echo DONE
