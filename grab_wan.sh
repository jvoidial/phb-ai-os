#!/data/data/com.termux/files/usr/bin/bash

TOKEN="glFbnWYH1offS0Zf0NgbRKCwZnHUSly8"

AUTH=$(python3 digest.py admin REALPASSWORD GET /xml_action.cgi)

printf 'GET /xml_action.cgi?method=get&module=duster&file=wan HTTP/1.0\r\nHost: 192.168.0.1\r\nAuthorization: %s\r\nCookie: token=%s\r\nAccept: text/xml\r\nUser-Agent: Mozilla/5.0\r\nConnection: keep-alive\r\n\r\n' "$AUTH" "$TOKEN" \
| nc -w 10 192.168.0.1 80 > wan.raw

echo "Saved:"
ls -l wan.raw

echo "Body:"
python3 - <<'PY'
d=open("wan.raw","rb").read()
print("total",len(d))
print(d[:300])
if b"\r\n\r\n" in d:
    body=d.split(b"\r\n\r\n",1)[1]
    open("wan.xml","wb").write(body)
    print("body bytes",len(body))
PY

