#!/data/data/com.termux/files/usr/bin/bash

echo "=== ULTIMATE bz50n1 Flipper Zero / Evil Portal / ECMP Defense Monitor ==="
GATEWAY="192.168.0.1"
SUBNET="192.168.0.0/24"
YOUR_MAC="50:05:6e:ae:54:01"
LOGFILE="bz50n1_ultimate_$(date +%Y%m%d_%H%M).log"

echo "=== ULTIMATE MONITOR START @ $(date) ===" > "$LOGFILE"

for i in {1..30}; do
  echo "=== Cycle $i / 30 @ $(date) ===" | tee -a "$LOGFILE"
  
  echo "Live Devices:" | tee -a "$LOGFILE"
  nmap -sn -T4 "$SUBNET" -oG - | grep "Status: Up" | tee -a "$LOGFILE"
  
  echo -e "\nOpen Ports (Disable SSH Immediately!):" | tee -a "$LOGFILE"
  nmap -p 22,80,443,23 "$GATEWAY" --open | tee -a "$LOGFILE"
  
  echo -e "\n→ Open Wi-Fi Analyzer app on phone NOW to scan for duplicate SSID / different BSSID (Evil Portal)" | tee -a "$LOGFILE"
  
  echo "-----------------------------------" | tee -a "$LOGFILE"
  sleep 8
done

echo ""
echo "=== ULTIMATE ACTION CHECKLIST (Router UI - Do This NOW) ===" | tee -a "$LOGFILE"
echo "1. Browser → http://$GATEWAY" | tee -a "$LOGFILE"
echo "2. Login admin/admin → Change Admin password FIRST (strong & unique)" | tee -a "$LOGFILE"
echo "3. Wi-Fi Settings → New strong WPA3 password → Save + Reboot (closes portals & boots all)" | tee -a "$LOGFILE"
echo "4. Advanced/System/Remote Access:" | tee -a "$LOGFILE"
echo "   - Disable SSH (port 22), Remote Management, WAN Access, Telnet, WPS, UPnP" | tee -a "$LOGFILE"
echo "5. Security → MAC Filter → Enable + Whitelist ONLY $YOUR_MAC" | tee -a "$LOGFILE"
echo "6. System Info → Note exact Sub Name (PMN / PMNE / POEQ etc.)" | tee -a "$LOGFILE"
echo "   Latest firmware available at https://www.suncomm.com/download-center/ (choose by Sub Name, e.g. PMN-20260612...)" | tee -a "$LOGFILE"
echo "   Upload .bin in Advance > System > Upgrade Firmware" | tee -a "$LOGFILE"
echo "7. After all changes: Reboot + run this script again" | tee -a "$LOGFILE"
echo "=== If paranoid: Factory reset (hold reset 10-15s) and setup fresh ===" | tee -a "$LOGFILE"
echo "=== MONITOR END @ $(date) ===" | tee -a "$LOGFILE"
echo "Log saved to $LOGFILE"
