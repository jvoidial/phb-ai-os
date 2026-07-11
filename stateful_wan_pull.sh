#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=admin
PASS=REALPASSWORD

OUT=state_wan
rm -rf $OUT
mkdir $OUT

echo "[1] Login"

curl -s \
-H "Content-Type: application/x-www-form-urlencoded; charset=UTF-8" \
--data-urlencode "loginparam={\"username\":\"$USER\",\"password\":\"$PASS\"}" \
http://$IP/adminLogin \
-o $OUT/login.txt


TOKEN=$(grep -o "<token>[^<]*" $OUT/login.txt | sed 's/<token>//')

echo "TOKEN=$TOKEN"


echo "[2] Get real CGI challenge"

curl -s \
-D $OUT/challenge.txt \
http://$IP/cgi/xml_action.cgi \
-o /dev/null

cat $OUT/challenge.txt


REALM=$(grep -i WWW $OUT/challenge.txt | sed -n 's/.*realm="\([^"]*\)".*/\1/p')
NONCE=$(grep -i WWW $OUT/challenge.txt | sed -n 's/.*nonce="\([^"]*\)".*/\1/p')

echo "$REALM $NONCE"


echo "[3] Use python requests digest (stateful)"

python3 - <<PY
import requests

s=requests.Session()

s.cookies.set("token","$TOKEN")

r=s.get(
"http://$IP/cgi/xml_action.cgi?method=get&module=duster&file=wan",
auth=requests.auth.HTTPDigestAuth("$USER","$PASS"),
headers={
"X-Requested-With":"XMLHttpRequest",
"Referer":"http://$IP/html/main.html",
"Accept":"application/xml,text/xml,*/*"
}
)

print(r.status_code)
print(r.headers)
print("LEN",len(r.content))

open("$OUT/wan.bin","wb").write(r.content)

PY


echo "[4] Result"

ls -lh $OUT/wan.bin

xxd $OUT/wan.bin | head

strings $OUT/wan.bin

