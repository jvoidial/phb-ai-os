import socket,ssl,time,hashlib,re

IP="192.168.0.1"
USER="admin"
PASS="REALPASSWORD"
TOKEN="glFbnWYH1offS0Zf0NgbRKCwZnHUSly8"

realm="Highwmg"
nonce="718337c309eacc5dc1d2558936225417"

uri="/cgi/xml_action.cgi"
nc="00000001"
cnonce="1234567890abcdef"
qop="auth"

ha1=hashlib.md5(f"{USER}:{realm}:{PASS}".encode()).hexdigest()
ha2=hashlib.md5(f"GET:{uri}".encode()).hexdigest()

resp=hashlib.md5(
f"{ha1}:{nonce}:{nc}:{cnonce}:{qop}:{ha2}".encode()
).hexdigest()

auth=f'''Digest username="{USER}", realm="{realm}", nonce="{nonce}", uri="{uri}", response="{resp}", qop={qop}, nc={nc}, cnonce="{cnonce}"'''

req=f"""GET /xml_action.cgi?method=get&module=duster&file=wan HTTP/1.1
Host: {IP}
User-Agent: Mozilla/5.0
Accept: */*
Accept-Language: en-US,en;q=0.9
Accept-Encoding: identity
Connection: keep-alive
Cookie: token={TOKEN}
X-Requested-With: XMLHttpRequest
Referer: http://{IP}/html/main.html
Authorization: {auth}

"""

s=socket.socket()
s.settimeout(5)
s.connect((IP,80))
s.send(req.replace("\n","\r\n").encode())

time.sleep(1)

data=b""

while True:
    try:
        chunk=s.recv(4096)
        if not chunk:
            break
        data+=chunk
    except:
        break

open("browser_raw.bin","wb").write(data)

print("RECV",len(data))
print(data[:300].decode(errors="ignore"))

print("HEX")
print(data.hex())

