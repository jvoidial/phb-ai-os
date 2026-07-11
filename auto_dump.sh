#!/bin/sh

ROUTER="192.168.0.1"
USER="admin"
PASS="REALPASSWORD"

echo "[1] Getting token..."

TOKEN=$(curl -s \
"http://$ROUTER/adminLogin" \
-G \
--data-urlencode "loginparam={\"username\":\"$USER\",\"password\":\"$PASS\"}" \
| sed -n 's/.*<token>\(.*\)<\/token>.*/\1/p')

echo "TOKEN=$TOKEN"

if [ -z "$TOKEN" ]; then
    echo "No token received"
    exit 1
fi

echo "[2] Getting Digest nonce..."

CHAL=$(curl -si \
"http://$ROUTER/xml_action.cgi?method=get&module=duster&file=wan" \
| grep -i "WWW-Authenticate")

echo "$CHAL"

NONCE=$(echo "$CHAL" | sed -n 's/.*nonce="\([^"]*\)".*/\1/p')
REALM=$(echo "$CHAL" | sed -n 's/.*realm="\([^"]*\)".*/\1/p')

echo "realm=$REALM"
echo "nonce=$NONCE"

echo "[3] Building Digest..."

NC="00000001"
CNONCE=$(date +%s)

HA1=$(printf "%s:%s:%s" "$USER" "$REALM" "$PASS" | md5sum | cut -d' ' -f1)
HA2=$(printf "GET:/xml_action.cgi" | md5sum | cut -d' ' -f1)

RESP=$(printf "%s:%s:%s:%s:%s:%s" \
"$HA1" "$NONCE" "$NC" "$CNONCE" "auth" "$HA2" \
| md5sum | cut -d' ' -f1)

AUTH="Digest username=\"$USER\", realm=\"$REALM\", nonce=\"$NONCE\", uri=\"/xml_action.cgi\", response=\"$RESP\", qop=auth, nc=$NC, cnonce=\"$CNONCE\""

echo "[4] Requesting WAN XML..."

curl -v \
-H "Authorization: $AUTH" \
-b "token=$TOKEN" \
-H "Accept: application/xml,text/xml,*/*" \
"http://$ROUTER/xml_action.cgi?method=get&module=duster&file=wan" \
--http1.0 \
--raw \
-o wan.raw

echo "[5] Result:"
ls -l wan.raw
file wan.raw
echo
xxd wan.raw | head -40
