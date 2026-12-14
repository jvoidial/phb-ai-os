#!/usr/bin/env python3
"""Minimal command listener for the legacy ritual scripts."""

import os
import shutil
import socket
import subprocess
from pathlib import Path

BASE = Path(__file__).resolve().parent
HOST = os.environ.get("PHB_LISTEN_HOST", "127.0.0.1")
PORT = int(os.environ.get("PHB_LISTEN_PORT", "65432"))


def run_gcs_command(command):
    cmd = command.upper()
    if "IMMORTALITY" in cmd:
        subprocess.Popen(["bash", str(BASE / "ImmortalStart.sh")])
        return "IMMORTALITY sequence activated."
    if "JINN" in cmd:
        subprocess.Popen(["bash", str(BASE / "jinn_bind.sh")])
        return "Jinn lineage binding triggered."
    if "SIREN" in cmd:
        player = shutil.which("termux-media-player")
        if player:
            subprocess.Popen([player, "play", str(BASE / "siren.mp3")])
            return "Siren sequence started."
        return "Siren skipped: termux-media-player is unavailable."
    return "Command received but no mapped action."


with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
    s.bind((HOST, PORT))
    s.listen()
    print(f"[GCS Listener] Listening on {HOST}:{PORT}...")
    while True:
        conn, addr = s.accept()
        with conn:
            print(f"[GCS Listener] Connected by {addr}")
            data = conn.recv(1024)
            if not data:
                continue
            msg = data.decode(errors="replace")
            print(f"[GCS Message Received]: {msg}")
            conn.sendall(run_gcs_command(msg).encode())
