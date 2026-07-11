#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=admin
PASS='REALPASSWORD'

mkdir -p router_final/js router_final/out

echo "=== Download UI ==="

curl -s "http://$IP/html/main.html" \
-o router_final/main.html

grep -oE 'src="[^"]+\.js"' router_final/main.html |
cut -d'"' -f2 > router_final/js/list.txt


while read J
do
[ -z "$J" ] && continue
curl -s "http://$IP$J" \
-o "router_final/js/$(basename $J)"
done < router_final/js/list.txt


echo "=== Find auth code ==="

grep -Rni \
"getAuthHeader\|Authrealm\|Gnonce\|AuthQop\|nonce\|adminLogin\|loginparam" \
router_final/js \
> router_final/out/auth_map.txt


cat router_final/out/auth_map.txt


echo "=== Try browser login with JS values ==="

python3 - <<PY

import hashlib,re,glob,requests,json,secrets,time

IP="$IP"
USER="$USER"
PASS="$PASS"

files=glob.glob("router_final/js/*")

code=""

for f in files:
    code+=open(f,errors="ignore").read()+"\n"


def md5(x):
    return hashlib.md5(x.encode()).hexdigest()


realm=re.search(r'Authrealm\s*=\s*["\'](.*?)["\']',code)
qop=re.search(r'AuthQop\s*=\s*["\'](.*?)["\']',code)
nonce=re.search(r'Gnonce\s*=\s*["\'](.*?)["\']',code)

print("realm", realm.group(1) if realm else "NONE")
print("qop", qop.group(1) if qop else "NONE")
print("nonce", nonce.group(1) if nonce else "NONE")


print("=== Raw login ===")

r=requests.get(
f"http://{IP}/adminLogin",
params={
"loginparam":json.dumps({
"username":USER,
"password":PASS
})
},
headers={
"X-Requested-With":"XMLHttpRequest",
"Referer":f"http://{IP}/html/main.html",
"User-Agent":"Mozilla/5.0"
})

print(r.text)


print("=== CGI ===")

for f in ["sysinfo","device_info","basic_device_info","lan","wan"]:

 r=requests.get(
 f"http://{IP}/cgi/xml_action.cgi",
 params={
 "method":"get",
 "module":"duster",
 "file":f
 },
 headers={
 "X-Requested-With":"XMLHttpRequest",
 "Referer":f"http://{IP}/html/main.html",
 "User-Agent":"Mozilla/5.0"
 })

 print(f,r.status_code,r.text[:100])


PY

echo "=== DONE ==="
