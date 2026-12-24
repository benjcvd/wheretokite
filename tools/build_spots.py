#!/usr/bin/env python3
"""Build the WhereToKite spot catalogue (Data/spots.json).

Usage:
    python3 tools/build_spots.py                      # -> Data/spots.json
    python3 tools/build_spots.py

Python 3.9, standard library only. All network responses are cached under
tools/.osm_cache/ (git-ignored), so re-runs are offline and reproducible.

Pipeline
  1. Spots come from the hand-curated list tools/curated_spots.csv (well-known
     spots only). Coordinates are never typed in: each row is located either
     via Nominatim (free-text search restricted to the row's country) or via
     an explicit OpenStreetMap element (e.g. a sport=kitesurfing beach/node).
  2. Orientation (seaFacingDeg, compass bearing from the beach to open water):
     - sea:  OSM natural=coastline. Coastline ways have land on the LEFT and
       water on the RIGHT, so the seaward normal of a segment with bearing b
       is (b + 90) mod 360. We walk the joined coastline +-400 m from the
       nearest point and take a length-weighted circular mean of the normals
       (+-800 m when groynes make the line zig-zag, i.e. resultant < 0.7).
       When the shore bends inside that window but runs straight for the
       +-150 m around the pin, the local facing wins (WHE-304).
     - lake / lagoon: nearest large OSM natural=water polygon (ways and
       multipolygon relations); each boundary segment's normal is oriented
       into the water with a point-in-polygon test. Falls back to coastline
       (lagoons such as bays are often inside the coastline).
     Multi-sided spots (isthmus, sandbar, sea + lagoon) list one hint per side,
     `W:west side|E:lagoon side:lagoon` (direction, label, optional water type);
     each side is oriented separately and published in `sides`.
     The CSV `hint` (rough expected direction) is used only to (a) pick the
     correct shore when the located point is on an isthmus / sandbar / in the
     water, by snapping to the nearest shore facing within 60 deg of the hint,
     and (b) flag disagreements in the report.
  3. Direction cross-check against Apple Maps (macOS, tools/check_directions.swift):
     Apple's map is rendered around each beach and its water pixels must lie on
     the side OSM says. Verdict per spot in `directionCheck` (agrees / uncertain
     / disagrees); everything not agreeing is listed in tools/review.md.
  4. Access: a car route from the nearest mainland city with ferries avoided
     (Valhalla, FOSSGIS server). If even that route needs a ferry, the spot gets
     `access: "ferry"` and, when it lies on an OSM place=island, `island` plus
     the island's simplified outline in the catalogue's `islands` (the app only
     shows such spots to someone on the same island).
  5. Checks: distance to shore, duplicate spots (< 1 km, same water and facing), OSM kite objects
     nearby (corroboration), and reference orientations; the script exits 1 if
     a reference is off by more than 30 deg or a spot is unusable.
  6. Shore: the coastline or lake edge 800 m each way from the pin, simplified to at
     most 16 points, in `shore` ([lat, lon] pairs): the spot map draws the water
     against it (WHE-305).
"""

import argparse
import contextlib
import fcntl
import subprocess
import csv
import datetime
import hashlib
import io
import json
import math
import os
import re
import ssl
import sys
import time
import unicodedata
import urllib.error
import urllib.parse
import urllib.request

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(HERE)
USER_AGENT = "wheretokite-dev/0.2 (spot catalogue builder; +https://github.com/benjcvd/wheretokite)"
OVERPASS_ENDPOINTS = [
    "https://overpass-api.de/api/interpreter",
    "https://maps.mail.ru/osm/tools/overpass/api/interpreter",
    "https://overpass.private.coffee/api/interpreter",   # fallback: the two above were down on 17 Dec
]
# (overpass.kumi.systems was hanging in 2026-10; add it back if all three are down.)
NOMINATIM = "https://nominatim.openstreetmap.org"
DEFAULT_CACHE = os.path.join(HERE, ".osm_cache")

EARTH_R = 6371008.8
ORIENT_WINDOW = 400.0       # metres along the shore each side
COAST_SEARCH = 3000.0       # max distance spot -> shore
MAX_SHORE_DIST = 1500.0     # beyond this the spot is rejected
HINT_SNAP_RADIUS = 1500.0   # how far we may move a spot to the hinted shore
DUP_RADIUS = 1000.0   # same water, same facing: closer than this = one spot (Ben, 5 Nov)
DUP_FACING_DEG = 45.0  # beaches facing this much apart are different spots, even side by side
SNAP_IF_FARTHER = 300.0    # move located points this far from the shore onto it
SNAP_CLOSE = 100.0         # ...or this far, if that keeps the facing and the pin nearby (WHE-245)
SNAP_CLOSE_MAX_TURN = 10.0   # degrees the facing may turn when the closer snap applies
PIN_MOVE_MAX = 400.0         # a pin further than this from its osm: element is a PROBLEM (WHE-571)
PIN_MOVES_OK = os.path.join(HERE, "spots", "PIN_MOVES_OK.txt")   # reviewed exceptions: `id  # why`
SNAP_CLOSE_MAX_MOVE = 500.0  # metres the pin may move when the closer snap applies
LOCAL_WINDOW = 150.0        # a bent shore: the facing of the straight bit at the pin (WHE-304)
LOCAL_STRAIGHT_R = 0.97     # ...only if the shore is this straight within LOCAL_WINDOW
LOCAL_MIN_TURN = 10.0       # ...and it differs this much from the wide average
LOCAL_MAX_TURN = 45.0       # ...but not more (the side of a jetty is not the beach)
MIN_WATER_EXTENT = 800.0    # ignore ponds smaller than this (bbox diagonal)
SHORE_TRACE_M = 800.0       # shore drawn on the spot map: this far each side of the pin (WHE-305)
SHORE_MAX_POINTS = 16       # ...simplified to at most this many points
SHORE_TOLERANCE_M = 15.0    # ...dropping bends smaller than this (raised until it fits)

COMPASS16 = ["N", "NNE", "NE", "ENE", "E", "ESE", "SE", "SSE",
             "S", "SSW", "SW", "WSW", "W", "WNW", "NW", "NNW"]

# Reference orientations (expected centre, deg). The build fails if the
# computed value is off by more than REF_TOL. "spot:<id>" refers to a catalogue
# spot; "q:<query>@CC" is located like a catalogue row but is not published.
REF_TOL = 30.0
REFERENCES = [
    ("Barceloneta (Barcelona)", "q:Platja de la Barceloneta@ES", "sea", "SE", 130),
    ("Castelldefels", "spot:es-castelldefels", None, None, 175),
    ("Sant Pere Pescador", "spot:es-sant-pere-pescador", None, None, 90),
    ("Leucate – Coussoules/Franqui", "spot:fr-leucate-les-coussoules-la-franqui", None, None, 105),
    ("Wissant", "spot:fr-wissant", None, None, 320),
    ("Hyères – L'Almanarre", "spot:fr-hyeres-l-almanarre", None, None, 255),
    ("Tarifa – Los Lances", "spot:es-tarifa-los-lances", None, None, 220),
]

CACHE_DIR = DEFAULT_CACHE


def log(*a):
    print(*a, file=sys.stderr)


# ---------------------------------------------------------------- fetching

def _cache_path(kind, key):
    h = hashlib.sha1(key.encode("utf-8")).hexdigest()[:16]
    return os.path.join(CACHE_DIR, "%s_%s.json" % (kind, h))


def _cache_get(path):
    if os.path.exists(path):
        with open(path, "r", encoding="utf-8") as f:
            return json.load(f)
    return None


def _cache_put(path, obj):
    os.makedirs(CACHE_DIR, exist_ok=True)
    tmp = "%s.%d.tmp" % (path, os.getpid())
    with open(tmp, "w", encoding="utf-8") as f:
        json.dump(obj, f)
    os.replace(tmp, path)


@contextlib.contextmanager
def service_slot(name, slots=1, min_interval=0.0):
    """Hold one of `slots` machine-wide slots for a public service, spaced at least
    `min_interval` s apart, so several builds running at once (e.g. one per region)
    stay within the services' usage policies. Lock files live in the cache dir."""
    os.makedirs(CACHE_DIR, exist_ok=True)
    while True:
        for i in range(slots):
            f = open(os.path.join(CACHE_DIR, ".lock-%s-%d" % (name, i)), "a+")
            try:
                fcntl.flock(f, fcntl.LOCK_EX | fcntl.LOCK_NB)
            except OSError:
                f.close()
                continue
            try:
                f.seek(0)
                last = float(f.read().strip() or 0)
                wait = min_interval - (time.time() - last)
                if wait > 0:
                    time.sleep(wait)
                yield
            finally:
                f.seek(0)
                f.truncate()
                f.write("%f" % time.time())
                f.flush()
                fcntl.flock(f, fcntl.LOCK_UN)
                f.close()
            return
        time.sleep(0.5)


# Old system Pythons (macOS /usr/bin/python3: LibreSSL 2.8) fail the TLS handshake with
# overpass-api.de. On the first TLS failure we switch to curl for the rest of the run.
_USE_CURL = [os.environ.get("WTK_HTTP") == "curl"]


class _CurlResp(io.BytesIO):
    def __enter__(self):
        return self

    def __exit__(self, *a):
        self.close()


def _curl_open(req, timeout):
    cmd = ["curl", "-sS", "-m", str(int(timeout) + 30), "-w", "\n%{http_code}"]
    for k, v in req.header_items():
        cmd += ["-H", "%s: %s" % (k, v)]
    if req.data is not None:
        cmd += ["--data-binary", "@-"]
    cmd.append(req.full_url)
    p = subprocess.run(cmd, input=req.data, capture_output=True)
    if p.returncode != 0:
        raise urllib.error.URLError("curl %d: %s" % (p.returncode, p.stderr.decode(errors="replace")[:200]))
    body, _, code = p.stdout.rpartition(b"\n")
    if not code.strip().isdigit() or int(code) >= 400:
        raise urllib.error.URLError("HTTP %s" % code.decode(errors="replace"))
    return _CurlResp(body)


def http_open(req, timeout):
    """urllib.request.urlopen, falling back to curl when this Python's TLS is too old."""
    if not _USE_CURL[0]:
        try:
            return urllib.request.urlopen(req, timeout=timeout)
        except (urllib.error.URLError, OSError) as e:
            reason = getattr(e, "reason", e)
            if not (isinstance(reason, ssl.SSLError) or "SSL" in str(e) or "TLS" in str(e)):
                raise
            log("  TLS failed in this Python (%s): using curl from now on" % (str(e)[:80],))
            _USE_CURL[0] = True
    return _curl_open(req, timeout)


def overpass(query, label="", endpoints=None):
    """Run an Overpass QL query (JSON output), with caching, retries, mirrors."""
    path = _cache_path("overpass", query)
    hit = _cache_get(path)
    if hit is not None:
        return hit
    data = urllib.parse.urlencode({"data": query}).encode("utf-8")
    last_err = None
    for attempt in range(12):
        for url in endpoints or OVERPASS_ENDPOINTS:
            log("overpass %s attempt %d -> %s" % (label, attempt + 1, url))
            req = urllib.request.Request(url, data=data, headers={
                "User-Agent": USER_AGENT,
                "Content-Type": "application/x-www-form-urlencoded",
            })
            try:
                with service_slot("overpass", slots=2, min_interval=1.0):
                    with http_open(req, 60) as resp:
                        body = resp.read()
                text = body.decode("utf-8", errors="replace")
                if not text.lstrip().startswith("{"):
                    raise ValueError("non-JSON response: " + re.sub(r"\s+", " ", text[:200]))
                obj = json.loads(text)
                remark = obj.get("remark", "")
                if remark and ("error" in remark.lower() or "timed out" in remark.lower()):
                    raise ValueError("overpass remark: " + remark)
                _cache_put(path, obj)
                return obj
            except (urllib.error.URLError, OSError, ValueError) as e:
                last_err = e
                log("  failed: %s" % (str(e)[:200],))
        backoff = min(60, 5 * (2 ** attempt))
        log("  all endpoints failed, backing off %ds" % backoff)
        time.sleep(backoff)
    raise RuntimeError("Overpass query failed (%s): %s" % (label, last_err))


_last_nominatim = [0.0]


def _nominatim_get(endpoint, params):
    key = endpoint + "?" + urllib.parse.urlencode(sorted(params.items()))
    path = _cache_path("nominatim", key)
    hit = _cache_get(path)
    if hit is not None:
        return hit
    url = NOMINATIM + endpoint + "?" + urllib.parse.urlencode(params)
    req = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    with service_slot("nominatim", slots=1, min_interval=1.1):   # policy: max 1 request/s
        with http_open(req, 30) as resp:
            obj = json.loads(resp.read().decode("utf-8"))
    _cache_put(path, obj)
    return obj


def nominatim_search(q, country):
    return _nominatim_get("/search", {"q": q, "format": "jsonv2", "limit": "3",
                                      "countrycodes": country.lower()})


_OSM_REFS = []


def osm_element(ref):
    """Centre + tags of an OSM element such as 'n123' / 'w45' / 'r6', fetched
    from Overpass together with all other refs of the CSV (one query).
    (Nominatim's lookup ignores unnamed / sport-only objects.)"""
    refs = sorted(set(_OSM_REFS + [ref]))
    kinds = {"n": "node", "w": "way", "r": "relation"}
    parts = []
    for k, t in kinds.items():
        ids = [r[1:] for r in refs if r[0] == k]
        if ids:
            parts.append("%s(id:%s);" % (t, ",".join(ids)))
    q = "[out:json][timeout:60];(%s);out center tags;" % "".join(parts)
    for el in overpass(q, "osm-elements").get("elements", []):
        if el["type"][0] + str(el["id"]) == ref:
            c = el if "lat" in el else el.get("center")
            return c["lat"], c["lon"], el.get("tags", {})
    return None


def osm_bboxes():
    """ref ('w123') -> (south, west, north, east) of every osm: element in the CSVs (a point
    for a node), from one Overpass query. Used by the far-pin check (WHE-571)."""
    refs = sorted(set(_OSM_REFS))
    kinds = {"n": "node", "w": "way", "r": "relation"}
    parts = []
    for k, t in kinds.items():
        ids = [r[1:] for r in refs if r[0] == k]
        if ids:
            parts.append("%s(id:%s);" % (t, ",".join(ids)))
    out = {}
    for el in overpass("[out:json][timeout:60];(%s);out bb;" % "".join(parts), "osm-bbox").get("elements", []):
        b = el.get("bounds")
        if b:
            out[el["type"][0] + str(el["id"])] = (b["minlat"], b["minlon"], b["maxlat"], b["maxlon"])
        elif "lat" in el:
            out[el["type"][0] + str(el["id"])] = (el["lat"], el["lon"], el["lat"], el["lon"])
    return out


def dist_to_bbox(lat, lon, bb):
    """Metres from a point to the nearest edge of a box (0 inside)."""
    la = min(max(lat, bb[0]), bb[2])
    lo = min(max(lon, bb[1]), bb[3])
    return haversine(lat, lon, la, lo)


# ---------------------------------------------------------------- geometry

def haversine(lat1, lon1, lat2, lon2):
    p1, p2 = math.radians(lat1), math.radians(lat2)
    dp = p2 - p1
    dl = math.radians(lon2 - lon1)
    a = math.sin(dp / 2) ** 2 + math.cos(p1) * math.cos(p2) * math.sin(dl / 2) ** 2
    return 2 * EARTH_R * math.asin(min(1.0, math.sqrt(a)))


class LocalProj:
    """Equirectangular projection around a reference point (metres)."""

    def __init__(self, lat0, lon0):
        self.lat0, self.lon0 = lat0, lon0
        self.kx = math.radians(1) * EARTH_R * math.cos(math.radians(lat0))
        self.ky = math.radians(1) * EARTH_R

    def xy(self, lat, lon):
        return ((lon - self.lon0) * self.kx, (lat - self.lat0) * self.ky)

    def latlon(self, x, y):
        return (self.lat0 + y / self.ky, self.lon0 + x / self.kx)


def bearing_xy(x1, y1, x2, y2):
    return math.degrees(math.atan2(x2 - x1, y2 - y1)) % 360.0


def point_seg(px, py, ax, ay, bx, by):
    """Return (distance, t) of the projection of P on segment AB."""
    dx, dy = bx - ax, by - ay
    l2 = dx * dx + dy * dy
    t = 0.0 if l2 == 0 else max(0.0, min(1.0, ((px - ax) * dx + (py - ay) * dy) / l2))
    qx, qy = ax + t * dx, ay + t * dy
    return math.hypot(px - qx, py - qy), t


def circ_mean(pairs):
    """pairs: iterable of (angle_deg, weight) -> (mean_deg, resultant 0..1)."""
    s = c = w = 0.0
    for ang, wt in pairs:
        r = math.radians(ang)
        s += wt * math.sin(r)
        c += wt * math.cos(r)
        w += wt
    if w == 0 or (s == 0 and c == 0):
        return None, 0.0
    return math.degrees(math.atan2(s, c)) % 360.0, math.hypot(s, c) / w


def angdiff(a, b):
    return abs((a - b + 180.0) % 360.0 - 180.0)


def hint_deg(h):
    return COMPASS16.index(h) * 22.5 if h else None


def compass(deg):
    return COMPASS16[int((deg + 11.25) // 22.5) % 16]


# ---------------------------------------------------------------- coastline

class Coastline:
    """Joined natural=coastline polylines (land left, water right)."""

    def __init__(self, ways):
        by_start = {}
        all_ways = [(n, g) for n, g in ways if len(g) >= 2]
        for nodes, geom in all_ways:
            by_start.setdefault(nodes[0], []).append((nodes, geom))
        used = set()
        self.chains = []
        ends = set(n[-1] for n, g in all_ways)
        order = [w for w in all_ways if w[0][0] not in ends] + all_ways
        for nodes, geom in order:
            if id(geom) in used:
                continue
            chain = list(geom)
            used.add(id(geom))
            last = nodes[-1]
            while True:
                nxt = [w for w in by_start.get(last, []) if id(w[1]) not in used]
                if not nxt:
                    break
                n2, g2 = nxt[0]
                used.add(id(g2))
                chain.extend(g2[1:])
                last = n2[-1]
            self.chains.append(chain)

    def nearest(self, lat, lon, max_dist=COAST_SEARCH, want=None, tol=60.0):
        """Nearest coastline point -> (dist_m, chain, seg, t, normal) or None.
        With `want` (deg), only segments whose seaward normal is within `tol`."""
        proj = LocalProj(lat, lon)
        best = None
        for ci, ch in enumerate(self.chains):
            prev = proj.xy(*ch[0])
            for si in range(1, len(ch)):
                cur = proj.xy(*ch[si])
                if (min(prev[0], cur[0]) > max_dist or max(prev[0], cur[0]) < -max_dist or
                        min(prev[1], cur[1]) > max_dist or max(prev[1], cur[1]) < -max_dist):
                    prev = cur
                    continue
                normal = (bearing_xy(prev[0], prev[1], cur[0], cur[1]) + 90.0) % 360.0
                if want is not None and angdiff(normal, want) > tol:
                    prev = cur
                    continue
                d, t = point_seg(0.0, 0.0, prev[0], prev[1], cur[0], cur[1])
                if best is None or d < best[0]:
                    best = (d, ci, si - 1, t, normal)
                prev = cur
        if best is None or best[0] > max_dist:
            return None
        return best

    def candidates(self, lat, lon, max_dist, want, tol=60.0):
        """All segments within max_dist whose seaward normal is within tol of
        want, as nearest()-style hits, nearest first (one per 50 m bucket)."""
        proj = LocalProj(lat, lon)
        out = []
        for ci, ch in enumerate(self.chains):
            prev = proj.xy(*ch[0])
            for si in range(1, len(ch)):
                cur = proj.xy(*ch[si])
                if (min(prev[0], cur[0]) > max_dist or max(prev[0], cur[0]) < -max_dist or
                        min(prev[1], cur[1]) > max_dist or max(prev[1], cur[1]) < -max_dist):
                    prev = cur
                    continue
                normal = (bearing_xy(prev[0], prev[1], cur[0], cur[1]) + 90.0) % 360.0
                if angdiff(normal, want) <= tol:
                    d, t = point_seg(0.0, 0.0, prev[0], prev[1], cur[0], cur[1])
                    if d <= max_dist:
                        out.append((d, ci, si - 1, t, normal))
                prev = cur
        out.sort()
        seen, uniq = set(), []
        for h in out:
            k = int(h[0] // 50)
            if k not in seen:
                seen.add(k)
                uniq.append(h)
        return uniq

    def point_of(self, hit):
        _, ci, si, t, _ = hit
        a, b = self.chains[ci][si], self.chains[ci][si + 1]
        return a[0] + t * (b[0] - a[0]), a[1] + t * (b[1] - a[1])

    def seaward(self, lat, lon, window=ORIENT_WINDOW, hit=None):
        """Return (seaFacingDeg, distance_m, resultant) or None."""
        if hit is None:
            hit = self.nearest(lat, lon)
        if hit is None:
            return None
        dist, ci, si, t, _ = hit
        ch = self.chains[ci]
        proj = LocalProj(lat, lon)
        pts = [proj.xy(*p) for p in ch]
        closed = ch[0] == ch[-1]
        n = len(pts) - 1
        pairs = []

        def seg(i):
            a, b = pts[i], pts[i + 1]
            return math.hypot(b[0] - a[0], b[1] - a[1]), (bearing_xy(a[0], a[1], b[0], b[1]) + 90.0) % 360.0

        L0, normal = seg(si)
        pairs.append((normal, L0))
        for direction in (1, -1):
            rem = window - (L0 * (1 - t) if direction == 1 else L0 * t)
            i = si + direction
            steps = 0
            while rem > 0 and steps < n:
                if i >= n or i < 0:
                    if not closed:
                        break
                    i = 0 if i >= n else n - 1
                L, normal = seg(i)
                pairs.append((normal, min(L, rem)))
                rem -= L
                i += direction
                steps += 1
        mean, R = circ_mean(pairs)
        if mean is None:
            return None
        return mean, dist, R


def _join_lines(lines):
    """Polylines that share end points -> longer chains (an OSM water relation's member ways)."""
    pool = [list(l) for l in lines if len(l) >= 2]
    chains = []
    while pool:
        ch = pool.pop()
        grown = True
        while grown and ch[0] != ch[-1]:
            grown = False
            for i, l in enumerate(pool):
                if l[0] == ch[-1]:
                    ch += l[1:]
                elif l[-1] == ch[-1]:
                    ch += l[-2::-1]
                elif l[-1] == ch[0]:
                    ch = l[:-1] + ch
                elif l[0] == ch[0]:
                    ch = l[:0:-1] + ch
                else:
                    continue
                pool.pop(i)
                grown = True
                break
        chains.append(ch)
    return chains


def simplify(pts, tol):
    """Douglas-Peucker on [(x, y)] -> the kept indexes, ends included."""
    keep = {0, len(pts) - 1}
    stack = [(0, len(pts) - 1)]
    while stack:
        i, j = stack.pop()
        best, bi = 0.0, None
        for k in range(i + 1, j):
            d, _ = point_seg(pts[k][0], pts[k][1], pts[i][0], pts[i][1], pts[j][0], pts[j][1])
            if d > best:
                best, bi = d, k
        if bi is not None and best > tol:
            keep.add(bi)
            stack += [(i, bi), (bi, j)]
    return sorted(keep)


def cut_spikes(line, keep=None, back_m=25.0, min_out_m=40.0):
    """Drop piers and groynes from a shore line [(x, y)] in metres: an out-and-back where the
    line returns to within `back_m` of an earlier vertex after wandering at least `min_out_m`
    away from it. The vertex nearest the pin (`keep`) is never cut away."""
    out = list(line)
    i = 0
    while i < len(out) - 2:
        cut = None
        for j in range(len(out) - 1, i + 1, -1):
            if math.hypot(out[j][0] - out[i][0], out[j][1] - out[i][1]) > back_m:
                continue
            far = max(math.hypot(q[0] - out[i][0], q[1] - out[i][1]) for q in out[i + 1:j])
            if far >= min_out_m and not (keep is not None and keep in out[i + 1:j]):
                cut = j
                break
        if cut is not None:
            out[i + 1:cut + 1] = [out[cut]] if out[cut] != out[i] else []
            continue
        i += 1
    return out if len(out) >= 2 else line


def shore_trace(lines, lat, lon, along=SHORE_TRACE_M, max_points=SHORE_MAX_POINTS):
    """The shore next to the pin, for the spot map (WHE-305): `along` metres each way from the
    nearest shore point, following the OSM line (coastline, or a lake / lagoon edge), simplified
    to at most `max_points` [lat, lon] pairs rounded to 5 decimals. None if no shore is near."""
    proj = LocalProj(lat, lon)
    best = None  # (dist, chain xy, seg, t, closed)
    for ch in _join_lines(lines):
        pts = [proj.xy(*p) for p in ch]
        for i in range(len(pts) - 1):
            a, b = pts[i], pts[i + 1]
            if min(a[0], b[0]) > COAST_SEARCH or max(a[0], b[0]) < -COAST_SEARCH or \
                    min(a[1], b[1]) > COAST_SEARCH or max(a[1], b[1]) < -COAST_SEARCH:
                continue
            d, t = point_seg(0.0, 0.0, a[0], a[1], b[0], b[1])
            if best is None or d < best[0]:
                best = (d, pts, i, t, ch[0] == ch[-1])
    if best is None or best[0] > MAX_SHORE_DIST:
        return None
    _, pts, si, t, closed = best
    n = len(pts) - 1   # segments
    a, b = pts[si], pts[si + 1]
    start = (a[0] + t * (b[0] - a[0]), a[1] + t * (b[1] - a[1]))
    perimeter = sum(math.hypot(pts[i + 1][0] - pts[i][0], pts[i + 1][1] - pts[i][1]) for i in range(n))
    reach = min(along, perimeter / 2) if closed else along

    def walk(direction):
        out, here, rem = [], start, reach
        i = si + 1 if direction == 1 else si   # next vertex index
        for _ in range(n + 1):
            if i > n or i < 0:
                if not closed:
                    break
                i = 1 if i > n else n - 1   # wrap past the repeated first/last vertex
            nxt = pts[i]
            L = math.hypot(nxt[0] - here[0], nxt[1] - here[1])
            if L >= rem:
                f = rem / L if L else 0.0
                out.append((here[0] + f * (nxt[0] - here[0]), here[1] + f * (nxt[1] - here[1])))
                break
            out.append(nxt)
            here, rem = nxt, rem - L
            i += direction
        return out

    line = walk(-1)[::-1] + [start] + walk(1)
    if len(line) < 2:
        return None
    line = cut_spikes(line, keep=start)
    tol = SHORE_TOLERANCE_M
    keep = simplify(line, tol)
    while len(keep) > max_points:
        tol *= 1.5
        keep = simplify(line, tol)
    out = []
    for k in keep:
        la, lo = proj.latlon(*line[k])
        pair = [round(la, 5), round(lo, 5)]
        if not out or pair != out[-1]:
            out.append(pair)
    return out if len(out) >= 2 else None


def prefer_local(facing, local, local_r, hint):
    """True when the straight shore right at the pin should set the facing instead of the
    +-400 m average: the shore bends within the window (a dyke, a point) and the riders
    launch from the straight bit (La Palme: 267 averaged, 296 at the pin, WHE-304)."""
    if local is None or local_r < LOCAL_STRAIGHT_R:
        return False
    turn = angdiff(local, facing)
    if turn < LOCAL_MIN_TURN or turn > LOCAL_MAX_TURN:
        return False
    return hint is None or angdiff(local, hint) <= 45


def coastline_query(lat, lon):
    dlat = 0.05
    dlon = dlat / max(0.2, math.cos(math.radians(lat)))
    # snap the box to a 0.01 deg grid so nearby spots can share cache entries
    s, w = math.floor((lat - dlat) * 100) / 100, math.floor((lon - dlon) * 100) / 100
    n, e = math.ceil((lat + dlat) * 100) / 100, math.ceil((lon + dlon) * 100) / 100
    return ('[out:json][timeout:90];way["natural"="coastline"](%.2f,%.2f,%.2f,%.2f);out geom;'
            % (s, w, n, e))


def load_coastline(lat, lon):
    obj = overpass(coastline_query(lat, lon), "coastline@%.2f,%.2f" % (lat, lon))
    ways = []
    for el in obj.get("elements", []):
        if el.get("type") == "way" and el.get("geometry"):
            ways.append((el["nodes"], [(p["lat"], p["lon"]) for p in el["geometry"]]))
    return Coastline(ways)


def seaward_offset(coast, lat, lon, hit):
    """Signed distance (m) of the point from the coastline at `hit`: > 0 on the water side
    (right of the way), < 0 on land. At a vertex the two segments' normals are averaged."""
    _, ci, si, t, normal = hit
    ch = coast.chains[ci]
    qlat, qlon = coast.point_of(hit)
    proj = LocalProj(qlat, qlon)

    def seg_normal(i):
        a, b = proj.xy(*ch[i]), proj.xy(*ch[i + 1])
        return (bearing_xy(a[0], a[1], b[0], b[1]) + 90.0) % 360.0

    other = si + 1 if t >= 1.0 - 1e-9 and si + 2 < len(ch) else (
        si - 1 if t <= 1e-9 and si > 0 else None)
    if other is not None:
        normal = circ_mean([(normal, 1.0), (seg_normal(other), 1.0)])[0] or normal
    x, y = proj.xy(lat, lon)
    r = math.radians(normal)
    return x * math.sin(r) + y * math.cos(r)


PULL_MIN = 3.0         # a pin this far on the sea side of the coastline is pulled ashore (WHE-321)
PULL_TO = 30.0         # ...to this far landward of the nearest coastline point
PULL_MAX_TURN = 20.0   # ...unless the beach facing there turns more than this (jetty tip, islet)


def pull_ashore(coast, lat, lon, hit, res, hint):
    """A pin within SNAP_IF_FARTHER of the shore but on its water side (the OSM coastline has
    land on the left) -> (moved_m, lat, lon, hit, res) PULL_TO landward of the nearest shore
    point, or None when it's already ashore or the move would change the beach (WHE-321)."""
    off = seaward_offset(coast, lat, lon, hit)
    if off <= PULL_MIN:
        return None
    qlat, qlon = coast.point_of(hit)
    for depth in (PULL_TO, PULL_TO / 2):   # narrow spits: try closer to the waterline
        back = math.radians(hit[4] + 180)
        nlat, nlon = LocalProj(qlat, qlon).latlon(depth * math.sin(back), depth * math.cos(back))
        nhit = coast.nearest(nlat, nlon)
        if nhit is None or seaward_offset(coast, nlat, nlon, nhit) > -PULL_MIN:
            continue   # still in the water (or on the far side of a sliver of land)
        nres = coast.seaward(nlat, nlon, hit=nhit)
        if nres is None or angdiff(nres[0], res[0]) > PULL_MAX_TURN:
            continue
        if hint is not None and angdiff(nres[0], hint) > 45 >= angdiff(res[0], hint):
            continue
        return haversine(lat, lon, nlat, nlon), nlat, nlon, nhit, nres
    return None


def sea_orientation(lat, lon, hint):
    """-> dict(facing, dist, R, lat, lon, snapped, wide) or None.

    The located point is moved onto the shore (30 m landward of the nearest
    coastline point) when it is more than SNAP_IF_FARTHER from the shore, or
    when the nearest shore faces away from the hint (isthmus / sandbar). A closer pin that
    sits on the water side of the coastline is pulled ashore the same way (pull_ashore)."""
    coast = load_coastline(lat, lon)
    hit = coast.nearest(lat, lon)
    if hit is None:
        return None
    res = coast.seaward(lat, lon, hit=hit)
    snapped = False
    far = hit[0] > SNAP_IF_FARTHER
    wrong_side = hint is not None and res is not None and angdiff(res[0], hint) > 90
    if far or wrong_side:
        # Candidate shore segments facing the hint, nearest first; take the
        # first whose averaged (+-400 m) orientation agrees with the hint, so
        # the short side of a jetty facing the hint is not mistaken for a beach.
        if hint is None:
            cands = [hit]
        else:
            cands = coast.candidates(lat, lon, COAST_SEARCH if far else HINT_SNAP_RADIUS, hint)
        chosen = None
        for alt in cands[:300]:
            plat, plon = coast.point_of(alt)
            p = LocalProj(plat, plon)
            back = math.radians(alt[4] + 180)
            nlat, nlon = p.latlon(30 * math.sin(back), 30 * math.cos(back))
            nhit = coast.nearest(nlat, nlon, max_dist=60.0) or alt
            nres = coast.seaward(nlat, nlon, hit=nhit)
            if nres is None:
                continue
            if chosen is None:
                chosen = (nlat, nlon, nhit, nres)
            if hint is None or angdiff(nres[0], hint) <= 45:
                chosen = (nlat, nlon, nhit, nres)
                break
        if chosen is not None:
            lat, lon, hit, res = chosen
            snapped = True
    if res is None:
        return None
    pulled = 0.0
    if not snapped:
        back = pull_ashore(coast, lat, lon, hit, res, hint)
        if back is not None:
            pulled, lat, lon, hit, res = back
    if res[2] < 0.7:
        res2 = coast.seaward(lat, lon, window=2 * ORIENT_WINDOW, hit=hit)
        res = res2 or res
    loc = coast.seaward(lat, lon, window=LOCAL_WINDOW, hit=hit)
    if loc is not None and prefer_local(res[0], loc[0], loc[2], hint):
        res = loc
    wide = coast.seaward(lat, lon, window=1500.0, hit=hit)
    return {"facing": res[0], "dist": res[1], "R": res[2], "lat": lat, "lon": lon,
            "snapped": snapped, "pulled": pulled, "wide": wide[0] if wide else None,
            "src": "osm-coastline",
            "shore": shore_trace(coast.chains, lat, lon)}


# ---------------------------------------------------------------- inland water

class WaterPoly:
    def __init__(self, name, lines):
        self.name = name
        self.lines = lines  # list of [(lat,lon), ...]; together they form closed rings
        lats = [p[0] for l in lines for p in l]
        lons = [p[1] for l in lines for p in l]
        self.bbox = (min(lats), min(lons), max(lats), max(lons))
        self.extent = haversine(self.bbox[0], self.bbox[1], self.bbox[2], self.bbox[3])

    def segments(self, proj):
        for l in self.lines:
            pts = [proj.xy(*p) for p in l]
            for i in range(len(pts) - 1):
                yield pts[i], pts[i + 1]

    def contains_xy(self, proj, x, y, segs=None):
        inside = False
        for (ax, ay), (bx, by) in (segs if segs is not None else self.segments(proj)):
            if (ay > y) != (by > y):
                xi = ax + (y - ay) * (bx - ax) / (by - ay)
                if xi > x:
                    inside = not inside
        return inside


def water_query(lat, lon):
    return ('[out:json][timeout:180];(way["natural"="water"](around:%d,%f,%f);'
            'relation["natural"="water"](around:%d,%f,%f););out geom;'
            % (int(COAST_SEARCH), lat, lon, int(COAST_SEARCH), lat, lon))


def load_water(lat, lon):
    obj = overpass(water_query(lat, lon), "water@%.4f,%.4f" % (lat, lon))
    polys = []
    for el in obj.get("elements", []):
        name = el.get("tags", {}).get("name")
        if el["type"] == "way" and el.get("geometry"):
            g = [(p["lat"], p["lon"]) for p in el["geometry"]]
            if len(g) >= 4 and g[0] == g[-1]:
                polys.append(WaterPoly(name, [g]))
        elif el["type"] == "relation":
            lines = []
            for m in el.get("members", []):
                if m.get("type") == "way" and m.get("geometry") and m.get("role") in ("outer", "inner", ""):
                    lines.append([(p["lat"], p["lon"]) for p in m["geometry"]])
            if lines:
                polys.append(WaterPoly(name, lines))
    return [p for p in polys if p.extent >= MIN_WATER_EXTENT]


def water_orientation(lat, lon, hint):
    polys = load_water(lat, lon)
    proj = LocalProj(lat, lon)
    # The water body: the largest polygon whose shore is within 1.5 km (a lake
    # spot is about the big lake, not the pond or canal next to it), else the
    # nearest one.
    cands = []  # (dist, extent, poly, segs)
    inside_any = None
    for poly in polys:
        segs = list(poly.segments(proj))
        if poly.contains_xy(proj, 0.0, 0.0, segs):
            inside_any = poly
        d = min(point_seg(0, 0, a[0], a[1], b[0], b[1])[0] for a, b in segs)
        cands.append((d, poly.extent, poly, segs))
    if not cands:
        return None
    close = [c for c in cands if c[0] <= MAX_SHORE_DIST]
    best = max(close, key=lambda c: c[1]) if close else min(cands, key=lambda c: c[0])
    if best[0] > COAST_SEARCH:
        return None
    poly, segs = best[2], best[3]
    if inside_any is not None and inside_any is not poly:
        inside_any = None
    if inside_any is not None:
        poly = inside_any
        segs = list(poly.segments(proj))

    def inward(a, b):
        nrm = (bearing_xy(a[0], a[1], b[0], b[1]) + 90.0) % 360.0
        mx, my = (a[0] + b[0]) / 2, (a[1] + b[1]) / 2
        r = math.radians(nrm)
        if not poly.contains_xy(proj, mx + 8 * math.sin(r), my + 8 * math.cos(r), segs):
            nrm = (nrm + 180.0) % 360.0
        return nrm

    # nearest boundary point (optionally restricted to the hinted shore)
    def nearest(want):
        bst = None
        for a, b in segs:
            d, t = point_seg(0, 0, a[0], a[1], b[0], b[1])
            if (bst is not None and d >= bst[0]) or d > 8000:
                continue
            if want is not None:
                if math.hypot(b[0] - a[0], b[1] - a[1]) < 1e-6 or angdiff(inward(a, b), want) > 60:
                    continue
            bst = (d, a, b, t)
        return bst

    hit = nearest(None)
    snapped = False
    nrm0 = inward(hit[1], hit[2])
    far = inside_any is not None or hit[0] > SNAP_IF_FARTHER
    if hint is not None and (far or angdiff(nrm0, hint) > 90):
        alt = nearest(hint)
        if alt is not None and (alt[0] <= HINT_SNAP_RADIUS or far):
            hit, snapped = alt, True
        elif far:
            snapped = True
    elif far:
        snapped = True  # point in the water or inland: move to the nearest shore
    d, a, b, t = hit
    px, py = a[0] + t * (b[0] - a[0]), a[1] + t * (b[1] - a[1])
    if snapped:
        nrm = inward(a, b)
        r = math.radians(nrm + 180)
        sx, sy = px + 30 * math.sin(r), py + 30 * math.cos(r)
        lat, lon = proj.latlon(sx, sy)
        d = 30.0
    else:
        sx, sy = 0.0, 0.0

    def mean_around(window):
        pairs = []
        for a2, b2 in segs:
            mx, my = (a2[0] + b2[0]) / 2, (a2[1] + b2[1]) / 2
            L = math.hypot(b2[0] - a2[0], b2[1] - a2[1])
            if L < 1e-6 or math.hypot(mx - px, my - py) > window:
                continue
            pairs.append((inward(a2, b2), L))
        return circ_mean(pairs)

    facing, R = mean_around(ORIENT_WINDOW)
    if facing is None:
        return None
    if R < 0.7:
        f2, R2 = mean_around(2 * ORIENT_WINDOW)
        if f2 is not None:
            facing, R = f2, R2
    fl, Rl = mean_around(LOCAL_WINDOW)
    if fl is not None and prefer_local(facing, fl, Rl, hint):
        facing, R = fl, Rl
    wide, _ = mean_around(1500.0)
    return {"facing": facing, "dist": d, "R": R, "lat": lat, "lon": lon, "snapped": snapped,
            "wide": wide, "src": "osm-water", "water": poly.name,
            "shore": shore_trace(poly.lines, lat, lon)}


# ---------------------------------------------------------------- spots

def slugify(s):
    s = unicodedata.normalize("NFKD", s).encode("ascii", "ignore").decode("ascii")
    return re.sub(r"[^a-z0-9]+", "-", s.lower()).strip("-")


TIDE_RULES = ("", "high", "low", "mid", "not-low", "not-high")
_TIDE_POINT = re.compile(r"^(-?\d{1,2}(?:\.\d+)?):(-?\d{1,3}(?:\.\d+)?):(\d{1,3})$")
_BAN = re.compile(r"^(\d\d)-(\d\d)\.\.(\d\d)-(\d\d)(?:\s+(\d\d):(\d\d)-(\d\d):(\d\d))?"
                  r"(?:\s+([a-z]{3}(?:,[a-z]{3})*))?$")
_WEEKDAYS = ("mon", "tue", "wed", "thu", "fri", "sat", "sun")


def parse_bans(text):
    """'06-15..09-15 11:00-19:00; 07-01..08-31; 06-01..09-30 sat,sun' -> [{"from": "06-15",
    "to": "09-15", "startHour": 11, "endHour": 19}, {"from": "07-01", "to": "08-31"},
    {"from": "06-01", "to": "09-30", "weekdays": [6, 7]}]. None if malformed.
    Weekdays are ISO numbers (1 = Monday).
    Dates are inclusive month-day (a range may wrap over the new year); hours are the
    local hours covered, end exclusive (minutes round outwards)."""
    out = []
    for part in [p.strip() for p in text.split(";") if p.strip()]:
        m = _BAN.match(part)
        if not m:
            return None
        mo1, d1, mo2, d2 = (int(x) for x in m.group(1, 2, 3, 4))
        if not (1 <= mo1 <= 12 and 1 <= mo2 <= 12 and 1 <= d1 <= 31 and 1 <= d2 <= 31):
            return None
        ban = {"from": "%02d-%02d" % (mo1, d1), "to": "%02d-%02d" % (mo2, d2)}
        if m.group(5):
            h1, mi1, h2, mi2 = (int(x) for x in m.group(5, 6, 7, 8))
            end = h2 + (1 if mi2 else 0)
            if not (0 <= h1 < end <= 24):
                return None
            ban["startHour"], ban["endHour"] = h1, end
        if m.group(9):
            names = m.group(9).split(",")
            if any(n not in _WEEKDAYS for n in names):
                return None
            ban["weekdays"] = sorted({_WEEKDAYS.index(n) + 1 for n in names})
        out.append(ban)
    return out


def read_curated(paths):
    """Rows of every CSV in `paths` (files or directories of *.csv)."""
    files = []
    for p in paths:
        files += sorted(os.path.join(p, f) for f in os.listdir(p) if f.endswith(".csv")) if os.path.isdir(p) else [p]
    rows = []
    for path in files:
        rows += _read_csv(path)
    return rows


def _read_csv(path):
    rows = []
    with open(path, "r", encoding="utf-8") as f:
        lines = [l for l in f if l.strip() and not l.lstrip().startswith("#")]
    for r in csv.DictReader(lines):
        if None in r:
            raise SystemExit("%s: too many fields (unquoted comma?) in row %r" % (path, r))
        r = {k: (v or "").strip() for k, v in r.items()}
        r.setdefault("sector", "")
        try:
            r["sector"] = float(r["sector"]) if r["sector"] else 180.0
        except ValueError:
            raise SystemExit("%s: bad sector in row %r" % (path, r))
        if not 0 <= r["sector"] <= 360:
            raise SystemExit("%s: sector must be 0-360 in row %r" % (path, r))
        # An osm: ref is pasted into an Overpass QL query: only n/w/r + digits.
        if r.get("locate", "").startswith("osm:") and not re.fullmatch(r"osm:[nwr][0-9]+", r["locate"]):
            raise SystemExit("%s: osm locator must look like osm:n123 / osm:w45 / osm:r6 in row %r" % (path, r))
        r["tier"] = r.get("tier") or "basic"
        if r["tier"] not in ("basic", "pro", "archived"):
            raise SystemExit("%s: tier must be basic / pro / archived in row %r" % (path, r))
        if r["tier"] == "archived":
            continue   # kept in the CSV for reference, never built
        r["bans"] = parse_bans(r.get("banned") or "")
        if r["bans"] is None:
            raise SystemExit("%s: bad banned value %r (format: MM-DD..MM-DD [HH:MM-HH:MM] [mon,...,sun]; ...)"
                             % (path, r.get("banned")))
        byg = [x.strip() for x in (r.get("before_you_go") or "").split(" | ") if x.strip()]
        if len(byg) > 3 or any(len(x) >= 70 for x in byg):
            raise SystemExit("%s: before_you_go takes up to 3 lines of under 70 characters, separated by ' | ' in row %r"
                             % (path, r.get("name")))
        r["before_you_go"] = byg
        # 'not-low:38.70:-9.21:60' = read the tide at that point, 60 min later at the spot.
        r["tide"], _, point = (r.get("tide") or "").partition(":")
        r["tide_point"] = None
        if point:
            m = _TIDE_POINT.match(point)
            if not (m and r["tide"] and abs(float(m.group(1))) <= 90 and abs(float(m.group(2))) <= 180
                    and int(m.group(3)) <= 360):
                raise SystemExit("%s: bad tide point %r (format: rule:lat:lon:minutes) in row %r" % (path, point, r))
            r["tide_point"] = {"latitude": float(m.group(1)), "longitude": float(m.group(2)),
                               "delayMinutes": int(m.group(3))}
        if r["tide"] not in TIDE_RULES:
            raise SystemExit("%s: tide must be one of %s in row %r" % (path, "/".join(TIDE_RULES[1:]), r))
        if r["water"] not in ("sea", "lagoon", "lake"):
            raise SystemExit("bad water type in row %r" % r)
        r["sides"] = parse_sides(r["hint"], r["water"])
        if r["sides"] is None:
            raise SystemExit("bad hint in row %r" % r)
        r["hint"] = r["sides"][0][0]   # 'SW:Roanoke Sound:bay' -> 'SW'
        rows.append(r)
    return rows


def parse_sides(hint, water):
    """'W' -> [('W', None, water, None)]; 'W:sea side|E:lagoon:lagoon' -> one tuple per side.
    'NW:lagoon:lagoon:0.55' = water only when the sea level is at least 0.55 m (never the
    first side). None if malformed."""
    if not hint:
        return [("", None, water, None)]
    sides = []
    for part in hint.split("|"):
        bits = [b.strip() for b in part.split(":")]
        if bits[0] not in COMPASS16 or len(bits) > 4:
            return None
        w = bits[2] if len(bits) >= 3 else water
        if w not in ("sea", "lagoon", "lake", "bay"):   # bay = sheltered sea water, oriented as sea
            return None
        level = None
        if len(bits) == 4:
            if not re.fullmatch(r"-?[0-9](\.[0-9]+)?", bits[3]):
                return None
            level = float(bits[3])
        sides.append((bits[0], (bits[1] or None) if len(bits) > 1 else None, w, level))
    if len(sides) > 1 and any(s[1] is None for s in sides):
        return None
    if sides[0][3] is not None:   # the main side always has water
        return None
    if ("sea" if sides[0][2] == "bay" else sides[0][2]) != water:   # the row's water type is the first side's
        return None
    return sides


# Nominatim categories by how much they say about where the beach is.
_LOCATE_RANK = {"natural": 0, "sport": 0, "water": 0, "waterway": 1, "leisure": 1, "place": 1,
                "boundary": 1}
_BAD_LOCATED = ("highway", "building", "amenity", "shop", "railway", "public_transport",
                "landuse", "office")


def locate(locator, country):
    """-> (lat, lon, description) or None."""
    kind, _, arg = locator.partition(":")
    if kind == "q":
        res = nominatim_search(arg, country)
        if not res:
            return None
        # Prefer a beach / shore feature over a bus stop or street of the same name.
        r = min(res, key=lambda x: _LOCATE_RANK.get(x.get("category"), 2))
        return float(r["lat"]), float(r["lon"]), "nominatim '%s' -> %s/%s %s=%s (%s)" % (
            arg, r.get("osm_type"), r.get("osm_id"), r.get("category"), r.get("type"),
            r.get("display_name", "")[:70])
    if kind == "osm":
        res = osm_element(arg)
        if not res:
            return None
        tags = res[2]
        what = ",".join("%s=%s" % (k, tags[k]) for k in ("natural", "leisure", "sport", "club",
                                                          "amenity", "shop") if k in tags)
        return res[0], res[1], "osm %s '%s' %s" % (arg, tags.get("name", ""), what)
    raise SystemExit("bad locator %r" % locator)


def orient(lat, lon, water, hint):
    """Pins 100-300 m inland (the middle of a wide beach) go onto the shore too, but only
    when that keeps the beach's facing (within SNAP_CLOSE_MAX_TURN) and moves the pin less
    than SNAP_CLOSE_MAX_MOVE; otherwise the 300 m rule's result stands (WHE-245)."""
    global SNAP_IF_FARTHER
    legacy = SNAP_IF_FARTHER
    base = _orient(lat, lon, water, hint)
    SNAP_IF_FARTHER = SNAP_CLOSE
    try:
        close = _orient(lat, lon, water, hint)
    finally:
        SNAP_IF_FARTHER = legacy
    if base is None or close is None:
        return base
    p = LocalProj(base["lat"], base["lon"])
    moved = math.hypot(*p.xy(close["lat"], close["lon"]))
    if angdiff(close["facing"], base["facing"]) <= SNAP_CLOSE_MAX_TURN and moved <= SNAP_CLOSE_MAX_MOVE:
        return close
    return base


def _orient(lat, lon, water, hint):
    if water == "sea":
        return sea_orientation(lat, lon, hint)
    res = water_orientation(lat, lon, hint)
    if res is None or res["dist"] > MAX_SHORE_DIST:
        alt = sea_orientation(lat, lon, hint)
        if alt is not None and (res is None or alt["dist"] < res["dist"]):
            return alt
    return res


# One Overpass query per region (a single worldwide query times out). The first box is
# Europe + Morocco + Egypt, kept as is so its cache stays valid; add a box per new region.
KITE_OBJECT_BOXES = [
    (20, -20, 62, 36),      # Europe, Morocco, Egypt / Red Sea
    (14, -130, 50, -60),    # USA, Mexico
    (-35, -75, 14, -30),    # Brazil, Caribbean coast of South America
    (-36, 10, -20, 36),     # South Africa
    (-45, 110, -10, 155),   # Australia
]


def load_kite_objects():
    out = []
    for box in KITE_OBJECT_BOXES:
        q = '[out:json][timeout:180];nwr["sport"~"kitesurf|kiteboard",i](%s);out center tags;' % (
            ",".join(str(v) for v in box))
        for el in overpass(q, "kite-objects %s" % (box,)).get("elements", []):
            ll = (el.get("lat"), el.get("lon")) if "lat" in el else (
                el.get("center", {}).get("lat"), el.get("center", {}).get("lon"))
            if ll[0] is not None:
                out.append(ll)
    return out


BEACH_RADIUS_M = 150.0   # a beach outline the pin sits on or within this distance of


def beach_query(lat, lon):
    return '[out:json][timeout:60];way["natural"="beach"](around:%d,%.5f,%.5f);out geom tags;' % (
        BEACH_RADIUS_M, lat, lon)


def beach_length_m(lat, lon):
    """Length along the shore (metres, to the nearest 10) of the OSM natural=beach outline the
    pin is on or within BEACH_RADIUS_M of; None when there is none. Open ways: their length.
    Closed outlines (sand strips): half the perimeter, capped at 1.6x the longest span so a
    fat blob isn't read as a long beach."""
    els = overpass(beach_query(lat, lon), "beach %.4f,%.4f" % (lat, lon)).get("elements", [])
    proj = LocalProj(lat, lon)
    best = None
    for el in els:
        pts = [proj.xy(g["lat"], g["lon"]) for g in el.get("geometry", [])]
        if len(pts) < 2:
            continue
        closed = len(pts) > 3 and pts[0] == pts[-1]
        if closed and point_in_ring([(g["lat"], g["lon"]) for g in el["geometry"]], lat, lon):
            d = 0.0
        else:
            d = min(point_seg(0.0, 0.0, a[0], a[1], b[0], b[1])[0] for a, b in zip(pts, pts[1:]))
        if d > BEACH_RADIUS_M:
            continue
        peri = sum(math.hypot(b[0] - a[0], b[1] - a[1]) for a, b in zip(pts, pts[1:]))
        if closed:
            span = max(math.hypot(a[0] - b[0], a[1] - b[1]) for a in pts for b in pts)
            length = min(peri / 2, 1.6 * span)
        else:
            length = peri
        if best is None or d < best[0] or (d == best[0] and length > best[1]):
            best = (d, length)
    if best is None or best[1] < 20:
        return None
    return int(round(best[1] / 10.0)) * 10


def prefetch_beaches(spots):
    import queue
    import threading
    todo = [beach_query(s["latitude"], s["longitude"]) for s in spots]
    todo = [q for q in dict.fromkeys(todo) if _cache_get(_cache_path("overpass", q)) is None]
    log("beaches: %d Overpass queries to fetch" % len(todo))
    jobs = queue.Queue()
    for q in todo:
        jobs.put(q)

    def worker(i):
        eps = OVERPASS_ENDPOINTS[i:] + OVERPASS_ENDPOINTS[:i]
        while True:
            try:
                q = jobs.get_nowait()
            except queue.Empty:
                return
            try:
                overpass(q, "beach[%d] %d left" % (i, jobs.qsize()), endpoints=eps)
            except RuntimeError as e:
                log("beach prefetch failed: %s" % e)

    threads = [threading.Thread(target=worker, args=(i,)) for i in range(2)]
    for t in threads:
        t.start()
    for t in threads:
        t.join()


def prefetch(rows):
    """Geocode every row, then fetch the Overpass queries in parallel, one
    worker per mirror for the first two mirrors (overpass-api.de allows 2 slots)."""
    import queue
    import threading
    todo = []
    for r in rows:
        loc = locate(r["locate"], r["country"])
        if loc is None:
            continue
        if r["water"] in ("sea", "lagoon"):
            todo.append(coastline_query(loc[0], loc[1]))
        if r["water"] in ("lake", "lagoon"):
            todo.append(water_query(loc[0], loc[1]))
    todo = [q for q in dict.fromkeys(todo) if _cache_get(_cache_path("overpass", q)) is None]
    log("prefetch: %d Overpass queries to fetch" % len(todo))
    jobs = queue.Queue()
    for q in todo:
        jobs.put(q)

    def worker(i):
        eps = OVERPASS_ENDPOINTS[i:] + OVERPASS_ENDPOINTS[:i]
        while True:
            try:
                q = jobs.get_nowait()
            except queue.Empty:
                return
            try:
                overpass(q, "prefetch[%d] %d left" % (i, jobs.qsize()), endpoints=eps)
            except RuntimeError as e:
                log("prefetch failed: %s" % e)

    threads = [threading.Thread(target=worker, args=(i,)) for i in range(2)]
    for t in threads:
        t.start()
    for t in threads:
        t.join()


# ---------------------------------------------------------------- Apple Maps check

def apple_checks(points):
    """points: [(key, lat, lon, facing)] -> {key: {"front", "back", "mean"}} (cached).
    {} when the checker can't run (not macOS / no Swift)."""
    path = os.path.join(CACHE_DIR, "apple_checks.json")
    cache = _cache_get(path) or {}
    ck = lambda lat, lon, f: "v2:%.5f,%.5f,%.1f" % (lat, lon, f)   # v2: with water sectors
    todo = [{"key": ck(la, lo, f), "lat": la, "lon": lo, "facing": f}
            for _, la, lo, f in points if ck(la, lo, f) not in cache]
    if todo:
        log("apple check: %d points" % len(todo))
        tmp_in = os.path.join(CACHE_DIR, "_apple_in.%d.json" % os.getpid())
        tmp_out = os.path.join(CACHE_DIR, "_apple_out.%d.json" % os.getpid())
        with open(tmp_in, "w") as f:
            json.dump(todo, f)
        try:
            subprocess.run(["swift", os.path.join(HERE, "check_directions.swift"), tmp_in, tmp_out],
                           check=True, timeout=3600)
            with open(tmp_out) as f:
                new = json.load(f)
            with service_slot("apple-cache"):   # other builds may have added entries meanwhile
                cache = _cache_get(path) or {}
                cache.update(new)
                _cache_put(path, cache)
            for t in (tmp_in, tmp_out):
                os.remove(t)
        except (OSError, subprocess.SubprocessError) as e:
            log("apple check unavailable: %s" % e)
    return {k: cache[ck(la, lo, f)] for k, la, lo, f in points if ck(la, lo, f) in cache}


def direction_verdict(res, facing, multi_sided):
    """Apple Maps vs OSM -> (verdict, detail)."""
    if res is None:
        return "unchecked", "no Apple Maps check"
    front, back, mean = res.get("front"), res.get("back"), res.get("mean")
    if mean is not None and not multi_sided:
        d = angdiff(mean, facing)
        detail = "Apple water at %.0f° vs OSM %.0f° (%.0f° apart)" % (mean, facing, d)
        if d <= 35:
            return "agrees", detail
        return ("uncertain" if d <= 60 else "disagrees"), detail
    # Water all around (spit, isthmus, lagoon) or a multi-sided spot: is the claimed side wet?
    detail = "%.0f%% water on the claimed side" % (100 * (front or 0))
    if front is not None and front >= 0.6:
        return "agrees", detail
    return ("disagrees" if front is None or front < 0.3 else "uncertain"), detail


# ---------------------------------------------------------------- access (ferry?)

VALHALLA = "https://valhalla1.openstreetmap.de/route"
# Mainland cities to route from (all reachable from each other without a ferry).
ANCHORS = [(48.857, 2.352), (40.417, -3.704), (38.722, -9.139), (37.389, -5.984), (43.296, 5.370),
           (45.464, 9.190), (41.903, 12.496), (40.852, 14.268), (41.117, 16.872), (52.520, 13.405),
           (53.551, 9.994), (55.676, 12.568), (57.049, 9.922), (59.329, 18.069), (59.913, 10.752),
           (58.970, 5.733), (60.170, 24.938), (65.012, 25.465), (59.437, 24.754), (56.950, 24.105),
           (54.687, 25.280), (52.230, 21.012), (54.352, 18.646), (48.208, 16.373), (47.498, 19.040),
           (46.948, 7.447), (50.075, 14.438), (45.815, 15.982), (43.508, 16.440), (42.441, 19.264),
           (44.787, 20.457), (42.698, 23.322), (44.427, 26.103), (40.640, 22.944), (37.984, 23.728),
           (52.370, 4.895), (50.850, 4.352), (51.507, -0.128), (55.953, -3.188), (53.408, -2.991),
           (36.013, -5.606)]
# Africa is a mainland of its own: Moroccan spots route from Moroccan cities (Casablanca,
# Agadir, Laâyoune), otherwise the Strait of Gibraltar marks every one as a ferry spot.
# Same for every country outside Europe: without its own cities, every spot reads as a ferry.
# Islands with no road link (Hawaii, Tasmania, Isla Mujeres…) still come out as ferry spots.
ANCHORS_BY_COUNTRY = {
    "MA": [(33.573, -7.589), (30.428, -9.598), (27.154, -13.199)],
    "EG": [(30.044, 31.236), (27.257, 33.812), (27.916, 34.330)],          # Cairo, Hurghada, Sharm
    "ZA": [(-33.925, 18.424), (-33.961, 25.602), (-29.858, 31.022)],       # Cape Town, Gqeberha, Durban
    "AU": [(-31.950, 115.860), (-37.814, 144.963), (-33.869, 151.209),     # Perth, Melbourne, Sydney
           (-34.929, 138.601), (-27.470, 153.026), (-12.463, 130.842)],    # Adelaide, Brisbane, Darwin
    "BR": [(-3.732, -38.527), (-5.795, -35.209), (-27.595, -48.548),       # Fortaleza, Natal, Florianópolis
           (-22.907, -43.173), (-12.971, -38.501)],                        # Rio, Salvador
    # La Paz covers Baja California (no road to mainland Mexico without crossing the US).
    "MX": [(24.142, -110.313), (21.161, -86.851), (19.433, -99.133)],     # La Paz, Cancún, Mexico City
    "US": [(36.851, -76.286), (25.762, -80.192), (27.801, -97.396),        # Norfolk, Miami, Corpus Christi
           (37.775, -122.419), (34.052, -118.244), (45.523, -122.676),     # San Francisco, Los Angeles, Portland
           (40.713, -74.006), (41.878, -87.630)],                          # New York, Chicago
    # Mainland spots read as ferry spots without a road city of their own (WHE-573).
    "AE": [(25.205, 55.271), (24.454, 54.377)],                            # Dubai, Abu Dhabi
    "AR": [(-34.604, -58.382), (-38.718, -62.266)],                        # Buenos Aires, Bahía Blanca
    "CA": [(49.283, -123.121), (43.653, -79.383), (45.502, -73.567),       # Vancouver, Toronto, Montréal
           (44.649, -63.575)],                                             # Halifax
    "CL": [(-33.449, -70.669)],                                            # Santiago
    "CO": [(4.711, -74.072), (10.391, -75.479), (10.969, -74.781)],        # Bogotá, Cartagena, Barranquilla
    "CR": [(9.928, -84.091)],                                              # San José
    "EC": [(-0.181, -78.468), (-2.170, -79.922)],                          # Quito, Guayaquil
    "IN": [(19.076, 72.878), (15.491, 73.828)],                            # Mumbai, Panaji
    "KE": [(-1.292, 36.822), (-4.044, 39.668)],                            # Nairobi, Mombasa
    "NA": [(-22.561, 17.066), (-22.958, 14.505)],                          # Windhoek, Walvis Bay
    "PA": [(8.982, -79.520)],                                              # Panama City
    "PE": [(-12.046, -77.043), (-5.195, -80.633)],                         # Lima, Piura
    "QA": [(25.285, 51.531)],                                              # Doha
    "SA": [(21.486, 39.193), (24.714, 46.675)],                            # Jeddah, Riyadh
    "TH": [(13.756, 100.502)],                                             # Bangkok
    "UY": [(-34.901, -56.164)],                                            # Montevideo
    "VE": [(10.481, -66.904), (10.643, -71.613)],                          # Caracas, Maracaibo
    "VN": [(10.823, 106.630), (21.028, 105.834)],                          # Ho Chi Minh City, Hanoi
}


def anchors_for(country):
    return ANCHORS_BY_COUNTRY.get(country, ANCHORS)


def ferry_needed(lat, lon, start=None, country=None):
    """True / False, or None when no route could be computed. From `start` (lat, lon), by
    default the nearest mainland anchor of `country`'s mainland. Cached."""
    a = start or min(anchors_for(country), key=lambda c: haversine(c[0], c[1], lat, lon))
    q = {"locations": [{"lat": a[0], "lon": a[1]}, {"lat": round(lat, 5), "lon": round(lon, 5)}],
         "costing": "auto", "costing_options": {"auto": {"use_ferry": 0.0}}, "directions_type": "none"}
    body = json.dumps(q, sort_keys=True)
    path = _cache_path("valhalla", body)
    hit = _cache_get(path)
    if hit is None:
        for attempt in range(4):
            with service_slot("valhalla", slots=1, min_interval=1.2):
                out = subprocess.run(["curl", "-s", "-m", "120", VALHALLA + "?json=" + urllib.parse.quote(body)],
                                     capture_output=True, text=True).stdout
            try:
                hit = json.loads(out)
            except ValueError:
                time.sleep(5 * (attempt + 1))
                continue
            if "trip" in hit or "error_code" in hit:
                break
        if hit is None:
            return None
        _cache_put(path, hit)
    if "trip" not in hit:
        return None
    return bool(hit["trip"]["summary"].get("has_ferry"))


def point_in_ring(ring, lat, lon):
    """Even-odd test; ring of (lat, lon)."""
    inside, j = False, len(ring) - 1
    for i in range(len(ring)):
        (yi, xi), (yj, xj) = ring[i], ring[j]
        if (yi > lat) != (yj > lat) and lon < (xj - xi) * (lat - yi) / (yj - yi) + xi:
            inside = not inside
        j = i
    return inside


def near_ring(ring, lat, lon, tol_m=1500.0):
    """Inside the ring or within tol_m of it (the simplified outline can cut off beaches)."""
    if point_in_ring(ring, lat, lon):
        return True
    p = LocalProj(lat, lon)
    pts = [p.xy(a, b) for a, b in ring]
    return any(point_seg(0.0, 0.0, ax, ay, bx, by)[0] <= tol_m
               for (ax, ay), (bx, by) in zip(pts, pts[1:] + pts[:1]))


def _real_island(isl):
    """An island at least 5 km across (not an islet or a nature island next to a harbour)."""
    if not isl:
        return False
    la = [c[0] for c in isl[2]]
    lo = [c[1] for c in isl[2]]
    span = max((max(la) - min(la)) * 111.0, (max(lo) - min(lo)) * 111.0 * math.cos(math.radians(la[0])))
    return span >= 5.0


def island_of(lat, lon, strict=False, radius=2000):
    """The OSM place=island/islet containing the point -> (id, name, outline) or None.
    Candidates are islands whose outline passes within 2 km (cheap Overpass query; spots
    are on the shore); containment is tested here on Nominatim's simplified polygon
    (~500 m), outer ring of the largest part. An island strictly containing the point beats
    one within 800 m of it; then the largest wins. Beaches still left out are matched
    afterwards against the islands found for other spots (see main)."""
    q = ('[out:json][timeout:120];(way["place"~"^(island|islet)$"](around:%d,%.5f,%.5f);'
         'relation["place"~"^(island|islet)$"](around:%d,%.5f,%.5f););out ids tags;' % (
             radius, lat, lon, radius, lat, lon))
    best = None
    key = "island@%.3f,%.3f" % (lat, lon) + ("" if radius == 2000 else "/%d" % radius)
    for el in overpass(q, key).get("elements", []):
        ref = el["type"][0].upper() + str(el["id"])
        res = _nominatim_get("/lookup", {"osm_ids": ref, "format": "json", "polygon_geojson": "1",
                                         "polygon_threshold": "0.005"})
        if not res or "geojson" not in res[0]:
            continue
        g = res[0]["geojson"]
        polys = [g["coordinates"]] if g["type"] == "Polygon" else g["coordinates"] if g["type"] == "MultiPolygon" else []
        rings = [p[0] for p in polys if p]
        if not rings:
            continue
        ring = [(c[1], c[0]) for c in max(rings, key=len)]
        # Beaches are often just outside the simplified outline; allow 800 m for real
        # islands, never for islets (rocks next to a beach).
        inside = point_in_ring(ring, lat, lon)
        if not inside and (strict or radius != 2000 or not (el.get("tags", {}).get("place") == "island"
                                          and near_ring(ring, lat, lon, 800.0))):
            continue
        size = (max(c[0] for c in ring) - min(c[0] for c in ring)) * (max(c[1] for c in ring) - min(c[1] for c in ring))
        tags = el.get("tags", {})
        cand = ((inside, size), ref.lower(), tags.get("name:en") or tags.get("name", ref),
                [[round(c[0], 4), round(c[1], 4)] for c in ring])
        if best is None or cand[0] > best[0]:
            best = cand
    return best[1:] if best else None


# Islands OSM maps without a place=island outline: the spot's id -> the admin boundary that
# covers exactly that island (Sal, Cabo Verde, is a municipality of its own).
ISLAND_OUTLINE_REFS = {"cv-sal-kite-beach-costa-da-fragata": "r3830198"}


def outline_from_ref(ref):
    """(id, name, outline) from an OSM relation's simplified outline (Nominatim)."""
    res = _nominatim_get("/lookup", {"osm_ids": ref.upper(), "format": "json", "polygon_geojson": "1",
                                     "polygon_threshold": "0.005"})
    if not res or "geojson" not in res[0]:
        return None
    g = res[0]["geojson"]
    polys = [g["coordinates"]] if g["type"] == "Polygon" else g["coordinates"] if g["type"] == "MultiPolygon" else []
    rings = [p[0] for p in polys if p]
    if not rings:
        return None
    ring = max(rings, key=len)
    return (ref.lower(), res[0].get("name") or res[0].get("display_name", ref).split(",")[0],
            [[round(c[1], 4), round(c[0], 4)] for c in ring])


_NUM = r"-?\d+(?:\.\d+)?(?:[eE][-+]?\d+)?"
_PAIR = re.compile(r"\[\s+(%s),\s+(%s)\s+\]" % (_NUM, _NUM))
_PAIRS = re.compile(r"\[\s+(\[%s, %s\](?:,\s+\[%s, %s\])*)\s+\]" % ((_NUM,) * 4))


def dump_catalog(doc):
    """The catalogue as indented JSON, but each list of [lat, lon] pairs (shore, island
    outline) on one line: one number per line made the shores of WHE-305 10x bigger."""
    text = json.dumps(doc, ensure_ascii=False, indent=2)
    text = _PAIR.sub(r"[\1, \2]", text)
    text = _PAIRS.sub(lambda m: "[" + re.sub(r",\s+", ", ", m.group(1)) + "]", text)
    return text + "\n"


def write_review(review, path):
    """Spots whose direction Apple Maps doesn't confirm, with map links, for a human look."""
    lines = ["# Spots to review", "",
             "Generated by `tools/build_spots.py`. The beach direction of these spots (from OpenStreetMap)",
             "is not confirmed by Apple Maps. Common harmless causes: huge tidal flats drawn as land,",
             "a lagoon or an isthmus. Fix a wrong one in `tools/curated_spots.csv` (pin it with",
             "`osm:<id>` or adjust the hint), then rebuild.", "",
             "| Spot | Verdict | Faces | Detail | Map |", "|---|---|---|---|---|"]
    for s_, detail in sorted(review, key=lambda x: x[0]["id"]):
        faces = ", ".join("%s %.0f°" % (compass(x["seaFacingDeg"]), x["seaFacingDeg"])
                          for x in (s_.get("sides") or [s_]))
        lines.append("| %s | %s | %s | %s | [map](https://www.openstreetmap.org/?mlat=%.5f&mlon=%.5f#map=16/%.5f/%.5f) |" % (
            s_["name"], s_["directionCheck"], faces, detail,
            s_["latitude"], s_["longitude"], s_["latitude"], s_["longitude"]))
    with open(path, "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")


def reviewed_pin_moves():
    """Spot ids whose pin may sit more than PIN_MOVE_MAX from its osm: element."""
    ok = set()
    if os.path.exists(PIN_MOVES_OK):
        with open(PIN_MOVES_OK, encoding="utf-8") as f:
            for line in f:
                line = line.split("#", 1)[0].strip()
                if line:
                    ok.add(line)
    return ok


def main():
    global CACHE_DIR
    ap = argparse.ArgumentParser()
    ap.add_argument("--curated", nargs="+", default=[os.path.join(HERE, "spots")],
                    help="CSV files or directories (default: tools/spots/)")
    ap.add_argument("--review", default=os.path.join(HERE, "review.md"))
    ap.add_argument("--out", default=os.path.join(REPO, "Data", "spots.json"))
    ap.add_argument("--also", action="append", default=[],
                    help="also write an identical copy here (legacy file name)")
    ap.add_argument("--cache", default=DEFAULT_CACHE)
    args = ap.parse_args()
    CACHE_DIR = args.cache

    rows = read_curated(args.curated)
    _OSM_REFS.extend(r["locate"][4:] for r in rows if r["locate"].startswith("osm:"))
    prefetch(rows)
    kite_objs = load_kite_objects()
    problems, warnings = [], []
    pin_ok = reviewed_pin_moves()
    try:
        bboxes = osm_bboxes()
    except RuntimeError as e:   # Overpass down: skip the far-pin check rather than fail the build
        bboxes = {}
        warnings.append("far-pin check skipped, no element boxes: %s" % str(e)[:100])
    spots = []
    for r in rows:
        sid = "%s-%s" % (r["country"].lower(), slugify(r["name"]))
        loc = locate(r["locate"], r["country"])
        if loc is None:
            problems.append("%s: could not locate (%s)" % (sid, r["locate"]))
            continue
        lat, lon, how = loc
        hint = hint_deg(r["hint"])
        o = orient(lat, lon, r["water"], hint)
        if o is None or o["dist"] > MAX_SHORE_DIST:
            problems.append("%s: no shore within %.0f m of %.5f,%.5f (%s)" % (
                sid, MAX_SHORE_DIST, lat, lon, how))
            continue
        # The CSV `notes` column is curation memory (sources, doubts, tips mixed together): it is
        # not published. Riders saw remarks like "official source not found" (Ben, 11 Nov 2026).
        # To show tips again, add a separate rider-facing column rather than exporting this one.
        nearby = sum(1 for k in kite_objs if haversine(o["lat"], o["lon"], k[0], k[1]) < 3000)
        spot = {
            "id": sid,
            "name": r["name"],
            "latitude": round(o["lat"], 5),
            "longitude": round(o["lon"], 5),
            "seaFacingDeg": round(o["facing"], 1),
            "orientationSource": o["src"],
            "distanceToShoreM": round(o["dist"], 1),
            "source": "curated",
            "country": r["country"],
            "region": r["region"],
            "waterType": r["water"],
        }
        if r["sector"] != 180:
            spot["waterSectorDeg"] = r["sector"]
        if o.get("shore"):
            spot["shore"] = o["shore"]   # the main side's shore, drawn on the spot map (WHE-305)
        if r["tide"]:
            spot["tide"] = r["tide"]
        if r["tide_point"]:
            spot["tidePoint"] = r["tide_point"]
        if r["tier"] == "pro":
            spot["tier"] = "pro"
        if r["bans"]:
            spot["bans"] = r["bans"]
        if r["before_you_go"]:
            spot["beforeYouGo"] = r["before_you_go"]
        spot["_how"] = how
        spot["_hint"] = r["hint"]
        spot["_snapped"] = o["snapped"]
        # The build can silently put the pin on another shore of the element (a lagoon
        # polygon, the far side of a spit). Far moves must be reviewed (WHE-571).
        bb = bboxes.get(r["locate"][4:])
        pin_moved = dist_to_bbox(o["lat"], o["lon"], bb) if bb else 0.0
        if pin_moved > PIN_MOVE_MAX and sid not in pin_ok:
            problems.append("%s: pin is %.0f m outside its map element %s (limit %.0f m): check on "
                            "satellite that it is the right shore, then fix the row or list the id "
                            "in tools/spots/PIN_MOVES_OK.txt with the reason" % (
                                sid, pin_moved, r["locate"], PIN_MOVE_MAX))
        if o.get("pulled"):
            warnings.append("%s: pin sat in the sea, moved %.0f m back onto the beach" % (
                sid, o["pulled"]))
        spot["_osm_kite"] = nearby
        spot["_R"] = o["R"]
        cat = re.search(r"-> \w+/\d+ (\w+)=", how)
        if cat and cat.group(1) in _BAD_LOCATED:
            warnings.append("%s: located on a %s (%s); check it is the beach" % (sid, cat.group(1), how[:70]))
        spots.append(spot)
        if hint is not None and angdiff(o["facing"], hint) > 45:
            warnings.append("%s: facing %.0f° (%s) but hint %s" % (
                sid, o["facing"], compass(o["facing"]), r["hint"]))
        if o["snapped"] and hint is not None and angdiff(o["facing"], hint) > 60:
            problems.append("%s: moved to the %s shore but the beach there faces %.0f°" % (
                sid, r["hint"], o["facing"]))
        if o["snapped"]:
            warnings.append("%s: moved to the %s-facing shore (located point %.5f,%.5f)" % (
                sid, r["hint"] or "nearest", lat, lon))
        if len(r["sides"]) > 1 or r["sides"][0][1] or r["sides"][0][2] != r["water"]:
            # several shores, or one labelled / bay shore: publish the sides
            sides = []
            for h, name, w, level in r["sides"]:
                ow = "sea" if w == "bay" else w   # a bay is oriented from the coastline
                so = o if (h, w) == (r["sides"][0][0], r["sides"][0][2]) else orient(lat, lon, ow, hint_deg(h))
                if so is None or so["dist"] > MAX_SHORE_DIST + HINT_SNAP_RADIUS:
                    problems.append("%s: no %s shore for side '%s'" % (sid, h, name))
                    continue
                if angdiff(so["facing"], hint_deg(h)) > 45:
                    problems.append("%s: side '%s' faces %.0f° (%s) but hint %s" % (
                        sid, name, so["facing"], compass(so["facing"]), h))
                side = {"name": name, "seaFacingDeg": round(so["facing"], 1), "waterType": w}
                if r["sector"] != 180:
                    side["waterSectorDeg"] = r["sector"]
                if level is None:
                    sides.append(side)
                else:   # apart from `sides`: older app versions would score it at any tide
                    side["minSeaLevelM"] = level
                    spot.setdefault("tidalSides", []).append(side)
                spot.setdefault("_side_pts", []).append((so["lat"], so["lon"], so["facing"]))
                warnings.append("%s: side '%s' faces %.0f° (%s, %s, %.0f m from the located point)" % (
                    sid, name, so["facing"], compass(so["facing"]), so["src"],
                    haversine(lat, lon, so["lat"], so["lon"])))
            spot["sides"] = sides

    # direction cross-check (Apple Maps)
    pts = []
    for s_ in spots:
        sp = s_.get("_side_pts") or [(s_["latitude"], s_["longitude"], s_["seaFacingDeg"])]
        pts += [("%s#%d" % (s_["id"], i), la, lo, f) for i, (la, lo, f) in enumerate(sp)]
    checks = apple_checks(pts)
    review = []
    order = {"agrees": 0, "corrected": 0, "unchecked": 1, "uncertain": 2, "disagrees": 3}
    for s_ in spots:
        sp = s_.get("_side_pts") or [(s_["latitude"], s_["longitude"], s_["seaFacingDeg"])]
        verdicts = [direction_verdict(checks.get("%s#%d" % (s_["id"], i)), f, len(sp) > 1)
                    for i, (_, _, f) in enumerate(sp)]
        worst = max(verdicts, key=lambda v: order[v[0]])
        s_["directionCheck"] = worst[0]
        # OSM outvoted: Apple Maps and the curated hint agree with each other but not with
        # OSM (typically a lagoon / harbour where the nearest OSM shore isn't the beach).
        res = checks.get("%s#0" % s_["id"])
        hint = hint_deg(s_["_hint"]) if s_.get("_hint") and "|" not in s_["_hint"] else None
        if (len(sp) == 1 and worst[0] == "disagrees" and res and res.get("mean") is not None
                and hint is not None and angdiff(res["mean"], hint) <= 45):
            warnings.append("%s: OSM %.0f° overruled by Apple Maps %.0f° (hint %s)" % (
                s_["id"], s_["seaFacingDeg"], res["mean"], s_["_hint"]))
            s_["seaFacingDeg"] = round(res["mean"], 1)
            s_["orientationSource"] = "apple-maps"
            s_["directionCheck"] = "corrected"
            problems[:] = [p_ for p_ in problems if not p_.startswith(s_["id"] + ": moved to the")]
            worst = ("corrected", worst[1])
        if worst[0] not in ("agrees", "corrected"):
            review.append((s_, "; ".join(v[1] for v in verdicts)))

    # Water arc measured on Apple Maps: a hint for curators only. Not published: from a point
    # just behind the beach, straight beaches measure 120-160° (the sand isn't water), so it
    # can't tell a cove from a beach reliably. Flag only the extremes worth a look.
    for s_ in spots:
        if s_.get("sides") or "waterSectorDeg" in s_:
            continue
        res = checks.get("%s#0" % s_["id"]) or {}
        near, far = res.get("sectorNear"), res.get("sectorFar")
        if near is not None and far is not None and (max(near, far) <= 90 or min(near, far) >= 270):
            warnings.append("%s: water arc %.0f°/%.0f° (300/600 m) on Apple Maps: cove, point or lake? "
                            "consider the `sector` column" % (s_["id"], near, far))

    # access: ferry needed from the mainland?
    islands = {}
    for s_ in spots:
        ferry = ferry_needed(s_["latitude"], s_["longitude"], country=s_["country"])
        if ferry:
            # The nearest city can sit across a gulf (Tallinn for Hanko): a ferry only counts
            # if the next two nearest cities need one as well.
            others = sorted(anchors_for(s_["country"]), key=lambda c: haversine(
                c[0], c[1], s_["latitude"], s_["longitude"]))[1:3]
            for a_ in others:
                if ferry_needed(s_["latitude"], s_["longitude"], start=a_) is False:
                    ferry = False
                    break
        if ferry is None:
            # Routing hiccup (point snapped onto a dyke, server error…): retry from the second
            # nearest city. Still nothing: only far from every mainland city (Dakhla) is
            # that a sea crossing; otherwise keep the spot on the road network.
            near2 = sorted(anchors_for(s_["country"]), key=lambda c: haversine(c[0], c[1], s_["latitude"], s_["longitude"]))
            ferry = ferry_needed(s_["latitude"], s_["longitude"], start=near2[1])
            if ferry is None and _real_island(island_of(s_["latitude"], s_["longitude"])):
                ferry = True   # an island without a car route (car-free Langeoog, Porto Santo…)
                warnings.append("%s: no car route found and on an island: needs a ferry" % s_["id"])
            if ferry is None:
                far = haversine(near2[0][0], near2[0][1], s_["latitude"], s_["longitude"]) > 1000000
                warnings.append("%s: no car route found; treated as %s" % (
                    s_["id"], "needing a ferry (far from the mainland cities)" if far else "reachable by road"))
                ferry = far
        if ferry:
            s_["access"] = "ferry"
            # Reuse an outline already found (one is_in query per island, not per spot).
            known = next((i for i in islands.values() if point_in_ring(
                [(c[0], c[1]) for c in i["outline"]], s_["latitude"], s_["longitude"])), None)
            isl = (known["id"], known["name"], known["outline"]) if known else island_of(
                s_["latitude"], s_["longitude"])
            if not isl and s_["id"] not in ISLAND_OUTLINE_REFS:
                # A lake or sandbar far from the coastline of its island (Nitinat Lake): look
                # wider, but only accept an island that strictly contains the point.
                isl = island_of(s_["latitude"], s_["longitude"], radius=15000)
            if not isl and s_["id"] in ISLAND_OUTLINE_REFS:
                isl = outline_from_ref(ISLAND_OUTLINE_REFS[s_["id"]])
            if isl:
                islands[isl[0]] = {"id": isl[0], "name": isl[1], "outline": isl[2]}
                s_["island"] = isl[0]

    # Beaches cut off by a simplified outline: within 1.5 km of an island found for another spot.
    for s_ in spots:
        if s_.get("access") == "ferry" and not s_.get("island"):
            near = next((i for i in islands.values() if near_ring(
                [(c[0], c[1]) for c in i["outline"]], s_["latitude"], s_["longitude"], 4000.0)), None)
            if near:
                s_["island"] = near["id"]

    # Islands joined by road (bridge, causeway) are one island: same id, several outlines.
    first_spot = {}
    for s_ in spots:
        if s_.get("island"):
            first_spot.setdefault(s_["island"], s_)
    ids_ = sorted(first_spot, key=lambda i: -len(islands[i]["outline"]))
    alias = {}
    for i, a_ in enumerate(ids_):
        for b_ in ids_[i + 1:]:
            if b_ in alias or a_ in alias:
                continue
            sa, sb = first_spot[a_], first_spot[b_]
            if haversine(sa["latitude"], sa["longitude"], sb["latitude"], sb["longitude"]) > 300000:
                continue
            if ferry_needed(sb["latitude"], sb["longitude"], start=(sa["latitude"], sa["longitude"])) is False:
                alias[b_] = a_
                warnings.append("island %s is joined by road to %s: merged" % (islands[b_]["name"], islands[a_]["name"]))
    for s_ in spots:
        if s_.get("island") in alias:
            s_["island"] = alias[s_["island"]]
    for b_, a_ in alias.items():
        islands[b_]["id"] = a_

    # Shape of each single-sided sea spot (WHE-266 measure, WHE-313): winds with open sea
    # downwind (score 0) and cross-cove winds that blow onto land (gusty, not dangerous).
    try:
        import measure_exposure as ME
    except ImportError:
        ME = None
    for s_ in spots if ME else []:
        if s_.get("orientationSource") != "osm-coastline" or s_.get("sides"):
            continue
        try:
            m = ME.measure(s_)
        except Exception as e:  # noqa: BLE001
            warnings.append("%s: shape not measured (%s)" % (s_["id"], e))
            continue
        if not m or "dirs" not in m:
            continue
        stricter, gusty, _ = ME.classify(m)
        if stricter:
            s_["openSeaWindsDeg"] = sorted(stricter)
        if gusty:
            s_["overLandWindsDeg"] = sorted(gusty)

    # duplicates
    ids = set()
    for i, a in enumerate(spots):
        if a["id"] in ids:
            problems.append("duplicate id %s" % a["id"])
        ids.add(a["id"])
        for b in spots[i + 1:]:
            d = haversine(a["latitude"], a["longitude"], b["latitude"], b["longitude"])
            if d >= DUP_RADIUS:
                continue
            # Sea and lagoon (or lake) launches a short walk apart are different spots:
            # different water, different winds (e.g. Sète La Corniche vs Pont-Levis).
            turn = abs((a["seaFacingDeg"] - b["seaFacingDeg"] + 180) % 360 - 180)
            if a.get("waterType") != b.get("waterType"):
                warnings.append("%s (%s) and %s (%s) are %.0f m apart: kept, different water"
                                % (a["id"], a.get("waterType"), b["id"], b.get("waterType"), d))
            elif turn >= DUP_FACING_DEG:
                warnings.append("%s and %s are %.0f m apart: kept, beaches face %.0f° apart"
                                % (a["id"], b["id"], d, turn))
            else:
                problems.append("%s and %s are only %.0f m apart" % (a["id"], b["id"], d))

    # report
    spots.sort(key=lambda s: (s["country"], s["latitude"], s["longitude"]))
    print("%-44s %9s %10s %6s %-4s %-4s %6s %4s %s" % (
        "id", "lat", "lon", "facing", "dir", "hint", "shore", "kite", "located by"))
    for s in spots:
        print("%-44s %9.5f %10.5f %6.1f %-4s %-4s %6.0f %4d %s%s" % (
            s["id"][:44], s["latitude"], s["longitude"], s["seaFacingDeg"],
            compass(s["seaFacingDeg"]), s["_hint"] or "-", s["distanceToShoreM"],
            s["_osm_kite"], "SNAPPED " if s["_snapped"] else "", s["_how"][:90]))

    print("\nReference orientations (fail if off by > %.0f°):" % REF_TOL)
    by_id = {s["id"]: s for s in spots}
    for label, ref, water, h, expected in REFERENCES:
        f_ = None
        if ref.startswith("spot:"):
            s = by_id.get(ref[5:])
            if s is None:   # partial build (--curated subset)
                continue
            f_ = s["seaFacingDeg"] if s else None
        else:
            q, _, cc = ref[2:].rpartition("@")
            loc = locate("q:" + q, cc)
            if loc:
                o = orient(loc[0], loc[1], water, hint_deg(h))
                f_ = o["facing"] if o else None
        ok = f_ is not None and angdiff(f_, expected) <= REF_TOL
        print("  %-28s computed %6s expected %3d -> %s" % (
            label, "%.1f" % f_ if f_ is not None else "null", expected, "OK" if ok else "FAIL"))
        if not ok:
            problems.append("reference %s off: %s vs %d" % (label, f_, expected))

    if warnings:
        print("\nWarnings (review):")
        for w in warnings:
            print("  " + w)
    counts = {}
    for s in spots:
        counts[s["country"]] = counts.get(s["country"], 0) + 1
    print("\n%d spots: %s" % (len(spots), ", ".join("%s %d" % kv for kv in sorted(counts.items()))))
    print("of which Pro-only: %d" % sum(1 for s_ in spots if s_.get("tier") == "pro"))
    ferry = [s_ for s_ in spots if s_.get("access") == "ferry"]
    # A ferry spot with no island outline is hidden from every search (WHE-573): either the
    # country lacks road cities in ANCHORS_BY_COUNTRY or the island has no usable outline.
    for s_ in ferry:
        if not s_.get("island"):
            problems.append("%s: needs a ferry but has no island outline: add road cities for %s to "
                            "ANCHORS_BY_COUNTRY, or an outline for the island" % (s_["id"], s_["country"]))
    print("\nNeed a ferry from the mainland (%d): %s" % (len(ferry), ", ".join(
        "%s%s" % (s_["id"], "" if s_.get("island") else " (no island outline)") for s_ in ferry)))
    print("\nDirection check vs Apple Maps: %s" % ", ".join(
        "%s %d" % (k, sum(1 for s_ in spots if s_["directionCheck"] == k)) for k in order))
    write_review(review, args.review)
    if problems:
        print("\nPROBLEMS:")
        for p in problems:
            print("  " + p)

    prefetch_beaches(spots)
    for s_ in spots:
        try:
            bl = beach_length_m(s_["latitude"], s_["longitude"])
        except RuntimeError as e:
            log("beach length failed for %s: %s" % (s_["id"], e))
            bl = None
        if bl:
            s_["beachLengthM"] = bl
    print("\nBeach length (OSM natural=beach within %d m): %d of %d spots" % (
        BEACH_RADIUS_M, sum(1 for s_ in spots if "beachLengthM" in s_), len(spots)))

    out_spots = [{k: v for k, v in s.items() if not k.startswith("_")} for s in spots]
    doc = {
        "generatedAt": datetime.datetime.utcnow().replace(microsecond=0).isoformat() + "Z",
        "region": "europe",
        "attribution": "Spot locations and shoreline geometry © OpenStreetMap contributors (ODbL); "
                       "spot selection curated by WhereToKite",
        "spots": out_spots,
        "islands": sorted(islands.values(), key=lambda i: (i["id"], -len(i["outline"]))),
    }
    for path in [args.out] + args.also:
        os.makedirs(os.path.dirname(os.path.abspath(path)), exist_ok=True)
        with open(path, "w", encoding="utf-8") as f:
            f.write(dump_catalog(doc))
        print("wrote %s" % path)
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
