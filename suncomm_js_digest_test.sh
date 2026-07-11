#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

python3 - <<PY > auth.txt
import hashlib

user="$USER"
pw="$PASS"

realm="Highwmg"
nonce="718337c309eacc5dc1d2558936225417"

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

AUTH=$(cat auth.txt)

echo "$AUTH"

curl -i --http1.0 \
-H "Authorization: $AUTH" \
"http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=checkNewVersion"

