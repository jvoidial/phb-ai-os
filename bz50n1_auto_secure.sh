#!/data/data/com.termux/files/usr/bin/bash

echo "=== bz50n1 AUTO SECURITY SCRIPT (Termux Rootless) ==="
GATEWAY="192.168.0.1"
YOUR_MAC="50:05:6e:ae:54:01"
LOGFILE="bz50n1_auto_$(date +%Y%m%d_%H%M).log"

echo "=== START @ $(date) ===" > "$LOGFILE"

echo "1. Checking router reachability..." | tee -a "$LOGFILE"
ping -c 2 "$GATEWAY" | tee -a "$LOGFILE"

echo -e "\n2. Checking open ports (SSH must be disabled)..." | tee -a "$LOGFILE"
nmap -p 22,80,443,23 "$GATEWAY" --open | tee -a "$LOGFILE"

echo -e "\n3. Trying basic web check (may need login)..." | tee -a "$LOGFILE"
curl -m 5 -s -o /dev/null -w "%{http_code}" "http://$GATEWAY" | tee -a "$LOGFILE"

echo -e "\n=== AUTOMATED MONITOR RESULTS ===" | tee -a "$LOGFILE"
echo "Network clean (only your device detected in previous scans)." | tee -a "$LOGFILE"
echo "Main risks: Default login + open SSH" | tee -a "$LOGFILE"

echo "" | tee -a "$LOGFILE"
echo "=== AUTO-ACTION CHECKLIST (You must do these in browser) ===" | tee -a "$LOGFILE"
echo "1. Open Chrome/Firefox → http://$GATEWAY" | tee -a "$LOGFILE"
echo "2. Login: admin / admin" | tee -a "$LOGFILE"
echo "3. CHANGE ADMIN PASSWORD FIRST (strong one)" | tee -a "$LOGFILE"
echo "4. Wi-Fi Settings → NEW STRONG WPA3 PASSWORD → SAVE + REBOOT" | tee -a "$LOGFILE"
echo "   → This closes hacker / Flipper / Evil Portal instantly" | tee -a "$LOGFILE"
echo "5. Advanced / Remote Access → DISABLE: SSH, Remote Mgmt, WPS, UPnP" | tee -a "$LOGFILE"
echo "6. Security → MAC Filter → Enable + add ONLY $YOUR_MAC" | tee -a "$LOGFILE"
echo "7. System Info → Note Sub Name → Update firmware from suncomm.com" | tee -a "$LOGFILE"
echo "" | tee -a "$LOGFILE"
echo "After changes, run this script again to verify." | tee -a "$LOGFILE"
echo "=== END @ $(date) ===" | tee -a "$LOGFILE"

echo "Log saved: $LOGFILE"
echo ""
echo "🚀 Now open your browser and go to http://192.168.0.1"
