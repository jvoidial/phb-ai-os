#!/data/data/com.termux/files/usr/bin/bash

echo "=== bz50n1 Firmware Auto Downloader (Termux) ==="

pkg install wget curl -y

echo "Trying common Sub Names for bz50n1..."

SUBNAMES=("PMN" "PMNE" "POEQ" "PS" "PM")

for SUB in "${SUBNAMES[@]}"; do
  echo "Trying $SUB..."
  FILENAME="${SUB}-20260612-Firmware-SUNCOMM.bin"
  URL="https://www.suncomm.com/firmware-downloads/${FILENAME}"
  
  wget --spider -q "$URL"
  if [ $? -eq 0 ]; then
    echo "✅ Found! Downloading $FILENAME"
    wget -O "$FILENAME" "$URL"
    echo "Download complete! File: $FILENAME"
    ls -lh "$FILENAME"
    echo "Transfer this .bin file to your phone's Downloads folder if needed."
    echo "Now go to router Upgrade → Local Upgrade → Choose this file → Upgrade"
    exit 0
  else
    echo "Not found for $SUB"
  fi
done

echo "No exact match found. Manually check https://www.suncomm.com/firmware-downloads/ and look for bz50n1 files."
echo "Reply here with the exact Sub Name from System Info."
