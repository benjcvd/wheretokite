"""Are the app's gusts too low in strong wind? (WHE-326, L'Escala tramuntana, 11 Dec 2026)

The app's gust = mean of the three models' gusts (Météo-France seamless on the beach cell,
ECMWF IFS and GFS on their sea cell). This compares that and a few alternatives with the
measured maximum gust at official coastal masts of the Gulf of Roses / Roussillon:

- Meteocat XEMA (var 50 = max gust at 10 m, 30 = mean speed; half-hourly, start-of-period
  stamps): U2 Sant Pere Pescador, D4 Roses.
- Météo-France hourly files (FXI3S = max 3 s gust in the hour, FF = 10 min mean):
  Torreilles, Leucate (Cap Béar and Canet: no wind data this autumn).

Forecasts: Open-Meteo historical-forecast API (first hours of each run, i.e. day 0), per
model, read at the station with the app's cell rule. ECMWF gusts are not archived past day 0
in Previous Runs, so a day-1 check covers MF/AROME/GFS only (--lead1).

    python3 tools/backtest/whe326.py --start 2026-09-01 --end 2026-12-08 > tools/backtest/results/whe326.md
"""
import argparse
import datetime
import gzip
import json
import os
import random
import statistics
import sys
import urllib.parse

sys.path.insert(0, os.path.dirname(__file__))
from model_backtest import fetch, months, KN_PER_MS  # noqa: E402
from stations import MF_URL  # noqa: E402

STATIONS = [
    {"src": "xema", "id": "U2", "name": "Sant Pere Pescador (Meteocat, 10 m, 8 km N of L'Escala)", "lat": 42.17716, "lon": 3.0968},
    {"src": "xema", "id": "D4", "name": "Roses (Meteocat, 10 m, 18 km NE)", "lat": 42.27068, "lon": 3.18147},
    # Cap Béar and Canet report no wind in Sep–Dec 2026 in the open files.
    {"src": "mf", "dept": "66", "id": "66212001", "name": "Torreilles (Météo-France, coast 7 m)", "lat": 42.755, "lon": 2.978333},
    {"src": "mf", "dept": "11", "id": "11202001", "name": "Leucate (Météo-France, 42 m)", "lat": 42.917333, "lon": 3.059667},
]
# model -> cell, as the app reads them (Forecast.swift cellByModel), plus AROME HD for reference.
MODELS = {"meteofrance_seamless": "land", "ecmwf_ifs": "sea", "gfs_seamless": "sea",
          "meteofrance_arome_france_hd": "land"}
APP = ["meteofrance_seamless", "ecmwf_ifs", "gfs_seamless"]
SHORT = {"meteofrance_seamless": "MF", "ecmwf_ifs": "ECMWF", "gfs_seamless": "GFS",
         "meteofrance_arome_france_hd": "AROME HD"}


def hour_shift(h, n):
    t = datetime.datetime.strptime(h, "%Y-%m-%dT%H") + datetime.timedelta(hours=n)
    return t.strftime("%Y-%m-%dT%H")


# MARK: observations: UTC hour (end of the hour, as Open-Meteo's gust) -> (mean kn, gust kn)

def xema_obs(st, start, end):
    vals = {"30": {}, "50": {}}
    for lo, hi in months(start, end):
        q = {"$select": "data_lectura,codi_variable,valor_lectura",
             "$where": f"codi_estacio='{st['id']}' AND codi_variable in('30','50') AND "
                       f"data_lectura between '{lo}T00:00:00' and '{hi}T23:59:59'",
             "$limit": "50000"}
        for r in json.loads(fetch("https://analisi.transparenciacatalunya.cat/resource/nzvn-apee.json?" + urllib.parse.urlencode(q))):
            vals[r["codi_variable"]][r["data_lectura"][:16]] = float(r["valor_lectura"]) * KN_PER_MS
    out = {}
    # periods starting at H-1:00 and H-1:30 make up the hour ending at H
    for t, g in vals["50"].items():
        if not t.endswith(":00"):
            continue
        g2 = vals["50"].get(t[:14] + "30")
        s1, s2 = vals["30"].get(t), vals["30"].get(t[:14] + "30")
        if g2 is None or s2 is None:
            continue
        out[hour_shift(t[:13], 1)] = (s2, max(g, g2))
    return out


_mf_lines = {}


def mf_obs(st, start, end):
    """FXI3S = strongest 3 s gust in the hour (the WMO gust, what models aim at). FXI is the
    instantaneous peak, ~10 kn higher in a tramuntana: not comparable."""
    if st["dept"] not in _mf_lines:
        _mf_lines[st["dept"]] = gzip.decompress(fetch(MF_URL.format(st["dept"]))).decode("latin-1").splitlines()
    lines = _mf_lines[st["dept"]]
    head = lines[0].split(";")
    i_t, i_ff, i_g = head.index("AAAAMMJJHH"), head.index("FF"), head.index("FXI3S")
    lo, hi = start.replace("-", "") + "00", end.replace("-", "") + "23"
    out = {}
    for line in lines[1:]:
        f = line.split(";")
        if f[0] != st["id"]:
            continue
        d = f[i_t].strip()
        if lo <= d <= hi and f[i_ff].strip() and f[i_g].strip():
            out[f"{d[0:4]}-{d[4:6]}-{d[6:8]}T{d[8:10]}"] = (float(f[i_ff]) * KN_PER_MS, float(f[i_g]) * KN_PER_MS)
    return out


# MARK: forecasts: model -> UTC hour -> (speed kn, gust kn)

def forecast(st, start, end, lead1=False):
    out = {}
    for m, cell in MODELS.items():
        out[m] = {}
        for lo, hi in months(start, end):
            if lead1:
                base = "https://previous-runs-api.open-meteo.com/v1/forecast"
                v = "wind_speed_10m_previous_day1,wind_gusts_10m_previous_day1"
            else:
                base = "https://historical-forecast-api.open-meteo.com/v1/forecast"
                v = "wind_speed_10m,wind_gusts_10m"
            q = {"latitude": st["lat"], "longitude": st["lon"], "hourly": v, "models": m,
                 "cell_selection": cell, "wind_speed_unit": "kn", "timezone": "GMT",
                 "start_date": lo, "end_date": hi}
            try:
                h = json.loads(fetch(base + "?" + urllib.parse.urlencode(q)))["hourly"]
            except Exception as e:  # noqa: BLE001
                print(f"{st['id']} {m} {lo}: {e}", file=sys.stderr)
                continue
            sk, gk = v.split(",")
            for t, s, g in zip(h["time"], h[sk], h[gk]):
                if s is not None and g is not None:
                    out[m][t[:13]] = (s, max(s, g))
    return out


# MARK: candidate gust estimators from the app's three models

def candidates(fc, h, lead1=False):
    models = [m for m in APP if not (lead1 and m == "ecmwf_ifs")]
    r = [fc[m][h] for m in models if h in fc[m]]
    if len(r) < len(models):
        return None
    gusts = [g for _, g in r]
    speeds = [s for s, _ in r]
    mean_s = sum(speeds) / len(speeds)
    out = {
        "App today: mean of gusts": sum(gusts) / len(gusts),
        "Max of the models' gusts": max(gusts),
        "Mean speed x mean gust factor": mean_s * (sum(g / max(s, 1) for s, g in r) / len(r)),
        "Mean speed x highest gust factor": mean_s * max(g / max(s, 1) for s, g in r),
    }
    rest = [fc[m][h][1] for m in models if m != "meteofrance_seamless"]
    out["Max of ECMWF, GFS (day 4+, no MF)"] = max(rest)
    for m in models:
        out[SHORT[m] + " alone"] = fc[m][h][1]
    if h in fc["meteofrance_arome_france_hd"]:
        out["AROME HD alone"] = fc["meteofrance_arome_france_hd"][h][1]
    out["_speed"] = mean_s
    return out


def run(args, lead1):
    rows = []   # (station, day, hour, obs speed, obs gust, {cand: gust})
    for st in STATIONS:
        obs = xema_obs(st, args.start, args.end) if st["src"] == "xema" else mf_obs(st, args.start, args.end)
        fc = forecast(st, args.start, args.end, lead1)
        n = 0
        for h, (s, g) in obs.items():
            c = candidates(fc, h, lead1)
            if c is None or "AROME HD alone" not in c:
                continue
            rows.append((st["id"], h[:10], h, s, g, c))
            n += 1
        print(f"{st['id']}: {len(obs)} obs hours, {n} matched", file=sys.stderr)
    return rows


def boot(days, f, n=1000, seed=1):
    rnd = random.Random(seed)
    keys = list(days)
    vals = []
    for _ in range(n):
        pick = [rnd.choice(keys) for _ in keys]
        v = f([r for k in pick for r in days[k]])
        if v is not None:
            vals.append(v)
    vals.sort()
    return vals[int(0.025 * len(vals))], vals[int(0.975 * len(vals))]


def report(rows, title, out):
    names = [k for k in rows[0][5] if not k.startswith("_")]
    out.append(f"\n## {title}\n")
    stations = sorted({r[0] for r in rows})

    # Daily max gust per station-day, on days where the measured max gust reached 30 kn.
    dmax = {}
    for st, day, h, s, g, c in rows:
        k = (st, day)
        d = dmax.setdefault(k, {"obs": 0, **{n: 0 for n in names}})
        d["obs"] = max(d["obs"], g)
        for n in names:
            d[n] = max(d[n], c.get(n, 0))
    strong = {k: v for k, v in dmax.items() if v["obs"] >= 30}
    out.append(f"Station-days with a measured gust of 30 kn or more: {len(strong)} "
               f"(of {len(dmax)}), over {len({k[1] for k in strong})} dates.\n")
    out.append("### Strongest gust of the day, on those days (kn; negative = forecast too low)\n")
    out.append("| Gust estimate | Bias | 95 % range (by date) | Mean abs error | Days read ≥ 5 kn low |")
    out.append("|---|---|---|---|---|")
    bydate = {}
    for k, v in strong.items():
        bydate.setdefault(k[1], []).append(v)
    for n in names:
        def bias(vs, n=n):
            return statistics.mean(v[n] - v["obs"] for v in vs) if vs else None
        lo, hi = boot(bydate, bias)
        vs = list(strong.values())
        mae = statistics.mean(abs(v[n] - v["obs"]) for v in vs)
        low5 = sum(v[n] - v["obs"] <= -5 for v in vs)
        out.append(f"| {n} | {bias(vs):+.1f} | {lo:+.1f} … {hi:+.1f} | {mae:.1f} | {low5}/{len(vs)} |")

    out.append("\n### Same, per station (bias on the day's strongest gust, kn)\n")
    out.append("| Gust estimate | " + " | ".join(stations) + " |")
    out.append("|---|" + "---|" * len(stations))
    for n in names:
        cells = []
        for s_ in stations:
            vs = [v for k, v in strong.items() if k[0] == s_]
            cells.append(f"{statistics.mean(v[n] - v['obs'] for v in vs):+.1f} ({len(vs)})" if vs else "–")
        out.append(f"| {n} | " + " | ".join(cells) + " |")

    # Hourly: catching a gust of 30 kn+ (safety) without crying wolf.
    out.append("\n### Hours with a gust of 30 kn or more: caught vs false alarms\n")
    out.append("| Gust estimate | Caught (of measured 30 kn+ hours) | False alarms (forecast 30+, measured < 25) | Hourly bias when measured ≥ 25 kn |")
    out.append("|---|---|---|---|")
    hits = [r for r in rows if r[4] >= 30]
    calm = [r for r in rows if r[4] < 25]
    big = [r for r in rows if r[4] >= 25]
    for n in names:
        caught = sum(r[5].get(n, 0) >= 30 for r in hits)
        fa = sum(r[5].get(n, 0) >= 30 for r in calm)
        fc30 = sum(r[5].get(n, 0) >= 30 for r in rows)
        b = statistics.mean(r[5][n] - r[4] for r in big if n in r[5])
        out.append(f"| {n} | {caught}/{len(hits)} ({100*caught/max(1,len(hits)):.0f} %) | "
                   f"{fa} of {fc30} forecast 30+ hours | {b:+.1f} |")

    # Context: does the station read the mean wind lower than the models (sheltering)?
    out.append("\n### Truth check: measured vs forecast mean wind and gust factor, hours ≥ 15 kn forecast\n")
    out.append("| Station | Hours | Measured mean / forecast mean | Measured gust / measured mean |")
    out.append("|---|---|---|---|")
    for s_ in stations:
        rs = [r for r in rows if r[0] == s_ and r[5]["_speed"] >= 15]
        if rs:
            ratio = statistics.mean(r[3] for r in rs) / statistics.mean(r[5]["_speed"] for r in rs)
            gf = statistics.mean(r[4] / max(r[3], 1) for r in rs)
            out.append(f"| {s_} | {len(rs)} | {ratio:.2f} | {gf:.2f} |")
    return strong


MAXK = "Max of the models' gusts"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--start", default="2026-09-01")
    ap.add_argument("--end", default="2026-12-08")
    a = ap.parse_args()
    out = [f"# WHE-326 gusts in strong wind, Gulf of Roses / Roussillon, {a.start} → {a.end}\n",
           "Stations: " + "; ".join(f"{s['id']} = {s['name']}" for s in STATIONS) + "."]
    rows0 = run(a, False)
    strong = report(rows0, "Day 0 (first hours of each run), all three app models", out)
    out.append("\n### The 10 windiest station-days (strongest gust, kn)\n")
    out.append("| Station | Date | Measured | App today | Max of models | MF | ECMWF | GFS | AROME HD |")
    out.append("|---|---|---|---|---|---|---|---|---|")
    for k, v in sorted(strong.items(), key=lambda kv: -kv[1]["obs"])[:10]:
        out.append(f"| {k[0]} | {k[1]} | {v['obs']:.0f} | {v['App today: mean of gusts']:.0f} | "
                   f"{v[MAXK]:.0f} | "
                   f"{v['MF alone']:.0f} | {v['ECMWF alone']:.0f} | {v['GFS alone']:.0f} | {v['AROME HD alone']:.0f} |")
    rows1 = run(a, True)
    if rows1:
        report(rows1, "Day 1 (previous day's run), MF + GFS only (ECMWF gusts not archived past day 0)", out)
    print("\n".join(out))


if __name__ == "__main__":
    main()
