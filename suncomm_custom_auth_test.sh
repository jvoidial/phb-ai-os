#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=$1
PASS=$2

python3 - <<PY
import hashlib,random,time,requests

user="$USER"
passwd="$PASS"

realm=""
nonce=""

method="GET"
uri="/cgi/xml_action.cgi"

ha1=hashlib.md5(f"{user}:{realm}:{passwd}".encode()).hexdigest()
ha2=hashlib.md5(f"{method}:{uri}".encode()).hexdigest()

cnonce=hashlib.md5(str(time.time()).encode()).hexdigest()[:16]
nc="00000001"
qop="auth"

resp=hashlib.md5(
f"{ha1}:{nonce}:{nc}:{cnonce}:{qop}:{ha2}".encode()
).hexdigest()

auth=f'Digest username="{user}", realm="{realm}", nonce="{nonce}", uri="{uri}", response="{resp}", qop={qop}, nc={nc}, cnonce="{cnonce}"'

print(auth)

r=requests.get(
"http://192.168.0.1/cgi/xml_action.cgi?method=get&module=duster&file=checkNewVersion",
headers={"Authorization":auth}
)

print(r.status_code)
print(r.text[:500])
PY
