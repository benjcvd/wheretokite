"""Delay of tide gauges (IOC sea level monitoring) behind Open-Meteo sea level. WHE-583
Usage: python3 lag.py CACHE_DIR START END   (dates, up to 30 days; CACHE_DIR holds stations.json,
from https://www.ioc-sealevelmonitoring.org/service.php?query=stationlist&showall=all)"""
import json, os, sys, time, urllib.parse, urllib.request
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime as D, timezone as Z
import numpy as np

C, A, B = sys.argv[1:4]
GROUPS = {
    "DE/DK": "cuxh helg bork horn esbj",
    "NL": "delf harl ters denh vlis trnz",
    "UK": "plym ptis bour ptmt nhav hasp dove shee harw lowe crom immi leit abed heys live mumb hink mhav fish barm ilfa",
    "IE": "kis1 ball cast",
    "FR": "boul diep leha ouis cher diel stma stqy bres conc tudy lecy herb leso larp iaix port arca",
    "ES": "gij2 san2 cadi huel vig2",
    "PT": "casc setu lgos sagr albu",
    "MA": "noua",
    "NZ": "auct mnkt wlgt",
    "ocean": "pdas hilo hono papa ascen stcr prin easter mare bdto pmur",
}
G = {}
for x in json.load(open(C + "/stations.json")):
    G.setdefault(x["Code"], x)


def get(url, path):
    if not os.path.exists(path):
        for k in range(3):
            try:
                b = urllib.request.urlopen(url, timeout=50).read()
                json.loads(b)
                break
            except Exception:
                if k == 2:
                    raise
                time.sleep(2)
        with open(path, "wb") as f:
            f.write(b)
    return json.load(open(path))


def sec(s):
    return D.fromisoformat(s).replace(tzinfo=Z.utc).timestamp()


def gauge(c):
    url = "https://www.ioc-sealevelmonitoring.org/service.php?query=data&code=%s&timestart=%s&timestop=%s&format=json" % (c, A, B)
    try:
        r = get(url, "%s/g_%s_%s.json" % (C, c, A))
    except Exception as e:
        return c, str(e)[:60]
    by = {}
    for q in r:
        if q.get("slevel") is not None:
            by.setdefault(q["sensor"], []).append((sec(q["stime"]), q["slevel"]))
    return c, by


def cubic(t, v, x):
    """Catmull-Rom on the hourly model; nan where a source hour is missing."""
    f = (x - t[0]) / 3600
    i = np.clip(np.floor(f).astype(int), 1, len(v) - 3)
    u = f - i
    a, b, c, d = v[i - 1], v[i], v[i + 1], v[i + 2]
    return b + .5 * u * (c - a + u * (2 * a - 5 * b + 4 * c - d + u * (3 * (b - c) + d - a)))


def lag(o, t, v):
    """Delay (min) that best lines the model up with the gauge, its correlation, and at 0."""
    a = np.array(sorted(o))
    a = a[np.abs(a[:, 1] - np.median(a[:, 1])) < 9]
    _, inv = np.unique((a[:, 0] // 600).astype(int), return_inverse=True)
    n = np.bincount(inv)
    y, x = np.bincount(inv, a[:, 1]) / n, np.bincount(inv, a[:, 0]) / n
    k = (x > t[0] + 4 * 3600) & (x < t[-1] - 4 * 3600)
    x, y = x[k], y[k]

    def r(m):
        z = cubic(t, v, x - m * 60)
        g = np.isfinite(z)
        return np.corrcoef(z[g], y[g])[0, 1] if g.sum() > 1000 else -1

    T = np.arange(-120, 181, 3)
    R = [r(m) for m in T]
    j = int(np.argmax(R))
    return T[j], R[j], r(0)


codes = [(g, c) for g, v in GROUPS.items() for c in v.split() if c in G]
print("not listed:", [c for v in GROUPS.values() for c in v.split() if c not in G])
with ThreadPoolExecutor(5) as p:
    obs = dict(p.map(gauge, [c for _, c in codes]))
q = lambda k: ",".join(str(round(G[c][k], 4)) for _, c in codes)
M = get("https://marine-api.open-meteo.com/v1/marine?" + urllib.parse.urlencode(dict(
    latitude=q("Lat"), longitude=q("Lon"), hourly="sea_level_height_msl", timezone="GMT",
    start_date=A, end_date=B)), "%s/m_%s.json" % (C, A))
last = None
for (g, c), m in zip(codes, M):
    if g != last:
        print("##", g)
        last = g
    o, name = obs[c], G[c]["Location"]
    if not isinstance(o, dict) or not o:
        print("  ", c, name, "no data", o or "")
        continue
    t = np.array([sec(s) for s in m["hourly"]["time"]])
    v = np.array([np.nan if z is None else z for z in m["hourly"]["sea_level_height_msl"]], float)
    if np.isfinite(v).sum() < 100:
        print("  ", c, name, "no model water")
        continue
    out = ["%s %+d min r=%.3f (r0 %.3f)" % (s, *lag(w, t, v)) for s, w in o.items() if len(w) > 1000]
    print("  ", c, name, "range %.1f |" % (np.nanmax(v) - np.nanmin(v)), " ; ".join(out) or "too few readings")
