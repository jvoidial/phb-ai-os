#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

OUT="suncomm_browser_fix_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "=== GET JS ==="

curl -s "http://$IP/js/ajax_calls.js" -o "$OUT/ajax_calls.js"
curl -s "http://$IP/js/settings.js" -o "$OUT/settings.js"

echo "=== Build Digest ==="

python3 <<PY > "$OUT/digest_header.txt"
import hashlib,random

u="$USER"
p="$PASS"
realm="Highwmg"
nonce="718337c309eacc5dc1d2558936225417"
uri="/xml_action.cgi"

method="GET"

ha1=hashlib.md5(f"{u}:{realm}:{p}".encode()).hexdigest()
ha2=hashlib.md5(f"{method}:{uri}".encode()).hexdigest()

nc="00000001"
cnonce="abcdef1234567890"
qop="auth"

resp=hashlib.md5(
f"{ha1}:{nonce}:{nc}:{cnonce}:{qop}:{ha2}".encode()
).hexdigest()

print(
f'Digest username="{u}", realm="{realm}", nonce="{nonce}", '
f'uri="{uri}", response="{resp}", qop={qop}, '
f'nc={nc}, cnonce="{cnonce}"'
)
PY

AUTH=$(cat "$OUT/digest_header.txt")

echo "$AUTH"


echo "=== CHECK UPDATE ==="

curl --http1.0 \
-H "Authorization: $AUTH" \
"http://$IP/xml_action.cgi?method=get&module=duster&file=checkNewVersion" \
-o "$OUT/check.xml" \
-v 2>"$OUT/debug.txt"


echo "=== RAW ==="
cat "$OUT/check.xml"


echo "=== PARSE ==="

grep -iE "newVersion|downloadAddr|sha256|version" "$OUT/check.xml"


echo "=== DONE ==="
echo "$OUT"

