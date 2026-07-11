#!/data/data/com.termux/files/usr/bin/bash

mkdir -p xml_payloads

echo "[1] Find JSON/XML builders"

grep -Rni \
-e "var .*Param" \
-e "JSON.stringify" \
-e "<request" \
-e "<wan" \
-e "<xml" \
browser_auto \
> xml_payloads/builders.txt

cat xml_payloads/builders.txt


echo
echo "[2] Extract XML related blocks"

while IFS=: read -r file line rest
do
    start=$((line-15))
    end=$((line+15))

    echo "==== $file:$line ===="

    sed -n "${start},${end}p" "$file"

done < xml_payloads/builders.txt \
> xml_payloads/context.txt


echo
echo "[3] Search file names"

grep -Rni \
-e "wan" \
-e "internet" \
-e "network" \
-e "device" \
-e "cfg" \
browser_auto \
> xml_payloads/names.txt

cat xml_payloads/names.txt

echo DONE
