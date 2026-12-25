"""Official 2026 high / low water times against Open-Meteo's sea level at each spot. WHE-584
Usage: python3 official.py CACHE_DIR   (needs network the first time; run from the project root)
Prints, per spot: official minus model minus the 30 min corrected everywhere (WHE-583), and what
each delay does to the spot's tide rule in daylight hours."""
import json, math, os, statistics as st, sys, time, urllib.parse, urllib.request
from datetime import datetime as D, timedelta as T, timezone as Z

C = sys.argv[1]
os.makedirs(C, exist_ok=True)
CLOCK = 30
BSH = {  # spot: station of the German tide office (BSH)
    "de-butjadingen-tossens": "771P 738P", "de-norddeich": "790A", "de-wremen": "735B",
    "de-dornumersiel": "783P", "de-neuharlingersiel": "780P", "de-schillig": "761P",
    "de-dorum-neufeld": "735A 735B", "de-cuxhaven-sahlenburg": "677B", "de-cuxhaven-kugelbake": "506P",
    "de-busum-perlebucht": "505P", "de-husum-dockkoog": "510P", "de-nordstrand-holmer-siel": "649B",
    "de-fohr-nieblum": "632P 631P", "de-dagebull": "635P", "de-sylt-hornum-mowennest": "624P",
    "de-sylt-list-konigshafen": "617P 616P", "dk-rm-snderstrand": "616P 617P", "dk-rm-lakolk": "616P"}
RWS = {  # spot: station of Rijkswaterstaat
    "nl-harlingen": "harlingen.waddenzee", "nl-delfzijl": "delfzijl", "nl-ameland-waddenzee": "ameland.nes",
    "nl-terschelling-groene-strand": "terschelling.west", "nl-texel-dijkmanshuizen": "texel.oudeschild",
    "nl-paulinapolder": "terneuzen", "nl-vrouwenpolder": "oosterschelde.roompotsluis.buiten"}


def get(name, url, body=None):
    path = os.path.join(C, name)
    if not os.path.exists(path):
        req = urllib.request.Request(url, json.dumps(body).encode() if body else None,
                                     {"Content-Type": "application/json"} if body else {})
        for k in range(3):
            try:
                b = urllib.request.urlopen(req, timeout=120).read()
                json.loads(b)
                break
            except Exception:
                if k == 2:
                    raise
                time.sleep(3)
        with open(path, "wb") as f:
            f.write(b)
    return json.load(open(path))


def utc(s):
    return D.fromisoformat(s).astimezone(Z.utc).replace(tzinfo=None)


def bsh(code):
    d = get("bsh_%s.json" % code, "https://gezeiten.bsh.de/data/DE_%s_tides.json" % code.rjust(5, "_"))
    y = next(v["2026"] for v in d["years"] if "2026" in v)
    return sorted((utc(e["timestamp"]), e["type"] == "HW") for e in y["hwnw_prediction"]["data"])


def rws(code):
    d = get("rws_%s.json" % code, "https://ddapi20-waterwebservices.rijkswaterstaat.nl/ONLINEWAARNEMINGENSERVICES/OphalenWaarnemingen", {
        "Locatie": {"Code": code},
        "AquoPlusWaarnemingMetadata": {"AquoMetadata": {
            "Compartiment": {"Code": "OW"}, "Groepering": {"Code": "GETETBRKD2"},
            "Grootheid": {"Code": "WATHTE"}, "ProcesType": "astronomisch"}},
        "Periode": {"Begindatumtijd": "2026-01-01T00:00:00.000+00:00", "Einddatumtijd": "2026-12-30T00:00:00.000+00:00"}})
    ev = sorted({(utc(m["Tijdstip"]), m["Meetwaarde"]["Waarde_Numeriek"]) for w in d["WaarnemingenLijst"] for m in w["MetingenLijst"]})
    mid = st.mean(h for _, h in ev)
    return [(t, h > mid) for t, h in ev]


def model(lat, lon):
    r = get("om_%.4f_%.4f.json" % (lat, lon), "https://marine-api.open-meteo.com/v1/marine?" + urllib.parse.urlencode(dict(
        latitude=round(lat, 4), longitude=round(lon, 4), hourly="sea_level_height_msl", timezone="GMT",
        start_date="2026-01-01", end_date="2026-12-22")))
    h = r["hourly"]
    return {D.fromisoformat(t): v for t, v in zip(h["time"], h["sea_level_height_msl"]) if v is not None}


def at(S, t):
    """Catmull-Rom through the four nearest hours, as the app does."""
    h = t.replace(minute=0, second=0)
    u = (t - h).total_seconds() / 3600
    p = [S.get(h + T(hours=k)) for k in (-1, 0, 1, 2)]
    if None in p:
        return None
    a, b, c, d = p
    return b + .5 * u * (c - a + u * (2 * a - 5 * b + 4 * c - d + u * (3 * (b - c) + d - a)))


def turns(S):
    out = []
    for t, b in S.items():
        a, c = S.get(t - T(hours=1)), S.get(t + T(hours=1))
        if a is None or c is None:
            continue
        if (b >= a and b > c) or (b <= a and b < c):
            q = a - 2 * b + c
            out.append((t + T(hours=.5 * (a - c) / q if q else 0), b > c))
    return out


def factor(rule, f):
    up = lambda x: min(1, max(0, (f - x + .15) / .15))
    dn = lambda x: min(1, max(0, (x + .15 - f) / .15))
    return {"high": up(.6), "low": dn(.4), "not-low": up(.3)}[rule]


def curve(ev):
    """Hourly official tide between table times: 0 at low water, 1 at high water, cosine between."""
    O = {}
    for (a, x), (b, y) in zip(ev, ev[1:]):
        if x == y or b - a > T(hours=9):
            continue
        t = a.replace(minute=0, second=0) + T(hours=1)
        while t <= b:
            O[t] = (x + y) / 2 + (x - y) / 2 * math.cos(math.pi * ((t - a) / (b - a)))
            t += T(hours=1)
    return O


def wrong(rule, O, S, delay):
    """Daylight hours (6 to 18 UTC) at the wrong end of the rule: (open but shut in truth, shut but open in truth)."""
    bad = miss = n = 0
    day = D(2026, 1, 2)
    while day < D(2026, 12, 21):
        m = [at(S, day + T(hours=h) - T(minutes=delay + CLOCK)) for h in range(24)]
        o = [O.get(day + T(hours=h)) for h in range(24)]
        day += T(days=1)
        if None in m or None in o:
            continue
        lo, hi = min(m), max(m)
        for h in range(6, 19):
            p, q = factor(rule, o[h]), factor(rule, (m[h] - lo) / (hi - lo))
            n += 1
            bad += p == 0 and q >= .5
            miss += p == 1 and q <= .5
    return bad, miss, n


def pct(v, p):
    return sorted(v)[int(p * (len(v) - 1))]


def report(sid, rule, station, ev, S):
    tm = turns(S)
    out = []
    for hi in (True, False):
        o = [t for t, h in ev if h == hi]
        v = []
        for e, h in tm:
            if h == hi and o:
                k = min(o, key=lambda t: abs(t - e))
                if abs(k - e) < T(hours=4.5):
                    v.append((k - e).total_seconds() / 60 - CLOCK)
        out.append("not in table" if not v else "%4d (%d to %d)" % (st.median(v), pct(v, .05), pct(v, .95)))
    if "not in table" in out:  # a flat that dries out: high water only
        print("%-32s %-8s %-34s high %-20s low %-20s |" % (sid, rule, station, *out))
        return
    O = curve(ev)
    W = {d: wrong(rule, O, S, d) for d in range(0, 166, 5)}
    best = min(W, key=lambda d: W[d][0] + W[d][1])
    print("%-32s %-8s %-34s high %-20s low %-20s | best %3d: open wrongly %d, shut wrongly %d; now %d, %d of %d h" % (
        sid, rule, station, *out, best, *W[best][:2], *W[0]))


if __name__ == "__main__":
    spots = {s["id"]: s for s in json.load(open("Data/spots.json"))["spots"]}
    for table, read in ((BSH, bsh), (RWS, rws)):
        for sid, codes in table.items():
            s = spots[sid]
            S = model(s["latitude"], s["longitude"])
            for code in codes.split():
                report(sid, s["tide"], code, read(code), S)
