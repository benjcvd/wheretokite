// Open-Meteo proxy with a per-location shared cache.
//
// A request for N locations is split into N cached locations, so two users whose searches
// overlap on 290 of 300 spots share 290 of them. Only the missing locations go upstream, in as
// few multi-location requests as possible (<= UPSTREAM_CHUNK each), and the response is
// reassembled in the caller's order with exactly Open-Meteo's shape.
//
// Two tiers: the instance's memory holds one entry per location; the shared Cache API holds one
// entry per TILE_DEG square ("tile") with every location of that square inside. Each Cache API
// call is a subrequest (50 per request on the free plan), so one per location could never cover
// a 100-spot search; one per tile does: a search within 400 km touches about 4 to 12 tiles.

import { type Cache, type CachedEntry, apiError, ApiError, json, readLimited } from "./util";

export type Endpoint = "forecast" | "archive" | "marine";

export interface EndpointConfig {
  free: string;
  customer: string;
  /** Seconds a location stays cached. */
  ttl: number;
}

export const ENDPOINTS: Record<Endpoint, EndpointConfig> = {
  // Open-Meteo refreshes its forecasts as model runs land (some every hour), so never keep
  // a forecast longer than an hour.
  forecast: {
    free: "https://api.open-meteo.com/v1/forecast",
    customer: "https://customer-api.open-meteo.com/v1/forecast",
    ttl: 3600,
  },
  marine: {
    free: "https://marine-api.open-meteo.com/v1/marine",
    customer: "https://customer-marine-api.open-meteo.com/v1/marine",
    ttl: 3600,
  },
  // What the models forecast for past days: doesn't change, a day is plenty.
  archive: {
    free: "https://historical-forecast-api.open-meteo.com/v1/forecast",
    customer: "https://customer-historical-forecast-api.open-meteo.com/v1/forecast",
    ttl: 86400,
  },
};

/** The app sends at most 100 spots per request (`OpenMeteoProvider.batchSize`). */
export const MAX_LOCATIONS = 150;
export const UPSTREAM_CHUNK = 100;
/** Missed locations per rate-limit unit: the per-IP limit counts what goes to Open-Meteo. */
export const LIMIT_UNIT_LOCATIONS = 50;
/** Bump to invalidate every cached location after a format change. */
const CACHE_VERSION = "2";
/** Side of a shared-cache tile, in degrees of latitude and longitude. */
export const TILE_DEG = 2;

/** Parameters that carry one value per location (comma lists aligned with the coordinates). */
const PER_LOCATION = ["elevation", "timezone"] as const;
/** Never forwarded from the client: the key is the server's. */
const DROPPED = new Set(["apikey", "latitude", "longitude"]);

export interface Location {
  /** Rounded to 4 decimals, as sent upstream and used in the cache key. */
  lat: string;
  lon: string;
  /** Per-location parameters (elevation, timezone) for this location, sorted by name. */
  extra: [string, string][];
}

export interface ParsedRequest {
  endpoint: Endpoint;
  /** Parameters shared by all locations, normalized and sorted by name. */
  shared: [string, string][];
  locations: Location[];
}

const NUMBER = /^[+-]?(\d+(\.\d*)?|\.\d+)$/;

function round4(value: string, name: string, limit: number): string {
  if (!NUMBER.test(value)) throw new ApiError(400, `Parameter '${name}' must be a number, got '${value}'`);
  const n = Number(value);
  if (!Number.isFinite(n) || Math.abs(n) > limit) {
    throw new ApiError(400, `Parameter '${name}' must be between -${limit} and ${limit}, got '${value}'`);
  }
  const s = n.toFixed(4);
  return s === "-0.0000" ? "0.0000" : s;
}

function splitList(value: string): string[] {
  return value.split(",").map((v) => v.trim());
}

/**
 * Normalizes Open-Meteo parameters: repeated keys are merged into one comma list, list items
 * are trimmed, empty values dropped, keys sorted. List order is kept (it is the order of the
 * keys in the response).
 */
export function parseParams(params: URLSearchParams, endpoint: Endpoint): ParsedRequest {
  const merged = new Map<string, string[]>();
  for (const [rawKey, rawValue] of params) {
    const key = rawKey.trim();
    if (!key) continue;
    // Empty coordinates are kept so that "1,,2" is reported, not silently shifted.
    const coord = key === "latitude" || key === "longitude";
    const items = splitList(rawValue).filter((v) => coord || v !== "");
    if (items.length === 0) continue;
    merged.set(key, [...(merged.get(key) ?? []), ...items]);
  }

  const format = merged.get("format");
  if (format && !(format.length === 1 && format[0] === "json")) {
    throw new ApiError(400, "Only format=json is supported");
  }

  const lats = merged.get("latitude") ?? [];
  const lons = merged.get("longitude") ?? [];
  if (lats.length === 0 || lons.length === 0) {
    throw new ApiError(400, "Parameter 'latitude' and 'longitude' are required");
  }
  if (lats.length !== lons.length) {
    throw new ApiError(400, "Parameter 'latitude' and 'longitude' must have the same number of elements");
  }
  const n = lats.length;
  if (n > MAX_LOCATIONS) {
    throw new ApiError(400, `At most ${MAX_LOCATIONS} locations per request, got ${n}`);
  }

  const perLocation = new Map<string, string[]>();
  for (const name of PER_LOCATION) {
    const values = merged.get(name);
    if (!values) continue;
    if (values.length === n) perLocation.set(name, values);
    else if (values.length === 1 && name === "timezone") perLocation.set(name, Array(n).fill(values[0]));
    else throw new ApiError(400, `Parameter '${name}' must have the same number of elements as coordinates`);
  }

  const locations: Location[] = lats.map((lat, i) => ({
    lat: round4(lat, "latitude", 90),
    lon: round4(lons[i], "longitude", 180),
    extra: [...perLocation.entries()].map(([k, v]) => [k, v[i]] as [string, string]).sort(byKey),
  }));

  const shared = [...merged.entries()]
    .filter(([k]) => !DROPPED.has(k) && !perLocation.has(k) && k !== "format")
    .map(([k, v]) => [k, v.join(",")] as [string, string])
    .sort(byKey);

  return { endpoint, shared, locations };
}

// What the app and the CLI send (KiteCore `Forecast.swift`, `Confidence.swift`), nothing more:
// every other parameter costs Open-Meteo calls nobody here needs. A new variable or model in
// the app needs this list (and a server deploy) first; older app versions keep working.
// temperature_2m: the Météo-France request only, for the spot page (WHE-563).
const FORECAST_HOURLY = ["wind_speed_10m", "wind_gusts_10m", "wind_direction_10m", "weather_code", "cape", "precipitation", "temperature_2m"];
const MODELS = ["best_match", "meteofrance_seamless", "ecmwf_ifs", "ecmwf_ifs025", "gfs_seamless", "icon_seamless"];

type Rule = { oneOf: string[]; list?: boolean } | "date";

const FORECAST_RULES: Record<string, Rule> = {
  hourly: { oneOf: FORECAST_HOURLY, list: true },
  daily: { oneOf: ["sunrise", "sunset"], list: true },
  wind_speed_unit: { oneOf: ["kn"] },
  models: { oneOf: MODELS, list: true },
  cell_selection: { oneOf: ["land", "sea", "nearest"] },
  start_date: "date",
  end_date: "date",
};

const RULES: Record<Endpoint, Record<string, Rule>> = {
  forecast: FORECAST_RULES,
  archive: FORECAST_RULES,
  // Tides, and wave height for the flat / wavy choice (WHE-221): two separate app requests.
  // Water temperature rides with the wave height (WHE-563).
  marine: { hourly: { oneOf: ["sea_level_height_msl", "wave_height", "sea_surface_temperature"], list: true }, start_date: "date", end_date: "date" },
};

/** Days a request may span (end - start), and how far ahead it may reach: Open-Meteo's 16. */
export const MAX_SPAN_DAYS = 16;
/** Forecast and marine may start a little in the past: riders west of UTC are a day behind. */
const FORECAST_PAST_DAYS = 3;
/** The historical forecast archive starts in 2021 for the models the app reads. */
const ARCHIVE_FIRST_DAY = "2021-01-01";

const DAY = /^\d{4}-\d{2}-\d{2}$/;

function dayNumber(value: string, name: string): number {
  const t = DAY.test(value) ? Date.parse(`${value}T00:00:00Z`) : NaN;
  if (!Number.isFinite(t) || new Date(t).toISOString().slice(0, 10) !== value) {
    throw new ApiError(400, `Parameter '${name}' must be a date (yyyy-mm-dd), got '${value}'`);
  }
  return Math.round(t / 86_400_000);
}

/**
 * Refuses anything the app and CLI never send: unknown parameters or values, missing dates,
 * date ranges longer than 16 days or outside what the endpoint serves. `now` gives today (UTC).
 */
export function checkAllowed(req: ParsedRequest, now: number): void {
  const rules = RULES[req.endpoint];
  const values = new Map(req.shared);
  for (const [name, value] of req.shared) {
    const rule = rules[name];
    if (!rule) throw new ApiError(400, `Parameter '${name}' is not supported`);
    if (rule === "date") continue;
    const items = rule.list ? splitList(value) : [value];
    const wrong = items.find((v) => !rule.oneOf.includes(v));
    if (wrong !== undefined) throw new ApiError(400, `Value '${wrong}' is not supported for '${name}'`);
  }
  for (const loc of req.locations) {
    for (const [name, value] of loc.extra) {
      if (name !== "timezone") throw new ApiError(400, `Parameter '${name}' is not supported`);
      if (value !== "auto") throw new ApiError(400, `Value '${value}' is not supported for 'timezone'`);
    }
  }
  for (const name of ["hourly", "start_date", "end_date"]) {
    if (!values.has(name)) throw new ApiError(400, `Parameter '${name}' is required`);
  }
  const start = dayNumber(values.get("start_date")!, "start_date");
  const end = dayNumber(values.get("end_date")!, "end_date");
  const today = Math.floor(now / 86_400_000);
  const first = req.endpoint === "archive" ? dayNumber(ARCHIVE_FIRST_DAY, "") : today - FORECAST_PAST_DAYS;
  if (end < start) throw new ApiError(400, "Parameter 'end_date' must not be before 'start_date'");
  if (end - start > MAX_SPAN_DAYS) throw new ApiError(400, `At most ${MAX_SPAN_DAYS} days per request`);
  if (start < first || end > today + MAX_SPAN_DAYS) {
    throw new ApiError(400, "Parameter 'start_date' or 'end_date' is out of the allowed range");
  }
}

function byKey(a: [string, string], b: [string, string]): number {
  return a[0] < b[0] ? -1 : a[0] > b[0] ? 1 : 0;
}

/**
 * Synthetic URL under which one location's response is cached. It lives under the Worker's own
 * origin (the Cache API is per zone) in a path no route serves.
 */
export function cacheKey(origin: string, req: ParsedRequest, loc: Location): string {
  const q = new URLSearchParams(req.shared);
  for (const [k, v] of loc.extra) q.append(k, v);
  q.append("latitude", loc.lat);
  q.append("longitude", loc.lon);
  return `${origin}/__cache/v${CACHE_VERSION}/${req.endpoint}?${q.toString()}`;
}

/** The shared-cache tile a location falls in. */
export function tileOf(loc: Location): string {
  return `${Math.floor(Number(loc.lat) / TILE_DEG)}_${Math.floor(Number(loc.lon) / TILE_DEG)}`;
}

/** URL of one tile's shared-cache entry: same parameters as the request, one square of the map. */
export function tileKey(origin: string, req: ParsedRequest, tile: string): string {
  const q = new URLSearchParams(req.shared);
  return `${origin}/__cache/v${CACHE_VERSION}/${req.endpoint}/tile/${tile}?${q.toString()}`;
}

/** What tells two locations of one tile apart (coordinates and per-location parameters). */
export function tileItemKey(loc: Location): string {
  return [`${loc.lat},${loc.lon}`, ...loc.extra.map(([k, v]) => `${k}=${v}`)].join("&");
}

/**
 * A tile's body: one JSON header line [[item key, fetchedAt, body length], ...], then the bodies
 * one after the other. Reading it parses only the header and slices the bodies out: no parse of
 * the forecasts themselves (CPU time is short on the free plan).
 */
export function encodeTile(items: Map<string, CachedEntry>): string {
  const list = [...items];
  const header = JSON.stringify(list.map(([k, e]) => [k, e.fetchedAt, e.body.length]));
  return `${header}\n${list.map(([, e]) => e.body).join("")}`;
}

/** The tile's locations, or an empty map if the body isn't a tile (old format, damaged). */
export function decodeTile(body: string): Map<string, CachedEntry> {
  const out = new Map<string, CachedEntry>();
  const nl = body.indexOf("\n");
  if (nl < 0) return out;
  let header: unknown;
  try {
    header = JSON.parse(body.slice(0, nl));
  } catch {
    return out;
  }
  if (!Array.isArray(header)) return out;
  let offset = nl + 1;
  for (const item of header) {
    if (!Array.isArray(item) || typeof item[0] !== "string" || typeof item[1] !== "number" || typeof item[2] !== "number") {
      return new Map();
    }
    out.set(item[0], { body: body.slice(offset, offset + item[2]), fetchedAt: item[1] });
    offset += item[2];
  }
  return offset === body.length ? out : new Map();
}

export function chunk<T>(items: T[], size: number): T[][] {
  const out: T[][] = [];
  for (let i = 0; i < items.length; i += size) out.push(items.slice(i, i + size));
  return out;
}

/** Form body of one upstream multi-location request. */
export function upstreamBody(shared: [string, string][], locs: Location[], apiKey?: string): string {
  const q = new URLSearchParams(shared);
  q.set("latitude", locs.map((l) => l.lat).join(","));
  q.set("longitude", locs.map((l) => l.lon).join(","));
  for (const [name] of locs[0]?.extra ?? []) {
    q.set(name, locs.map((l) => l.extra.find(([k]) => k === name)![1]).join(","));
  }
  if (apiKey) q.set("apikey", apiKey);
  return q.toString();
}

/**
 * Splits an upstream response into one object per location. `location_id` (Open-Meteo's index
 * within that upstream request) is removed: it is re-added for the caller's order.
 */
export function splitUpstreamObjects(body: unknown, expected: number): Record<string, unknown>[] {
  const items = expected === 1 && !Array.isArray(body) ? [body] : body;
  if (!Array.isArray(items) || items.length !== expected) {
    throw new ApiError(502, `Upstream returned ${Array.isArray(items) ? items.length : "no"} locations, expected ${expected}`);
  }
  return items.map((item) => {
    if (item === null || typeof item !== "object" || Array.isArray(item)) {
      throw new ApiError(502, "Upstream returned an unexpected location entry");
    }
    const { location_id: _ignored, ...rest } = item as Record<string, unknown>;
    return rest;
  });
}

/** Same as `splitUpstreamObjects`, one JSON string per location. */
export function splitUpstream(body: unknown, expected: number): string[] {
  return splitUpstreamObjects(body, expected).map((o) => JSON.stringify(o));
}

/**
 * Open-Meteo's shape: one location -> the object; several -> an array where every element but
 * the first carries `location_id` = its index.
 */
export function reassemble(items: string[]): string {
  if (items.length === 1) return items[0];
  return `[${items
    .map((s, i) => {
      if (i === 0) return s;
      const o = JSON.parse(s) as Record<string, unknown>;
      o.location_id = i;
      return JSON.stringify(o);
    })
    .join(",")}]`;
}

export interface ForecastDeps {
  cache: Cache;
  fetch: typeof fetch;
  now: () => number;
  apiKey?: string;
  /** Background work that must outlive the response (ctx.waitUntil in the Worker). */
  waitUntil: (p: Promise<unknown>) => void;
  upstreamTimeoutMs?: number;
  /**
   * Per-IP limit on what goes upstream: takes one unit, false once the caller is over the
   * limit. Called once per LIMIT_UNIT_LOCATIONS missed locations (cache hits are free).
   */
  limit?: () => Promise<boolean>;
  /** Called when Open-Meteo answers 429 (quota or rate limit hit), with its error text. */
  onQuota?: (reason: string) => void;
  /** Answers of the scheduled scan (WHE-303), read before the shared cache. */
  scan?: { lookup(endpoint: Endpoint, shared: [string, string][], locs: Location[], now: number): Promise<Map<string, CachedEntry>> };
  /** How long a scanned answer is served (seconds). */
  scanMaxAge?: number;
}

/** Reads GET query or POST form body (query string parameters are merged in). */
export async function readParams(request: Request, maxBytes: number): Promise<URLSearchParams> {
  const params = new URLSearchParams(new URL(request.url).search);
  if (request.method === "POST") {
    const type = request.headers.get("content-type") ?? "";
    if (type && !type.toLowerCase().startsWith("application/x-www-form-urlencoded")) {
      throw new ApiError(415, "POST body must be application/x-www-form-urlencoded");
    }
    const body = new TextDecoder().decode(await readLimited(request, maxBytes));
    for (const [k, v] of new URLSearchParams(body)) params.append(k, v);
  }
  return params;
}

export async function handleForecast(
  request: Request,
  endpoint: Endpoint,
  deps: ForecastDeps,
): Promise<Response> {
  const config = ENDPOINTS[endpoint];
  const parsed = parseParams(await readParams(request, 64 * 1024), endpoint);
  const now = deps.now();
  checkAllowed(parsed, now);
  const origin = new URL(request.url).origin;
  const keys = parsed.locations.map((loc) => cacheKey(origin, parsed, loc));

  const fresh = (e: CachedEntry | undefined): e is CachedEntry =>
    e !== undefined && now - e.fetchedAt < config.ttl * 1000 && now >= e.fetchedAt;

  // 1. Memory lookups (identical locations in one request are looked up once).
  const unique = [...new Set(keys)];
  const locOf = new Map(unique.map((k) => [k, parsed.locations[keys.indexOf(k)]]));
  const found = new Map<string, CachedEntry>();
  for (const key of unique) {
    const entry = deps.cache.getLocal(key);
    if (fresh(entry)) found.set(key, entry);
  }

  // 1b. The scheduled scan (WHE-303): whole countries fetched every 3 h, for everyone.
  const fromScan = new Set<string>();
  if (deps.scan) {
    const want = unique.filter((k) => !found.has(k));
    const got = await deps.scan.lookup(endpoint, parsed.shared, want.map((k) => locOf.get(k)!), now);
    for (const key of want) {
      const e = got.get(tileItemKey(locOf.get(key)!));
      if (!e) continue;
      found.set(key, e);
      fromScan.add(key);
    }
  }

  // 2. Shared-cache lookups, one per tile that still misses a location (in parallel). What the
  // tile held is kept so the store in step 4 adds to it rather than replacing it.
  const byTile = new Map<string, string[]>();
  for (const key of unique) {
    const tile = tileOf(locOf.get(key)!);
    byTile.set(tile, [...(byTile.get(tile) ?? []), key]);
  }
  const tileHeld = new Map<string, Map<string, CachedEntry>>();
  await Promise.all(
    [...byTile].filter(([, ks]) => ks.some((k) => !found.has(k))).map(async ([tile, ks]) => {
      const entry = await deps.cache.getShared(tileKey(origin, parsed, tile));
      if (!entry) return;
      const held = decodeTile(entry.body);
      for (const [item, e] of held) if (!fresh(e)) held.delete(item);
      tileHeld.set(tile, held);
      for (const key of ks) {
        const e = held.get(tileItemKey(locOf.get(key)!));
        if (!e || found.has(key)) continue;
        found.set(key, e);
        deps.cache.putLocal(key, e, config.ttl);
      }
    }),
  );

  // 3. Missing locations upstream, <= UPSTREAM_CHUNK per request, chunks in parallel.
  const missing = unique.filter((k) => !found.has(k));
  if (deps.limit && missing.length > 0) {
    // Sequential, at most 3 calls (150 locations): each may count as a subrequest.
    for (let units = Math.ceil(missing.length / LIMIT_UNIT_LOCATIONS); units > 0; units--) {
      if (!(await deps.limit())) {
        const res = apiError(429, "Too many requests");
        res.headers.set("Retry-After", "60");
        return res;
      }
    }
  }
  const chunks = chunk(missing.map((key) => ({ loc: locOf.get(key)!, key })), UPSTREAM_CHUNK);
  const results = await Promise.all(
    chunks.map((c) => fetchUpstream(config, parsed.shared, c.map((x) => x.loc), deps)),
  );
  const failed = results.find((r): r is Response => r instanceof Response);
  if (failed) return failed;
  chunks.forEach((c, ci) => {
    const bodies = results[ci] as string[];
    c.forEach(({ key }, i) => {
      const entry = { body: bodies[i], fetchedAt: now };
      found.set(key, entry);
      deps.cache.putLocal(key, entry, config.ttl);
    });
  });

  // 4. Store each tile that gained a location: what it held + every location of this request
  // in it (fetched now or found in memory). Concurrent requests may overwrite each other's
  // additions: the cache is then just less full, never wrong (each location keeps its fetchedAt).
  const fetched = new Set(missing);
  for (const [tile, ks] of byTile) {
    if (!ks.some((k) => fetched.has(k))) continue;
    const items = new Map(tileHeld.get(tile));
    for (const key of ks) items.set(tileItemKey(locOf.get(key)!), found.get(key)!);
    deps.waitUntil(deps.cache.putShared(tileKey(origin, parsed, tile), { body: encodeTile(items), fetchedAt: now }, config.ttl));
  }

  // 3. Reassemble in the caller's order.
  const items = keys.map((k) => found.get(k)!.body);
  const hits = keys.filter((k) => !fetched.has(k)).length;
  const lifetime = (k: string) => (fromScan.has(k) ? (deps.scanMaxAge ?? config.ttl) : config.ttl);
  const maxAge = Math.max(0, Math.floor(Math.min(...keys.map((k) => lifetime(k) - (now - found.get(k)!.fetchedAt) / 1000))));
  return new Response(reassemble(items), {
    headers: {
      "Content-Type": "application/json; charset=utf-8",
      "Cache-Control": `public, max-age=${maxAge}`,
      "X-Cache": hits === keys.length ? "HIT" : hits === 0 ? "MISS" : "PARTIAL",
      "X-Cache-Hits": `${hits}/${keys.length}`,
      "X-Scan-Hits": `${keys.filter((k) => fromScan.has(k)).length}/${keys.length}`,
    },
  });
}

/** Open-Meteo's `reason` from an error body, or the start of the raw text. */
export function upstreamReason(text: string): string {
  try {
    const reason = (JSON.parse(text) as { reason?: unknown }).reason;
    if (typeof reason === "string") return reason.slice(0, 300);
  } catch {
    // not JSON
  }
  return text.slice(0, 300);
}

/** One upstream request: the per-location JSON strings, or an error Response to pass through. */
async function fetchUpstream(
  config: EndpointConfig,
  shared: [string, string][],
  locs: Location[],
  deps: ForecastDeps,
): Promise<string[] | Response> {
  const r = await fetchUpstreamObjects(config, shared, locs, deps);
  return r instanceof Response ? r : r.map((o) => JSON.stringify(o));
}

export type UpstreamDeps = Pick<ForecastDeps, "fetch" | "apiKey" | "upstreamTimeoutMs" | "onQuota">;

/** One upstream request: one object per location, or an error Response to pass through. */
export async function fetchUpstreamObjects(
  config: EndpointConfig,
  shared: [string, string][],
  locs: Location[],
  deps: UpstreamDeps,
): Promise<Record<string, unknown>[] | Response> {
  const url = deps.apiKey ? config.customer : config.free;
  let res: Response;
  try {
    res = await deps.fetch(url, {
      method: "POST",
      headers: { "Content-Type": "application/x-www-form-urlencoded", Accept: "application/json" },
      body: upstreamBody(shared, locs, deps.apiKey),
      signal: AbortSignal.timeout(deps.upstreamTimeoutMs ?? 25_000),
    });
  } catch (e) {
    const timeout = e instanceof Error && (e.name === "TimeoutError" || e.name === "AbortError");
    return apiError(timeout ? 504 : 502, timeout ? "Upstream timeout" : "Upstream unreachable");
  }
  const text = await res.text();
  if (!res.ok) {
    if (res.status === 429) deps.onQuota?.(upstreamReason(text));
    // Open-Meteo errors are {"error":true,"reason":...}: pass them through as they are.
    return new Response(text, {
      status: res.status,
      headers: {
        "Content-Type": res.headers.get("content-type") ?? "application/json; charset=utf-8",
        "Cache-Control": "no-store",
        "X-Cache": "MISS",
      },
    });
  }
  try {
    return splitUpstreamObjects(JSON.parse(text), locs.length);
  } catch (e) {
    if (e instanceof ApiError) return json({ error: true, reason: e.message }, e.status);
    return apiError(502, "Upstream returned invalid JSON");
  }
}
