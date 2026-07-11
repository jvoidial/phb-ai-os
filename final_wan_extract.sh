#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=admin
PASS=REALPASSWORD

mkdir -p final_wan
rm -f final_wan/*

echo "[1] Login"

curl -s \
-H "Content-Type: application/x-www-form-urlencoded" \
--data-urlencode "loginparam={\"username\":\"$USER\",\"password\":\"$PASS\"}" \
http://$IP/adminLogin \
-o final_wan/login.txt


TOKEN=$(grep -o "<token>[^<]*" final_wan/login.txt | sed 's/<token>//')

echo "TOKEN=$TOKEN"


echo "[2] Python raw digest request with stream disabled"

python3 - <<PY
import requests,time

ip="$IP"
user="$USER"
pw="$PASS"
token="$TOKEN"

url=f"http://{ip}/xml_action.cgi?method=get&module=duster&file=wan{int(time.time()*1000)}"

s=requests.Session()
s.cookies.set("token",token)

r=s.get(
 url,
 auth=requests.auth.HTTPDigestAuth(user,pw),
 headers={
  "X-Requested-With":"XMLHttpRequest",
  "Referer":f"http://{ip}/html/main.html",
  "Accept":"application/xml,text/xml,*/*",
  "Connection":"keep-alive"
 },
 stream=True
)

print("STATUS",r.status_code)
print(r.headers)

data=b""

try:
    for chunk in r.raw.stream(1024,decode_content=False):
        data+=chunk
except Exception as e:
    print("stream end:",e)

print("GOT",len(data))

open("final_wan/wan.bin","wb").write(data)

PY


echo "[3] Check"

ls -lh final_wan/wan.bin

echo "HEX"
xxd final_wan/wan.bin | head -50

echo "TEXT"
strings final_wan/wan.bin

