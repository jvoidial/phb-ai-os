#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
TOKEN=$(grep -o "<token>[^<]*" final/login.txt | sed 's/<token>//')

mkdir -p startup
rm -f startup/*

echo "[1] Grab all XML calls from JS"

grep -Rho "xml_action.cgi[^\"']*" jsflow \
| sort -u > startup/endpoints.txt

cat startup/endpoints.txt


echo "[2] Replay each endpoint"

while read E
do

NAME=$(echo "$E" | tr '/?=&' '_')

echo "TEST $E"

curl -s \
--digest \
-u admin:REALPASSWORD \
-H "Cookie: token=$TOKEN" \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/html/main.html" \
-H "Accept: application/xml,text/xml,*/*" \
"http://$IP/$E" \
--ignore-content-length \
-o "startup/$NAME.bin"

SIZE=$(stat -c %s "startup/$NAME.bin")

echo "SIZE=$SIZE"

if [ "$SIZE" != "0" ]; then
 echo "FOUND:"
 strings "startup/$NAME.bin"
fi

done < startup/endpoints.txt

echo DONE
