import hashlib,random,time,socket,re

IP="192.168.0.1"
USER="admin"
PASS="REALPASSWORD"

def md5(x):
    return hashlib.md5(x.encode()).hexdigest()

def get(path):

    s=socket.socket()
    s.connect((IP,80))

    req=f"GET {path} HTTP/1.1\r\nHost: {IP}\r\nConnection: close\r\n\r\n"
    s.send(req.encode())

    data=b""
    while True:
        x=s.recv(4096)
        if not x: break
        data+=x

    text=data.decode(errors="ignore")

    print(text[:300])

    m=re.search(
    r'realm="([^"]+)".*?nonce="([^"]+)".*?qop="([^"]+)"',
    text,
    re.S)

    if not m:
        print("No digest challenge")
        return

    realm,nonce,qop=m.groups()

    uri=path

    nc="00000001"
    cnonce=md5(str(time.time()))[:16]

    ha1=md5(f"{USER}:{realm}:{PASS}")
    ha2=md5(f"GET:{uri}")

    response=md5(
    f"{ha1}:{nonce}:{nc}:{cnonce}:{qop}:{ha2}"
    )

    auth=(
    f'Digest username="{USER}", realm="{realm}", '
    f'nonce="{nonce}", uri="{uri}", '
    f'response="{response}", qop={qop}, '
    f'nc={nc}, cnonce="{cnonce}"'
    )

    s=socket.socket()
    s.connect((IP,80))

    req=f"""GET {uri} HTTP/1.1
Host: {IP}
Authorization: {auth}
Connection: close

"""

    s.send(req.encode())

    out=b""
    while True:
        x=s.recv(4096)
        if not x: break
        out+=x

    print("\n=== RESULT ===")
    print(out.decode(errors="ignore")[:1000])


files=[
"sysinfo",
"device_info",
"basic_device_info",
"checkNewVersion",
"lan",
"wan",
"internetconn"
]

for f in files:
    print("\n====",f,"====")
    get("/cgi/xml_action.cgi?method=get&module=duster&file="+f)

