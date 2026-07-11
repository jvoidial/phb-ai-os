#!/data/data/com.termux/files/usr/bin/bash

IP=${IP:-192.168.0.1}
USER=$1
PASS=$2

OUT="suncomm_auto_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"

echo "=== SUNCOMM AUTO FINDER/FIXER ==="

echo "[1] Pull JS"
curl -s http://$IP/js/ajax_calls.js -o $OUT/ajax_calls.js
curl -s http://$IP/js/settings.js -o $OUT/settings.js

grep -nE "getAuthHeader|checkNewVersion|onlineUpdate|downloadAddr|sha256sum" \
$OUT/*.js > $OUT/findings.txt

cat $OUT/findings.txt


echo "[2] Login session"

curl -s \
-c $OUT/cookies.txt \
-d "postlogin={username:$USER,password:$PASS}" \
"http://$IP/login.cgi" \
-o $OUT/login.txt

cat $OUT/login.txt


TOKEN=$(grep -o '<token>[^<]*' $OUT/login.txt | cut -d'>' -f2)

echo "TOKEN=$TOKEN"


echo "[3] Build Digest"

python3 - <<PY > $OUT/auth.txt
import hashlib,random,time

u="$USER"
p="$PASS"

realm="Highwmg"
nonce="718337c309eacc5dc1d2558936225417"

uri="/cgi/xml_action.cgi"
method="GET"

nc="00000001"
cnonce="abcdef1234567890"
qop="auth"

ha1=hashlib.md5(
f"{u}:{realm}:{p}".encode()
).hexdigest()

ha2=hashlib.md5(
f"{method}:{uri}".encode()
).hexdigest()

r=hashlib.md5(
f"{ha1}:{nonce}:{nc}:{cnonce}:{qop}:{ha2}".encode()
).hexdigest()

print(
f'Digest username="{u}", realm="{realm}", nonce="{nonce}", uri="{uri}", response="{r}", qop={qop}, nc={nc}, cnonce="{cnonce}"'
)
PY

AUTH=$(cat $OUT/auth.txt)

cat $OUT/auth.txt


echo "[4] Check firmware"

curl -s \
-b $OUT/cookies.txt \
-H "Authorization: $AUTH" \
"http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=checkNewVersion" \
-o $OUT/check.xml


echo "=== RESULT ==="

cat $OUT/check.xml

echo

grep -iE \
"version|download|url|sha|firmware|state" \
$OUT/check.xml || true


echo "[5] Done"
echo "$OUT"

