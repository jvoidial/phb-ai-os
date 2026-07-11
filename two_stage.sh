#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
TOKEN="glFbnWYH1offS0Zf0NgbRKCwZnHUSly8"

# first request primes auth
AUTH=$(python3 digest.py admin REALPASSWORD GET /xml_action.cgi)

curl -s \
-H "Authorization: $AUTH" \
-b "token=$TOKEN" \
"http://$IP/xml_action.cgi?method=get&module=duster&file=wan" \
-o /dev/null

sleep 1

# second request
AUTH=$(python3 digest.py admin REALPASSWORD GET /xml_action.cgi)

curl -v \
-H "Authorization: $AUTH" \
-b "token=$TOKEN" \
-H "Accept: text/xml" \
"http://$IP/xml_action.cgi?method=get&module=duster&file=wan" \
--http1.0 \
--raw \
--ignore-content-length \
-o wan.xml

ls -l wan.xml
xxd wan.xml | head

