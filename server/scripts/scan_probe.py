#!/usr/bin/env python3
"""WHE-303: measure the scheduled scan's Open-Meteo cost, and prove the grid-square dedup.

For every catalogue spot of the scanned countries, fetch exactly what the app asks for (same
parameters as `OpenMeteoProvider.formBody` / `fetchMarine`, one spot at a time), then group the
spots of each 2-degree tile whose answers are identical (same timezone and hourly series; for
the Meteo-France request the sunrise / sunset too, the app reads them from it). One fetch per
group serves the whole group with exactly the wind each spot gets on its own.

    python3 server/scripts/scan_probe.py [--day YYYY-MM-DD] [--out probe.json]

--day: check on a past day through the historical-forecast API (other model runs than today's):
if the groups found today give the same answers there too, they come from the grid, not luck.
--groups probe.json: reuse groups found earlier and only check them (no new grouping).
"""
import argparse, datetime as dt, json, math, os, sys, time, urllib.parse, urllib.request
from collections import defaultdict

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
COUNTRIES = {"FR", "ES", "PT", "MA"}
HOURLY = "wind_speed_10m,wind_gusts_10m,wind_direction_10m,weather_code,cape,precipitation"
FORECAST = "https://api.open-meteo.com/v1/forecast"
ARCHIVE = "https://historical-forecast-api.open-meteo.com/v1/forecast"
MARINE = "https://marine-api.open-meteo.com/v1/marine"

# name -> (endpoint kind, params, which spots, compare daily too, Open-Meteo weight per location)
JOBS = {
    "mf": ("forecast", {"hourly": HOURLY + ",temperature_2m", "daily": "sunrise,sunset", "wind_speed_unit": "kn",
                        "models": "meteofrance_seamless", "cell_selection": "land"}, lambda s: True, True, 1.0),
    "sea": ("forecast", {"hourly": HOURLY, "daily": "sunrise,sunset", "wind_speed_unit": "kn",
                         "models": "ecmwf_ifs,gfs_seamless", "cell_selection": "sea"}, lambda s: True, False, 1.2),
    "waves": ("marine", {"hourly": "wave_height,sea_surface_temperature"}, lambda s: s.get("waterType") not in ("lake", "lagoon"), False, 1.0),
    "tides": ("marine", {"hourly": "sea_level_height_msl"}, lambda s: bool(s.get("tide")), False, 1.0),
}


def coord(v):
    return f"{v:.4f}"


def tile(s):
    return f"{math.floor(s['latitude'] / 2)}_{math.floor(s['longitude'] / 2)}"


def fetch(url, params, spots, calls):
    q = dict(params, latitude=",".join(coord(s["latitude"]) for s in spots),
             longitude=",".join(coord(s["longitude"]) for s in spots), timezone="auto")
    for attempt in range(5):
        try:
            req = urllib.request.Request(url, data=urllib.parse.urlencode(q).encode(), method="POST")
            with urllib.request.urlopen(req, timeout=60) as r:
                body = json.load(r)
            calls[0] += len(spots)
            return body if isinstance(body, list) else [body]
        except Exception as e:  # noqa: BLE001
            print(f"  retry {attempt + 1}: {e}", file=sys.stderr)
            time.sleep(5 * (attempt + 1))
    raise SystemExit("upstream keeps failing")


def fingerprint(o, daily):
    return json.dumps([o.get("timezone"), o.get("utc_offset_seconds"), o.get("hourly"),
                       o.get("daily") if daily else None], sort_keys=True)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--day")
    ap.add_argument("--out")
    ap.add_argument("--groups")
    ap.add_argument("--countries", default=",".join(sorted(COUNTRIES)))
    ap.add_argument("--no-waves", action="store_true")
    a = ap.parse_args()
    countries = set(a.countries.split(","))
    cat = json.load(open(os.path.join(ROOT, "Data", "spots.json")))["spots"]
    spots = [s for s in cat if s.get("country") in countries and s.get("tier") != "archived"]
    if a.day:
        start = end = a.day
    else:
        today = dt.datetime.now(dt.timezone(dt.timedelta(hours=1))).date()
        start, end = today.isoformat(), (today + dt.timedelta(days=6)).isoformat()
    calls = [0]
    known = json.load(open(a.groups))["groups"] if a.groups else None
    report = {"spots": len(spots), "tiles": len({tile(s) for s in spots}), "start": start, "end": end, "jobs": {}, "groups": {}}
    for name, (kind, params, wants, daily, weight) in JOBS.items():
        if a.no_waves and name == "waves":
            continue
        if a.day and kind == "marine":
            continue  # the marine API has no historical-forecast twin: grids checked live only
        url = MARINE if kind == "marine" else (ARCHIVE if a.day else FORECAST)
        sel = [s for s in spots if wants(s)]
        p = dict(params, start_date=start, end_date=end)
        answers = {}
        for i in range(0, len(sel), 50):
            batch = sel[i:i + 50]
            for s, o in zip(batch, fetch(url, p, batch, calls)):
                answers[s["id"]] = fingerprint(o, daily)
        if known:
            mism = [(m, rep) for rep, members in known[name].items() for m in members if answers.get(m) != answers.get(rep)]
            report["jobs"][name] = {"checked": sum(len(v) for v in known[name].values()), "mismatches": mism}
            print(f"{name}: {len(mism)} mismatches over {report['jobs'][name]['checked']} grouped spots", file=sys.stderr)
            continue
        groups = {}
        by_tile = defaultdict(list)
        for s in sel:
            by_tile[tile(s)].append(s)
        for members in by_tile.values():
            seen = {}
            for s in members:
                fp = answers[s["id"]]
                if fp in seen:
                    groups[seen[fp]].append(s["id"])
                else:
                    seen[fp] = s["id"]
                    groups[s["id"]] = []
        report["groups"][name] = groups
        report["jobs"][name] = {"spots": len(sel), "fetches": len(groups), "weight": weight,
                                "calls_per_scan": round(len(groups) * weight, 1),
                                "calls_per_scan_without_dedup": round(len(sel) * weight, 1)}
        print(f"{name}: {len(sel)} spots -> {len(groups)} fetches", file=sys.stderr)
    if not known:
        per_scan = sum(j["calls_per_scan"] for j in report["jobs"].values())
        before = sum(j["calls_per_scan_without_dedup"] for j in report["jobs"].values())
        report["calls_per_scan"] = round(per_scan)
        report["calls_per_scan_without_dedup"] = round(before)
        report["calls_per_day"] = {"every_3h": round(per_scan * 8), "every_4h": round(per_scan * 6)}
    report["probe_calls_spent"] = calls[0]
    text = json.dumps(report, indent=1)
    if a.out:
        open(a.out, "w").write(text)
    print(json.dumps({k: v for k, v in report.items() if k != "groups"}, indent=1))


if __name__ == "__main__":
    main()
