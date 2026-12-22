#!/usr/bin/env python3
"""Rebuilds the offline package from index.html.

Run this after changing index.html or anything in offline/, then commit the results:
    python3 build-offline.py

It writes:
  offline/modern.html          the same page as index.html, minus the web-app bits
  offline/TipCalc-Share.zip    everything in offline/ in one download (folder name TipCalc-Share)
"""
import io
import os
import zipfile

# ---- 1. offline/modern.html -------------------------------------------------------------------
src = io.open("index.html", encoding="utf-8").read()

# the offline copy runs from a file, so it has no web-app manifest and no service worker
src = src.replace('<link rel="manifest" href="manifest.webmanifest">\n', "")
a = src.index('if ("serviceWorker" in navigator) {')
end = src.index("</script>", a)
src = src[:a] + src[end:]
src = src.replace('<script type="text/javascript">\n</script>\n', "")
io.open("offline/modern.html", "w", encoding="utf-8", newline="\n").write(src)
print("wrote offline/modern.html")

# ---- 2. offline/TipCalc-Share.zip -------------------------------------------------------------
FILES = ["Setup.vbs", "Launcher.vbs", "classic.hta", "modern.html", "settings.ini", "icon.ico", "README.txt"]
out = "offline/TipCalc-Share.zip"
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
    for name in FILES:
        data = open(os.path.join("offline", name), "rb").read()
        info = zipfile.ZipInfo("TipCalc-Share/" + name, date_time=(2026, 1, 1, 0, 0, 0))  # fixed date: same input, same zip
        info.compress_type = zipfile.ZIP_DEFLATED
        info.external_attr = 0o644 << 16
        z.writestr(info, data)
print("wrote " + out)
