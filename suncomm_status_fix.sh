#!/data/data/com.termux/files/usr/bin/bash

IP=192.168.0.1
TOKEN=$1

for x in sysinfo internetconn wan esim_status getMobileCfg datausagestatus; do
 echo
 echo "==== $x ===="
 curl -s \
 -H "Cookie: token=$TOKEN" \
 "http://$IP/jsonp_$x"
done

