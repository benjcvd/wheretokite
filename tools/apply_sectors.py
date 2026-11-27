#!/usr/bin/env python3
"""Write measured sectors into the spot CSVs (WHE-266), only for the spots you list.

    python3 tools/apply_sectors.py /tmp/sectors.json --ids es-menorca-cala-tirant,gr-ftelia
    python3 tools/apply_sectors.py /tmp/sectors.json --all-coves

Only rows whose `sector` is empty are touched; other lines are left byte for byte.
"""
import argparse
import csv
import glob
import io
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from build_spots import slugify  # noqa: E402


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("measures")
    ap.add_argument("--ids")
    ap.add_argument("--all-coves", action="store_true")
    ap.add_argument("--csv-dir", default="tools/spots")
    a = ap.parse_args()
    rows = {r["id"]: r for r in json.load(open(a.measures)) if r.get("proposed")}
    if a.all_coves:
        want = {i: r["proposed"] for i, r in rows.items() if r["proposed"] < 180}
    else:
        want = {i: rows[i]["proposed"] for i in (a.ids or "").split(",") if i in rows}
    done = set()
    for path in sorted(glob.glob(os.path.join(a.csv_dir, "*.csv"))):
        lines = open(path, encoding="utf-8").read().split("\n")
        header, changed = None, False
        for n, line in enumerate(lines):
            if not line or line.startswith("#"):
                continue
            f = next(csv.reader([line]))
            if header is None:
                header = f
                continue
            r = dict(zip(header, f))
            sid = "%s-%s" % (r["country"].lower(), slugify(r["name"]))
            if sid in want and not r.get("sector"):
                f[header.index("sector")] = str(want[sid])
                buf = io.StringIO()
                csv.writer(buf, lineterminator="").writerow(f)
                lines[n] = buf.getvalue()
                changed = True
                done.add(sid)
        if changed:
            open(path, "w", encoding="utf-8").write("\n".join(lines))
    print("wrote %d sectors; not found or already set: %s" % (len(done), ", ".join(sorted(set(want) - done)) or "none"))


if __name__ == "__main__":
    main()
