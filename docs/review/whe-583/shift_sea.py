"""Moves saved Open-Meteo sea levels 30 min later, as the app does. WHE-583
Usage: python3 shift_sea.py IN.json OUT.json   (hourly=sea_level_height_msl)"""
import json, sys
d = json.load(open(sys.argv[1]))
v = d["hourly"]["sea_level_height_msl"]
out = [None] * len(v)
for i in range(2, len(v) - 1):
    a, b, c, e = v[i - 2:i + 2]
    if None not in (a, b, c, e):
        out[i] = (-a + 9 * b + 9 * c - e) / 16
d["hourly"]["sea_level_height_msl"] = out
json.dump(d, open(sys.argv[2], "w"))
