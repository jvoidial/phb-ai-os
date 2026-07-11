#!/data/data/com.termux/files/usr/bin/bash

echo "=== bz50n1 Firmware Downloader (v0.1 / V1.0) ==="
pkg install wget -y

echo "Go to router → About Router / System Info"
echo "Find and note the exact **Sub Name** (very important!)"

echo ""
echo "Common Sub Names for bz50n1:"
echo "PMN, PMNE, POEQ, PS, PM, POW, PME, PD, etc."

read -p "Enter your exact Sub Name now: " SUBNAME

if [ -z "$SUBNAME" ]; then
  echo "Please check System Info again for 'Sub Name'."
  exit 1
fi

FILENAME="${SUBNAME}-20260612-Firmware-SUNCOMM.bin"
URL="https://www.suncomm.com/firmware-downloads/${FILENAME}"

echo "Attempting to download: $FILENAME"
wget --content-disposition -O "$FILENAME" "$URL" || {
  echo "Download failed. Trying alternative date..."
  FILENAME="${SUBNAME}-20260624-Firmware-SUNCOMM.bin"
  URL="https://www.suncomm.com/firmware-downloads/${FILENAME}"
  wget -O "$FILENAME" "$URL"
}

if [ -f "$FILENAME" ]; then
  echo "✅ Download successful! File: $FILENAME"
  ls -lh "$FILENAME"
  echo ""
  echo "Transfer .bin to phone Downloads if needed, then:"
  echo "Router UI → Upgrade → Local Upgrade → Choose file → Upgrade"
else
  echo "❌ No match. Manually visit: https://www.suncomm.com/firmware-downloads/"
  echo "Look for your Sub Name and download the .bin"
fi

echo ""
echo "⚠️ BEFORE UPGRADE: Change Wi-Fi password first in 'My Wi-Fi'"
echo "This boots any unauthorized devices."
