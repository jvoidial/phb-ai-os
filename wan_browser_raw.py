#!/usr/bin/env python3
import socket, hashlib, os, re, time

IP="192.168.0.1"
USER="admin"
PASS="REALPASSWORD"

os.makedirs("wan_fix",exist_ok=True)

# login
s=socket.socket()
s.connect((IP,80))

body=f'loginparam={{"username":"{USER}","password":"{PASS}"}}'

req=f"""POST /adminLogin HTTP/1.1
Host: {IP}
Content-Type: application/x-www-form-urlencoded; charset=UTF-8
Content-Length: {len(body)}
Connection: keep-alive

{body}"""

s.send(req.replace("\n","\r\n").encode())

data=b""
while True:
    x=s.recv(4096)
    if not x: break
    data+=x

open("wan_fix/login.raw","wb").write(data)

m=re.search(b"<token>(.*?)</token>",data)
token=m.group(1).decode() if m else ""

print("TOKEN",token)

# digest known from router JS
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

auth=(
f'Digest username="{USER}", realm="{realm}", '
f'nonce="{nonce}", uri="{uri}", response="{resp}", '
f'qop={qop}, nc={nc}, cnonce="{cnonce}"'
)

print("AUTH BUILT")

# raw WAN pull
s=socket.socket()
s.connect((IP,80))

req=f"""GET /cgi/xml_action.cgi?method=get&module=duster&file=wan HTTP/1.1
Host: {IP}
Authorization: {auth}
Cookie: token={token}
X-Requested-With: XMLHttpRequest
Referer: http://{IP}/html/main.html
Accept: application/xml,text/xml,*/*
Connection: close

"""

s.send(req.replace("\n","\r\n").encode())

data=b""

while True:
    try:
        x=s.recv(8192)
        if not x:
            break
        data+=x
    except:
        break

open("wan_fix/full_response.raw","wb").write(data)

head,sep,body=data.partition(b"\r\n\r\n")

print(head.decode(errors="ignore"))
print("TOTAL",len(data),"BODY",len(body))

open("wan_fix/wan.xml","wb").write(body)

print("DONE")
