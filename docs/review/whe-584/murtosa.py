"""Murtosa: one delay against Cais do Bico's official corrections, eased between spring and neap tides
by the size of each Aveiro tide. WHE-584. Usage: python3 murtosa.py CACHE_DIR (project root)"""
import io, os, re, sys, contextlib
from datetime import datetime as D, timedelta as T
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
with contextlib.redirect_stdout(io.StringIO()):
    from checks import S, pg
from official import curve, wrong

src = open("docs/review/whe-582/compare_ports.py").read()
ns = {"re": re, "D": D}
exec(src[src.index("M=["):src.index("P=[")].replace(",b>ml)", ",b)"), ns)
SP, NE = {True: 3.30, False: 0.70}, {True: 2.63, False: 1.37}  # Aveiro heights at springs / neaps
MIN = {True: (79, 97), False: (116, 161)}                      # minutes after Aveiro at springs / neaps


def corrected(t, h):
    hi = h > 2.0
    u = min(1, max(0, (h - SP[hi]) / (NE[hi] - SP[hi])))
    return t + T(minutes=round(MIN[hi][0] + u * (MIN[hi][1] - MIN[hi][0]))), hi


O = curve(sorted(corrected(t, h) for t, h in ns["parse"](pg, 2.0)))
for d in range(0, 171, 15):
    print(d, "min: open wrongly %d, shut wrongly %d, of %d h" % wrong("not-low", O, S, d))
