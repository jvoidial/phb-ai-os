#!/data/data/com.termux/files/usr/bin/bash

echo "=== ULTIMATE Theoretical bz50n1 Defense Monitor (Flipper / Evil Portal / ECMP) ==="
GATEWAY="192.168.0.1"
SUBNET="192.168.0.0/24"
YOUR_MAC="50:05:6e:ae:54:01"
LOGFILE="bz50n1_defense_$(date +%Y%m%d_%H%M).log"

echo "=== MONITOR START @ $(date) ===" > "$LOGFILE"

for i in {1..20}; do
  echo "=== Cycle $i / 20 @ $(date) ===" | tee -a "$LOGFILE"
  
  echo "Live Devices:" | tee -a "$LOGFILE"
  nmap -sn -T4 "$SUBNET" -oG - | grep "Status: Up" | tee -a "$LOGFILE"
  
  echo -e "\nOpen Ports (CRITICAL: Disable SSH!):" | tee -a "$LOGFILE"
  nmap -p 22,80,443,23 "$GATEWAY" --open | tee -a "$LOGFILE"
  
  echo -e "\n→ Use Wi-Fi Analyzer app (e.g. 'Wifi Analyzer' on Play Store) to check for duplicate SSID with different BSSID (Evil Portal indicator)" | tee -a "$LOGFILE"
  
  echo "-----------------------------------" | tee -a "$LOGFILE"
  sleep 10
done

echo ""
echo "=== CRITICAL ACTIONS - PERFORM THESE IN ROUTER WEB UI NOW ===" | tee -a "$LOGFILE"
echo "1. Go to http://$GATEWAY" | tee -a "$LOGFILE"
echo "2. Login: admin / admin → Immediately change Admin password (strong, unique)" | tee -a "$LOGFILE"
echo "3. Wi-Fi / Wireless → Change to new strong WPA3 password → Save + Reboot (this closes any portal & boots everything)" | tee -a "$LOGFILE"
echo "4. Advanced / System / Remote:" | tee -a "$LOGFILE"
echo "   • Disable SSH (port 22 open is risky)" | tee -a "$LOGFILE"
echo "   • Disable Remote Management, WAN Access, Telnet, WPS, UPnP" | tee -a "$LOGFILE"
echo "5. Security / MAC Filter → Enable + Whitelist ONLY $YOUR_MAC" | tee -a "$LOGFILE"
echo "6. System Info → Note exact 'Sub Name' (e.g. PMN, PMNE...) and Firmware version" | tee -a "$LOGFILE"
echo "   Download matching firmware from https://www.suncomm.com/download-center/" | tee -a "$LOGFILE"
echo "   Upgrade via Advance > System > Upgrade Firmware" | tee -a "$LOGFILE"
echo "7. Reboot router after all changes. Re-run this script to confirm clean state." | tee -a "$LOGFILE"
echo "=== If issues persist: Factory reset (hold reset button 10-15s) and reconfigure from scratch ===" | tee -a "$LOGFILE"
echo "=== MONITOR END @ $(date) ===" | tee -a "$LOGFILE"
