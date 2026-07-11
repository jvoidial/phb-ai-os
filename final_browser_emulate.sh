#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=admin
PASS=REALPASSWORD

mkdir -p final
rm -f final/*

echo "[1] Login"

LOGIN=$(curl -s \
-X POST \
-H "Content-Type: application/x-www-form-urlencoded; charset=UTF-8" \
--data-urlencode "loginparam={\"username\":\"$USER\",\"password\":\"$PASS\"}" \
"http://$IP/adminLogin")

echo "$LOGIN" > final/login.txt

TOKEN=$(echo "$LOGIN" | sed -n 's/.*<token>\(.*\)<\/token>.*/\1/p')

echo "TOKEN=$TOKEN"


echo "[2] Get digest challenge"

curl -s --http1.0 \
-D final/challenge.txt \
"http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=wan" \
-o /dev/null

cat final/challenge.txt


NONCE=$(grep -i WWW final/challenge.txt | sed 's/.*nonce="\([^"]*\)".*/\1/')
REALM=$(grep -i WWW final/challenge.txt | sed 's/.*realm="\([^"]*\)".*/\1/')

echo "realm=$REALM"
echo "nonce=$NONCE"


echo "[3] Build auth"

AUTH=$(python3 digest.py \
"$USER" \
"$PASS" \
GET \
"/cgi/xml_action.cgi" \
"$REALM" \
"$NONCE")

echo "$AUTH" > final/auth.txt


echo "[4] Browser style WAN"

curl -v \
-H "Authorization: $AUTH" \
-H "Cookie: token=$TOKEN" \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/" \
-H "Accept: application/xml,text/xml,*/*" \
"http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=wan" \
-o final/wan.xml


echo "===== RESULT ====="

ls -lh final

file final/wan.xml 2>/dev/null
strings final/wan.xml 2>/dev/null | head -100

