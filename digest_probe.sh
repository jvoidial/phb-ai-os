#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=admin
PASS='REALPASSWORD'

echo "=== GET CGI CHALLENGE ==="

curl -s -D digest_headers.txt \
-o /dev/null \
"http://$IP/cgi/xml_action.cgi"

cat digest_headers.txt

REALM=$(grep -i www-authenticate digest_headers.txt | sed -n 's/.*realm="\([^"]*\)".*/\1/p')
NONCE=$(grep -i www-authenticate digest_headers.txt | sed -n 's/.*nonce="\([^"]*\)".*/\1/p')
QOP=$(grep -i www-authenticate digest_headers.txt | sed -n 's/.*qop="\([^"]*\)".*/\1/p')

echo
echo "REALM=$REALM"
echo "NONCE=$NONCE"
echo "QOP=$QOP"

if [ -z "$REALM" ]; then
 echo "No digest challenge"
 exit
fi

NC=00000001
CNONCE=$(echo test123 | md5sum | cut -c1-16)

HA1=$(printf "%s:%s:%s" \
"$USER" "$REALM" "$PASS" | md5sum | cut -d' ' -f1)

HA2=$(printf "GET:/cgi/xml_action.cgi" | md5sum | cut -d' ' -f1)

RESP=$(printf "%s:%s:%s:%s:%s:%s" \
"$HA1" "$NONCE" "$NC" "$CNONCE" "$QOP" "$HA2" \
| md5sum | cut -d' ' -f1)

AUTH="Digest username=\"$USER\", realm=\"$REALM\", nonce=\"$NONCE\", uri=\"/cgi/xml_action.cgi\", response=\"$RESP\", qop=$QOP, nc=$NC, cnonce=\"$CNONCE\""

echo
echo "=== AUTH TRY ==="

curl -v \
-H "Authorization: $AUTH" \
"http://$IP/cgi/xml_action.cgi"

