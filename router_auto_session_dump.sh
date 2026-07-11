#!/data/data/com.termux/files/usr/bin/bash

IP="192.168.0.1"
USER="${1:-admin}"
PASS="$2"

OUT="auto_dump_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "=== 1 LOGIN ==="

LOGIN=$(curl -s \
"http://$IP/adminLogin?loginparam={\"username\":\"$USER\",\"password\":\"$PASS\"}")

echo "$LOGIN" | tee "$OUT/login.txt"

TOKEN=$(echo "$LOGIN" | sed -n 's/.*<token>\(.*\)<\/token>.*/\1/p')

if [ -z "$TOKEN" ]; then
 echo "NO TOKEN"
 exit 1
fi

echo "TOKEN=$TOKEN"


echo
echo "=== 2 GET DIGEST CHALLENGE ==="

CHAL=$(curl -s -i \
"http://$IP/cgi/xml_action.cgi" )

echo "$CHAL" | tee "$OUT/challenge.txt"

REALM=$(echo "$CHAL" | sed -n 's/.*realm="\([^"]*\)".*/\1/p')
NONCE=$(echo "$CHAL" | sed -n 's/.*nonce="\([^"]*\)".*/\1/p')
QOP=$(echo "$CHAL" | sed -n 's/.*qop="\([^"]*\)".*/\1/p')

echo "REALM=$REALM"
echo "NONCE=$NONCE"
echo "QOP=$QOP"


if [ -z "$NONCE" ]; then
 echo "No nonce - router uses internal digest mode"
 exit 1
fi


URI="/cgi/xml_action.cgi"
METHOD="GET"
NC="00000001"

CNONCE=$(echo -n "$(date +%s%N)" | md5sum | cut -c1-16)

HA1=$(echo -n \
"$USER:$REALM:$PASS" \
| md5sum | cut -d' ' -f1)

HA2=$(echo -n \
"$METHOD:$URI" \
| md5sum | cut -d' ' -f1)

RESP=$(echo -n \
"$HA1:$NONCE:$NC:$CNONCE:$QOP:$HA2" \
| md5sum | cut -d' ' -f1)


AUTH="Digest username=\"$USER\", realm=\"$REALM\", nonce=\"$NONCE\", uri=\"$URI\", response=\"$RESP\", qop=$QOP, nc=$NC, cnonce=\"$CNONCE\""


echo
echo "=== AUTH ==="
echo "$AUTH" > "$OUT/auth.txt"


echo
echo "=== SYSINFO ==="

curl -s \
"http://$IP/xml_action.cgi?method=get&module=duster&file=sysinfo" \
-H "Authorization: $AUTH" \
-b "token=$TOKEN" | tee "$OUT/sysinfo.txt"


echo
echo "=== WAN ==="

curl -s \
"http://$IP/xml_action.cgi?method=get&module=duster&file=wan" \
-H "Authorization: $AUTH" \
-b "token=$TOKEN" | tee "$OUT/wan.txt"


echo
echo "DONE $OUT"

