#!/usr/bin/env python3
"""Measure how much open water each sea spot faces (WHE-266) and propose a `sector`.

For every sea spot of Data/spots.json located on the OSM coastline, cast a ray every 5°
from the shoreline in front of the pin (15 m out). A ray is "open water" when it crosses
no coastline out to R. The open rays form runs; the run around the beach direction
(`seaFacingDeg`) is the water the launch faces. Measured at R = 500, 1000 and 2000 m.

A sector is proposed only when the measure is trustworthy:
- one run holds the beach direction, and it is under 150° (cove) or over 210° (point);
- the run is roughly centred on the beach direction (the engine centres the sector on it);
- 500 m and 1000 m agree within 30° (not a pier, a moored boat or a parity glitch).
Spits with water on both sides (two separate runs) are listed, not proposed: they need a
second side, not a wider sector.

    python3 tools/measure_sectors.py --out /tmp/sectors.json --report docs/validation/sectors.md
"""
import argparse
import json
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import build_spots as B  # noqa: E402

STEP = 5
OBSTACLE = 100.0      # land this close on the sea side = local clutter
THIN = 80.0           # land narrower than this along a ray is see-through
OFFSET = 15.0         # metres out to sea from the shoreline
RADII = (500.0, 1000.0, 2000.0)
COVE_MAX, POINT_MIN = 150, 210
MAX_OFFSET = 30       # run centre vs beach direction
MAX_SPREAD = 30       # 500 m vs 1000 m


def seg_hit(dx, dy, a, b):
    ex, ey = b[0] - a[0], b[1] - a[1]
    den = dx * ey - dy * ex
    if abs(den) < 1e-12:
        return None
    t = (a[0] * ey - a[1] * ex) / den
    u = (a[0] * dy - a[1] * dx) / den
    return t if t > 0 and 0 <= u < 1 else None


def segments(lat, lon, reach):
    coast = B.load_coastline(lat, lon)
    p = B.LocalProj(lat, lon)
    segs = []
    for ch in coast.chains:
        pts = [p.xy(a, b) for a, b in ch]
        for a, b in zip(pts, pts[1:]):
            if max(a[0], b[0]) < -reach or min(a[0], b[0]) > reach or \
                    max(a[1], b[1]) < -reach or min(a[1], b[1]) > reach:
                continue
            segs.append((a, b))
    return segs


def shore_origin(segs, facing):
    """Start from the shoreline in front of the pin, OFFSET m out to sea: pins sit up to a few
    hundred metres inland, and from there slanted rays cross the beach itself, which made
    straight beaches look like coves. -> (x, y) or None when no shore lies within 500 m."""
    ang = math.radians(facing)
    dx, dy = math.sin(ang), math.cos(ang)
    ts = sorted(t for t in (seg_hit(dx, dy, a, b) for a, b in segs) if t is not None and t <= 500.0)
    if len(ts) % 2 == 0 and (not ts or ts[0] > 200.0):
        return (0.0, 0.0)            # pin already in the sea
    if not ts:
        return None
    t = ts[0] + OFFSET
    return (dx * t, dy * t)


def open_rays(segs, R):
    """From an origin in the sea: open = no land out to R. A strip of land crossed in under
    THIN m (breakwater, harbour mole, groyne, sandbar) doesn't count: the wind blows over it,
    and harbour walls a few hundred metres away were turning straight beaches into coves."""
    out = []
    for k in range(360 // STEP):
        ang = math.radians(k * STEP)
        dx, dy = math.sin(ang), math.cos(ang)
        ts = sorted(t for t in (seg_hit(dx, dy, a, b) for a, b in segs) if t is not None and t <= R + THIN)
        blocked = False
        for i in range(0, len(ts), 2):           # (enter land, back to sea) pairs
            if ts[i] > R:
                break
            if i + 1 >= len(ts) or ts[i + 1] - ts[i] > THIN:
                blocked = True
                break
        out.append(not blocked)
    return out


def runs(rays):
    n = len(rays)
    if all(rays):
        return [(0.0, 360)]
    start = next(i for i in range(n) if not rays[i])   # begin on land so runs don't wrap
    res, cur = [], None
    for j in range(1, n + 1):
        i = (start + j) % n
        if rays[i]:
            cur = [i, 1] if cur is None else [cur[0], cur[1] + 1]
        elif cur is not None:
            res.append(cur)
            cur = None
    if cur is not None:
        res.append(cur)
    # (centre deg, width deg); a run of k rays spans k * STEP degrees
    return [(((i + (k - 1) / 2.0) * STEP) % 360, k * STEP) for i, k in res]


def facing_run(rs, facing):
    hold = [r for r in rs if B.angdiff(r[0], facing) <= r[1] / 2.0 + STEP]
    if hold:
        return max(hold, key=lambda r: r[1])
    return None


def measure(spot):
    lat, lon, facing = spot["latitude"], spot["longitude"], spot["seaFacingDeg"]
    segs = segments(lat, lon, max(RADII) + 600)
    if not segs:
        return None
    o = shore_origin(segs, facing)
    if o is None:
        return {"id": spot["id"], "country": spot["country"], "facing": facing, "shoreM": None,
                "byR": {str(int(R)): {"runs": [], "width": 0, "offset": None, "total": 0} for R in RADII}}
    segs = [((a[0] - o[0], a[1] - o[1]), (b[0] - o[0], b[1] - o[1])) for a, b in segs]
    res = {"id": spot["id"], "country": spot["country"], "facing": facing,
           "shoreM": round(math.hypot(*o)), "byR": {}, "obstacle": None}
    # Land within OBSTACLE m on the sea side (±60° of the beach direction): a groyne, a pier
    # or a notch in the outline, which says nothing about the bay. Reported, not proposed.
    for k in range(-60, 61, STEP):
        ang = math.radians(facing + k)
        dx, dy = math.sin(ang), math.cos(ang)
        ts = [t for t in (seg_hit(dx, dy, a, b) for a, b in segs) if t is not None and t <= OBSTACLE]
        if ts:
            res["obstacle"] = [round((facing + k) % 360), round(min(ts))]
            break
    for R in RADII:
        rs = runs(open_rays(segs, R))
        fr = facing_run(rs, facing)
        res["byR"][str(int(R))] = {
            "runs": [[round(c), w] for c, w in rs],
            "width": fr[1] if fr else 0,
            "offset": round(B.angdiff(fr[0], facing)) if fr else None,
            "total": sum(w for _, w in rs),
        }
    return res


def propose(m, current):
    r5, r1 = m["byR"]["500"], m["byR"]["1000"]
    w, off = r1["width"], r1["offset"]
    big_runs = [x for x in r1["runs"] if x[1] >= 45]
    if current != 180:
        return None, "already set by hand (%g°)" % current
    if w == 0:
        return None, "no open water in the beach direction at 1 km (or no shore within 500 m of the pin): pin or direction suspect"
    if COVE_MAX <= w <= POINT_MIN:
        return None, "straight"
    if m.get("obstacle"):
        return None, "land %d m away toward %d° (groyne, pier or notch next to the pin): check by eye" % (
            m["obstacle"][1], m["obstacle"][0])
    if len(big_runs) > 1:
        return None, "water on %d separate sides (%s): spit or channel, consider a second side" % (
            len(big_runs), ", ".join("%d° wide toward %d°" % (x[1], x[0]) for x in big_runs))
    if off is not None and off > MAX_OFFSET:
        return None, "open water centred %d° away from the beach direction: check the pin or direction" % off
    if abs(r5["width"] - w) > MAX_SPREAD:
        return None, "unstable: %d° at 500 m, %d° at 1 km" % (r5["width"], w)
    return int(round(w / 5.0) * 5), "cove" if w < COVE_MAX else "point"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--spots", default="Data/spots.json")
    ap.add_argument("--csv-dir", default="tools/spots")
    ap.add_argument("--out", required=True)
    ap.add_argument("--only", help="comma-separated spot ids")
    a = ap.parse_args()
    d = json.load(open(a.spots))
    spots = d["spots"] if isinstance(d, dict) else d
    only = set(a.only.split(",")) if a.only else None
    current = {}
    for s in spots:
        current[s["id"]] = s.get("waterSectorDeg", 180)
    rows = []
    for s in spots:
        if s.get("orientationSource") != "osm-coastline" or s.get("sides"):
            continue
        if only and s["id"] not in only:
            continue
        try:
            m = measure(s)
        except Exception as e:  # noqa: BLE001
            print("%s: %s" % (s["id"], e), file=sys.stderr)
            continue
        if m is None:
            continue
        m["proposed"], m["why"] = propose(m, current[s["id"]])
        m["name"] = s["name"]
        rows.append(m)
        if len(rows) % 50 == 0:
            print(len(rows), flush=True, file=sys.stderr)
    json.dump(rows, open(a.out, "w"), indent=1)
    from collections import Counter
    print(len(rows), Counter(("proposed " + r["why"]) if r["proposed"] else r["why"].split(":")[0] for r in rows))


if __name__ == "__main__":
    main()
