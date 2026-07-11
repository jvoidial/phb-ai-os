#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=admin
PASS='REALPASSWORD'

mkdir -p browser_dump

echo "[1] Login"

LOGIN=$(curl -s \
"http://$IP/adminLogin?loginparam={\"username\":\"$USER\",\"password\":\"$PASS\"}" \
-H "X-Requested-With: XMLHttpRequest")

TOKEN=$(echo "$LOGIN" | grep -o '<token>[^<]*' | sed 's/<token>//')

echo "TOKEN=$TOKEN"

echo "[2] Get XML like browser"

# Get digest challenge
curl -s -D headers.txt \
"http://$IP/cgi/xml_action.cgi" \
-o /dev/null

REALM=$(grep -i "realm=" headers.txt | sed 's/.*realm="\([^"]*\)".*/\1/')
NONCE=$(grep -i "nonce=" headers.txt | sed 's/.*nonce="\([^"]*\)".*/\1/')

echo "REALM=$REALM"
echo "NONCE=$NONCE"


for F in sysinfo internetconn lan dashboard battery_level device_management_all
do

echo "==== $F ===="

URI="/cgi/xml_action.cgi"
METHOD="GET"

HA1=$(echo -n "$USER:$REALM:$PASS" | md5sum | cut -d' ' -f1)
HA2=$(echo -n "$METHOD:$URI" | md5sum | cut -d' ' -f1)

NC="00000001"
CNONCE=$(date +%s | md5sum | cut -c1-16)
QOP="auth"

RESP=$(echo -n "$HA1:$NONCE:$NC:$CNONCE:$QOP:$HA2" | md5sum | cut -d' ' -f1)

AUTH="Digest username=\"$USER\", realm=\"$REALM\", nonce=\"$NONCE\", uri=\"$URI\", response=\"$RESP\", qop=$QOP, nc=$NC, cnonce=\"$CNONCE\""


curl \
--http1.0 \
-H "Authorization: $AUTH" \
-H "Cookie: token=$TOKEN" \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/html/main.html" \
-H "Accept: */*" \
-H "Connection: close" \
--ignore-content-length \
--raw \
"http://$IP/xml_action.cgi?method=get&file=$F" \
-o "browser_dump/$F.raw"


echo "SIZE $(wc -c < browser_dump/$F.raw)"
strings browser_dump/$F.raw | head

done

echo DONE
