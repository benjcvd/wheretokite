"""Is the forecast really worse in Morocco, or were the airports the problem? (WHE-241)

WHE-239 found a Go came true only 65-74 % of the time in Morocco (85 % in Spain and France), but its
Morocco truth was two airports set back from the beaches. Here every region is judged with the same
yardstick: wind measured over the sea by satellite (ascat.py), at the nearest clean sea cell.

Forecast = what the app shows (WHE-239 'new' set): mean of Météo-France seamless (beach cell, days
0-3), ECMWF 9 km and GFS (sea cells), read at the spot, Open-Meteo Previous Runs, interpolated to
the satellite's minute. Also the same three models read at the satellite cell itself (sea cells),
to separate "the model is off over the water" from "the spot's wind differs from 20 km out".

Scores per region, 07-17 UTC passes, days ahead 1-3 pooled (riders plan 1-4 days ahead):
  bias, MAE (kn); 'Go-like' hit rate: of the passes where the forecast said >= 15 kn, the share
  where the sea measured >= 12 kn; caught: of the passes measured >= 15 kn, the share the forecast
  put >= 12 kn. Intervals: 90 % bootstrap over dates (hours of a day aren't independent).
And at the two WHE-239 airports: airport minus sea at the same pass, to size the truth problem.

    python3 tools/backtest/ascat.py fetch 2026-08-08 2026-11-16
    python3 tools/backtest/whe241.py > tools/backtest/results/whe241.md
"""
import datetime as dt
import os
import random
import statistics
import sys

sys.path.insert(0, os.path.dirname(__file__))
import ascat  # noqa: E402
from stations import metar_obs  # noqa: E402
from whe87 import fetch as prev_runs  # noqa: E402

START, END = "2026-08-08", "2026-11-16"
MF, EC9, GFS = "meteofrance_seamless", "ecmwf_ifs", "gfs_seamless"
APP = [(MF, "land"), (EC9, "sea"), (GFS, "sea")]
AT_CELL = [(MF, "sea"), (EC9, "sea"), (GFS, "sea")]
MF_LAST = 3
LEADS = [0, 1, 2, 3]
GO_FC, GO_OBS = 15, 12
AIRPORTS = {"ma-dakhla-oum-labouir-westpoint": "GMMH", "ma-essaouira": "GMMI"}
FAMILY = {"metopb": "Metop 12.5 km (~10 UTC)", "metopc": "Metop 12.5 km (~10 UTC)",
          "hy2c-asc": "HY-2C 25 km (any hour)", "hy2c-des": "HY-2C 25 km (any hour)"}


def at(series, t):
    """Forecast interpolated to datetime t from {'YYYY-MM-DDTHH': (kn, dir)}; None if an end is missing."""
    h0 = t.replace(minute=0, second=0)
    a, b = series.get(h0.strftime("%Y-%m-%dT%H")), series.get((h0 + dt.timedelta(hours=1)).strftime("%Y-%m-%dT%H"))
    if not a or not b:
        return None
    w = t.minute / 60
    return a[0] * (1 - w) + b[0] * w


def mix(fcs, keys, lead, t):
    vals = []
    for k in keys:
        if k[0] == MF and lead > MF_LAST:
            continue
        v = at(fcs[k][lead], t)
        if v is None:
            return None
        vals.append(v)
    return sum(vals) / len(vals) if vals else None


def collect():
    spots, cells, obs = ascat.load_spots(), ascat.cells(), ascat.readings(START, END)
    rows = []
    for sid in ascat.SPOTS:
        s = spots[sid]
        fc_spot = {k: prev_runs(s["latitude"], s["longitude"], k[0], k[1], START, END) for k in APP}
        fc_cell = {}
        for p in ("metopb", "hy2c-asc", "hy2c-des"):
            c = cells.get(f"{p}|{sid}")
            if c:
                fc_cell[p] = {k: prev_runs(c["lat"], c["lon"], k[0], k[1], START, END) for k in AT_CELL}
        for product, t, kn, _ in obs.get(sid, []):
            if not (7 <= t.hour < 17):
                continue
            fam = "metopb" if product.startswith("metop") else product
            if not cells.get(f"{fam}|{sid}"):
                continue
            for lead in LEADS:
                f = mix(fc_spot, APP, lead, t)
                if f is None:
                    continue
                fcc = mix(fc_cell[fam], AT_CELL, lead, t) if fam in fc_cell else None
                rows.append({"spot": sid, "group": ascat.group(sid), "family": FAMILY[product], "lead": lead,
                             "day": t.date().isoformat(), "t": t, "obs": kn, "fc": f, "fc_cell": fcc,
                             "km": cells[f"{fam}|{sid}"]["km"]})
    return rows


# MARK: Scores

def score(rows, key="fc"):
    rs = [r for r in rows if r[key] is not None]
    if not rs:
        return None
    err = [r[key] - r["obs"] for r in rs]
    said = [r for r in rs if r[key] >= GO_FC]
    real = [r for r in rs if r["obs"] >= GO_FC]
    return {"n": len(rs), "days": len({r["day"] for r in rs}), "bias": statistics.mean(err),
            "mae": statistics.mean(abs(e) for e in err),
            "hit": sum(r["obs"] >= GO_OBS for r in said) / len(said) if said else None, "n_said": len(said),
            "caught": sum(r[key] >= GO_OBS for r in real) / len(real) if real else None, "n_real": len(real)}


def boot(rows, fn, reps=500, seed=241):
    """90 % interval of fn(rows) resampling whole dates."""
    by = {}
    for r in rows:
        by.setdefault(r["day"], []).append(r)
    keys = list(by)
    rnd = random.Random(seed)
    vals = []
    for _ in range(reps):
        sample = [r for k in (rnd.choice(keys) for _ in keys) for r in by[k]]
        v = fn(sample)
        if v is not None:
            vals.append(v)
    vals.sort()
    return (vals[int(0.05 * len(vals))], vals[int(0.95 * len(vals)) - 1]) if vals else None


def f1(x):
    return "–" if x is None else f"{x:+.1f}"


def pc(x):
    return "–" if x is None else f"{100 * x:.0f} %"


def iv(t, fmt):
    return "" if not t else f" ({fmt(t[0])}…{fmt(t[1])})"


def region_table(rows, family, leads):
    rs = [r for r in rows if r["family"] == family and r["lead"] in leads]
    print(f"\n#### {family}, days ahead {leads[0]}–{leads[-1]}\n")
    print("| Region | passes (dates) | median km to sea cell | Bias at spot (kn) | MAE | Bias at sea cell | "
          "Forecast ≥ 15 → sea ≥ 12 | Sea ≥ 15 → forecast ≥ 12 | Same two, models read at the sea cell |")
    print("|---|---|---|---|---|---|---|---|---|")
    for g in ("Morocco", "Canaries", "Spain/France"):
        sub = [r for r in rs if r["group"] == g]
        sc = score(sub)
        if not sc:
            continue
        cell = score(sub, "fc_cell")
        b = boot(sub, lambda x: (score(x) or {}).get("bias"))
        h = boot(sub, lambda x: (score(x) or {}).get("hit"))
        c = boot(sub, lambda x: (score(x) or {}).get("caught"))
        kms = statistics.median(r["km"] for r in sub)
        hc = boot(sub, lambda x: (score(x, "fc_cell") or {}).get("hit"))
        same = (f"{pc(cell['hit'])}{iv(hc, pc)} of {cell['n_said']}; {pc(cell['caught'])} of {cell['n_real']}"
                if cell else "–")
        print(f"| {g} | {sc['n']} ({sc['days']}) | {kms:.0f} | {f1(sc['bias'])}{iv(b, f1)} | {sc['mae']:.1f} | "
              f"{f1(cell['bias']) if cell else '–'} | {pc(sc['hit'])}{iv(h, pc)} of {sc['n_said']} | "
              f"{pc(sc['caught'])}{iv(c, pc)} of {sc['n_real']} | {same} |")
    return rs


def diff(rows, family, leads, a, b, metric):
    rs = [r for r in rows if r["family"] == family and r["lead"] in leads and r["group"] in (a, b)]

    def d(x):
        sa, sb = score([r for r in x if r["group"] == a]), score([r for r in x if r["group"] == b])
        if not sa or not sb or sa[metric] is None or sb[metric] is None:
            return None
        return sa[metric] - sb[metric]
    return d(rs), boot(rs, d)


def per_spot(rows, leads):
    print("\n#### Per spot (Metop, days 1–3)\n")
    print("| Spot | sea cell km | passes | Bias at spot | Bias at sea cell | MAE | Forecast ≥ 15 → sea ≥ 12 |")
    print("|---|---|---|---|---|---|---|")
    for sid in ascat.SPOTS:
        sub = [r for r in rows if r["spot"] == sid and r["lead"] in leads and r["family"].startswith("Metop")]
        sc = score(sub)
        if not sc:
            print(f"| {sid} | – | 0 | | | | |")
            continue
        cell = score(sub, "fc_cell")
        print(f"| {sid} | {sub[0]['km']:.0f} | {sc['n']} | {f1(sc['bias'])} | {f1(cell['bias']) if cell else '–'} | "
              f"{sc['mae']:.1f} | {pc(sc['hit'])} of {sc['n_said']} |")


def airports(rows):
    """Airport minus sea at the same pass (Metop, the 12.5 km cell), and forecast minus each."""
    print("\n#### Airport vs sea, same moment (Metop passes)\n")
    print("| Spot | Airport | passes | Airport − sea (kn) | Forecast − airport | Forecast − sea |")
    print("|---|---|---|---|---|---|")
    for sid, icao in AIRPORTS.items():
        ob = metar_obs(icao, START, END)[0]
        sub = [r for r in rows if r["spot"] == sid and r["lead"] == 1 and r["family"].startswith("Metop")]
        trip = []
        for r in sub:
            a = at(ob, r["t"])
            if a is not None:
                trip.append((a, r["obs"], r["fc"]))
        if not trip:
            print(f"| {sid} | {icao} | 0 | | | |")
            continue
        print(f"| {sid} | {icao} | {len(trip)} | {f1(statistics.mean(a - s for a, s, _ in trip))} | "
              f"{f1(statistics.mean(f - a for a, _, f in trip))} | {f1(statistics.mean(f - s for _, s, f in trip))} |")


def days_by_hand(rows):
    print("\n#### Largest misses in Morocco (Metop, day 1)\n")
    sub = sorted((r for r in rows if r["group"] == "Morocco" and r["lead"] == 1 and r["family"].startswith("Metop")),
                 key=lambda r: -abs(r["fc"] - r["obs"]))[:8]
    for r in sub:
        cell = "" if r["fc_cell"] is None else f", forecast at sea cell {r['fc_cell']:.1f}"
        print(f"- {r['spot']} {r['t']:%Y-%m-%d %H:%M} UTC: forecast {r['fc']:.1f} kn, sea {r['obs']:.1f} kn{cell}")


def main():
    rows = collect()
    print(f"# WHE-241: forecast vs wind measured over the sea by satellite, {START} → {END}\n")
    print(f"{len(rows)} forecast-pass pairs (all leads). Spots: {len(ascat.SPOTS)}. Truth: Copernicus Marine L3 "
          "scatterometer winds (stress-equivalent 10 m), nearest clean sea cell.")
    for fam in ("Metop 12.5 km (~10 UTC)", "HY-2C 25 km (any hour)"):
        for leads in ([1, 2, 3], [0]):
            region_table(rows, fam, leads)
        for metric in ("bias", "hit"):
            for other in ("Spain/France", "Canaries"):
                d, i = diff(rows, fam, [1, 2, 3], "Morocco", other, metric)
                fmt = f1 if metric == "bias" else (lambda x: "–" if x is None else f"{100 * x:+.0f} pts")
                print(f"\nMorocco − {other}, {metric}, {fam}, d1–3: {fmt(d)}{iv(i, fmt)}")
    per_spot(rows, [1, 2, 3])
    airports(rows)
    days_by_hand(rows)


if __name__ == "__main__":
    main()
