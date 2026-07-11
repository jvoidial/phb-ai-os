#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=admin
PASS=REALPASSWORD

OUT=xml_probe
rm -rf $OUT
mkdir $OUT

TOKEN=$(grep -o "<token>[^<]*" browser_auto/login.txt | sed 's/<token>//')

echo "[1] Try XML bodies"

cat > $OUT/tests.txt <<EOF
<wan/>
<get/>
<request/>
<method>get</method>
<xml><method>get</method></xml>
<duster><file>wan</file></duster>
<request><module>duster</module><file>wan</file></request>
EOF


i=0

while read XML
do

i=$((i+1))

echo "==== TEST $i ===="
echo "$XML"

printf "%s" "$XML" > "$OUT/body$i.xml"

curl -s \
--digest \
-u "$USER:$PASS" \
-H "Cookie: token=$TOKEN" \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/html/main.html" \
-H "Content-Type: text/xml" \
--data-binary @"$OUT/body$i.xml" \
"http://$IP/xml_action.cgi?method=get&module=duster&file=wan" \
--ignore-content-length \
-o "$OUT/result$i.bin"

ls -l "$OUT/result$i.bin"

strings "$OUT/result$i.bin"

done < $OUT/tests.txt

echo DONE
