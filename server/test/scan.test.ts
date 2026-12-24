// Scheduled forecast scan (WHE-303), tested at full size: the real catalogue (339 spots in
// France, Spain, Portugal and Morocco), every slice, subrequests counted per invocation.

// @ts-expect-error node builtin, available to vitest (no @types/node in this Worker project)
import { readFileSync } from "node:fs";
import { describe, expect, it, vi } from "vitest";
import { parseParams } from "../src/forecast";
import { handle, type Deps } from "../src/index";
import {
  assignSlices,
  buildPlan,
  decodeScanTile,
  jobRequest,
  jobWeight,
  JOBS,
  type Plan,
  PLAN_KEY,
  queryId,
  runScheduled,
  runSlice,
  SCAN_COUNTRIES,
  SCAN_DAILY_CALLS_MAX,
  SCAN_EVERY_HOURS,
  SCAN_MAX_AGE_S,
  scanJobs,
  scanStart,
  ScanReader,
  type ScanStore,
  SLICES,
  tileStart,
  tileKvKey,
} from "../src/scan";
import { MemoryCache } from "../src/util";

const CATALOG = JSON.parse(readFileSync("../Data/spots.json", "utf8") /* run from server/ */) as {
  spots: { latitude: number; longitude: number; country: string; tier?: string; waterType?: string; tide?: unknown }[];
};
const ORIGIN = "https://api.test";
/** A scan hour: 5 Dec 2026, 13:00 UTC (14:00 in Paris). */
const T0 = Date.UTC(2026, 11, 5, 13, 0);

class FakeKV implements ScanStore {
  data = new Map<string, string>();
  ops = 0;
  async get(key: string) {
    this.ops++;
    return this.data.get(key) ?? null;
  }
  async put(key: string, value: string) {
    this.ops++;
    this.data.set(key, value);
  }
}

/**
 * Fake Open-Meteo with grids: answers depend only on the grid cell of each model (fine for
 * Météo-France, coarse for ECMWF / GFS, medium for marine), plus sunrise from the exact longitude,
 * like the real API. `drift` changes every answer (a new model run).
 */
function fakeGrid(drift = 0) {
  const locations: number[] = [];
  const fetch = vi.fn(async (url: string | URL | Request, init?: RequestInit) => {
    const q = new URLSearchParams(String(init!.body));
    const lats = q.get("latitude")!.split(",").map(Number);
    const lons = q.get("longitude")!.split(",").map(Number);
    locations.push(lats.length);
    const models = q.get("models") ?? "marine";
    const step = models.includes("meteofrance") ? 0.02 : models === "marine" ? 0.05 : 0.15;
    const hourly = q.get("hourly")!.split(",");
    const items = lats.map((lat, i) => {
      const cell = [Math.round(lat / step), Math.round(lons[i] / step)];
      const seed = cell[0] * 31 + cell[1] * 17 + drift + (String(url).includes("marine") ? 7 : 0);
      const series: Record<string, unknown> = { time: ["2026-12-05T00:00", "2026-12-05T01:00"] };
      for (const m of models.split(",")) for (const v of hourly) series[models.includes(",") ? `${v}_${m}` : v] = [seed % 40, (seed * 7) % 40];
      return {
        latitude: cell[0] * step,
        longitude: cell[1] * step,
        timezone: lons[i] < -7 ? "Europe/Lisbon" : "Europe/Paris",
        utc_offset_seconds: lons[i] < -7 ? 0 : 3600,
        elevation: Math.round(lat * 10),
        hourly: series,
        ...(q.has("daily") ? { daily: { time: ["2026-12-05"], sunrise: [`08:${String(Math.round(-lons[i] * 4) + 30).padStart(2, "0")}`] } } : {}),
        ...(i > 0 ? { location_id: i } : {}),
      };
    });
    return new Response(JSON.stringify(items.length === 1 ? items[0] : items), { headers: { "Content-Type": "application/json" } });
  });
  return { fetch, locations };
}

async function scanAll(plan: Plan, kv: FakeKV, upstream: ReturnType<typeof fakeGrid>, now: number, waves = false) {
  kv.data.set(PLAN_KEY, JSON.stringify(plan));
  const perSlice: number[] = [];
  let calls = 0;
  for (let slice = 1; slice < SLICES; slice++) {
    const before = kv.ops + upstream.fetch.mock.calls.length;
    const r = await runSlice(plan, slice, { store: kv, fetch: upstream.fetch, now: () => now }, scanJobs(waves));
    perSlice.push(kv.ops + upstream.fetch.mock.calls.length - before);
    calls += r.calls;
    expect(r.failed).toEqual([]);
  }
  return { perSlice, calls };
}

/** The app's own request for these spots (same parameters as `OpenMeteoProvider`). */
function appRequest(endpoint: "forecast" | "marine", params: string, spots: { lat: number; lon: number }[], start: string) {
  const end = new Date(Date.parse(`${start}T00:00:00Z`) + 6 * 86_400_000).toISOString().slice(0, 10);
  const q = new URLSearchParams(params);
  q.set("latitude", spots.map((s) => s.lat.toFixed(4)).join(","));
  q.set("longitude", spots.map((s) => s.lon.toFixed(4)).join(","));
  q.set("timezone", "auto");
  q.set("start_date", start);
  q.set("end_date", end);
  return new Request(`${ORIGIN}/v1/${endpoint}`, { method: "POST", headers: { "Content-Type": "application/x-www-form-urlencoded" }, body: q.toString() });
}
const HOURLY = "wind_speed_10m,wind_gusts_10m,wind_direction_10m,weather_code,cape,precipitation";
const APP_MF = `hourly=${HOURLY},temperature_2m&daily=sunrise,sunset&wind_speed_unit=kn&models=meteofrance_seamless&cell_selection=land`;
const APP_SEA = `hourly=${HOURLY}&daily=sunrise,sunset&wind_speed_unit=kn&models=ecmwf_ifs,gfs_seamless&cell_selection=sea`;

function deps(fetchImpl: Deps["fetch"], now: number, scan?: ScanReader): Deps {
  return { cache: new MemoryCache(10_000, () => now), fetch: fetchImpl, now: () => now, waitUntil: () => {}, scan };
}

describe("plan and slices", () => {
  const plan = buildPlan(CATALOG);
  const spots = Object.values(plan.tiles).flat();

  it("takes every live spot of the scanned countries, once; same rhythm everywhere by default", () => {
    const expected = CATALOG.spots.filter((s) => SCAN_COUNTRIES.has(s.country) && s.tier !== "archived");
    expect(spots.length).toBeGreaterThan(330);
    expect(plan.slow).toBeUndefined();
    const gbSlow = buildPlan(CATALOG, new Set(["FR", "GB"]), new Set(["GB"]));
    expect(gbSlow.slow?.length).toBeGreaterThan(5);
    for (const t of gbSlow.slow!) for (const s of gbSlow.tiles[t]) expect(s.lat).toBeGreaterThan(49); // British Isles
    expect(spots.length).toBeLessThanOrEqual(expected.length);
    expect(new Set(spots.map((s) => `${s.lat},${s.lon}`)).size).toBe(spots.length);
    expect(buildPlan({ spots: [{ latitude: 1, longitude: 2, country: "DE" }, { latitude: 1, longitude: 2, country: "FR", tier: "archived" }] }).tiles).toEqual({});
    expect(Object.values(buildPlan({ spots: [{ latitude: 51, longitude: 1, country: "GB" }] }, new Set(["GB"])).tiles).flat()).toHaveLength(1);
  });

  it("leaves 20 % of the free daily calls to on-demand searches", () => {
    const perScan = scanJobs(false).reduce((sum, job) => sum + spots.filter(job.wants).length * jobWeight(job), 0);
    const grouping = 0.93; // measured 24 Dec 2026: spots sharing a grid cell save 7 to 8 %
    expect((perScan * grouping * 24) / SCAN_EVERY_HOURS).toBeLessThanOrEqual(SCAN_DAILY_CALLS_MAX);
  });

  it("stays under the 1,000 free KV writes a day", () => {
    expect(((Object.keys(plan.tiles).length + 1) * 24) / SCAN_EVERY_HOURS).toBeLessThan(1000);
  });

  it("gives every tile to exactly one slice, slice 0 to the plan, loads balanced", () => {
    const slices = assignSlices(plan);
    expect(slices).toHaveLength(SLICES);
    expect(slices[0]).toEqual([]);
    const all = slices.flat();
    expect(all.sort()).toEqual(Object.keys(plan.tiles).sort());
    const loads = slices.slice(1).map((ts) => ts.reduce((n, t) => n + plan.tiles[t].length, 0));
    expect(Math.max(...loads)).toBeLessThanOrEqual(Math.max(40, ...Object.values(plan.tiles).map((s) => s.length)));
  });

  it("files answers under exactly the parameters the app sends", () => {
    const s = [{ lat: 41.2345, lon: 2.1, sea: true, tide: false }];
    for (const [id, params] of [["mf", APP_MF], ["sea", APP_SEA]] as const) {
      const job = JOBS.find((j) => j.id === id)!;
      const app = new URLSearchParams(params);
      app.set("latitude", "41.2345");
      app.set("longitude", "2.1");
      app.set("timezone", "auto");
      app.set("start_date", "2026-12-05");
      app.set("end_date", "2026-12-11");
      expect(jobRequest(job, s, "2026-12-05").shared).toEqual(parseParams(app, "forecast").shared);
    }
  });

  it("asks tides for a side that dries out, even without a spot-wide rule (WHE-579)", () => {
    const at = { latitude: 28.1156, longitude: -14.2538, country: "ES", waterType: "sea" };
    const tides = (extra: object) => Object.values(buildPlan({ spots: [{ ...at, ...extra }] }).tiles).flat().map((s) => s.tide);
    expect(tides({ tidalSides: [{ name: "lagoon side", minSeaLevelM: 0.55 }] })).toEqual([true]);
    expect(tides({ tidalSides: [] })).toEqual([false]);
    expect(tides({ tide: "high" })).toEqual([true]);
  });

  it("counts Open-Meteo calls like Open-Meteo: variables x models / 10", () => {
    expect(JOBS.map((j) => [j.id, jobWeight(j)])).toEqual([["mf", 1], ["sea", 1.2], ["tides", 1], ["waves", 1]]);
  });

  it("dates the scan in Paris time", () => {
    expect(scanStart(Date.UTC(2026, 11, 5, 22, 30))).toBe("2026-12-05");
    expect(scanStart(Date.UTC(2026, 11, 5, 23, 30))).toBe("2026-12-06");
    expect(scanStart(Date.UTC(2026, 6, 5, 22, 30))).toBe("2026-07-06"); // summer time
  });
});

describe("a full scan", () => {
  const plan = buildPlan(CATALOG);
  const spots = Object.values(plan.tiles).flat();

  it("stays under 50 subrequests per invocation and stores every spot of every job", async () => {
    const kv = new FakeKV();
    const up = fakeGrid();
    const { perSlice } = await scanAll(plan, kv, up, T0);
    expect(Math.max(...perSlice)).toBeLessThanOrEqual(50);
    expect(Math.max(...up.locations)).toBeLessThanOrEqual(100);
    for (const [tile, list] of Object.entries(plan.tiles)) {
      const t = decodeScanTile(kv.data.get(tileKvKey(tile)) ?? null)!;
      expect(Object.keys(t.meta.items).filter((k) => k.startsWith("mf|"))).toHaveLength(list.length);
      expect(Object.keys(t.meta.items).filter((k) => k.startsWith("sea|"))).toHaveLength(list.length);
      expect(Object.keys(t.meta.items).filter((k) => k.startsWith("tides|"))).toHaveLength(list.filter((s) => s.tide).length);
      expect(Object.keys(t.meta.items).some((k) => k.startsWith("waves|"))).toBe(false);
    }
  });

  it("then fetches each shared grid cell once, and every spot still gets its own answer", async () => {
    const kv = new FakeKV();
    await scanAll(plan, kv, fakeGrid(), T0);
    const up = fakeGrid(5); // the next model run
    const later = T0 + 6 * 3600_000; // 19:00 UTC: slow tiles are due too
    const first = await scanAll(plan, new FakeKV(), fakeGrid(5), later);
    const second = await scanAll(plan, kv, up, later);
    expect(second.calls).toBeLessThan(first.calls);

    // What the scan serves = what Open-Meteo answers that spot alone (sea: but sunrise, unused).
    const reader = new ScanReader(kv);
    const start = scanStart(later);
    // Searches of up to 100 spots over at most 14 tiles (a 400 km radius touches 4 to 12).
    const batches: typeof spots[] = [[]];
    let tiles = 0;
    for (const list of Object.values(plan.tiles)) {
      if (batches.at(-1)!.length + list.length > 100 || tiles === 14) {
        batches.push([]);
        tiles = 0;
      }
      batches.at(-1)!.push(...list);
      tiles++;
    }
    for (const [params, ignoreDaily] of [[APP_MF, false], [APP_SEA, true]] as const) {
      for (const batch of batches) {
        const res = await handle(appRequest("forecast", params, batch, start), {}, deps(vi.fn(async () => new Response("no", { status: 500 })), later, reader));
        expect(res.status).toBe(200);
        expect(res.headers.get("X-Scan-Hits")).toBe(`${batch.length}/${batch.length}`);
        const served = JSON.parse(await res.text()) as Record<string, unknown>[];
        for (const [k, s] of batch.entries()) {
          const alone = JSON.parse(await (await handle(appRequest("forecast", params, [s], start), {}, deps(fakeGrid(5).fetch, later))).text());
          const got = served[k];
          expect(got.hourly).toEqual(alone.hourly);
          expect(got.timezone).toEqual(alone.timezone);
          expect(got.utc_offset_seconds).toEqual(alone.utc_offset_seconds);
          if (!ignoreDaily) expect(got.daily).toEqual(alone.daily);
        }
      }
    }
  });

  it("sends the ECMWF + GFS request without sunrise / sunset (1.2 calls a spot, not 1.6)", async () => {
    const up = fakeGrid();
    await scanAll(plan, new FakeKV(), up, T0);
    const bodies = up.fetch.mock.calls.map((c) => new URLSearchParams(String(c[1]!.body)));
    expect(bodies.find((b) => b.get("models") === "ecmwf_ifs,gfs_seamless")!.has("daily")).toBe(false);
    expect(bodies.find((b) => b.get("models") === "meteofrance_seamless")!.get("daily")).toBe("sunrise,sunset");
  });

  it("fetches waves too when asked", async () => {
    const kv = new FakeKV();
    await scanAll(plan, kv, fakeGrid(), T0, true);
    const t = decodeScanTile(kv.data.get(tileKvKey(Object.keys(plan.tiles).find((name) => plan.tiles[name].some((s) => s.sea))!)) ?? null)!;
    expect(Object.keys(t.meta.items).some((k) => k.startsWith("waves|"))).toBe(true);
  });
});

describe("local days", () => {
  const paris = { lat: 41.3, lon: 2.1, sea: true, tide: false };
  const baja = { lat: 24.05, lon: -109.99, sea: true, tide: false };
  const night = Date.UTC(2026, 11, 6, 1, 0); // 02:00 on the 6th in Paris, 18:00 on the 5th in Baja

  it("scans the day the rider's phone is on", () => {
    expect(tileStart("20_1", night)).toBe("2026-12-06"); // Barcelona
    expect(tileStart("12_-55", night)).toBe("2026-12-05"); // La Ventana
    expect(tileStart("-11_28", Date.UTC(2026, 11, 5, 21, 0))).toBe("2026-12-06"); // Mauritius, 01:00
    expect(tileStart("-17_9", night)).toBe("2026-12-06"); // Cape Town
  });

  it("answers each region for its own dates only", async () => {
    const plan: Plan = { v: 1, tiles: {} };
    for (const s of [paris, baja]) plan.tiles[`${Math.floor(s.lat / 2)}_${Math.floor(s.lon / 2)}`] = [s];
    const kv = new FakeKV();
    kv.data.set(PLAN_KEY, JSON.stringify(plan));
    const up = fakeGrid();
    for (let slice = 1; slice < SLICES; slice++) await runSlice(plan, slice, { store: kv, fetch: up.fetch, now: () => night }, scanJobs(false));
    const reader = new ScanReader(kv);
    for (const [s, day, other] of [[paris, "2026-12-06", "2026-12-05"], [baja, "2026-12-05", "2026-12-06"]] as const) {
      const hit = jobRequest(JOBS[0], [s], day);
      expect((await reader.lookup("forecast", hit.shared, hit.locations, night)).size).toBe(1);
      const miss = jobRequest(JOBS[0], [s], other);
      expect((await reader.lookup("forecast", miss.shared, miss.locations, night)).size).toBe(0);
    }
  });

  it("serves every spot for its own day when Europe and the Americas are on different dates", async () => {
    // Wider than the default list, so that some slices hold both dates.
    const plan = buildPlan(CATALOG, new Set([...SCAN_COUNTRIES, "US", "MX", "DO", "CO"]));
    const mixed = assignSlices(plan).filter((ts) => new Set(ts.map((n) => tileStart(n, night))).size > 1);
    expect(mixed.length).toBeGreaterThan(0); // some slices hold both dates
    const kv = new FakeKV();
    const { perSlice } = await scanAll(plan, kv, fakeGrid(), night);
    expect(Math.max(...perSlice)).toBeLessThanOrEqual(50);
    const reader = new ScanReader(kv);
    for (const [tile, list] of Object.entries(plan.tiles)) {
      for (const job of JOBS.slice(0, 2)) {
        const req = jobRequest(job, list, tileStart(tile, night));
        expect((await reader.lookup("forecast", req.shared, req.locations, night)).size).toBe(req.locations.length);
      }
    }
  });
});

describe("groups over time", () => {
  // Two spots in one ECMWF / GFS cell (0.15 deg), apart for Météo-France (0.02 deg).
  const a = { lat: 41.3, lon: 2.1, sea: true, tide: false };
  const b = { lat: 41.31, lon: 2.11, sea: true, tide: false };
  const c = { lat: 41.32, lon: 2.12, sea: true, tide: false };
  const plan = (...s: typeof a[]): Plan => ({ v: 1, tiles: { "20_1": s } });
  const slice = (p: Plan) => assignSlices(p).findIndex((ts) => ts.includes("20_1"));
  const sent = (up: ReturnType<typeof fakeGrid>, models: string) =>
    up.fetch.mock.calls.map((c) => new URLSearchParams(String(c[1]!.body))).filter((q) => q.get("models") === models).reduce((n, q) => n + q.get("latitude")!.split(",").length, 0);

  it("a new spot joins a group only once its own answer matched; regroups after a week", async () => {
    const kv = new FakeKV();
    let up = fakeGrid();
    await runSlice(plan(a, b), slice(plan(a, b)), { store: kv, fetch: up.fetch, now: () => T0 }, scanJobs(false));
    expect(sent(up, "ecmwf_ifs,gfs_seamless")).toBe(2); // calibration: everyone
    up = fakeGrid(1);
    await runSlice(plan(a, b), slice(plan(a, b)), { store: kv, fetch: up.fetch, now: () => T0 + 3600_000 }, scanJobs(false));
    expect(sent(up, "ecmwf_ifs,gfs_seamless")).toBe(1);
    expect(sent(up, "meteofrance_seamless")).toBe(2);
    up = fakeGrid(2);
    await runSlice(plan(a, b, c), slice(plan(a, b, c)), { store: kv, fetch: up.fetch, now: () => T0 + 2 * 3600_000 }, scanJobs(false));
    expect(sent(up, "ecmwf_ifs,gfs_seamless")).toBe(2); // a + the new c
    up = fakeGrid(3);
    await runSlice(plan(a, b, c), slice(plan(a, b, c)), { store: kv, fetch: up.fetch, now: () => T0 + 3 * 3600_000 }, scanJobs(false));
    expect(sent(up, "ecmwf_ifs,gfs_seamless")).toBe(1); // c matched: grouped
    up = fakeGrid(4);
    await runSlice(plan(a, b, c), slice(plan(a, b, c)), { store: kv, fetch: up.fetch, now: () => T0 + 8 * 86_400_000 }, scanJobs(false));
    expect(sent(up, "ecmwf_ifs,gfs_seamless")).toBe(3); // weekly calibration
  });

  it("a spot whose fetched partner left the catalogue is fetched again", async () => {
    const kv = new FakeKV();
    await runSlice(plan(a, b), slice(plan(a, b)), { store: kv, fetch: fakeGrid().fetch, now: () => T0 }, scanJobs(false));
    const up = fakeGrid(1);
    await runSlice(plan(b), slice(plan(b)), { store: kv, fetch: up.fetch, now: () => T0 + 3600_000 }, scanJobs(false));
    expect(sent(up, "ecmwf_ifs,gfs_seamless")).toBe(1);
    const t = decodeScanTile(kv.data.get(tileKvKey("20_1")) ?? null)!;
    expect(Object.keys(t.meta.items).filter((k) => k.startsWith("sea|"))).toEqual(["sea|41.3100,2.1100&timezone=auto"]);
  });

  it("an upstream failure keeps the last answers until they age out", async () => {
    const kv = new FakeKV();
    kv.data.set(PLAN_KEY, JSON.stringify(plan(a)));
    await runSlice(plan(a), slice(plan(a)), { store: kv, fetch: fakeGrid().fetch, now: () => T0 }, scanJobs(false));
    const onQuota = vi.fn();
    const r = await runSlice(plan(a), slice(plan(a)), { store: kv, fetch: vi.fn(async () => new Response('{"error":true,"reason":"Daily API request limit exceeded"}', { status: 429 })), now: () => T0 + 3 * 3600_000, onQuota }, scanJobs(false));
    expect(r.failed).toContain("mf:429");
    expect(onQuota).toHaveBeenCalled();
    const reader = new ScanReader(kv);
    const start = scanStart(T0);
    const fresh = await handle(appRequest("forecast", APP_MF, [a], start), {}, deps(fakeGrid(9).fetch, T0 + 3 * 3600_000, reader));
    expect(fresh.headers.get("X-Scan-Hits")).toBe("1/1");
    const stale = await handle(appRequest("forecast", APP_MF, [a], start), {}, deps(fakeGrid(9).fetch, T0 + SCAN_MAX_AGE_S * 1000 + 60_000, new ScanReader(kv)));
    expect(stale.headers.get("X-Scan-Hits")).toBe("0/1");
    expect(stale.headers.get("X-Cache")).toBe("MISS");
  });
});

describe("6 h tiles (optional, e.g. Great Britain)", () => {
  const gb = { lat: 50.8, lon: -1.2, sea: true, tide: false };
  const fr = { lat: 43.3, lon: 3.5, sea: true, tide: false };
  const plan: Plan = { v: 1, tiles: { "25_-1": [gb], "27_-1": [{ ...gb, lat: 55.5 }], "21_1": [fr] }, slow: ["25_-1"] };
  const run = async (kv: FakeKV, now: number) => {
    let tiles = 0;
    for (let slice = 1; slice < SLICES; slice++) tiles += (await runSlice(plan, slice, { store: kv, fetch: fakeGrid().fetch, now: () => now }, scanJobs(false))).tiles;
    return tiles;
  };

  it("are scanned at UTC 01, 07, 13, 19 only, and served for 7 h", async () => {
    const kv = new FakeKV();
    kv.data.set(PLAN_KEY, JSON.stringify(plan));
    expect(await run(kv, T0)).toBe(3); // 13:00
    expect(await run(kv, T0 + 3 * 3600_000)).toBe(2); // 16:00: the slow tile waits
    const start = scanStart(T0);
    const at = (h: number) => handle(appRequest("forecast", APP_MF, [gb], start), {}, deps(fakeGrid().fetch, T0 + h * 3600_000, new ScanReader(kv)));
    expect((await at(5)).headers.get("X-Scan-Hits")).toBe("1/1");
    expect((await at(7.5)).headers.get("X-Scan-Hits")).toBe("0/1");
  });

  it("a tile shared with a 3 h country stays at 3 h", () => {
    const p = buildPlan({ spots: [{ latitude: 51.1, longitude: 1.3, country: "GB" }, { latitude: 50.9, longitude: 1.7, country: "FR" }, { latitude: 54, longitude: -3, country: "GB" }] }, new Set(["FR", "GB"]), new Set(["GB"]));
    expect(Object.keys(p.tiles)).toHaveLength(2);
    expect(p.slow).toEqual(["27_-2"]);
  });
});

describe("reading the scan", () => {
  const a = { lat: 41.3, lon: 2.1, sea: true, tide: true };
  const p: Plan = { v: 1, tiles: { "20_1": [a] } };
  const prepare = async () => {
    const kv = new FakeKV();
    kv.data.set(PLAN_KEY, JSON.stringify(p));
    await runSlice(p, assignSlices(p).findIndex((ts) => ts.length > 0), { store: kv, fetch: fakeGrid().fetch, now: () => T0 }, scanJobs(false));
    return kv;
  };

  it("serves only matching requests: other dates, spots, models or the archive go on demand", async () => {
    const kv = await prepare();
    const reader = new ScanReader(kv);
    const start = scanStart(T0);
    const hit = (r: Response) => r.headers.get("X-Scan-Hits");
    const up = fakeGrid();
    expect(hit(await handle(appRequest("forecast", APP_MF, [a], start), {}, deps(up.fetch, T0, reader)))).toBe("1/1");
    expect(hit(await handle(appRequest("marine", "hourly=sea_level_height_msl", [a], start), {}, deps(up.fetch, T0, reader)))).toBe("1/1");
    expect(up.fetch).not.toHaveBeenCalled();
    expect(hit(await handle(appRequest("forecast", APP_MF, [a], "2026-12-06"), {}, deps(up.fetch, T0, reader)))).toBe("0/1");
    expect(hit(await handle(appRequest("forecast", APP_MF, [{ lat: 41.31, lon: 2.1 }], start), {}, deps(up.fetch, T0, reader)))).toBe("0/1");
    expect(hit(await handle(appRequest("forecast", APP_MF.replace("land", "sea"), [a], start), {}, deps(up.fetch, T0, reader)))).toBe("0/1");
    expect(hit(await handle(appRequest("marine", "hourly=wave_height,sea_surface_temperature", [a], start), {}, deps(up.fetch, T0, reader)))).toBe("0/1");
  });

  it("reads KV once per tile, then from memory", async () => {
    const kv = await prepare();
    const reader = new ScanReader(kv);
    const start = scanStart(T0);
    kv.ops = 0;
    await handle(appRequest("forecast", APP_MF, [a], start), {}, deps(fakeGrid().fetch, T0, reader));
    await handle(appRequest("forecast", APP_SEA, [a], start), {}, deps(fakeGrid().fetch, T0 + 1000, reader));
    expect(kv.ops).toBe(2); // plan + tile
  });

  it("stays at most 14 tile reads per request on a 100-spot search", async () => {
    const plan = buildPlan(CATALOG);
    const kv = new FakeKV();
    kv.data.set(PLAN_KEY, JSON.stringify(plan));
    await scanAll(plan, kv, fakeGrid(), T0);
    kv.ops = 0;
    const spots = Object.values(plan.tiles).flat().slice(0, 100);
    const res = await handle(appRequest("forecast", APP_MF, spots, scanStart(T0)), {}, deps(fakeGrid().fetch, T0, new ScanReader(kv)));
    expect(res.status).toBe(200);
    expect(kv.ops).toBeLessThanOrEqual(15);
  });
});

describe("cron", () => {
  it("minute 0 writes the plan from the catalogue, later minutes scan their slice", async () => {
    const kv = new FakeKV();
    const up = fakeGrid();
    const fetch = vi.fn(async (url: string | URL | Request, init?: RequestInit) =>
      String(url).endsWith("spots.json") ? new Response(JSON.stringify(CATALOG)) : up.fetch(url, init));
    const d = { store: kv, fetch, now: () => T0, catalogUrl: "https://x/spots.json", waves: false };
    expect(await runScheduled(T0 + 6 * 60_000, d)).toBe("idle"); // no plan yet
    expect(await runScheduled(T0, d)).toBe("plan");
    expect(JSON.parse(kv.data.get(PLAN_KEY)!)).toEqual(buildPlan(CATALOG));
    const r = await runScheduled(T0 + 6 * 60_000, d);
    expect(r).toMatchObject({ slice: 6 });
    expect(queryId("forecast", [["a", "b"]])).toBe("forecast?a=b");
  });
});
