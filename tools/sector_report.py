#!/usr/bin/env python3
"""Turn tools/measure_sectors.py output into a review report (WHE-266).

For each proposed sector, lists which wind directions change between rideable and offshore
under the engine's rule (Scoring.swift: relative angle >= sideShoreMaxDeg = 100° scores 0
with the default offshore tolerance). Cove = fewer rideable directions (safer);
point = more rideable directions (riskier: check those first).

    python3 tools/sector_report.py /tmp/sectors_all.json > docs/validation/sectors.md
"""
import json
import sys

OFF = 100.0


def adiff(a, b):
    d = abs(a - b) % 360
    return 360 - d if d > 180 else d


def rel(direction, facing, sector):
    """Scoring.relativeAngle, same maths."""
    sector = min(360, max(0, sector))
    off = adiff(direction, facing)
    if sector <= 180:
        return min(180, max(0, off - sector / 2 + 90))
    span = min(360, 2 * (sector - 180))
    steps = max(1, int(-(-span // 5)))
    return min(adiff(direction, facing - span / 2 + span * i / steps) for i in range(steps + 1))


COMPASS = "N NNE NE ENE E ESE SE SSE S SSW SW WSW W WNW NW NNW".split()


def name(d):
    return COMPASS[int((d % 360) / 22.5 + 0.5) % 16]


def ranges(dirs):
    """[10, 15, 20, 200] -> '10–20°, 200°' with compass names."""
    if not dirs:
        return "none"
    dirs = sorted(dirs)
    groups, cur = [], [dirs[0], dirs[0]]
    for d in dirs[1:]:
        if d - cur[1] <= 5:
            cur[1] = d
        else:
            groups.append(cur)
            cur = [d, d]
    groups.append(cur)
    if len(groups) > 1 and groups[0][0] == 0 and groups[-1][1] == 355:
        groups[0][0] = groups[-1][0] - 360
        groups.pop()
    return ", ".join("%s (%d°)" % (name(a), a % 360) if a == b else "%s–%s (%d–%d°)" % (
        name(a), name(b), a % 360, b % 360) for a, b in groups)


def changes(facing, sector):
    gained, lost = [], []
    for d in range(0, 360, 5):
        before = rel(d, facing, 180) < OFF
        after = rel(d, facing, sector) < OFF
        if after and not before:
            gained.append(d)
        elif before and not after:
            lost.append(d)
    return gained, lost


def main():
    rows = json.load(open(sys.argv[1]))
    prop = [r for r in rows if r["proposed"]]
    coves = sorted([r for r in prop if r["proposed"] < 180], key=lambda r: r["proposed"])
    points = sorted([r for r in prop if r["proposed"] > 180], key=lambda r: -r["proposed"])
    flagged = [r for r in rows if not r["proposed"] and r["why"] not in ("straight",) and not r["why"].startswith("already")]
    print("# Open water per spot: proposed sectors (WHE-266)\n")
    print("Measured %d sea spots with `tools/measure_sectors.py` (rays every 5° from the pin, open "
          "water out to 1 km, checked at 500 m and 2 km). %d are straight beaches and stay as they are. "
          "**%d sectors are proposed**: %d coves (fewer rideable winds: safer) and %d points "
          "(more rideable winds: check these first). %d spots look odd and are left alone, listed at the end.\n"
          % (len(rows), sum(1 for r in rows if r["why"] == "straight"), len(prop), len(coves), len(points), len(flagged)))
    print("Rule used: with the default offshore tolerance a wind 100° or more off the beach scores 0.\n")
    for title, group, col in (("Points: winds that become rideable", points, 0), ("Coves: winds that become offshore (score 0)", coves, 1)):
        print("## %s\n" % title)
        if not group:
            print("None.\n")
            continue
        print("| Spot | Beach faces | Open water | Change |\n|---|---|---|---|")
        for r in group:
            g, l = changes(r["facing"], r["proposed"])
            print("| %s (`%s`) | %s %.0f° | %d° | %s |" % (r["name"], r["id"], name(r["facing"]), r["facing"],
                                                       r["proposed"], ranges(g if col == 0 else l)))
        print()
    print("## Left alone: check by eye\n")
    print("| Spot | Why |\n|---|---|")
    for r in sorted(flagged, key=lambda r: r["why"]):
        print("| %s (`%s`) | %s |" % (r["name"], r["id"], r["why"]))


if __name__ == "__main__":
    main()
