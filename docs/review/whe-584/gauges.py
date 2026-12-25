"""Measured water levels against Open-Meteo at each spot: which delay suits the tide rule. WHE-584
Usage: python3 gauges.py CACHE_DIR   (from the project root, after official.py)
Germany: WSV gauges (Pegelonline, last 30 days only). Netherlands: Rijkswaterstaat, 4 months of 2026.
Arcachon: Eyrac gauge (IOC, last 30 days of a run; the dates are ARC below)."""
import json, os, sys, urllib.request
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime as D, timedelta as T, timezone as Z
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from official import C, CLOCK, RWS, at, factor, get, model, utc

DE = {  # spot: BSH station whose file names the WSV gauge
    "de-butjadingen-tossens": "768P", "de-wremen": "737S", "de-dorum-neufeld": "737S", "de-schillig": "761P",
    "de-dornumersiel": "781P", "de-neuharlingersiel": "779P", "de-norddeich": "111P",
    "de-cuxhaven-kugelbake": "506P", "de-cuxhaven-sahlenburg": "506P", "de-busum-perlebucht": "505P",
    "de-husum-dockkoog": "510P", "de-fohr-nieblum": "631P", "de-dagebull": "635P",
    "de-sylt-hornum-mowennest": "624P", "de-sylt-list-konigshafen": "617P", "dk-rm-snderstrand": "617P"}
MONTHS = ("2026-03", "2026-06", "2026-09", "2026-11")
ARC = ("2026-11-23", "2026-12-22")
SOUTH = ("fr-bassin-d-arcachon-la-hume", "fr-bassin-d-arcachon-andernos-le-betey")


def hourly(raw):
    """Mean of the readings within 5 min of each hour."""
    by = {}
    for t, v in raw:
        h = (t + T(minutes=30)).replace(minute=0, second=0, microsecond=0)
        if abs(t - h) <= T(minutes=5):
            by.setdefault(h, []).append(v)
    return {h: sum(v) / len(v) for h, v in by.items()}


def wsv(code):
    b = get("bsh_%s.json" % code, "https://gezeiten.bsh.de/data/DE_%s_tides.json" % code.rjust(5, "_"))
    r = get("wsv_%s.json" % code, "https://www.pegelonline.wsv.de/webservices/rest-api/v2/stations/%s/W/measurements.json?start=P31D" % b["pegelonline_uuid"])
    return hourly((utc(x["timestamp"]), x["value"] / 100) for x in r)


def rws_month(a):
    code, m = a
    end = D.fromisoformat(m + "-01") + T(days=30)
    d = get("rwsm_%s_%s.json" % (code, m), "https://ddapi20-waterwebservices.rijkswaterstaat.nl/ONLINEWAARNEMINGENSERVICES/OphalenWaarnemingen", {
        "Locatie": {"Code": code},
        "AquoPlusWaarnemingMetadata": {"AquoMetadata": {
            "Compartiment": {"Code": "OW"}, "Groepering": {"Code": ""},
            "Grootheid": {"Code": "WATHTE"}, "ProcesType": "meting"}},
        "Periode": {"Begindatumtijd": m + "-01T00:00:00.000+00:00", "Einddatumtijd": end.isoformat() + ".000+00:00"}})
    return [(utc(x["Tijdstip"]), x["Meetwaarde"]["Waarde_Numeriek"] / 100) for w in d["WaarnemingenLijst"]
            for x in w["MetingenLijst"] if x["Meetwaarde"].get("Waarde_Numeriek") is not None and abs(x["Meetwaarde"]["Waarde_Numeriek"]) < 900]


def ioc(code):
    r = get("ioc_%s.json" % code, "https://www.ioc-sealevelmonitoring.org/service.php?query=data&code=%s&timestart=%s&timestop=%s&format=json" % (code, *ARC))
    by = {}
    for q in r:
        if q.get("slevel") is not None:
            by.setdefault(q["sensor"], []).append((D.fromisoformat(q["stime"].strip()), q["slevel"]))
    return hourly(max(by.values(), key=len))


def corr(x, y):
    n = len(x); a = sum(x) / n; b = sum(y) / n
    return sum((p - a) * (q - b) for p, q in zip(x, y)) / (sum((p - a) ** 2 for p in x) * sum((q - b) ** 2 for q in y)) ** .5


def sweep(sid, rule, station, O, S):
    days = sorted({t.date() for t in O})
    days = [D(d.year, d.month, d.day) for d in days]
    days = [d for d in days if all(d + T(hours=h) in O for h in range(24))]
    res = []
    for delay in range(0, 211, 10):
        bad = miss = n = 0
        x, y = [], []
        for d in days:
            m = [at(S, d + T(hours=h) - T(minutes=delay + CLOCK)) for h in range(24)]
            if None in m:
                continue
            o = [O[d + T(hours=h)] for h in range(24)]
            x += m; y += o
            f = lambda v, h: factor(rule, (v[h] - min(v)) / (max(v) - min(v)))
            for h in range(6, 19):
                p, q = f(o, h), f(m, h)
                n += 1
                bad += p == 0 and q >= .5
                miss += p == 1 and q <= .5
        res.append((delay, bad, miss, n, corr(x, y)))
    show = lambda r: "%d min: open wrongly %d, shut wrongly %d, r %.3f" % (r[0], r[1], r[2], r[4])
    b = min(res, key=lambda r: r[1] + r[2])
    c = max(res, key=lambda r: r[4])
    ok = [r[0] for r in res if r[1] + r[2] <= b[1] + b[2] + max(2, .003 * r[3])]
    print("%-40s %-8s %-31s %5d h | now %s | best %s | as good: %d to %d | best curve fit %d" % (
        sid, rule, station, b[3], show(res[0])[7:], show(b), min(ok), max(ok), c[0]), flush=True)


if __name__ == "__main__":
    spots = {s["id"]: s for s in json.load(open("Data/spots.json"))["spots"]}
    with ThreadPoolExecutor(4) as p:
        nl = dict(zip([(c, m) for c in RWS.values() for m in MONTHS],
                      p.map(rws_month, [(c, m) for c in RWS.values() for m in MONTHS])))
        de = dict(zip(set(DE.values()), p.map(wsv, set(DE.values()))))
        arc = ioc("arca")
        S = dict(p.map(lambda i: (i, model(spots[i]["latitude"], spots[i]["longitude"])), [*DE, *RWS, *SOUTH]))
    for sid, c in DE.items():
        sweep(sid, spots[sid]["tide"], c, de[c], S[sid])
    for sid, c in RWS.items():
        sweep(sid, spots[sid]["tide"], c, hourly(x for m in MONTHS for x in nl[c, m]), S[sid])
    for sid in SOUTH:
        sweep(sid, spots[sid]["tide"], "Arcachon Eyrac", arc, S[sid])
