#!/data/data/com.termux/files/usr/bin/python3

import requests
import os
import time

IP="192.168.0.1"
USER="admin"
PASS="REALPASSWORD"

out="digest_dump"
os.makedirs(out, exist_ok=True)

s=requests.Session()

files=[
"sysinfo",
"internetconn",
"lan",
"dashboard",
"battery_level",
"device_management_all"
]

print("[1] Login")

r=s.get(
f"http://{IP}/adminLogin",
params={
"loginparam":
'{"username":"%s","password":"%s"}'%(USER,PASS)
},
headers={
"X-Requested-With":"XMLHttpRequest"
}
)

print(r.text)

print("[2] Digest pull")

for f in files:

    url=f"http://{IP}/cgi/xml_action.cgi"

    print("====",f,"====")

    r=s.get(
        url,
        params={
        "method":"get",
        "module":"duster",
        "file":f+str(int(time.time()*1000))
        },
        auth=requests.auth.HTTPDigestAuth(USER,PASS),
        headers={
        "X-Requested-With":"XMLHttpRequest",
        "Referer":f"http://{IP}/html/main.html"
        }
    )

    print("STATUS",r.status_code)
    print("LEN",len(r.content))

    open(
    f"{out}/{f}.bin",
    "wb"
    ).write(r.content)

print("DONE")
