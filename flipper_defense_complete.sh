#!/data/data/com.termux/files/usr/bin/bash

echo "=== COMPLETE Theoretical bz50n1 Flipper Zero / ECMP / Evil Portal Defense Monitor ==="
GATEWAY="192.168.0.1"
SUBNET="192.168.0.0/24"
YOUR_MAC="50:05:6e:ae:54:01"
LOGFILE="full_defense_$(date +%Y%m%d).log"

echo "=== START MONITOR @ $(date) ===" > "$LOGFILE"

for i in {1..15}; do
  echo "=== Cycle $i / 15 @ $(date) ===" | tee -a "$LOGFILE"

  echo "Live Devices:" | tee -a "$LOGFILE"
  nmap -sn -T4 "$SUBNET" -oG - | grep "Status: Up" | tee -a "$LOGFILE"

  echo -e "\nOpen Ports (SSH risk!):" | tee -a "$LOGFILE"
  nmap -p 22,80,443,23 "$GATEWAY" --open | tee -a "$LOGFILE"

  echo -e "\nRogue/Evil Portal Note: Use Wi-Fi Analyzer app for duplicate SSID / different BSSID" | tee -a "$LOGFILE"

  echo "-----------------------------------" | tee -a "$LOGFILE"
  sleep 12
done

echo ""
echo "=== FULL THEORETICAL ACTIONS SUMMARY (Do These in Router UI) ===" | tee -a "$LOGFILE"
echo "1. Browser → http://$GATEWAY   Login: admin / admin" | tee -a "$LOGFILE"
echo "2. IMMEDIATELY change Admin password to strong new one" | tee -a "$LOGFILE"
echo "3. Wi-Fi Settings → New strong WPA3 password → Save + Reboot (this closes portals & kicks everything)" | tee -a "$LOGFILE"
echo "4. Advanced / System / Remote Access:" | tee -a "$LOGFILE"
echo "   - Disable SSH (port 22)" | tee -a "$LOGFILE"
echo "   - Disable Remote Management / WAN Access / Telnet / WPS / UPnP" | tee -a "$LOGFILE"
echo "5. Security / MAC Filter → Enable + Whitelist ONLY your MAC: $YOUR_MAC" | tee -a "$LOGFILE"
echo "6. System Info → Note exact Sub Name (e.g. PMN, PMNE, POEQ)" | tee -a "$LOGFILE"
echo "   → Download matching firmware from https://www.suncomm.com/download-center/ or firmware-downloads" | tee -a "$LOGFILE"
echo "   → Advance > System > Upgrade Firmware → Upload .bin → Update" | tee -a "$LOGFILE"
echo "7. After changes: Factory reset if needed (hold reset button 10-15s) and reconfigure" | tee -a "$LOGFILE"
echo "=== Re-run this script after applying fixes. Network should stay clean. ===" | tee -a "$LOGFILE"
echo "=== END @ $(date) ===" | tee -a "$LOGFILE"
