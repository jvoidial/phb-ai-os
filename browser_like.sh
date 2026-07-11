#!/data/data/com.termux/files/usr/bin/bash

TOKEN="glFbnWYH1offS0Zf0NgbRKCwZnHUSly8"
AUTH=$(python3 digest.py admin REALPASSWORD GET /xml_action.cgi)

curl -v \
-H "Authorization: $AUTH" \
-H "Cookie: token=$TOKEN" \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://192.168.0.1/" \
-H "Origin: http://192.168.0.1" \
-H "Accept: application/xml, text/xml, */*; q=0.01" \
-H "Accept-Language: en-US,en;q=0.9" \
-H "Connection: keep-alive" \
"http://192.168.0.1/xml_action.cgi?method=get&module=duster&file=wan" \
--http1.1 \
--raw \
--ignore-content-length \
-o wan.xml

ls -l wan.xml
xxd wan.xml | head

