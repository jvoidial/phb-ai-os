#!/data/data/com.termux/files/usr/bin/bash

mkdir -p xml_templates

echo "[1] Find postXML callers"

grep -Rni \
"postXML(" \
browser_auto \
> xml_templates/post_calls.txt

cat xml_templates/post_calls.txt


echo
echo "[2] Extract nearby XML builders"

while read line
do
FILE=$(echo "$line" | cut -d: -f1)
NUM=$(echo "$line" | cut -d: -f2)

echo "==== $FILE:$NUM ===="

START=$((NUM-20))
END=$((NUM+20))

sed -n "${START},${END}p" "$FILE"

done < xml_templates/post_calls.txt \
> xml_templates/context.txt


echo
echo "[3] Find XML strings"

grep -Rni \
-e "<" \
-e "xmlData" \
-e "xmlName" \
browser_auto \
> xml_templates/xml_strings.txt

cat xml_templates/xml_strings.txt

echo DONE
