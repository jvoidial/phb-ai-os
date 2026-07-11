#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

OUT="suncomm_v2_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "=== PULL JS ==="

curl -s http://$IP/js/ajax_calls.js \
-o "$OUT/ajax_calls.js"

grep -n "function getAuthHeader" "$OUT/ajax_calls.js"

echo
echo "=== GET NONCE ==="

curl -s -D "$OUT/head.txt" \
"http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=checkNewVersion" \
-o "$OUT/body.txt"

cat "$OUT/head.txt"

NONCE=$(grep -i nonce "$OUT/head.txt" | sed -n 's/.*nonce="\([^"]*\)".*/\1/p')
REALM=$(grep -i realm "$OUT/head.txt" | sed -n 's/.*realm="\([^"]*\)".*/\1/p')

if [ -z "$REALM" ]; then
REALM="Highwmg"
fi

echo "REALM=$REALM"
echo "NONCE=$NONCE"

echo
echo "=== BUILD JS DIGEST ==="

python3 - <<PY > "$OUT/auth.txt"
import hashlib,random,time

user="$USER"
pw="$PASS"
realm="$REALM"
nonce="$NONCE"

method="GET"
uri="/cgi/xml_action.cgi"
qop="auth"
nc="00000001"
cnonce="abcdef1234567890"

ha1=hashlib.md5(
f"{user}:{realm}:{pw}".encode()
).hexdigest()

ha2=hashlib.md5(
f"{method}:{uri}".encode()
).hexdigest()

resp=hashlib.md5(
f"{ha1}:{nonce}:{nc}:{cnonce}:{qop}:{ha2}".encode()
).hexdigest()

print(
f'Digest username="{user}", realm="{realm}", nonce="{nonce}", uri="{uri}", response="{resp}", qop={qop}, nc={nc}, cnonce="{cnonce}"'
)
PY

cat "$OUT/auth.txt"

echo
echo "=== REQUEST CHECK VERSION ==="

AUTH=$(cat "$OUT/auth.txt")

curl -s \
-H "Authorization: $AUTH" \
"http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=checkNewVersion" \
-o "$OUT/version.xml"

echo
echo "=== RESPONSE ==="

cat "$OUT/version.xml"

echo
echo "=== FIND ==="

grep -iE \
"version|downloadAddr|url|sha256|firmware|state" \
"$OUT/version.xml"

echo
echo "Saved $OUT"

