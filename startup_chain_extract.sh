#!/data/data/com.termux/files/usr/bin/bash

mkdir -p startup_chain

grep -Rni \
-e "stone_getXMLCfg" \
-e "GetSyncXML" \
-e "callProductXML" \
-e "init" \
-e "onload" \
browser_auto \
> startup_chain/hits.txt

cat startup_chain/hits.txt


echo "==== CONTEXT ===="

while IFS=: read -r file line rest
do
    start=$((line-25))
    end=$((line+40))
    echo "===== $file:$line ====="
    sed -n "${start},${end}p" "$file"
done < startup_chain/hits.txt \
> startup_chain/context.txt

echo "Saved startup_chain/context.txt"
