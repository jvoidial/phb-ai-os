#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
mkdir -p session

echo "[1] Pull main page"

curl -s \
-c session/cookies.txt \
-b session/cookies.txt \
"http://$IP/html/main.html" \
-o session/main.html


echo "[2] Pull JS login files"

grep -oE 'src="[^"]+\.js"' session/main.html | cut -d'"' -f2 > session/jslist.txt

while read j
do
  echo "GET $j"
  curl -s \
  -c session/cookies.txt \
  -b session/cookies.txt \
  "http://$IP$j" \
  -o "session/$(basename $j)"
done < session/jslist.txt


echo "[3] Find login flow"

grep -Rni \
"adminLogin\|loginKey\|loginkey\|password\|token" \
session/


echo DONE
