#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=admin
PASS=REALPASSWORD

OUT=browser_auto
rm -rf $OUT
mkdir $OUT

echo "[1] Login"

curl -s \
-H "Content-Type: application/x-www-form-urlencoded; charset=UTF-8" \
--data-urlencode "loginparam={\"username\":\"$USER\",\"password\":\"$PASS\"}" \
"http://$IP/adminLogin" \
-o $OUT/login.txt

TOKEN=$(grep -o "<token>[^<]*" $OUT/login.txt | sed 's/<token>//')

echo "TOKEN=$TOKEN"


echo "[2] Download JS"

for j in ajax_calls settings network wifi menu; do
 curl -s "http://$IP/js/$j.js" -o "$OUT/$j.js"
done


echo "[3] Find CGI calls + data fields"

grep -Rni \
-e "xml_action" \
-e "data:" \
-e "method:" \
-e "file:" \
-e "module:" \
$OUT > $OUT/js_hits.txt

cat $OUT/js_hits.txt


echo "[4] Extract file names"

grep -Rho \
"file[=:][^,;\"']*" \
$OUT \
| sort -u > $OUT/files.txt

cat $OUT/files.txt


echo "[5] Try browser GET/POST matrix"


FILES="
wan
wan.xml
status
internet
network
basic
"

for F in $FILES
do

echo "==== $F GET ===="

curl -s \
--digest \
-u "$USER:$PASS" \
-H "Cookie: token=$TOKEN" \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/html/main.html" \
-H "Accept: */*" \
"http://$IP/xml_action.cgi?method=get&module=duster&file=$F" \
--ignore-content-length \
-o "$OUT/get_$F.bin"

echo "SIZE $(stat -c %s $OUT/get_$F.bin)"


echo "==== $F POST ===="

curl -s \
--digest \
-u "$USER:$PASS" \
-H "Cookie: token=$TOKEN" \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/html/main.html" \
-H "Content-Type: application/x-www-form-urlencoded" \
--data "method=get&module=duster&file=$F" \
"http://$IP/xml_action.cgi" \
--ignore-content-length \
-o "$OUT/post_$F.bin"

echo "SIZE $(stat -c %s $OUT/post_$F.bin)"

done


echo "[6] Search non-empty"

find $OUT -type f -size +0c \
-exec sh -c 'echo ==== $1 ====; strings $1 | head -20' sh {} \;

echo DONE
