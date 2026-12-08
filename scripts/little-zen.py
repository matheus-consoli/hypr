#!/usr/bin/env python3
"""Open Little Zen through Hyprland's targeted keyboard shortcut."""
import json
import subprocess
import time


def clients():
    return json.loads(subprocess.check_output(["hyprctl", "clients", "-j"]))


def main_window():
    return next((w for w in clients() if w["class"] == "zen"
                 and w["initialTitle"] != "Little Zen"), None)


window = main_window()
if window is None:
    subprocess.Popen([
        "/opt/zen-browser/zen", "--profile",
        "/home/consoli/.config/zen/xmwgv9sg.Default (release)",
    ], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
       start_new_session=True)
    for _ in range(100):
        time.sleep(0.1)
        window = main_window()
        if window:
            break
if window is None:
    raise SystemExit("Zen did not open within 10 seconds.")

subprocess.run(["vicinae", "close"], check=False,
               stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
time.sleep(0.15)
command = ('hl.dsp.send_shortcut({mods="ALT", key="L", window="address:'
           + window["address"] + '"})')
result = subprocess.check_output(["hyprctl", "dispatch", command], text=True)
if result.strip() != "ok":
    raise SystemExit(result)
