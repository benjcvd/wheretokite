"""Three cross-checks. WHE-584. Usage: python3 checks.py CACHE_DIR (project root, after gauges.py)
1. Official table at the spot minus official table at the gauge used in gauges.py.
2. Best curve fit for each month separately (is one delay right all year?).
3. Murtosa: Aveiro's official times + the official corrections of Cais do Bico."""
import json, os, re, statistics as st, sys
from datetime import datetime as D, timedelta as T
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from official import C, CLOCK, RWS, at, bsh, model, report
from gauges import MONTHS, corr, hourly, rws_month, wsv

spots = {s["id"]: s for s in json.load(open("Data/spots.json"))["spots"]}
print("1. minutes the spot's own table runs after the gauge's table")
for name, a, b in (("Norddeich", "790A", "111P"), ("Dornumersiel", "783P", "781P"), ("Neuharlingersiel", "780P", "779P"),
                   ("Sahlenburg", "677B", "506P"), ("Wremen", "735B", "737S"), ("Dorum / Spieka", "735A", "737S"),
                   ("Holmer Siel", "649B", "510P"), ("Wyk (Foehr)", "632P", "631P"), ("List West", "616P", "617P")):
    try:
        wsv(b); B = bsh(b); A = bsh(a)
    except Exception as e:
        print("  ", name, "failed", e); continue
    out = []
    for hi in (True, False):
        q = [t for t, h in B if h == hi]
        v = [min(((t - x).total_seconds() / 60 for x in q), key=abs) for t, h in A if h == hi]
        out.append("%.0f" % st.median(v) if v else "-")
    print("   %-18s high %s, low %s" % (name, *out))

print("2. best curve fit by month")


def fit(O, S):
    best = None
    for d in range(-20, 211, 5):
        p = [(at(S, t - T(minutes=d + CLOCK)), v) for t, v in O.items()]
        p = [x for x in p if x[0] is not None]
        r = corr(*zip(*p))
        best = max(best or (r, d), (r, d))
    return best[1]


for sid, c in RWS.items():
    S = model(spots[sid]["latitude"], spots[sid]["longitude"])
    print("  ", sid, {m: fit(hourly(rws_month((c, m))), S) for m in MONTHS}, flush=True)
print("   table minus model by quarter (high, low):")
for sid, c in (("de-husum-dockkoog", "510P"), ("de-dagebull", "635P"), ("de-sylt-list-konigshafen", "617P"),
               ("de-sylt-hornum-mowennest", "624P"), ("de-fohr-nieblum", "631P")):
    from official import turns
    tm = turns(model(spots[sid]["latitude"], spots[sid]["longitude"]))
    ev = bsh(c); row = []
    for q in range(4):
        cell = []
        for hi in (True, False):
            o = [t for t, h in ev if h == hi]
            v = [min(((t - e).total_seconds() / 60 for t in o), key=abs) - CLOCK for e, h in tm if h == hi and (e.month - 1) // 3 == q]
            cell.append(round(st.median(v)))
        row.append(tuple(cell))
    print("  ", sid, row)

print("3. Murtosa")
txt = open("/tmp/whe582/t2026.txt").read()  # docs/review/whe-582/extract_table.py
src = open("docs/review/whe-582/compare_ports.py").read()
ns = {"re": re, "D": D}
exec(src[src.index("M=["):src.index("P=[")], ns)
pages = re.split(r"\n=====PAGE \d+\n", txt)
pg = "\n".join(q for q in pages if re.search("AVEIRO", q[:400], re.I) and "Horas do Fuso" in q
               and len(re.findall(r"\d\d:\d\d", q)) > 100 and "horárias" not in q[:400])
ev = ns["parse"](pg, 2.0)
print("   Aveiro tides read:", len(ev))
s = spots["pt-murtosa-ria-de-aveiro"]
S = model(s["latitude"], s["longitude"])
report(s["id"], s["tide"], "Aveiro port", ev, S)
for name, hi, lo in (("Cais do Bico, spring tides", 79, 116), ("Cais do Bico, neap tides", 97, 161)):
    report(s["id"], s["tide"], name, sorted((t + T(minutes=hi if h else lo), h) for t, h in ev), S)
