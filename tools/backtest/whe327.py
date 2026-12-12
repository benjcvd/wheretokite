"""WHE-327: which Météo-France model fills each hour of Open-Meteo's "meteofrance_seamless".

For every run (every 3 h) in a period, fetches that run of seamless, AROME HD (1.3 km),
AROME France (2.5 km) and ARPEGE Europe from Open-Meteo's single-runs API, then labels each
hour of seamless by the model it copies (±0.05 kn), by hours after the run starts.

    python3 tools/backtest/whe327.py --from 2026-12-01T00:00 --to 2026-12-09T21:00
    python3 tools/backtest/whe327.py --lat 42.89825 --lon 3.05462 --from ... --to ...

~4 calls per run and spot, cached in tools/backtest/.cache/whe327/.
"""
import argparse, collections, datetime as D, json, os, urllib.parse, urllib.request

HERE = os.path.dirname(__file__)
CACHE = os.path.join(HERE, ".cache", "whe327")
SEAM, HD, F25, ARP = ("meteofrance_seamless", "meteofrance_arome_france_hd",
                      "meteofrance_arome_france", "meteofrance_arpege_europe")
SHORT = {HD: "AROME 1.3", F25: "AROME 2.5", ARP: "ARPEGE"}
BANDS = [(0, 6), (7, 24), (25, 48), (49, 51), (52, 102)]


def get(model, run, lat, lon):
    os.makedirs(CACHE, exist_ok=True)
    path = os.path.join(CACHE, f"run_{lat}_{lon}_{model}_{run}.json")
    if os.path.exists(path):
        return json.load(open(path))
    q = urllib.parse.urlencode(dict(latitude=lat, longitude=lon, hourly="wind_speed_10m", models=model,
                                    run=run, wind_speed_unit="kn", cell_selection="land", timezone="UTC"))
    d = json.load(urllib.request.urlopen("https://single-runs-api.open-meteo.com/v1/forecast?" + q, timeout=60))
    json.dump(d, open(path, "w"))
    return d


def label(run, lat, lon):
    """lead hour -> (label, seamless, {model: value})."""
    ser = {}
    for m in (SEAM, HD, F25, ARP):
        d = get(m, run, lat, lon)
        if "hourly" in d:
            ser[m] = dict(zip(d["hourly"]["time"], d["hourly"]["wind_speed_10m"]))
    t0 = D.datetime.fromisoformat(run)
    out = {}
    for t, v in ser.get(SEAM, {}).items():
        if v is None:
            continue
        vals = {m: ser[m].get(t) for m in (HD, F25, ARP) if m in ser}
        same = [m for m, x in vals.items() if x is not None and abs(x - v) < 0.05]
        if HD in same:
            lab = "AROME 1.3"            # ties with 2.5 or ARPEGE count as 1.3: it's the HD value
        elif same:
            lab = SHORT[same[0]]
        else:
            lab = "blend"
        out[int((D.datetime.fromisoformat(t) - t0).total_seconds() // 3600)] = (lab, v, vals)
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--lat", type=float, default=42.11566)   # L'Escala, Platja dels Riells
    ap.add_argument("--lon", type=float, default=3.13984)
    ap.add_argument("--from", dest="start", default="2026-12-01T00:00")
    ap.add_argument("--to", dest="end", default="2026-12-09T21:00")
    a = ap.parse_args()
    t, end = D.datetime.fromisoformat(a.start), D.datetime.fromisoformat(a.end)
    count = collections.defaultdict(collections.Counter)
    diff = []   # AROME 2.5 minus 1.3, leads 7-48
    runs = 0
    while t <= end:
        run = t.strftime("%Y-%m-%dT%H:%M")
        for lead, (lab, v, vals) in label(run, a.lat, a.lon).items():
            band = next((b for b in BANDS if b[0] <= lead <= b[1]), None)
            if band:
                count[band][lab] += 1
            if 7 <= lead <= 48 and vals.get(HD) is not None and vals.get(F25) is not None:
                diff.append(vals[F25] - vals[HD])
        runs += 1
        t += D.timedelta(hours=3)
    labs = ["AROME 1.3", "AROME 2.5", "ARPEGE", "blend"]
    print(f"# WHE-327: what Météo-France seamless serves, {a.lat},{a.lon}, {runs} runs {a.start} → {a.end}\n")
    print("| Hours after run start | Hours | " + " | ".join(labs) + " |")
    print("|---|---|" + "---|" * len(labs))
    for b in BANDS:
        n = sum(count[b].values())
        if n:
            print(f"| {b[0]}–{b[1]} | {n} | " + " | ".join(f"{100 * count[b][l] / n:.0f} %" for l in labs) + " |")
    if diff:
        diff.sort()
        print(f"\nAROME 2.5 minus 1.3 at this point, hours 7–48: mean {sum(diff) / len(diff):+.1f} kn, "
              f"median {diff[len(diff) // 2]:+.1f}, {len(diff)} hours.")


if __name__ == "__main__":
    main()
