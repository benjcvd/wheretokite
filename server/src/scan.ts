// Scheduled forecast scan (WHE-303): one fetch every 3 h for every catalogue spot of the busiest
// countries, shared by all riders, so the Open-Meteo bill stays flat whatever the number of users.
//
// - When: a cron fires every minute during the scan hours (UTC 1, 4, …, 22: just after
//   Météo-France AROME runs land, and ECMWF / GFS ones for every other scan). Minute 0 rebuilds
//   the plan from the catalogue; each later minute is one slice of the 2-degree tiles. Slices keep
//   every invocation under the free plan's 50 subrequests and 10 ms of CPU (~9 spots each), with no shared state.
// - What: exactly what the app asks for (`OpenMeteoProvider.formBody`, `fetchMarine`), today to +6
//   (Paris day, or the local one far from Europe: `tileStart`), so a search's request matches the stored answers key for key.
// - Cheaper: spots of one tile whose answers were identical at the last calibration share one
//   fetch (same grid cell of every model). Identical means same timezone and hourly series, plus
//   sunrise / sunset for Météo-France (the app reads them from that request only). Groups are
//   rebuilt from scratch every week per tile, and a new spot joins a group only if its own fetch
//   matches. The ECMWF + GFS request is sent without `daily` (the app takes sunrise / sunset from
//   the Météo-France one): 12 variables instead of 16, 1.2 calls a location instead of 1.6.
// - Where: Workers KV, one value per tile (all jobs inside), written once per scan. KV is global
//   and free (1,000 writes, 100,000 reads a day: ~380 writes and a few reads per isolate here);
//   the Cache API is per data centre and off on workers.dev, R2 needs a payment method.
// - Reads: `ScanReader.lookup` from the forecast route, before the caches. Misses, spots
//   outside these countries and user spots go on demand as before.

import { ENDPOINTS, type Endpoint, fetchUpstreamObjects, type Location, parseParams, tileItemKey, tileOf, type UpstreamDeps } from "./forecast";
import type { CachedEntry } from "./util";

/**
 * Default countries (Ben, 24 Dec: keep France, Spain and Morocco, then Mauritius, Switzerland,
 * Brazil and Portugal in that order; then the most relevant others up to SCAN_DAILY_CALLS_MAX:
 * Italy, Egypt, South Africa, Cape Verde, United States, Mexico, Dominican Republic, Colombia).
 * ~7,580 Open-Meteo calls a day; the rest is room for new spots. Var SCAN_COUNTRIES overrides them.
 */
export const SCAN_COUNTRIES = new Set(["FR", "ES", "MA", "MU", "CH", "BR", "PT", "IT", "EG", "ZA", "CV", "US", "MX", "DO", "CO"]);
/** The scan's ceiling: 20 % of the 10,000 free daily calls stay for on-demand searches (Ben, 24 Dec). */
export const SCAN_DAILY_CALLS_MAX = 8_000;
/**
 * Countries scanned only every other scan (6 h, at UTC 01, 07, 13, 19: the scans with fresh ECMWF
 * and GFS runs). None by default: Ben wants the same rule everywhere (8 Dec), and the whole week
 * every 3 h already refreshes every day every 3 h. A lever if the quota bites (var
 * SCAN_SLOW_COUNTRIES, e.g. "NL"). A tile shared with a 3 h country stays at 3 h.
 */
export const SLOW_COUNTRIES = new Set<string>();
/** Scan hours (UTC) and slices: keep in step with `crons` in wrangler.toml. */
export const SCAN_EVERY_HOURS = 3;
export const SLICE_MINUTES = 1;
export const SLICES = 60 / SLICE_MINUTES;
/** A scanned answer is served up to the next scan plus an hour of grace, then on demand. */
export const SCAN_MAX_AGE_S = (SCAN_EVERY_HOURS + 1) * 3600;
export const SLOW_MAX_AGE_S = (2 * SCAN_EVERY_HOURS + 1) * 3600;

/** Slow tiles are scanned at UTC 01, 07, 13 and 19 only. */
export function slowScanDue(now: number): boolean {
  return Math.floor(new Date(now).getUTCHours() / SCAN_EVERY_HOURS) % 2 === 0;
}
/** Every tile's groups are rebuilt from scratch about weekly (spread over a day per tile). */
export const RECALIBRATE_MS = 6 * 86_400_000;
const RECALIBRATE_SPREAD_MS = 86_400_000;
export const DAYS = 7;
const UPSTREAM_CHUNK = 100;
export const PLAN_KEY = "scan/v1/plan";
export const tileKvKey = (tile: string) => `scan/v1/tile/${tile}`;

/** The KV subset used here (a KVNamespace fits). */
export interface ScanStore {
  get(key: string): Promise<string | null>;
  put(key: string, value: string): Promise<void>;
}

const HOURLY = "wind_speed_10m,wind_gusts_10m,wind_direction_10m,weather_code,cape,precipitation";
/** The app asks Météo-France alone for the air temperature (WHE-563): still under 10 variables. */
const HOURLY_MF = `${HOURLY},temperature_2m`;

export interface PlanSpot {
  lat: number;
  lon: number;
  /** Wants wave height (sea, not lake or lagoon). */
  sea: boolean;
  /** Has a tide rule or a side that dries out: wants sea level. */
  tide: boolean;
}

export interface Job {
  id: string;
  endpoint: Endpoint;
  /** Parameters the app sends, coordinates and dates aside. */
  params: [string, string][];
  /** Left out upstream, the stored answer still filed under the app's parameters. */
  dropUpstream?: string[];
  /** Sunrise / sunset are part of what must be identical to share a fetch. */
  dailyMatters: boolean;
  wants: (s: PlanSpot) => boolean;
}

export const JOBS: Job[] = [
  {
    id: "mf",
    endpoint: "forecast",
    params: [["hourly", HOURLY_MF], ["daily", "sunrise,sunset"], ["wind_speed_unit", "kn"], ["models", "meteofrance_seamless"], ["cell_selection", "land"]],
    dailyMatters: true,
    wants: () => true,
  },
  {
    id: "sea",
    endpoint: "forecast",
    params: [["hourly", HOURLY], ["daily", "sunrise,sunset"], ["wind_speed_unit", "kn"], ["models", "ecmwf_ifs,gfs_seamless"], ["cell_selection", "sea"]],
    dropUpstream: ["daily"],
    dailyMatters: false,
    wants: () => true,
  },
  { id: "tides", endpoint: "marine", params: [["hourly", "sea_level_height_msl"]], dailyMatters: false, wants: (s) => s.tide },
  // Wave height only matters to riders who pick flat or wavy (WHE-286): on demand unless SCAN_WAVES.
  { id: "waves", endpoint: "marine", params: [["hourly", "wave_height,sea_surface_temperature"]], dailyMatters: false, wants: (s) => s.sea },
];

export function scanJobs(waves: boolean): Job[] {
  return JOBS.filter((j) => waves || j.id !== "waves");
}

/** Open-Meteo's weight of one location: variables × models / 10, at least 1. */
export function jobWeight(job: Job): number {
  const shared = new Map(job.params);
  const vars = (job.dropUpstream?.includes("daily") ? [] : (shared.get("daily")?.split(",") ?? [])).length
    + (shared.get("hourly")?.split(",").length ?? 0);
  const models = shared.get("models")?.split(",").length ?? 1;
  return Math.max(1, (vars * models) / 10);
}

/** Today in Paris (yyyy-mm-dd): what a rider's phone in Europe and Africa asks for, near enough. */
export function scanStart(now: number): string {
  return new Intl.DateTimeFormat("en-CA", { timeZone: "Europe/Paris", year: "numeric", month: "2-digit", day: "2-digit" }).format(new Date(now));
}

/**
 * First day scanned for a tile: today in Paris from the Atlantic islands to the Red Sea, elsewhere
 * today by the sun (longitude / 15 h). Close enough to the phone's own day: with Paris dates, an
 * evening search in Mexico would find nothing stored.
 */
export function tileStart(tile: string, now: number): string {
  const lon = (Number(tile.split("_")[1]) + 0.5) * 2; // middle of the 2-degree tile
  if (lon > -30 && lon < 50) return scanStart(now);
  return new Date(now + Math.round(lon / 15) * 3_600_000).toISOString().slice(0, 10);
}

function addDays(day: string, n: number): string {
  return new Date(Date.parse(`${day}T00:00:00Z`) + n * 86_400_000).toISOString().slice(0, 10);
}

/** The job's request as the app sends it, through the route's own parser (same normalization). */
export function jobRequest(job: Job, spots: PlanSpot[], start: string) {
  const q = new URLSearchParams(job.params);
  q.set("latitude", spots.map((s) => s.lat.toFixed(4)).join(","));
  q.set("longitude", spots.map((s) => s.lon.toFixed(4)).join(","));
  q.set("timezone", "auto");
  q.set("start_date", start);
  q.set("end_date", addDays(start, DAYS - 1));
  return parseParams(q, job.endpoint);
}

/** What a stored answer is filed under: endpoint and shared parameters (dates included). */
export function queryId(endpoint: Endpoint, shared: [string, string][]): string {
  return `${endpoint}?${new URLSearchParams(shared).toString()}`;
}

// MARK: plan

export interface Plan {
  v: 1;
  /** Tile → its spots; tiles sorted. */
  tiles: Record<string, PlanSpot[]>;
  /** Tiles scanned every other scan (only slow-country spots in them). */
  slow?: string[];
}

interface CatalogSpot {
  latitude?: unknown;
  longitude?: unknown;
  country?: unknown;
  tier?: unknown;
  waterType?: unknown;
  tide?: unknown;
  /** Sides that dry out below a sea level (WHE-579). */
  tidalSides?: unknown;
}

export function buildPlan(catalog: { spots?: CatalogSpot[] }, countries: Set<string> = SCAN_COUNTRIES, slowCountries: Set<string> = SLOW_COUNTRIES): Plan {
  const tiles: Record<string, PlanSpot[]> = {};
  const fast = new Set<string>();
  const seen = new Set<string>();
  for (const s of catalog.spots ?? []) {
    if (typeof s.latitude !== "number" || typeof s.longitude !== "number") continue;
    if (!countries.has(String(s.country)) || s.tier === "archived") continue;
    const spot: PlanSpot = {
      lat: s.latitude,
      lon: s.longitude,
      sea: s.waterType !== "lake" && s.waterType !== "lagoon",
      tide: (s.tide !== undefined && s.tide !== null) || (Array.isArray(s.tidalSides) && s.tidalSides.length > 0),
    };
    const id = `${spot.lat.toFixed(4)},${spot.lon.toFixed(4)}`;
    if (seen.has(id)) continue;
    seen.add(id);
    const tile = tileOf({ lat: spot.lat.toFixed(4), lon: spot.lon.toFixed(4), extra: [] });
    (tiles[tile] ??= []).push(spot);
    if (!slowCountries.has(String(s.country))) fast.add(tile);
  }
  const names = Object.keys(tiles).sort();
  const slow = names.filter((t) => !fast.has(t));
  return { v: 1, tiles: Object.fromEntries(names.map((t) => [t, tiles[t]])), ...(slow.length ? { slow } : {}) };
}

/** Tiles per slice 1…SLICES-1, balanced by spot count (slice 0 builds the plan). */
export function assignSlices(plan: Plan, slices = SLICES): string[][] {
  const bins = Array.from({ length: slices - 1 }, () => ({ tiles: [] as string[], load: 0 }));
  const tiles = Object.entries(plan.tiles).sort(([a, x], [b, y]) => y.length - x.length || (a < b ? -1 : 1));
  for (const [tile, spots] of tiles) {
    const bin = bins.reduce((best, b) => (b.load < best.load ? b : best));
    bin.tiles.push(tile);
    bin.load += spots.length;
  }
  return [[], ...bins.map((b) => b.tiles)];
}

// MARK: tile value

/**
 * One tile in KV: a JSON line, then the distinct answers one after the other. Grouped spots
 * point at the same bytes. Reading parses the line only and slices the answers out.
 */
export interface TileMeta {
  v: 1;
  calibratedAt: number;
  /** Seconds an answer of this tile is served (longer for slow tiles). */
  maxAgeS?: number;
  /** Job id → query id (endpoint, parameters, dates) its answers were fetched for. */
  queries: Record<string, string>;
  /** `job|itemKey` → [offset, length, fetchedAt] in the bodies. */
  items: Record<string, [number, number, number]>;
  /** Job id → itemKey of a grouped spot → itemKey of the spot fetched for it. */
  groups: Record<string, Record<string, string>>;
}

export interface Tile {
  meta: TileMeta;
  bodies: string;
}

export function encodeScanTile(t: Tile): string {
  return `${JSON.stringify(t.meta)}\n${t.bodies}`;
}

export function decodeScanTile(text: string | null): Tile | undefined {
  if (!text) return undefined;
  const nl = text.indexOf("\n");
  if (nl < 0) return undefined;
  try {
    const meta = JSON.parse(text.slice(0, nl)) as TileMeta;
    if (meta?.v !== 1 || typeof meta.items !== "object") return undefined;
    return { meta, bodies: text.slice(nl + 1) };
  } catch {
    return undefined;
  }
}

export function tileEntry(t: Tile, job: string, itemKey: string): CachedEntry | undefined {
  const it = t.meta.items[`${job}|${itemKey}`];
  if (!it) return undefined;
  return { body: t.bodies.slice(it[0], it[0] + it[1]), fetchedAt: it[2] };
}

/**
 * What two spots must share for one fetch to serve both: timezone, UTC offset and the hourly
 * series (then sunrise / sunset if `dailyMatters`). Cut from the answer's own JSON text, which
 * keeps Open-Meteo's key order (hourly after the coordinates and elevation, daily last): a second
 * serialization would cost a third of a slice's CPU (10 ms on the free plan).
 */
export function fingerprint(o: Record<string, unknown>, body: string, dailyMatters: boolean): string {
  const head = `${String(o.timezone)}|${String(o.utc_offset_seconds)}|`;
  const h = body.indexOf('"hourly":');
  if (h < 0) return head + JSON.stringify([o.hourly, dailyMatters ? o.daily : null]);
  const d = dailyMatters ? -1 : body.indexOf(',"daily_units":', h);
  const end = d >= 0 ? d : dailyMatters ? body.length : (() => {
    const dd = body.indexOf(',"daily":', h);
    return dd >= 0 ? dd : body.length;
  })();
  return head + body.slice(h, end);
}

function hash(s: string): number {
  let h = 2166136261;
  for (let i = 0; i < s.length; i++) h = Math.imul(h ^ s.charCodeAt(i), 16777619);
  return h >>> 0;
}

export function needsCalibration(tile: string, prev: Tile | undefined, now: number): boolean {
  if (!prev) return true;
  return now - prev.meta.calibratedAt >= RECALIBRATE_MS + (hash(tile) % RECALIBRATE_SPREAD_MS);
}

// MARK: one slice

export interface ScanDeps extends UpstreamDeps {
  store: ScanStore;
  now: () => number;
  log?: (line: Record<string, unknown>) => void;
}

export interface SliceReport {
  slice: number;
  tiles: number;
  spots: number;
  /** Locations sent upstream per job. */
  fetched: Record<string, number>;
  /** Open-Meteo calls (weighted). */
  calls: number;
  calibrated: number;
  failed: string[];
}

interface TileWork {
  tile: string;
  prev?: Tile;
  calibrate: boolean;
  /** Per job: every location wanting it, and which are fetched. */
  jobs: Map<string, { all: Location[]; fetch: Location[]; shared: [string, string][] }>;
}

/** Scans the slice's tiles: one KV read and one write per tile, one upstream request per job and 100 locations. */
export async function runSlice(plan: Plan, slice: number, deps: ScanDeps, jobs: Job[]): Promise<SliceReport> {
  const now = deps.now();
  const slowDue = slowScanDue(now);
  const tiles = (assignSlices(plan)[slice] ?? []).filter((t) => slowDue || !plan.slow?.includes(t));
  const report: SliceReport = { slice, tiles: tiles.length, spots: 0, fetched: {}, calls: 0, calibrated: 0, failed: [] };
  if (tiles.length === 0) return report;

  const work: TileWork[] = await Promise.all(
    tiles.map(async (tile) => {
      const prev = decodeScanTile(await deps.store.get(tileKvKey(tile)));
      const calibrate = needsCalibration(tile, prev, now);
      const w: TileWork = { tile, prev, calibrate, jobs: new Map() };
      for (const job of jobs) {
        const spots = plan.tiles[tile].filter(job.wants);
        if (spots.length === 0) continue;
        const req = jobRequest(job, spots, tileStart(tile, now));
        const groups = calibrate ? {} : (prev?.meta.groups[job.id] ?? {});
        const keys = new Set(req.locations.map(tileItemKey));
        // A grouped spot is skipped only while the spot fetched for it is still in the tile.
        const fetch = req.locations.filter((l) => {
          const rep = groups[tileItemKey(l)];
          return rep === undefined || !keys.has(rep) || groups[rep] !== undefined;
        });
        w.jobs.set(job.id, { all: req.locations, fetch, shared: req.shared });
      }
      report.spots += plan.tiles[tile].length;
      if (calibrate) report.calibrated += 1;
      return w;
    }),
  );

  // Upstream: per job, all the slice's tiles of the same dates together, <= 100 locations a request.
  const answers = new Map<string, Map<string, Record<string, unknown>>>(); // job → tile|itemKey → answer
  await Promise.all(
    jobs.map(async (job) => {
      const todo = work.flatMap((w) => (w.jobs.get(job.id)?.fetch ?? []).map((loc) => ({ tile: w.tile, loc })));
      if (todo.length === 0) return;
      const got = new Map<string, Record<string, unknown>>();
      for (const start of new Set(todo.map((t) => tileStart(t.tile, now)))) {
        const sameDates = todo.filter((t) => tileStart(t.tile, now) === start);
        const shared = work.find((w) => w.tile === sameDates[0].tile)!.jobs.get(job.id)!.shared.filter(([k]) => !job.dropUpstream?.includes(k));
        for (let i = 0; i < sameDates.length; i += UPSTREAM_CHUNK) {
          const part = sameDates.slice(i, i + UPSTREAM_CHUNK);
          const r = await fetchUpstreamObjects(ENDPOINTS[job.endpoint], shared, part.map((p) => p.loc), deps);
          if (r instanceof Response) {
            report.failed.push(`${job.id}:${r.status}`);
            return; // the whole job keeps last scan's answers for these tiles
          }
          part.forEach((p, k) => got.set(`${p.tile}|${tileItemKey(p.loc)}`, r[k]));
        }
      }
      answers.set(job.id, got);
      report.fetched[job.id] = todo.length;
      report.calls += todo.length * jobWeight(job);
    }),
  );

  // Build and store each tile.
  await Promise.all(
    work.map(async (w) => {
      const meta: TileMeta = {
        v: 1,
        calibratedAt: w.calibrate ? now : w.prev!.meta.calibratedAt,
        maxAgeS: plan.slow?.includes(w.tile) ? SLOW_MAX_AGE_S : SCAN_MAX_AGE_S,
        queries: {},
        items: {},
        groups: {},
      };
      const parts: string[] = [];
      let offset = 0;
      const add = (body: string): [number, number] => {
        parts.push(body);
        const at: [number, number] = [offset, body.length];
        offset += body.length;
        return at;
      };
      for (const job of jobs) {
        const j = w.jobs.get(job.id);
        if (!j) continue;
        const got = answers.get(job.id);
        if (!got) {
          // Upstream failed: keep what the tile had for this job (it ages out on its own).
          const prevQuery = w.prev?.meta.queries[job.id];
          if (!w.prev || !prevQuery) continue;
          meta.queries[job.id] = prevQuery;
          meta.groups[job.id] = w.prev.meta.groups[job.id] ?? {};
          for (const l of j.all) {
            const e = tileEntry(w.prev, job.id, tileItemKey(l));
            if (!e) continue;
            const [o, n] = add(e.body);
            meta.items[`${job.id}|${tileItemKey(l)}`] = [o, n, e.fetchedAt];
          }
          continue;
        }
        meta.queries[job.id] = queryId(job.endpoint, j.shared);
        const groups: Record<string, string> = {};
        const prevGroups = w.calibrate ? {} : (w.prev?.meta.groups[job.id] ?? {});
        const fetched = new Map(j.fetch.map((l) => [tileItemKey(l), got.get(`${w.tile}|${tileItemKey(l)}`)!]));
        // Distinct answers by fingerprint, in fetch order: the first spot of each is the one fetched.
        const byPrint = new Map<string, string>(); // fingerprint → itemKey
        const where = new Map<string, [number, number]>(); // itemKey → bytes
        for (const [key, o] of fetched) {
          const body = JSON.stringify(o);
          const fp = fingerprint(o, body, job.dailyMatters);
          const rep = byPrint.get(fp);
          // Spots fetched on their own last time stay apart until the next calibration; new
          // spots (or ones whose group lost its fetched spot) join a group only on an exact match.
          const wasOwn = !w.calibrate && !(key in prevGroups) && !isNew(key, w.prev, job.id);
          if (rep !== undefined && !wasOwn) {
            groups[key] = rep;
            where.set(key, where.get(rep)!);
            continue;
          }
          if (rep === undefined) byPrint.set(fp, key);
          where.set(key, add(body));
        }
        for (const l of j.all) {
          const key = tileItemKey(l);
          if (!where.has(key)) {
            const rep = prevGroups[key];
            groups[key] = rep;
            where.set(key, where.get(rep)!);
          }
          const [o, n] = where.get(key)!;
          meta.items[`${job.id}|${key}`] = [o, n, now];
        }
        meta.groups[job.id] = groups;
      }
      await deps.store.put(tileKvKey(w.tile), encodeScanTile({ meta, bodies: parts.join("") }));
    }),
  );
  deps.log?.({ kind: "scan_slice", ...report, calls: Math.round(report.calls * 10) / 10 });
  return report;
}

/** A spot the previous value of the tile didn't hold for this job (new in the catalogue). */
function isNew(key: string, prev: Tile | undefined, job: string): boolean {
  return !prev?.meta.items[`${job}|${key}`];
}

// MARK: cron entry

export interface CronDeps extends ScanDeps {
  catalogUrl: string;
  countries?: Set<string>;
  slowCountries?: Set<string>;
  waves: boolean;
}

/** One cron invocation: minute 0 refreshes the plan, the others scan their slice. */
export async function runScheduled(scheduledTime: number, deps: CronDeps): Promise<SliceReport | "plan" | "idle"> {
  const slice = Math.floor(new Date(scheduledTime).getUTCMinutes() / SLICE_MINUTES);
  if (slice === 0) {
    const res = await deps.fetch(deps.catalogUrl, { headers: { Accept: "application/json" } });
    if (!res.ok) throw new Error(`catalogue HTTP ${res.status}`);
    const plan = JSON.stringify(buildPlan((await res.json()) as { spots?: CatalogSpot[] }, deps.countries, deps.slowCountries));
    if ((await deps.store.get(PLAN_KEY)) !== plan) await deps.store.put(PLAN_KEY, plan);
    deps.log?.({ kind: "scan_plan", tiles: Object.keys((JSON.parse(plan) as Plan).tiles).length });
    return "plan";
  }
  const text = await deps.store.get(PLAN_KEY);
  if (!text) return "idle";
  return runSlice(JSON.parse(text) as Plan, slice, deps, scanJobs(deps.waves));
}

// MARK: reading

/** Tile values kept in an isolate's memory before KV is asked again. */
const TILE_MEMO_MS = 5 * 60_000;
const TILE_MEMO_MAX = 24;
const PLAN_MEMO_MS = 10 * 60_000;
/** KV reads one search may spend (each is a subrequest; a 100-spot search touches ~4–12 tiles, the rest go to the caches). */
export const SCAN_READS_PER_REQUEST = 14;

/** Reads scanned answers for the forecast route; one per isolate. */
export class ScanReader {
  private tiles = new Map<string, { tile?: Tile; readAt: number }>();
  private plan?: { spots: Set<string>; readAt: number };

  constructor(private store: ScanStore) {}

  private async scanned(now: number): Promise<Set<string>> {
    if (this.plan && now - this.plan.readAt < PLAN_MEMO_MS) return this.plan.spots;
    const spots = new Set<string>();
    try {
      const text = await this.store.get(PLAN_KEY);
      const plan = text ? (JSON.parse(text) as Plan) : undefined;
      for (const list of Object.values(plan?.tiles ?? {})) for (const s of list) spots.add(`${s.lat.toFixed(4)},${s.lon.toFixed(4)}`);
    } catch {
      // no plan: nothing scanned
    }
    this.plan = { spots, readAt: now };
    return spots;
  }

  private async tile(name: string, now: number): Promise<Tile | undefined> {
    const m = this.tiles.get(name);
    if (m && now - m.readAt < TILE_MEMO_MS) return m.tile;
    let tile: Tile | undefined;
    try {
      tile = decodeScanTile(await this.store.get(tileKvKey(name)));
    } catch {
      tile = undefined;
    }
    this.tiles.delete(name);
    this.tiles.set(name, { tile, readAt: now });
    while (this.tiles.size > TILE_MEMO_MAX) this.tiles.delete(this.tiles.keys().next().value!);
    return tile;
  }

  /** Fresh scanned answers for these locations of one request, by tileItemKey. */
  async lookup(endpoint: Endpoint, shared: [string, string][], locs: Location[], now: number): Promise<Map<string, CachedEntry>> {
    const out = new Map<string, CachedEntry>();
    if (endpoint === "archive" || locs.length === 0) return out;
    const spots = await this.scanned(now);
    const byTile = new Map<string, Location[]>();
    for (const l of locs) {
      if (!spots.has(`${l.lat},${l.lon}`)) continue;
      const t = tileOf(l);
      byTile.set(t, [...(byTile.get(t) ?? []), l]);
    }
    const query = queryId(endpoint, shared);
    await Promise.all(
      [...byTile].slice(0, SCAN_READS_PER_REQUEST).map(async ([name, ls]) => {
        const tile = await this.tile(name, now);
        const job = tile && Object.entries(tile.meta.queries).find(([, q]) => q === query)?.[0];
        if (!tile || !job) return;
        for (const l of ls) {
          const e = tileEntry(tile, job, tileItemKey(l));
          if (e && now >= e.fetchedAt && now - e.fetchedAt < (tile.meta.maxAgeS ?? SCAN_MAX_AGE_S) * 1000) out.set(tileItemKey(l), e);
        }
      }),
    );
    return out;
  }
}
