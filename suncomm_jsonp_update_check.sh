#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

OUT="suncomm_jsonp_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

PARAM="{\"username\":\"$USER\",\"password\":\"$PASS\"}"

curl -s -G \
"http://$IP/adminLogin" \
--data-urlencode "loginparam=$PARAM" \
-o "$OUT/login.txt"

TOKEN=$(grep -o '<token>[^<]*' "$OUT/login.txt" | cut -d'>' -f2)

python3 - <<PY > "$OUT/auth.txt"
import hashlib
u="$USER"; p="$PASS"
realm="Highwmg"
nonce="718337c309eacc5dc1d2558936225417"
uri="/cgi/xml_action.cgi"
ha1=hashlib.md5(f"{u}:{realm}:{p}".encode()).hexdigest()
ha2=hashlib.md5(b"GET:/cgi/xml_action.cgi").hexdigest()
r=hashlib.md5(
f"{ha1}:{nonce}:00000001:abcdef1234567890:auth:{ha2}".encode()
).hexdigest()

print(f'Digest username="{u}", realm="{realm}", nonce="{nonce}", uri="{uri}", response="{r}", qop=auth, nc=00000001, cnonce="abcdef1234567890"')
PY

AUTH=$(cat "$OUT/auth.txt")

curl -s \
-H "Authorization: $AUTH" \
-H "Cookie: token=$TOKEN" \
-H "User-Agent: Mozilla/5.0" \
-H "Accept: */*" \
-G \
"http://$IP/cgi/xml_action.cgi" \
--data-urlencode "method=get" \
--data-urlencode "module=duster" \
--data-urlencode "file=checkNewVersion" \
--data-urlencode "callback=jsonp12345" \
-o "$OUT/result.txt"

echo "=== RESPONSE ==="
cat "$OUT/result.txt"

echo
echo "=== SAVED ==="
echo "$OUT"

