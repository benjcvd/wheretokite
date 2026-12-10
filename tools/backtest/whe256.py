"""Which forecast models outside Europe? The US, Brazil and Australia first (WHE-256).

What the app reads today everywhere: the mean of Météo-France seamless (beach cell, days 0-3),
ECMWF 9 km and GFS (sea cells), WHE-87. Outside Europe Météo-France seamless is ARPEGE World
(25 km), not AROME; in the US GFS seamless is HRRR 3 km for its first ~2 days. The chance badge
(Scoring.chanceTuning) was tuned on French and southern Spanish masts (WHE-239).

Candidates (all in Open-Meteo, all in the Previous Runs archive so day 1-5 forecasts can be
replayed): each model alone, and a few mixes fixed in advance (not picked after looking):
  app mix              MF seamless land + ECMWF 9 km sea + GFS sea (MF to day 3)
  ECMWF + GFS          what the card assumed the app falls back to
  + ICON / + UKMO / + AIFS   ECMWF + GFS plus one more global model (sea cells)
  US: NBM (NOAA's own bias-corrected blend, 2.5 km), NBM + ECMWF + GFS
Truth (official, open, hourly): airport METARs (IEM), Bureau of Meteorology coastal stations
(hourly SYNOP via Ogimet), NOAA CO-OPS water-side stations (piers, harbours). Brazil has no open
hourly coastal station feed reachable from here (INMET API silent, SYNOPs twice a day), so Brazil
is airports only, most set back from the beach.

Per spot-day, local hours 08-18 (riders' daylight): best 2 h = highest mean of two consecutive
hours of kiteable speed (0 when offshore); go = two hours in a row 12-28 kn, not offshore (same
rule as WHE-81/87/239). Scores: bias and mean abs error of the best 2 h, go days caught, false
gos, CSI. Chance badge: the shipped formula and numbers on the app mix's models (Go = 'likely').
95 % intervals: bootstrap over whole dates (paired for differences).

    python3 tools/backtest/whe256.py --fetch       # fill the cache (~1,000 Previous Runs requests)
    BACKTEST_OFFLINE=1 python3 tools/backtest/whe256.py > tools/backtest/results/whe256.md
"""
import argparse
import concurrent.futures as cf
import datetime as dt
import json
import math
import os
import random
import statistics
import sys
import time
import urllib.parse
import http.client as http_client
from zoneinfo import ZoneInfo

sys.path.insert(0, os.path.dirname(__file__))
from esfr_backtest import om, vmean  # noqa: E402
from model_backtest import fetch as http, months, angle  # noqa: E402
from stations import metar_obs, synop_obs, km  # noqa: E402

START, END = "2026-08-15", "2026-11-30"
LEADS = [0, 1, 2, 3, 4, 5]
HOURS = list(range(8, 19))   # local
LO, HI = 12, 28
MF, EC9, GFS = "meteofrance_seamless", "ecmwf_ifs", "gfs_seamless"
ICON, UKMO, AIFS, GEM = "icon_global", "ukmo_global_deterministic_10km", "ecmwf_aifs025_single", "gem_seamless"
NBM, HRRR = "ncep_nbm_conus", "ncep_hrrr_conus"
MF_LAST = 3
SHORT = {MF: "MF seamless (ARPEGE World)", EC9: "ECMWF 9 km", GFS: "GFS seamless", ICON: "ICON global 13 km",
         UKMO: "UKMO 10 km", AIFS: "ECMWF AIFS (AI)", GEM: "GEM global", NBM: "NBM (US blend)", HRRR: "HRRR 3 km"}
GLOBAL = [(MF, "land"), (EC9, "sea"), (EC9, "land"), (GFS, "sea"), (GFS, "land"), (ICON, "sea"), (UKMO, "sea"),
          (AIFS, "sea"), (GEM, "sea")]
US_ONLY = [(NBM, "land"), (HRRR, "land")]
APP = [(MF, "land"), (EC9, "sea"), (GFS, "sea")]
MIXES = {
    "app mix (MF + ECMWF + GFS)": APP,
    "ECMWF + GFS": [(EC9, "sea"), (GFS, "sea")],
    "ECMWF + GFS + ICON": [(EC9, "sea"), (GFS, "sea"), (ICON, "sea")],
    "ECMWF + GFS + UKMO": [(EC9, "sea"), (GFS, "sea"), (UKMO, "sea")],
    "ECMWF + GFS + AIFS": [(EC9, "sea"), (GFS, "sea"), (AIFS, "sea")],
    "NBM + ECMWF + GFS": [(NBM, "land"), (EC9, "sea"), (GFS, "sea")],
}
REF = "app mix (MF + ECMWF + GFS)"
CHANCE_MIXES = [REF, "ECMWF + GFS", "ECMWF + GFS + AIFS"]
KEY = [REF, "ECMWF + GFS", "ECMWF + GFS + AIFS", "ECMWF + GFS + ICON", "ECMWF + GFS + UKMO"]
# Scoring.chanceTuning (shipped, WHE-239): lead -> (bias kn, error kn, Go from)
TUNING = {0: (-1.25, 2.25, 0.69), 1: (-1.5, 2.75, 0.77), 2: (-1.0, 2.75, 0.68), 3: (-1.25, 3.25, 0.80),
          4: (-2.25, 5.0, 0.80), 5: (-2.75, 5.75, 0.80)}
UNCERTAIN = 0.40

# Spots: hand-placed on the kite beach for this study only (not catalogue entries; the catalogue
# stops at Europe + Morocco). facing = direction the beach looks at the water; lagoon = any wind.
# Stations: (source, id, name, lat, lon, kind). kind: airport / coast (BOM AWS on the shore) /
# water (NOAA pier or harbour gauge). METAR and BOM anemometers are 10 m; CO-OPS ~ 5-10 m (taken as is).
SITES = [
    # United States
    ("us-kill-devil-hills", "US", 36.020, -75.665, 95, "America/New_York",
     [("metar", "KFFA", "First Flight airport", 36.018, -75.671, "airport"),
      ("coops", "8651370", "Duck pier", 36.183, -75.747, "water")]),
    ("us-hatteras-canadian-hole", "US", 35.300, -75.513, "lagoon", "America/New_York",
     [("metar", "KHSE", "Billy Mitchell airport", 35.232, -75.622, "airport"),
      ("coops", "8654467", "USCG Hatteras", 35.209, -75.704, "water")]),
    ("us-maui-kanaha", "US", 20.897, -156.430, 15, "Pacific/Honolulu",
     [("metar", "PHOG", "Kahului airport", 20.889, -156.435, "airport"),
      ("coops", "1615680", "Kahului harbour", 20.895, -156.469, "water")]),
    ("us-oahu-kailua", "US", 21.397, -157.728, 70, "Pacific/Honolulu",
     [("metar", "PHNG", "Kaneohe MCAS", 21.450, -157.768, "airport"),
      ("coops", "1612480", "Mokuoloe", 21.433, -157.790, "water")]),
    ("us-key-west-smathers", "US", 24.551, -81.770, 170, "America/New_York",
     [("metar", "KEYW", "Key West airport", 24.557, -81.755, "airport"),
      ("coops", "8724580", "Key West harbour", 24.556, -81.808, "water")]),
    ("us-miami-crandon", "US", 25.710, -80.155, 100, "America/New_York",
     [("coops", "8723214", "Virginia Key", 25.731, -80.162, "water")]),
    ("us-corpus-christi-oleander", "US", 27.733, -97.343, 60, "America/Chicago",
     [("metar", "KNGP", "Corpus Christi NAS", 27.688, -97.292, "airport")]),
    ("us-south-padre-kite-beach", "US", 26.140, -97.175, "lagoon", "America/Chicago",
     [("coops", "8779748", "South Padre CG station", 26.073, -97.168, "water")]),
    ("us-san-francisco-crissy", "US", 37.806, -122.465, 0, "America/Los_Angeles",
     [("coops", "9414290", "Fort Point (San Francisco)", 37.806, -122.466, "water")]),
    ("us-san-diego-mission-bay", "US", 32.775, -117.225, "lagoon", "America/Los_Angeles",
     [("metar", "KSAN", "San Diego airport", 32.734, -117.183, "airport")]),
    ("us-hyannis-kalmus", "US", 41.635, -70.280, 170, "America/New_York",
     [("metar", "KHYA", "Hyannis airport", 41.672, -70.270, "airport")]),
    # Brazil (airports only)
    ("br-cumbuco", "BR", -3.625, -38.730, 15, "America/Fortaleza",
     [("metar", "SBFZ", "Fortaleza airport", -3.776, -38.533, "airport")]),
    ("br-jericoacoara", "BR", -2.795, -40.510, 0, "America/Fortaleza",
     [("metar", "SBJE", "Jericoacoara airport", -2.906, -40.358, "airport")]),
    ("br-parnaiba-pedra-do-sal", "BR", -2.805, -41.728, 0, "America/Fortaleza",
     [("metar", "SBPB", "Parnaíba airport", -2.894, -41.732, "airport")]),
    ("br-barra-da-tijuca", "BR", -23.012, -43.330, 180, "America/Sao_Paulo",
     [("metar", "SBJR", "Jacarepaguá airport", -22.988, -43.370, "airport")]),
    ("br-cabo-frio-praia-do-forte", "BR", -22.885, -42.015, 120, "America/Sao_Paulo",
     [("metar", "SBCB", "Cabo Frio airport", -22.921, -42.074, "airport")]),
    ("br-buzios-rasa", "BR", -22.738, -41.958, 20, "America/Sao_Paulo",
     [("metar", "SBBZ", "Búzios airport", -22.771, -41.963, "airport")]),
    ("br-florianopolis-lagoa", "BR", -27.600, -48.465, "lagoon", "America/Sao_Paulo",
     [("metar", "SBFL", "Florianópolis airport", -27.670, -48.547, "airport")]),
    # Australia
    ("au-perth-city-beach", "AU", -31.935, 115.755, 265, "Australia/Perth",
     [("synop", "94614", "Swanbourne (BOM)", -31.950, 115.767, "coast")]),
    ("au-perth-woodman-point", "AU", -32.137, 115.748, 250, "Australia/Perth",
     [("synop", "95607", "Garden Island (BOM)", -32.233, 115.683, "coast")]),
    ("au-melbourne-st-kilda", "AU", -37.866, 144.972, 235, "Australia/Melbourne",
     [("synop", "95864", "St Kilda Harbour (BOM)", -37.867, 144.967, "coast"),
      ("synop", "95872", "Fawkner Beacon (BOM)", -37.950, 144.933, "water")]),
    ("au-sydney-brighton-le-sands", "AU", -33.960, 151.155, 95, "Australia/Sydney",
     [("metar", "YSSY", "Sydney airport", -33.946, 151.177, "airport")]),
    ("au-adelaide-west-beach", "AU", -34.946, 138.497, 265, "Australia/Adelaide",
     [("metar", "YPAD", "Adelaide airport", -34.945, 138.531, "airport")]),
    ("au-brisbane-redcliffe", "AU", -27.228, 153.113, 80, "Australia/Brisbane",
     [("synop", "95591", "Redcliffe (BOM)", -27.217, 153.100, "coast")]),
    ("au-esperance", "AU", -33.862, 121.890, 170, "Australia/Perth",
     [("synop", "94638", "Esperance (BOM)", -33.833, 121.893, "coast")]),
    ("au-geraldton-point-moore", "AU", -28.787, 114.585, 225, "Australia/Perth",
     [("metar", "YGEL", "Geraldton airport", -28.796, 114.708, "airport")]),
]
# Stations that read far below their neighbours on windy days (measured): left out of the 'trusted' set.
# KFFA / KHSE: 10-19 kn on 17 Oct when Duck pier and USCG Hatteras measured 25-36 kn (forecast 33).
# Fort Point: tucked under the Golden Gate Bridge, August afternoons average 11 kn at a spot known for 15-25.
DOUBTFUL = {"KFFA", "KHSE", "9414290"}
REGION = {"US": "United States", "BR": "Brazil", "AU": "Australia"}


def spot_of(site):
    sid, reg, lat, lon, facing, tz, _ = site
    s = {"id": sid, "region": reg, "latitude": lat, "longitude": lon, "tz": tz}
    if facing == "lagoon":
        s["waterType"] = "lagoon"
    else:
        s["seaFacingDeg"] = facing
    return s


def sources_for(spot):
    return GLOBAL + (US_ONLY if spot["region"] == "US" else [])


# MARK: Data

def prev_runs(lat, lon, model, cell):
    """lead -> 'YYYY-MM-DDTHH' (UTC) -> (kn, dir), every hour."""
    sufs = {0: ""} | {n: f"_previous_day{n}" for n in LEADS if n}
    vars_ = ",".join(f"{v}{s}" for s in sufs.values() for v in ("wind_speed_10m", "wind_direction_10m"))
    out = {n: {} for n in LEADS}
    for lo, hi in months(START, END):
        body = urllib.parse.urlencode({
            "latitude": f"{lat:.5f}", "longitude": f"{lon:.5f}", "hourly": vars_, "wind_speed_unit": "kn",
            "timezone": "GMT", "start_date": lo, "end_date": hi, "models": model, "cell_selection": cell})
        for attempt in range(5):
            try:
                j = om("https://previous-runs-api.open-meteo.com/v1/forecast", body)
                break
            except http_client.IncompleteRead:   # dropped connection mid-answer: nothing cached, retry
                time.sleep(10)
        else:
            j = {}
        h = j.get("hourly") or {}
        for n, suf in sufs.items():
            for t, a, b in zip(h.get("time", []), h.get(f"wind_speed_10m{suf}") or [],
                               h.get(f"wind_direction_10m{suf}") or []):
                if a is not None and b is not None:
                    out[n][t[:13]] = (a, b)
    return out


def coops_obs(station):
    """NOAA CO-OPS hourly wind (kn), month by month. 'YYYY-MM-DDTHH' UTC -> (kn, dir)."""
    out = {}
    for lo, hi in months(START, END):
        url = ("https://api.tidesandcurrents.noaa.gov/api/prod/datagetter?" + urllib.parse.urlencode({
            "product": "wind", "station": station, "begin_date": lo.replace("-", ""), "end_date": hi.replace("-", ""),
            "time_zone": "gmt", "units": "english", "format": "json", "interval": "h",
            "application": "backtest"}))
        j = json.loads(http(url))
        for r in j.get("data", []):
            try:
                out[r["t"][:13].replace(" ", "T")] = (float(r["s"]), float(r["d"]))
            except (ValueError, KeyError):
                continue
    return out


def truth(src, sid):
    if src == "metar":
        return metar_obs(sid, START, END)[0]
    if src == "synop":
        return synop_obs(sid, START, END)[0]
    return coops_obs(sid)


def to_local(series, tz):
    """'YYYY-MM-DDTHH' UTC keys -> {local date: {local hour: value}}."""
    z, out = ZoneInfo(tz), {}
    for k, v in series.items():
        t = dt.datetime.strptime(k, "%Y-%m-%dT%H").replace(tzinfo=dt.timezone.utc).astimezone(z)
        out.setdefault(t.date().isoformat(), {})[t.hour] = v
    return out


def fetch_all():
    jobs = []
    for site in SITES:
        spot = spot_of(site)
        for key in sources_for(spot):
            jobs.append((spot, key))
    fc = {}
    with cf.ThreadPoolExecutor(3) as ex:
        futs = {ex.submit(prev_runs, s["latitude"], s["longitude"], k[0], k[1]): (s["id"], k) for s, k in jobs}
        for i, f in enumerate(cf.as_completed(futs)):
            fc[futs[f]] = f.result()
            if i % 20 == 0:
                print(f"forecasts {i + 1}/{len(jobs)}", file=sys.stderr)
    obs = {}
    for site in SITES:
        for src, sid, *_ in site[6]:
            obs[(src, sid)] = truth(src, sid)
            print(f"truth {src} {sid}: {len(obs[(src, sid)])} hours", file=sys.stderr)
    return fc, obs


# MARK: Spot-day rules (local hours)

def usable(direction, spot):
    if spot.get("waterType") == "lagoon" or direction is None:
        return True
    return angle(direction, spot["seaFacingDeg"]) < 100


def ride(series, spot):
    ok = [h in series and LO <= series[h][0] <= HI and usable(series[h][1], spot) for h in HOURS]
    return any(a and b for a, b in zip(ok, ok[1:]))


def best2(series, spot):
    if any(h not in series for h in HOURS):
        return None
    k = [series[h][0] if usable(series[h][1], spot) else 0 for h in HOURS]
    return max((a + b) / 2 for a, b in zip(k, k[1:]))


def mix_keys(name, lead):
    return [k for k in MIXES[name] if not (k[0] == MF and lead > MF_LAST)]


def phi(z):
    return 0.5 * math.erfc(-z / math.sqrt(2))


def chance(b2s, lead):
    b, s, go = TUNING[min(lead, 5)]
    p = phi((statistics.mean(b2s) - LO + b) / math.sqrt(statistics.pstdev(b2s) ** 2 + s ** 2))
    return p, "likely" if p >= go else "uncertain" if p >= UNCERTAIN else "unlikely"


def collect(fc, obs):
    rows = []
    for site in SITES:
        spot = spot_of(site)
        local_fc = {(k, n): to_local(fc[(spot["id"], k)][n], spot["tz"]) for k in sources_for(spot) for n in LEADS}
        for src, sid, sname, slat, slon, kind in site[6]:
            ob = to_local(obs[(src, sid)], spot["tz"])
            for day, o in sorted(ob.items()):
                if not (START <= day <= END) or any(h not in o for h in HOURS):
                    continue
                for lead in LEADS:
                    series = {}
                    for k in sources_for(spot):
                        ser = local_fc[(k, lead)].get(day, {})
                        if all(h in ser for h in HOURS):
                            series[k] = ser
                    src_out = {k: (best2(v, spot), ride(v, spot)) for k, v in series.items()}
                    for name in MIXES:
                        keys = mix_keys(name, lead)
                        if all(k in series for k in keys):
                            bl = {h: vmean([series[k][h] for k in keys]) for h in HOURS}
                            src_out[name] = (best2(bl, spot), ride(bl, spot))
                    chs = {}
                    for name in CHANCE_MIXES:
                        keys = mix_keys(name, lead)
                        if all(k in src_out for k in keys):
                            chs[name] = chance([src_out[k][0] for k in keys], lead)
                    ch = chs.get(REF)
                    rows.append({"pair": f"{spot['id']}|{sid}", "spot": spot["id"], "region": spot["region"],
                                 "kind": kind, "km": km(spot["latitude"], spot["longitude"], slat, slon),
                                 "station": sname, "trusted": sid not in DOUBTFUL, "day": day, "lead": lead, "obs": ride(o, spot),
                                 "obs_b2": best2(o, spot), "src": src_out, "chance": ch, "chances": chs})
    return rows


# MARK: Scores

def score(rows, name):
    rr = [r for r in rows if name in r["src"]]
    if not rr:
        return None
    d = [r["src"][name][0] - r["obs_b2"] for r in rr]
    hits = sum(r["obs"] and r["src"][name][1] for r in rr)
    said = sum(r["src"][name][1] for r in rr)
    ev = sum(r["obs"] for r in rr)
    return {"n": len(rr), "ev": ev, "said": said, "bias": statistics.mean(d), "mae": statistics.mean(abs(x) for x in d),
            "pod": hits / ev if ev else None, "far": (said - hits) / said if said else None,
            "csi": hits / (ev + said - hits) if ev + said - hits else None}


def by_date(rows):
    by = {}
    for r in rows:
        by.setdefault(r["day"], []).append(r)
    return by


def boot(rows, fn, reps=400, seed=256):
    by = by_date(rows)
    dates = sorted(by)
    rng = random.Random(seed)
    out = []
    for _ in range(reps):
        x = fn([r for d in (rng.choice(dates) for _ in dates) for r in by[d]])
        if x is not None:
            out.append(x)
    out.sort()
    return (out[int(0.025 * len(out))], out[int(0.975 * len(out)) - 1]) if out else None


def pc(x):
    return "–" if x is None else f"{x * 100:.0f} %"


def f2(x):
    return "–" if x is None else f"{x:.2f}"


def sources_in(rows):
    seen = []
    for r in rows:
        for k in r["src"]:
            if k not in seen:
                seen.append(k)
    mixes = [k for k in MIXES if k in seen]
    singles = [k for k in GLOBAL + US_ONLY if k in seen]
    return mixes + singles


def label(k):
    return k if isinstance(k, str) else f"{SHORT[k[0]]}, {'beach' if k[1] == 'land' else 'sea'} cell"


def common(rows, names):
    """Rows where every named source exists (paired comparison)."""
    return [r for r in rows if all(n in r["src"] for n in names)]


def diff_csi(rows, a, b):
    def d(x):
        sa, sb = score(x, a), score(x, b)
        if not sa or not sb or sa["csi"] is None or sb["csi"] is None:
            return None
        return sa["csi"] - sb["csi"]
    return d(rows), boot(rows, d)


def diff_mae(rows, a, b):
    def d(x):
        sa, sb = score(x, a), score(x, b)
        return None if not sa or not sb else sa["mae"] - sb["mae"]
    return d(rows), boot(rows, d)


def region_table(rows, region, leads, title):
    rs = [r for r in rows if r["region"] == region and r["lead"] in leads]
    if not rs:
        return
    names = sources_in(rs)
    print(f"\n#### {REGION[region]}, {title}\n")
    print("| Source | Spot-days (go days) | Bias (kn) | Mean abs error | Go days caught | False gos | CSI | "
          "CSI vs app mix, same days (95 %) | Abs error vs app mix |")
    print("|---|---|---|---|---|---|---|---|---|")
    for n in names:
        s = score(rs, n)
        if not s or s["n"] < 0.5 * len([r for r in rs if REF in r["src"]]):
            continue
        cm = common(rs, [n, REF])
        if n == REF:
            dc = dm = "–"
        else:
            c, ci = diff_csi(cm, n, REF)
            m, mi = diff_mae(cm, n, REF)
            dc = "–" if c is None or not ci else f"{c:+.2f} ({ci[0]:+.2f}…{ci[1]:+.2f})"
            dm = "–" if m is None or not mi else f"{m:+.1f} ({mi[0]:+.1f}…{mi[1]:+.1f})"
        print(f"| {label(n)} | {s['n']} ({s['ev']}) | {s['bias']:+.1f} | {s['mae']:.1f} | {pc(s['pod'])} | {pc(s['far'])} | "
              f"{f2(s['csi'])} | {dc} | {dm} |")


def pooled(rows, leads, title):
    rs = common([r for r in rows if r["lead"] in leads], [k for k in KEY if k != "NBM + ECMWF + GFS"])
    print(f"\n#### {title}, {len({r['pair'] for r in rs})} pairs, same spot-days for every mix\n")
    print("| Mix | Spot-days (go days) | Bias (kn) | Mean abs error | Go days caught | False gos | CSI | CSI vs app mix (95 %) | "
          "Abs error vs app mix |")
    print("|---|---|---|---|---|---|---|---|---|")
    for n in KEY:
        s = score(rs, n)
        if n == REF:
            dc = dm = "–"
        else:
            c, ci = diff_csi(rs, n, REF)
            m, mi = diff_mae(rs, n, REF)
            dc = f"{c:+.2f} ({ci[0]:+.2f}…{ci[1]:+.2f})"
            dm = f"{m:+.1f} ({mi[0]:+.1f}…{mi[1]:+.1f})"
        print(f"| {n} | {s['n']} ({s['ev']}) | {s['bias']:+.1f} | {s['mae']:.1f} | {pc(s['pod'])} | {pc(s['far'])} | "
              f"{f2(s['csi'])} | {dc} | {dm} |")
    for reg in ("US", "BR", "AU"):
        rr = [r for r in rs if r["region"] == reg]
        cells = []
        for n in KEY[1:3]:
            c, ci = diff_csi(rr, n, REF)
            cells.append(f"{n}: CSI {c:+.2f} ({ci[0]:+.2f}…{ci[1]:+.2f})")
        print(f"\n{REGION[reg]}: " + "; ".join(cells))


def chance_stats(rows, mix=REF):
    rr = [dict(r, chance=r["chances"][mix]) for r in rows if mix in r["chances"]]
    go = [r for r in rr if r["chance"][1] == "likely"]
    unc = [r for r in rr if r["chance"][1] == "uncertain"]
    ev = sum(r["obs"] for r in rr)
    hits = sum(r["obs"] for r in go)
    return {"n": len(rr), "ev": ev, "go": len(go), "hit": hits / len(go) if go else None,
            "caught": hits / ev if ev else None, "unc": len(unc),
            "unc_hit": sum(r["obs"] for r in unc) / len(unc) if unc else None,
            "lost": sum(r["obs"] for r in rr if r["chance"][1] == "unlikely") / ev if ev else None}


def chance_table(rows, title, groups, mix=REF):
    print(f"\n### {title}\n")
    print("Europe reference (WHE-239, unseen weeks): a Go came true 84–85 % of the time on days 0–3.\n")
    print("| Group | Day ahead | Spot-days (kite days) | Go shown | Go came true (95 %) | Kite days caught by Go | "
          "Uncertain came true | Kite days left in 'unlikely' |")
    print("|---|---|---|---|---|---|---|---|")
    for gname, pred in groups:
        for leads in ([0, 1], [2, 3], [4, 5]):
            rl = [r for r in rows if pred(r) and r["lead"] in leads]
            s = chance_stats(rl, mix)
            if not s["n"]:
                continue
            iv = boot([r for r in rl if mix in r["chances"]], lambda x: chance_stats(x, mix)["hit"]) if s["go"] >= 5 else None
            ivs = "" if not iv else f" ({iv[0] * 100:.0f}–{iv[1] * 100:.0f})"
            small = " (few)" if s["go"] < 30 else ""
            print(f"| {gname} | {leads[0]}–{leads[-1]} | {s['n']} ({s['ev']}) | {s['go']}{small} | {pc(s['hit'])}{ivs} | "
                  f"{pc(s['caught'])} | {pc(s['unc_hit'])} | {pc(s['lost'])} |")


def site_table(rows):
    print("\n## Stations\n")
    print("| Spot | Station | Kind | km | Spot-days with full 08–18 local readings | Measured go days |")
    print("|---|---|---|---|---|---|")
    for site in SITES:
        for src, sid, sname, *_ in site[6]:
            rr = [r for r in rows if r["pair"] == f"{site[0]}|{sid}" and r["lead"] == 1]
            k = rr[0]["km"] if rr else km(site[2], site[3], site[6][0][3], site[6][0][4])
            kind = rr[0]["kind"] if rr else "?"
            print(f"| {site[0]} | {sname} ({src} {sid}) | {kind} | {k:.1f} | {len(rr)} | {sum(r['obs'] for r in rr)} |")


def per_pair(rows, leads):
    print(f"\n### Per station, app mix, days {leads[0]}–{leads[-1]}\n")
    print("| Spot | Station | km | Spot-days | Bias (kn) | Mean abs error | Go days caught | False gos | CSI |")
    print("|---|---|---|---|---|---|---|---|---|")
    for p in dict.fromkeys(r["pair"] for r in rows):
        rr = [r for r in rows if r["pair"] == p and r["lead"] in leads]
        s = score(rr, REF)
        if not s:
            continue
        print(f"| {rr[0]['spot']} | {rr[0]['station']} | {rr[0]['km']:.1f} | {s['n']} | {s['bias']:+.1f} | {s['mae']:.1f} | "
              f"{pc(s['pod'])} | {pc(s['far'])} | {f2(s['csi'])} |")


def per_pair_best(rows, leads):
    """Which single source has the lowest abs error per station (not a pick: shows how local wins are)."""
    print(f"\n### Per station: lowest-error single model, days {leads[0]}–{leads[-1]}\n")
    print("| Spot | Station | Best single (MAE) | App mix MAE | Worst single (MAE) |")
    print("|---|---|---|---|---|")
    for p in dict.fromkeys(r["pair"] for r in rows):
        rr = [r for r in rows if r["pair"] == p and r["lead"] in leads]
        sc = [(score(rr, k)["mae"], k) for k in GLOBAL + US_ONLY if score(rr, k) and score(rr, k)["n"] > 0.8 * len(rr) / 1]
        app = score(rr, REF)
        if not sc or not app:
            continue
        sc.sort(key=lambda x: x[0])
        print(f"| {rr[0]['spot']} | {rr[0]['station']} | {label(sc[0][1])} ({sc[0][0]:.1f}) | {app['mae']:.1f} | "
              f"{label(sc[-1][1])} ({sc[-1][0]:.1f}) |")


def sanity(rows):
    print("\n### Days by hand (largest app-mix misses, day 1)\n")
    rr = [r for r in rows if r["lead"] == 1 and REF in r["src"]]
    rr.sort(key=lambda r: -abs(r["src"][REF][0] - r["obs_b2"]))
    for r in rr[:10]:
        parts = ", ".join(f"{SHORT[k[0]].split(' (')[0]} {r['src'][k][0]:.0f}" for k in APP + [(ICON, "sea"), (UKMO, "sea")]
                          if k in r["src"])
        print(f"- {r['day']} {r['spot']} ({r['station']}): measured best 2 h {r['obs_b2']:.0f} kn, app mix "
              f"{r['src'][REF][0]:.0f} kn ({parts})")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--fetch", action="store_true")
    a = ap.parse_args()
    fc, obs = fetch_all()
    if a.fetch:
        return
    rows = collect(fc, obs)
    json.dump([{k: v for k, v in r.items() if k != "src"} | {"src": {label(k): v for k, v in r["src"].items()}}
               for r in rows], open(os.path.join(os.path.dirname(__file__), ".cache", "whe256_rows.json"), "w"))
    print(f"# WHE-256: forecast models outside Europe, {START} → {END}\n")
    print(f"{len({r['pair'] for r in rows})} spot-station pairs, {len({(r['pair'], r['day']) for r in rows})} "
          "station-days. Local hours 08–18, go = 2 h in a row 12–28 kn not offshore.")
    site_table(rows)
    print("\n## Which source, per region\n")
    for reg in ("US", "BR", "AU"):
        for leads, t in (([1, 2, 3], "days 1–3 (how riders plan)"), ([0], "today"), ([4, 5], "days 4–5")):
            region_table(rows, reg, leads, t)
    print("\n## All three regions pooled, trusted stations\n")
    tr = [r for r in rows if r["trusted"]]
    for leads, t in (([1, 2, 3], "days 1–3"), ([0], "today"), ([4, 5], "days 4–5")):
        pooled(tr, leads, t)
    print("\n## Robustness\n")
    for reg in ("US", "BR", "AU"):
        region_table(tr, reg, [1, 2, 3], "days 1–3, trusted stations only")
    near = [r for r in rows if r["km"] <= 8 and r["kind"] != "airport"]
    for reg in ("US", "AU"):
        region_table(near, reg, [1, 2, 3], "days 1–3, only water/shore stations within 8 km (no airports)")
    for reg in ("US", "BR", "AU"):
        region_table([r for r in rows if r["km"] <= 8], reg, [1, 2, 3], "days 1–3, only stations within 8 km")
    print("\n## The chance badge outside Europe (shipped numbers, app mix)\n")
    groups = [(REGION[g], (lambda g: lambda r: r["region"] == g)(g)) for g in ("US", "BR", "AU")]
    groups += [("All, water/shore stations ≤ 8 km", lambda r: r["kind"] != "airport" and r["km"] <= 8),
               ("All, airports", lambda r: r["kind"] == "airport")]
    chance_table(rows, "Go = 'likely' on the app mix with the numbers tuned in Spain and France", groups)
    tgroups = [(REGION[g] + ", trusted", (lambda g: lambda r: r["region"] == g and r["trusted"])(g)) for g in ("US", "BR", "AU")]
    tgroups += [("All trusted", lambda r: r["trusted"])]
    for mix in CHANCE_MIXES:
        chance_table(rows, f"Trusted stations, chance on '{mix}' (same shipped numbers)", tgroups, mix)
    for leads in ([1, 2, 3],):
        per_pair(rows, leads)
        per_pair_best(rows, leads)
    sanity(rows)


if __name__ == "__main__":
    main()
