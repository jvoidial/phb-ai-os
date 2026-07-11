#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=admin
PASS='REALPASSWORD'

mkdir -p manual_dump

echo "[1] Capture challenge"

python3 - <<PY > manual_dump/challenge.txt
import socket

s=socket.socket()
s.connect(("$IP",80))

req=b"GET /cgi/xml_action.cgi?method=get&module=duster&file=sysinfo HTTP/1.1\r\nHost: $IP\r\nConnection: close\r\n\r\n"

s.send(req)

data=b""
while True:
    x=s.recv(4096)
    if not x:
        break
    data+=x

print(data.decode(errors="ignore"))
PY


cat manual_dump/challenge.txt


REALM=$(grep -o 'realm="[^"]*"' manual_dump/challenge.txt | cut -d'"' -f2)
NONCE=$(grep -o 'nonce="[^"]*"' manual_dump/challenge.txt | cut -d'"' -f2)
QOP=$(grep -o 'qop="[^"]*"' manual_dump/challenge.txt | cut -d'"' -f2)


echo
echo "REALM=$REALM"
echo "NONCE=$NONCE"
echo "QOP=$QOP"


if [ -z "$NONCE" ]; then
 echo "NO NONCE"
 exit
fi


for F in sysinfo internetconn lan dashboard battery_level device_management_all device_info checkNewVersion
do

echo "==== $F ===="


python3 - <<PY
import hashlib,requests,time

user="$USER"
pw="$PASS"
realm="$REALM"
nonce="$NONCE"

uri="/cgi/xml_action.cgi"

nc="00000001"
cnonce="abcdef1234567890"

ha1=hashlib.md5(
(f"{user}:{realm}:{pw}").encode()
).hexdigest()

ha2=hashlib.md5(
(f"GET:{uri}").encode()
).hexdigest()

resp=hashlib.md5(
(f"{ha1}:{nonce}:{nc}:{cnonce}:auth:{ha2}").encode()
).hexdigest()


auth=(
'Digest username="'+user+
'", realm="'+realm+
'", nonce="'+nonce+
'", uri="'+uri+
'", response="'+resp+
'", qop=auth, nc='+nc+
', cnonce="'+cnonce+'"'
)

url="http://$IP/xml_action.cgi?method=get&module=duster&file=$F"+str(int(time.time()*1000))


r=requests.get(
url,
headers={
"Authorization":auth,
"X-Requested-With":"XMLHttpRequest",
"Referer":"http://$IP/html/main.html",
"User-Agent":"Mozilla/5.0"
},
timeout=5
)

print("STATUS",r.status_code)
print("LEN",len(r.content))

open("manual_dump/$F.raw","wb").write(r.content)

PY

done


echo DONE
