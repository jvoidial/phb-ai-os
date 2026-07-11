#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

REALM="Highwmg"
NONCE="718337c309eacc5dc1d2558936225417"
QOP="auth"
URI="/xml_action.cgi"

NC="00000001"
CNONCE=$(date +%s%N | md5sum | cut -c1-16)

HA1=$(echo -n "$USER:$REALM:$PASS" | md5sum | cut -d' ' -f1)
HA2=$(echo -n "GET:$URI" | md5sum | cut -d' ' -f1)

RESP=$(echo -n \
"$HA1:$NONCE:$NC:$CNONCE:$QOP:$HA2" \
| md5sum | cut -d' ' -f1)

AUTH="Digest username=\"$USER\", realm=\"$REALM\", nonce=\"$NONCE\", uri=\"$URI\", response=\"$RESP\", qop=$QOP, nc=$NC, cnonce=\"$CNONCE\""

curl --http1.0 --raw -s \
-H "Authorization: $AUTH" \
"http://$IP/xml_action.cgi?method=get&module=duster&file=checkNewVersion" \
-o checkNewVersion.bin

echo "=== RESULT ==="
ls -l checkNewVersion.bin
strings checkNewVersion.bin

