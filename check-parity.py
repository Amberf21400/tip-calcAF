#!/usr/bin/env python3
"""Checks that the modern page (index.html) and the classic XP page (offline/classic.hta)
give the same answers. Needs: pip install playwright && playwright install chromium

    python3 check-parity.py
"""
import os, shutil, sys, tempfile
from playwright.sync_api import sync_playwright

root = os.path.dirname(os.path.abspath(__file__))
tmp = tempfile.mkdtemp()
shutil.copy(os.path.join(root, "index.html"), os.path.join(tmp, "modern.html"))
shutil.copy(os.path.join(root, "offline", "classic.hta"), os.path.join(tmp, "classic.html"))

# (units, full/half, depth mode, angle, depth, width, die height, base)
CASES = [
    ("um", "full", "direct", "30", "800", "1000", "", ""),
    ("um", "full", "direct", "12", "1500", "700", "", ""),
    ("um", "half", "direct", "15", "800", "1000", "", ""),
    ("um", "full", "hb", "30", "", "1000", "1500", "700"),
    ("mm", "full", "direct", "30", "0.8", "1", "", ""),
    ("mm", "half", "hb", "20", "", "2", "5", "3.5"),
    ("um", "full", "direct", "30", "900", "300", "", ""),      # not possible
    ("um", "full", "direct", "60", "300", "346.41", "", ""),   # exactly a sharp point
    ("um", "full", "direct", "180", "800", "1000", "", ""),    # angle too large
    ("um", "half", "direct", "90", "800", "1000", "", ""),
    ("um", "full", "direct", "30", "", "1000", "", ""),        # missing field
    ("um", "full", "direct", "30", "0", "1000", "", ""),
    ("um", "full", "hb", "30", "", "1000", "500", "700"),      # base taller than die
    ("um", "full", "hb", "30", "", "1000", "500", "-1"),
    ("um", "full", "direct", "30", "800", "1,000", "", ""),    # decimal comma / thousands
]

def run(page, url, button, c):
    units, ang, dmode, angle, depth, width, dh, bt = c
    page.goto(url); page.wait_for_timeout(200)
    page.click("#unitMm" if units == "mm" else "#unitUm")
    page.click("#modeHalf" if ang == "half" else "#modeFull")
    page.click("#depHB" if dmode == "hb" else "#depDirect")
    page.fill("#angle", angle); page.fill("#width", width)
    if dmode == "hb":
        page.fill("#dh", dh); page.fill("#bt", bt)
    else:
        page.fill("#cd", depth)
    page.click(button); page.wait_for_timeout(150)
    norm = lambda t: " ".join(t.split())
    return norm(page.inner_text("#result")), norm(page.inner_text("#pvcap"))

bad = 0
with sync_playwright() as p:
    b = p.chromium.launch()
    page = b.new_page(viewport={"width": 1280, "height": 800})
    for c in CASES:
        m = run(page, "file://" + os.path.join(tmp, "modern.html"), "text=Calculate", c)
        k = run(page, "file://" + os.path.join(tmp, "classic.html"), "input.btn", c)
        if m != k:
            bad += 1
            print("MISMATCH", c); print("  modern :", m); print("  classic:", k)
    b.close()
print("%d of %d cases identical" % (len(CASES) - bad, len(CASES)))
sys.exit(1 if bad else 0)
