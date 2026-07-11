#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER="$1"
PASS="$2"

REALM="Highwmg"
NONCE="718337c309eacc5dc1d2558936225417"
QOP="auth"
URI="/cgi/xml_action.cgi"

OUT="router_dump_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "=== LOGIN TOKEN ==="

LOGIN=$(curl -s \
"http://$IP/adminLogin?loginparam={\"username\":\"$USER\",\"password\":\"$PASS\"}")

echo "$LOGIN" | tee "$OUT/login.txt"

TOKEN=$(echo "$LOGIN" | grep -o "<token>[^<]*" | cut -d">" -f2)

echo
echo "TOKEN=$TOKEN"

if [ -z "$TOKEN" ]; then
 echo "No token"
 exit
fi


digest(){

METHOD="$1"
FILE="$2"

NC="00000001"

CNONCE=$(echo -n "$(date +%s%N)" | md5sum | cut -c1-16)

HA1=$(echo -n "$USER:$REALM:$PASS" | md5sum | cut -d' ' -f1)

HA2=$(echo -n "$METHOD:$URI" | md5sum | cut -d' ' -f1)

RESP=$(echo -n \
"$HA1:$NONCE:$NC:$CNONCE:$QOP:$HA2" \
| md5sum | cut -d' ' -f1)

echo "Digest username=\"$USER\", realm=\"$REALM\", nonce=\"$NONCE\", uri=\"$URI\", response=\"$RESP\", qop=$QOP, nc=$NC, cnonce=\"$CNONCE\""

}


AUTH=$(digest GET)

echo
echo "=== SYSINFO ==="

curl -s \
"http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=sysinfo" \
-H "Authorization: $AUTH" \
-b "token=$TOKEN" \
| tee "$OUT/sysinfo.xml"


echo
echo "=== WAN ==="

curl -s \
"http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=wan" \
-H "Authorization: $AUTH" \
-b "token=$TOKEN" \
| tee "$OUT/wan.xml"


echo
echo "=== WIFI ==="

curl -s \
"http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=wifi" \
-H "Authorization: $AUTH" \
-b "token=$TOKEN" \
| tee "$OUT/wifi.xml"


echo
echo "DONE $OUT"

