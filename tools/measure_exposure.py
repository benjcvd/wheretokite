#!/usr/bin/env python3
"""Per wind direction, what is downwind and upwind of each sea spot (WHE-266, second pass).

Ben (3 Dec): a cove can't be scored by "how much open water it faces". In a cove a cross wind
blows the rider onto the far shore: safe, only gusty because it comes over land. What makes a
wind dangerous is open sea DOWNWIND (you drift out); what makes it bad is land UPWIND (gusty).

For every sea spot measured by measure_sectors.py (same origin: 15 m out from the shoreline in
front of the pin), and every wind direction `d` (where the wind comes FROM, 5° steps):
- downwind sea: the ray toward d+180 crosses no land out to DOWN_R  -> you'd drift out to sea;
- upwind land:  the ray toward d meets land within UP_R            -> the wind is gusty.
Strips under THIN m (groynes, moles, sandbars) are see-through both ways: stricter downwind,
and too small to make gusts upwind.

It then compares with today's rule for a straight beach (a wind 100°+ off the beach
direction scores 0) and lists where the two disagree:
- stricter: today rideable, but open sea downwind (a point, a spit, a pin near a corner);
- gusty, not offshore: today 0, but land downwind (cross-cove winds Ben described).

    python3 tools/measure_exposure.py --out /tmp/exposure.json --report docs/validation/exposure.md
"""
import argparse
import json
import math
import os
import sys
from collections import Counter

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import build_spots as B  # noqa: E402
import measure_sectors as M  # noqa: E402

STEP = 5
DOWN_RS = (1000.0, 2000.0)   # land within this downwind = you wash up, not out to sea
UP_R = 300.0                 # land within this upwind = wind over land, gusty
OFFSHORE_DEG = 100           # today's straight-beach rule (default offshore tolerance)
# Near the 100° line the downwind ray grazes the beach itself and flips on noise, so only
# clear cases count: stricter needs a wind at most 85° off the beach; cross-cove needs
# 115–150° off (a wind 150°+ off is straight offshore and never called safe), with land
# within 1 km downwind (you stay inside the cove, not 2 km across to a headland).
STRICT_MAX, CROSS_MIN, CROSS_MAX = 85, 115, 150


def first_land(segs, deg, reach):
    """Distance to the first land strip wider than THIN along `deg`, or None out to `reach`.
    Uses the OSM coastline rule (land on the left of each way) to tell entering land from
    leaving it: plain crossing parity broke on doubled or notched coastlines, which made
    straight beaches look like open sea behind the rider."""
    ang = math.radians(deg)
    dx, dy = math.sin(ang), math.cos(ang)
    hits = []
    for a, b in segs:
        t = M.seg_hit(dx, dy, a, b)
        if t is not None and t <= reach + M.THIN:
            ex, ey = b[0] - a[0], b[1] - a[1]
            hits.append((t, ex * dy - ey * dx > 0))   # True = entering land
    hits.sort()
    start = None
    for t, entering in hits:
        if entering:
            if start is None:
                if t > reach:
                    return None
                start = t
        elif start is not None:
            if t - start > M.THIN:
                return start
            start = None
        # leaving land with no entry seen: the origin sat on a notch of land; ignore
    return start


def sea_origin(segs, facing):
    """A point in the water in front of the pin: OFFSET m past the first crossing where the
    ray toward the beach direction leaves land (OSM orientation). (0, 0) when the pin is
    already in the water (no crossing, or the first one enters land); None when no way out."""
    ang = math.radians(facing)
    dx, dy = math.sin(ang), math.cos(ang)
    hits = []
    for a, b in segs:
        t = M.seg_hit(dx, dy, a, b)
        if t is not None and t <= 500.0:
            ex, ey = b[0] - a[0], b[1] - a[1]
            hits.append((t, ex * dy - ey * dx > 0))
    hits.sort()
    if not hits or hits[0][1]:
        return (0.0, 0.0)            # first crossing enters land: the pin is in the water
    for k, (t, entering) in enumerate(hits):
        if not entering:
            nxt = hits[k + 1][0] if k + 1 < len(hits) else math.inf
            if nxt - t > 2 * M.OFFSET:      # skip slivers of water inside the beach outline
                d = t + M.OFFSET
                return (dx * d, dy * d)
    return None


def spans(dirs):
    """[0, 5, 10, 50, 55] -> 'N–NNE (0–10°), NE (50–55°)'-style ranges."""
    if not dirs:
        return ""
    s = sorted(set(dirs))
    groups, cur = [], [s[0], s[0]]
    for d in s[1:]:
        if d - cur[1] == STEP:
            cur[1] = d
        else:
            groups.append(cur)
            cur = [d, d]
    groups.append(cur)
    if len(groups) > 1 and groups[0][0] == 0 and groups[-1][1] == 360 - STEP:
        groups[0][0] = groups[-1][0]
        groups.pop()
    return ", ".join("%d°" % a if a == b else "%d–%d°" % (a, b) for a, b in groups)


def measure(spot):
    lat, lon, facing = spot["latitude"], spot["longitude"], spot["seaFacingDeg"]
    segs = M.segments(lat, lon, max(DOWN_RS) + 600)
    if not segs:
        return None
    o = sea_origin(segs, facing)
    if o is None:
        return {"id": spot["id"], "skip": "no shore within 500 m of the pin"}
    segs = [((a[0] - o[0], a[1] - o[1]), (b[0] - o[0], b[1] - o[1])) for a, b in segs]
    rows = []
    for d in range(0, 360, STEP):
        down = {str(int(R)): first_land(segs, (d + 180) % 360, R) is None for R in DOWN_RS}
        up = first_land(segs, d, UP_R)
        rows.append({"d": d, "today0": B.angdiff(d, facing) >= OFFSHORE_DEG,
                     "seaDown": down, "landUpM": None if up is None else round(up)})
    return {"id": spot["id"], "name": spot["name"], "country": spot["country"],
            "facing": facing, "dirs": rows}


def classify(m):
    off = lambda r: B.angdiff(r["d"], m["facing"])  # noqa: E731
    stricter = [r["d"] for r in m["dirs"] if off(r) <= STRICT_MAX and r["seaDown"]["2000"]]
    gusty = [r["d"] for r in m["dirs"] if CROSS_MIN <= off(r) <= CROSS_MAX and not r["seaDown"]["1000"]]
    # A cross-cove claim loosens the score, so it needs a solid run of 20°+ (4 rays), not a
    # single ray clipping a jetty; stricter cases are all kept (safety errs that way).
    gusty = [d for d in gusty if sum((d + k * STEP) % 360 in gusty for k in range(-3, 4)) >= 4
             and any(all((d + (j + k) * STEP) % 360 in gusty for k in range(4)) for j in range(-3, 1))]
    unstable = [r["d"] for r in m["dirs"] if r["seaDown"]["1000"] != r["seaDown"]["2000"]]
    return stricter, gusty, unstable


def report(rows, path):
    ok = [m for m in rows if "dirs" in m]
    cls = {m["id"]: classify(m) for m in ok}
    stricter = [m for m in ok if cls[m["id"]][0]]
    gusty = [m for m in ok if cls[m["id"]][1]]
    same = [m for m in ok if not cls[m["id"]][0] and not cls[m["id"]][1]]
    out = ["# Downwind sea, upwind land: second pass (WHE-266)", "",
           "Your rule (3 Dec): a wind is **dangerous** when there is open sea downwind (you drift out), "
           "and only **gusty** when it comes over land. Measured per wind direction, every 5°, from the "
           "water in front of each pin. Downwind: no land within 2 km. Upwind: land within 300 m. "
           "Compared with today's rule for a straight beach (100°+ off the beach direction scores 0). "
           "Only clear cases are listed: stricter = a wind at most 85° off the beach with no land within 2 km "
           "downwind; cross-cove = a wind 115–150° off the beach with land within 1 km downwind over a run of 20° or more (a wind "
           "more than 150° off is straight offshore and is never called safe).", "",
           "## Summary", "",
           "- **%d sea spots measured**, %d skipped (no shore near the pin)." % (len(ok), len(rows) - len(ok)),
           "- **%d agree with today's rule** on every direction." % len(same),
           "- **%d would get stricter**: some wind today rideable has open sea downwind." % len(stricter),
           "- **%d have winds today scored 0 that blow onto land**: cross-cove winds, safe but gusty." % len(gusty),
           "", "## Stricter: rideable today, but open sea downwind", "",
           "| Spot | Beach faces | Winds (from) |", "|---|---|---|"]
    for m in sorted(stricter, key=lambda m: -len(cls[m["id"]][0])):
        out.append("| %s (`%s`) | %d° | %s |" % (m["name"], m["id"], round(m["facing"]), spans(cls[m["id"]][0])))
    out += ["", "## Gusty, not offshore: scored 0 today, but you'd drift onto land", "",
            "| Spot | Beach faces | Winds (from) | Comes over land |", "|---|---|---|---|"]
    for m in sorted(gusty, key=lambda m: -len(cls[m["id"]][1])):
        g = set(cls[m["id"]][1])
        overland = [r["d"] for r in m["dirs"] if r["d"] in g and r["landUpM"] is not None]
        out.append("| %s (`%s`) | %d° | %s | %s |" % (m["name"], m["id"], round(m["facing"]),
                                                     spans(sorted(g)), spans(overland) or "no"))
    open(path, "w").write("\n".join(out) + "\n")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--spots", default="Data/spots.json")
    ap.add_argument("--out", required=True)
    ap.add_argument("--report")
    ap.add_argument("--only", help="comma-separated spot ids")
    a = ap.parse_args()
    d = json.load(open(a.spots))
    spots = d["spots"] if isinstance(d, dict) else d
    only = set(a.only.split(",")) if a.only else None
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
        if m is not None:
            rows.append(m)
        if len(rows) % 100 == 0:
            print(len(rows), flush=True, file=sys.stderr)
    json.dump(rows, open(a.out, "w"), indent=1)
    c = Counter()
    for m in rows:
        if "dirs" not in m:
            c["skipped"] += 1
            continue
        st, gu, _ = classify(m)
        c["stricter"] += bool(st)
        c["gusty"] += bool(gu)
        c["same"] += not st and not gu
    print(len(rows), dict(c))
    if a.report:
        report(rows, a.report)


if __name__ == "__main__":
    main()
