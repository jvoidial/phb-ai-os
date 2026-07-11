#!/data/data/com.termux/files/usr/bin/bash

DIR=$(ls -dt suncomm_fix_* | head -1)

echo "=== USING $DIR ==="

echo
echo "=== UPDATE FUNCTION ==="

grep -n -A80 \
"function onLineUpdate" \
"$DIR/settings.js"

echo
echo "=== CHECK VERSION FUNCTION ==="

grep -n -A60 \
"checkNewVersion\|getUploadValue" \
"$DIR/settings.js"

echo
echo "=== XML ACTION ENDPOINTS ==="

grep -Rni \
"xml_action.cgi" \
"$DIR/ajax_calls.js"

echo
echo DONE
