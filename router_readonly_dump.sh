#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=admin
PASS="$1"
TOKEN=$(grep -o "<token>[^<]*" login.txt | cut -d">" -f2)

REALM="Highwmg"
NONCE="718337c309eacc5dc1d2558936225417"
QOP="auth"

URI="/cgi/xml_action.cgi"
METHOD="GET"

CNONCE=$(echo -n "$(date +%s)" | md5sum | cut -c1-16)
NC="00000001"

HA1=$(echo -n "$USER:$REALM:$PASS" | md5sum | cut -d' ' -f1)
HA2=$(echo -n "$METHOD:$URI" | md5sum | cut -d' ' -f1)

RESP=$(echo -n "$HA1:$NONCE:$NC:$CNONCE:$QOP:$HA2" | md5sum | cut -d' ' -f1)

AUTH="Digest username=\"$USER\", realm=\"$REALM\", nonce=\"$NONCE\", uri=\"$URI\", response=\"$RESP\", qop=$QOP, nc=$NC, cnonce=\"$CNONCE\""

echo "=== TOKEN ==="
echo "$TOKEN"

echo
echo "=== SYSINFO ==="

curl -s \
"http://$IP/xml_action.cgi?method=get&module=duster&file=sysinfo" \
-H "Authorization: $AUTH" \
-b "token=$TOKEN"

echo

echo "=== WAN ==="

curl -s \
"http://$IP/xml_action.cgi?method=get&module=duster&file=wan" \
-H "Authorization: $AUTH" \
-b "token=$TOKEN"

