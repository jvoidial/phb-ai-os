#!/usr/bin/env python3

import hashlib
import os
import re
import json
import time
import requests
import secrets

IP="192.168.0.1"
USER="admin"
PASS="REALPASSWORD"

S=requests.Session()

def md5(x):
    return hashlib.md5(x.encode()).hexdigest()

# JS values
realm="Highwmg"
uri="/cgi/xml_action.cgi"
nonce=""
qop="auth"

print("=== LOGIN TEST ===")

# browser style login
param=json.dumps({
    "username":USER,
    "password":PASS
})

url=f"http://{IP}/adminLogin"

r=S.get(
    url,
    params={"loginparam":param},
    headers={
        "X-Requested-With":"XMLHttpRequest",
        "Referer":f"http://{IP}/html/main.html",
        "User-Agent":"Mozilla/5.0"
    }
)

print(r.text)

m=re.search(r'loginkey>(.*?)<',r.text)
t=re.search(r'token>(.*?)<',r.text)

if m:
    print("LOGINKEY:",m.group(1))
else:
    print("NO LOGINKEY")

if t:
    token=t.group(1)
    print("TOKEN:",token)
else:
    print("NO TOKEN")


print("\n=== CGI TEST ===")

for f in [
"sysinfo",
"device_info",
"basic_device_info",
"lan",
"wan",
"internetconn"
]:

    url=f"http://{IP}/cgi/xml_action.cgi"

    r=S.get(
        url,
        params={
        "method":"get",
        "module":"duster",
        "file":f
        },
        headers={
        "X-Requested-With":"XMLHttpRequest",
        "Referer":f"http://{IP}/html/main.html",
        "User-Agent":"Mozilla/5.0"
        }
    )

    print("\n---",f,"---")
    print(r.status_code)
    print(r.text[:300])


print("\nCOOKIES")
print(S.cookies.get_dict())
