#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=admin
PASS=REALPASSWORD
TOKEN="glFbnWYH1offS0Zf0NgbRKCwZnHUSly8"

cat > wan_pull.py <<PY
import socket,hashlib,time

IP="$IP"
USER="$USER"
PASS="$PASS"
TOKEN="$TOKEN"

realm="Highwmg"
nonce="718337c309eacc5dc1d2558936225417"

uri="/cgi/xml_action.cgi"

nc="00000001"
cnonce="abcdef1234567890"
qop="auth"

ha1=hashlib.md5(
f"{USER}:{realm}:{PASS}".encode()
).hexdigest()

ha2=hashlib.md5(
f"GET:{uri}".encode()
).hexdigest()

resp=hashlib.md5(
f"{ha1}:{nonce}:{nc}:{cnonce}:{qop}:{ha2}".encode()
).hexdigest()


auth=f'Digest username="{USER}", realm="{realm}", nonce="{nonce}", uri="{uri}", response="{resp}", qop={qop}, nc={nc}, cnonce="{cnonce}"'


req=f"""GET /xml_action.cgi?method=get&module=duster&file=wan HTTP/1.1
Host: {IP}
User-Agent: Mozilla/5.0
Accept: */*
Connection: close
Cookie: token={TOKEN}
Authorization: {auth}
X-Requested-With: XMLHttpRequest
Referer: http://{IP}/html/main.html

"""

s=socket.socket()
s.settimeout(15)
s.connect((IP,80))
s.send(req.replace("\n","\r\n").encode())

data=b""

while True:
    try:
        chunk=s.recv(8192)
        print("chunk",len(chunk))
        if not chunk:
            break
        data+=chunk
    except Exception as e:
        print(e)
        break


open("WAN_FULL.raw","wb").write(data)

print("TOTAL",len(data))

body=data.split(b"\r\n\r\n",1)

if len(body)==2:
    open("WAN_BODY.bin","wb").write(body[1])
    print("BODY",len(body[1]))

PY

python3 wan_pull.py

ls -lh WAN*
strings WAN_BODY.bin 2>/dev/null
