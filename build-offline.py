#!/usr/bin/env python3
"""Regenerates offline/modern.html from index.html (same page, minus the web-app bits).

Run this after changing index.html, then commit both files:
    python3 build-offline.py
"""
import io

src = io.open("index.html", encoding="utf-8").read()

# the offline copy runs from a file, so it has no web-app manifest and no service worker
src = src.replace('<link rel="manifest" href="manifest.webmanifest">\n', "")
a = src.index('if ("serviceWorker" in navigator) {')
end = src.index("</script>", a)
src = src[:a] + src[end:]
src = src.replace('<script type="text/javascript">\n</script>\n', "")

io.open("offline/modern.html", "w", encoding="utf-8", newline="\n").write(src)
print("wrote offline/modern.html")
