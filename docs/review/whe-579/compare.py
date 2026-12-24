"""Which tide rule best matches René Egli's lagoon tables? (WHE-579)
Usage: python3 compare.py DIR   DIR has 2025.pdf, 2026.pdf (the school's tables) and
sea2025.json, sea2026.json (Open-Meteo marine, hourly=sea_level_height_msl, timezone=GMT)."""
import datetime as D, json, re, sys
import pypdf
from zoneinfo import ZoneInfo
root = sys.argv[1]; tz = ZoneInfo("Atlantic/Canary")
table = {}
for y in (2025, 2026):
    month, prev = 0, 99
    for page in pypdf.PdfReader("%s/%d.pdf" % (root, y)).pages:
        for m in re.finditer(r"^\s*(\d\d)\s+(?:Mo|Tu|We|Th|Fr|Sa|Su)\b[ \t]*(?:(\d\d:\d\d)\s+(\d+)|(\*))?", page.extract_text(), re.M):
            day = int(m[1])
            if day <= prev: month += 1
            prev = day
            d = D.date(y, month, day)
            table[d] = int(m[3]) if m[2] else 0 if m[4] else None   # None = left blank
    assert month == 12, (y, month)
days = {}
for y in (2025, 2026):
    h = json.load(open("%s/sea%d.json" % (root, y)))["hourly"]
    for t, v in zip(h["time"], h["sea_level_height_msl"]):
        if v is None: continue
        l = D.datetime.fromisoformat(t).replace(tzinfo=D.timezone.utc).astimezone(tz)
        days.setdefault(l.date(), {})[l.hour] = v
rows = [(d, x, table[d]) for d, x in sorted(days.items()) if len(x) >= 23 and table.get(d) is not None]
dry = [r for r in rows if r[2] == 0]; good = [r for r in rows if r[2] >= 50]; low = [r for r in rows if 0 < r[2] < 50]
print(rows[0][0], rows[-1][0], "| days", len(rows), "dry", len(dry), "under 50 cm", len(low), "good", len(good))
def opens(x, ok): return any(ok(x, k) and ok(x, k + 1) for k in range(10, 18))
def rel(x, k): lo, hi = min(x.values()), max(x.values()); return (x[k] - lo) / (hi - lo)
rules = {"around high tide (existing)": lambda x, k: rel(x, k) >= .6}
for r in (1.6, 1.8, 2.0): rules["high tide, day's range >= %.1f m" % r] = lambda x, k, r=r: rel(x, k) >= .6 and max(x.values()) - min(x.values()) >= r
for c in range(40, 72, 2): rules["level >= %.2f m" % (c / 100)] = lambda x, k, c=c: x[k] >= c / 100
rules["level >= 0.55 m"] = lambda x, k: x[k] >= .55
def score(rs, f):
    a = [opens(x, f) for _, x, t in rs if t < 50]; g = [opens(x, f) for _, x, t in rs if t >= 50]
    return sum(a), len(a), sum(g), len(g)
for n, f in sorted(rules.items()):
    g, ng = score(rows, f)[2:]; a, na = sum(opens(x, f) for _, x, _ in dry), len(dry); s = sum(opens(x, f) for _, x, _ in low)
    # Right = open when the school lists 50 cm or more, closed otherwise (dry or too shallow).
    print("%-36s right %5.1f%% | dry days open %3d/%d | good days kept %3d/%d | under 50 cm open %2d/%d" % (n, 100 * (na - a + g + len(low) - s) / len(rows), a, na, g, ng, s, len(low)))
# Pick the level on one half of the months, score it on the other.
half = lambda p: [r for r in rows if r[0].month % 2 == p]
lv = [n for n in rules if n.startswith("level")]
acc = lambda rs, n: (lambda s: (s[1] - s[0] + s[2]) / (s[1] + s[3]))(score(rs, rules[n]))
for p in (0, 1):
    b = max(lv, key=lambda n: acc(half(p), n)); print("best on", ("even", "odd")[p], "months:", b, "-> on the others: %.1f%%" % (100 * acc(half(1 - p), b)))
for n in ("level >= 0.50 m", "level >= 0.55 m", "level >= 0.60 m"):
    print(n, "wrongly open:", [(str(d), round(max(x[k] for k in range(10, 19)), 2)) for d, x, t in dry if opens(x, rules[n])])
