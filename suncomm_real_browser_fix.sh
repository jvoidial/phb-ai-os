#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

OUT="suncomm_real_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "=== LOGIN TOKEN ==="

PARAM="{\"username\":\"$USER\",\"password\":\"$PASS\"}"

curl -s -G \
"http://$IP/adminLogin" \
--data-urlencode "loginparam=$PARAM" \
-o "$OUT/login.txt"

cat "$OUT/login.txt"

TOKEN=$(grep -o '<token>[^<]*' "$OUT/login.txt" | cut -d'>' -f2)

echo
echo "TOKEN=$TOKEN"


echo
echo "=== BUILD BROWSER DIGEST ==="

python3 - <<PY > "$OUT/auth.txt"
import hashlib

u="$USER"
p="$PASS"

realm="Highwmg"
nonce="718337c309eacc5dc1d2558936225417"
uri="/cgi/xml_action.cgi"
method="GET"
nc="00000001"
cnonce="abcdef1234567890"
qop="auth"

ha1=hashlib.md5(f"{u}:{realm}:{p}".encode()).hexdigest()
ha2=hashlib.md5(f"{method}:{uri}".encode()).hexdigest()

resp=hashlib.md5(
f"{ha1}:{nonce}:{nc}:{cnonce}:{qop}:{ha2}".encode()
).hexdigest()

print(
f'Digest username="{u}", realm="{realm}", nonce="{nonce}", uri="{uri}", response="{resp}", qop={qop}, nc={nc}, cnonce="{cnonce}"'
)
PY


AUTH=$(cat "$OUT/auth.txt")

cat "$OUT/auth.txt"


echo
echo "=== CHECK VERSION ==="

curl -s \
-H "Authorization: $AUTH" \
-H "Cookie: token=$TOKEN" \
"http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=checkNewVersion" \
-o "$OUT/check.xml"


echo
echo "=== RAW ==="

cat "$OUT/check.xml" 2>/dev/null || echo "empty"


echo
echo "=== UPDATE DATA ==="

grep -iE "version|download|url|sha|firmware|state" \
"$OUT/check.xml" 2>/dev/null || true


echo
echo "DONE $OUT"

