#!/data/data/com.termux/files/usr/bin/bash
PORT=10150
SCRIPT_FILE="$HOME/rootless_unified/master_persistence_aggressive.lua"
echo "Waiting for executor on port $PORT..."
while ! (echo > /dev/tcp/127.0.0.1/$PORT) 2>/dev/null; do sleep 1; done
cat "$SCRIPT_FILE" > /dev/tcp/127.0.0.1/$PORT
echo "Injection complete."
