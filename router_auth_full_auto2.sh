#!/data/data/com.termux/files/usr/bin/bash

mkdir -p auth_auto

echo "=== 1 FIND AUTH FILES ==="

find . -type f \( -name "*.js" -o -name "*.html" \) \
| while read f
do
    grep -qiE "getAuthHeader|Authrealm|AuthQop|nonce|Cnonce|DigestRes|adminLogin" "$f" && echo "$f"
done > auth_auto/files.txt

cat auth_auto/files.txt


echo
echo "=== 2 EXTRACT AUTH FUNCTIONS ==="

while read F
do
    echo "===== $F ====="

    grep -n \
    "getAuthHeader\|Authrealm\|AuthQop\|nonce\|Cnonce\|DigestRes\|HA1\|HA2" \
    "$F"

done < auth_auto/files.txt \
> auth_auto/auth_dump.txt


cat auth_auto/auth_dump.txt


echo
echo "=== 3 FIND LOGIN FLOW ==="

grep -Rni \
"adminLogin\|loginparam\|loginkey\|token\|setCookie" \
. > auth_auto/login_flow.txt


cat auth_auto/login_flow.txt | head -200


echo
echo "=== 4 DONE ==="
echo "Files:"
ls -l auth_auto
