#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
USER=admin
PASS=REALPASSWORD

mkdir -p probe_out
rm -f probe_out/*

echo "=== ROUTER XML AUTO PROBE ==="

echo "[1] Base session"
curl -s -c probe_out/cookies.txt \
"http://$IP/" \
-o probe_out/index.html


try() {
    NAME="$1"
    URL="$2"

    echo
    echo ">>> TEST: $NAME"

    curl -sS \
    --digest \
    -u "$USER:$PASS" \
    -b probe_out/cookies.txt \
    -c probe_out/cookies.txt \
    -H "X-Requested-With: XMLHttpRequest" \
    -H "Referer: http://$IP/" \
    -H "Accept: application/xml,text/xml,*/*" \
    --http1.0 \
    --ignore-content-length \
    "$URL" \
    -o "probe_out/$NAME.raw"

    SIZE=$(stat -c%s "probe_out/$NAME.raw" 2>/dev/null)

    echo "SIZE=$SIZE"

    if [ "$SIZE" -gt 0 ]; then
        echo "--- HEADER/BODY ---"
        xxd "probe_out/$NAME.raw" | head -40
    fi
}


try wan_get \
"http://$IP/xml_action.cgi?method=get&module=duster&file=wan"


try wan_get_time \
"http://$IP/xml_action.cgi?method=get&module=duster&file=wan$(date +%s%3N)"


try wan_plain \
"http://$IP/xml_action.cgi?method=get&file=wan"


try wan_plain_time \
"http://$IP/xml_action.cgi?method=get&file=wan$(date +%s%3N)"


try post_wan \
"http://$IP/xml_action.cgi?method=get&module=duster&file=wan"


curl -s \
--digest \
-u "$USER:$PASS" \
-b probe_out/cookies.txt \
-c probe_out/cookies.txt \
-X POST \
-H "X-Requested-With: XMLHttpRequest" \
-H "Referer: http://$IP/" \
-H "Content-Type: application/x-www-form-urlencoded" \
"http://$IP/xml_action.cgi?method=get&module=duster&file=wan" \
-o probe_out/post_body.raw


echo
echo "=== FINISHED ==="
ls -lh probe_out

echo "Searching XML:"
grep -R "wan\|<" probe_out 2>/dev/null | head -50

