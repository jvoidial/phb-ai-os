#!/data/data/com.termux/files/usr/bin/bash

echo "=== Full Theoretical bz50n1 Flipper Zero / Evil Portal Defense ==="
GATEWAY="192.168.0.1"
SUBNET="192.168.0.0/24"
YOUR_MAC="50:05:6e:ae:54:01"
LOGFILE="router_defense.log"

echo "Logging to $LOGFILE"
echo "=== Start @ $(date) ===" > "$LOGFILE"

for i in {1..10}; do
  echo "=== Cycle $i / 10 @ $(date) ===" | tee -a "$LOGFILE"

  # Live hosts
  echo "Live Devices:" | tee -a "$LOGFILE"
  nmap -sn -T4 "$SUBNET" -oG - | grep "Status: Up" | tee -a "$LOGFILE"

  # Ports (focus on SSH risk)
  echo -e "\nOpen Ports:" | tee -a "$LOGFILE"
  nmap -p 22,80,443,23 "$GATEWAY" --open | tee -a "$LOGFILE"

  # Basic rogue check note
  echo "→ Check phone Wi-Fi Analyzer app for duplicate SSID / different BSSID (Evil Portal)" | tee -a "$LOGFILE"

  echo "-----------------------------------" | tee -a "$LOGFILE"
  sleep 10
done

echo ""
echo "=== Theoretical Actions Summary ==="
echo "1. http://$GATEWAY → admin/admin → CHANGE ADMIN PASSWORD NOW"
echo "2. Wi-Fi → New strong WPA3 password (breaks Evil Portals & kicks all)"
echo "3. Disable SSH (port 22), Remote Management, WPS, UPnP"
echo "4. MAC Filter: Whitelist ONLY $YOUR_MAC"
echo "5. Firmware update (Sub Name from System Info)"
echo "6. Factory reset if persistent issues"
echo "Reboot router after changes. Run this script again to verify."
echo "=== End ===" | tee -a "$LOGFILE"
