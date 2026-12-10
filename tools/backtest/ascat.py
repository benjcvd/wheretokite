"""Wind measured over the sea by satellite scatterometers, at one sea cell next to each spot (WHE-241).

Morocco's only land truth is airports set back from the kite beaches. Scatterometers measure the
wind over the water itself (radar backscatter from wind ripples), the same way everywhere, so they
give one yardstick for Morocco and for Europe.

Source: Copernicus Marine WIND_GLO_PHY_L3_NRT_012_002 (KNMI / OSI SAF processing), daily files
per satellite and pass on the public S3 mirror (no account). netCDF4 reads only the bytes it needs
(`#mode=bytes`), about 0.15 s per value, so a full day costs seconds instead of 357 MB.

- Metop-B and Metop-C ASCAT, descending pass, 12.5 km coastal product (0.125 deg grid): about
  09:00-11:30 UTC over Morocco and Europe. The best data, but morning only.
- HY-2C HSCAT, both passes, 25 km (0.25 deg): drifting orbit, so passes fall at varying hours,
  afternoons included. Coarser and further from the coast.

Wind: 'stress-equivalent' 10 m wind (what the sea surface feels). In stable air over cold water
(Morocco's upwelling coast) it reads a few tenths of a m/s below the true 10 m wind.

Cell per spot: the nearest grid cell that passed quality control on at least half the sampled
passes that saw it (land, rain, ice and QC failures rejected). Its distance from the spot goes in
the report: the satellite can't see the last 10-25 km, where the coast speeds the wind up or
slows it down.

    python3 tools/backtest/ascat.py pick          # choose the cells (cached)
    python3 tools/backtest/ascat.py fetch START END   # read every pass (cached per file)
"""
import concurrent.futures as cf
import datetime as dt
import json
import math
import os
import sys
import threading

HERE = os.path.dirname(os.path.abspath(__file__))
CACHE = os.path.join(HERE, ".cache", "ascat")
ROOT = "https://s3.waw3-1.cloudferro.com/mdl-native-04/native/WIND_GLO_PHY_L3_NRT_012_002/"
KN = 1.943844
EPOCH = dt.datetime(1990, 1, 1)
# name -> (dataset dir, file tag, grid step in degrees)
PRODUCTS = {
    "metopb": ("cmems_obs-wind_glo_phy_nrt_l3-metopb-ascat-des-0.125deg_P1D-i_202311", "METOP-B_ASCAT_12_DES", 0.125),
    "metopc": ("cmems_obs-wind_glo_phy_nrt_l3-metopc-ascat-des-0.125deg_P1D-i_202311", "METOP-C_ASCAT_12_DES", 0.125),
    "hy2c-asc": ("cmems_obs-wind_glo_phy_nrt_l3-hy2c-hscat-asc-0.25deg_P1D-i_202311", "HY-2C_HSCAT_25_ASC", 0.25),
    "hy2c-des": ("cmems_obs-wind_glo_phy_nrt_l3-hy2c-hscat-des-0.25deg_P1D-i_202311", "HY-2C_HSCAT_25_DES", 0.25),
}
# rain, GMF distance, inversion failure, ice, variational QC, KNMI QC, too few sigma0. The 'some land
# in the footprint' bit (32768) is kept: the coastal product sets it on every near-shore cell and
# its own land-fraction screening has already removed the contaminated ones.
BAD = 64 | 512 | 8192 | 16384 | 65536 | 131072 | 4194304

MOROCCO = ["ma-dakhla-lassarga", "ma-dakhla-oum-labouir-westpoint", "ma-dakhla-dune-blanche",
           "ma-dakhla-speed-spot-pk25-camps", "ma-sidi-kaouki", "ma-essaouira", "ma-moulay-bouzerktoun",
           "ma-oualidia", "ma-moulay-bousselham", "ma-tangier-achakar-cap-spartel"]
# Same trade-wind regime and also outside AROME: the Canaries. Then Spain and France, where the
# WHE-239 masts say a Go comes true about 85 % of the time.
CANARIES = ["es-gran-canaria-pozo-izquierdo", "es-tenerife-el-medano", "es-fuerteventura-sotavento",
            "es-lanzarote-famara"]
ESFR = ["es-tarifa-valdevaqueros", "es-el-palmar-vejer", "es-razo-carballo", "es-somo", "es-sant-pere-pescador",
        "fr-leucate-les-coussoules-la-franqui", "fr-gruissan-la-vieille-nouvelle", "fr-beauduc",
        "fr-hyeres-l-almanarre", "fr-lacanau-ocean", "fr-oleron-plage-des-huttes", "fr-penthievre", "fr-wissant"]
SPOTS = MOROCCO + CANARIES + ESFR
SAMPLE_DAYS = ["2026-08-12", "2026-08-25", "2026-09-03", "2026-09-17", "2026-09-29", "2026-10-08",
               "2026-10-19", "2026-10-30", "2026-11-06", "2026-11-13"]
_local = threading.local()


def group(spot_id):
    return "Morocco" if spot_id in MOROCCO else "Canaries" if spot_id in CANARIES else "Spain/France"


def km(a, b, c, d):
    p = math.pi / 180
    x = (d - b) * p * math.cos((a + c) / 2 * p)
    return 6371 * math.hypot(x, (c - a) * p)


def url(product, day):
    d, tag, _ = PRODUCTS[product]
    return f"{ROOT}{d}/{day[:4]}/{day[5:7]}/GLO-WIND_L3-OBS_{tag}_{day.replace('-', '')}.nc"


def dataset(product, day):
    import netCDF4  # pip3 install --user netCDF4 (also needed by buoys.py)
    return netCDF4.Dataset(url(product, day) + "#mode=bytes")


def index(product, lat, lon):
    """Grid indices of the cell containing (lat, lon). Grids start at -90 + step/2 and 0 + step/2 (0-360)."""
    step = PRODUCTS[product][2]
    return int((lat + 90) // step), int((lon % 360) // step)


def centre(product, i, j):
    step = PRODUCTS[product][2]
    lon = (j + 0.5) * step
    return -90 + (i + 0.5) * step, lon - 360 if lon > 180 else lon


def load_spots():
    d = json.load(open(os.path.join(HERE, "..", "..", "Data", "spots.json")))
    return {s["id"]: s for s in (d["spots"] if isinstance(d, dict) else d)}


# MARK: Cells

def box(product, day, spot, half=0.6):
    """Wind speed and quality flag over a small box around the spot, one pass. None if no file."""
    i0, j0 = index(product, spot["latitude"] - half, spot["longitude"] - half)
    i1, j1 = index(product, spot["latitude"] + half, spot["longitude"] + half)
    try:
        d = dataset(product, day)
    except OSError:
        return None
    ws = d["wind_speed"][0, i0:i1 + 1, j0:j1 + 1]
    fl = d["wvc_quality_flag"][0, i0:i1 + 1, j0:j1 + 1]
    import numpy.ma as ma
    wm, fm = ma.getmaskarray(ws), ma.getmaskarray(fl)
    out = {}
    for a in range(ws.shape[0]):
        for b in range(ws.shape[1]):
            seen = not fm[a, b] or not wm[a, b]
            good = (not wm[a, b]) and not (int(fl[a, b]) & BAD)
            out[(i0 + a, j0 + b)] = (seen, good)
    d.close()
    return out


def _pick_one(job):
    product, sid = job
    s = load_spots()[sid]
    tally = {}
    for day in SAMPLE_DAYS:
        b = box(product, day, s)
        for c, (seen, good) in (b or {}).items():
            t = tally.setdefault(c, [0, 0])
            t[0] += seen
            t[1] += good
    best = None
    for (i, j), (seen, good) in tally.items():
        if seen >= 3 and good >= 0.5 * seen:
            la, lo = centre(product, i, j)
            d = km(s["latitude"], s["longitude"], la, lo)
            if best is None or d < best["km"]:
                best = {"i": i, "j": j, "lat": round(la, 4), "lon": round(lo, 4), "km": round(d, 1),
                        "good": good, "seen": seen}
    return job, best


def pick():
    path = os.path.join(CACHE, "cells.json")
    cells = json.load(open(path)) if os.path.exists(path) else {}
    os.makedirs(CACHE, exist_ok=True)
    jobs = [(p, sid) for p in PRODUCTS if p != "metopc" for sid in SPOTS if f"{p}|{sid}" not in cells]

    # Processes, not threads: the netCDF/HDF5 C library crashes when shared between threads.
    with cf.ProcessPoolExecutor(6) as ex:
        for (product, sid), best in ex.map(_pick_one, jobs):
            cells[f"{product}|{sid}"] = best
            print(product, sid, best, file=sys.stderr)
            json.dump(cells, open(path, "w"), indent=1)
    # Metop-C flies the same 12.5 km grid as Metop-B: same cell.
    for sid in SPOTS:
        cells[f"metopc|{sid}"] = cells.get(f"metopb|{sid}")
    json.dump(cells, open(path, "w"), indent=1)
    return cells


# MARK: Readings

def read_day(product, day, cells):
    """{spot id: (UTC datetime iso, speed kn, from-direction deg)} for one pass file, cached."""
    path = os.path.join(CACHE, f"{product}_{day}.json")
    if os.path.exists(path):
        return json.load(open(path))
    try:
        d = dataset(product, day)
    except OSError:
        return None   # file missing (gap in the archive): not cached, retried next run
    out = {}
    for sid in SPOTS:
        c = cells.get(f"{product}|{sid}")
        if not c:
            continue
        i, j = c["i"], c["j"]
        import numpy.ma as ma
        ws, fl = d["wind_speed"][0, i, j], d["wvc_quality_flag"][0, i, j]
        if ma.is_masked(ws) or ma.is_masked(fl) or int(fl) & BAD:
            continue
        ws = float(ws)
        t = EPOCH + dt.timedelta(seconds=float(d["measurement_time"][0, i, j]))
        to_dir = float(d["wind_to_dir"][0, i, j])
        out[sid] = (t.isoformat(timespec="minutes"), round(ws * KN, 2), round((to_dir + 180) % 360, 1))
    d.close()
    json.dump(out, open(path, "w"))
    return out


def days(start, end):
    d, e = dt.date.fromisoformat(start), dt.date.fromisoformat(end)
    while d <= e:
        yield d.isoformat()
        d += dt.timedelta(days=1)


def _read_one(job):
    return read_day(*job) is not None


def fetch(start, end):
    cells = pick()
    jobs = [(p, day) for p in PRODUCTS for day in days(start, end)]
    with cf.ProcessPoolExecutor(8) as ex:
        for n, _ in enumerate(ex.map(_read_one, [(p, d, cells) for p, d in jobs]), 1):
            if n % 25 == 0:
                print(f"{n}/{len(jobs)}", file=sys.stderr, flush=True)


def readings(start, end):
    """{spot id: [(product, UTC datetime, kn, from-dir)]} from the cache."""
    out = {}
    for p in PRODUCTS:
        for day in days(start, end):
            path = os.path.join(CACHE, f"{p}_{day}.json")
            if not os.path.exists(path):
                continue
            for sid, (t, kn, d) in json.load(open(path)).items():
                out.setdefault(sid, []).append((p, dt.datetime.fromisoformat(t), kn, d))
    return out


def cells():
    return json.load(open(os.path.join(CACHE, "cells.json")))


if __name__ == "__main__":
    if sys.argv[1] == "pick":
        for k, v in sorted(pick().items()):
            print(k, v)
    elif sys.argv[1] == "fetch":
        fetch(sys.argv[2], sys.argv[3])
