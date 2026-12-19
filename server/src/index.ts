// WhereToKite API (Cloudflare Worker). See ../README.md.

import { DEFAULT_CATALOG_URL, handleCatalog } from "./catalog";
import { type ConfigEnv, handleConfig } from "./config";
import { runScheduled, SCAN_MAX_AGE_S, SCAN_READS_PER_REQUEST, ScanReader, type ScanStore } from "./scan";
import { type Endpoint, handleForecast } from "./forecast";
import { handleIngest, type IngestKind } from "./ingest";
import { type AttestConfig, checkReportAttestation, DEFAULT_APP_ATTEST_APP_ID, APPLE_APP_ATTEST_ROOT_PEM, pemToDer } from "./attest";
import { buildIssue, fileQuotaAlert, fileReportIssue } from "./github";
import { type PageEnv, privacyPage, supportPage } from "./pages";
import { ApiError, apiError, type Cache, json, TieredCache } from "./util";

export interface Env extends PageEnv, ConfigEnv {
  /** Paid Open-Meteo key (secret). Unset = free endpoints. */
  OPEN_METEO_API_KEY?: string;
  /** Override the spot catalogue source. */
  CATALOG_URL?: string;
  /** Optional Rate Limiting binding for the POST intake endpoints. */
  INGEST_LIMITER?: RateLimiter;
  /** Stricter per-IP limit for POST /v1/report (each report becomes a public issue). */
  REPORT_LIMITER?: RateLimiter;
  /** Ceiling on report issues filed per rolling 24 h, all users together (default 15). */
  REPORT_ISSUES_PER_DAY?: string;
  /** Of those, how many may come from copies without App Attest (default 5; "0" = none). */
  REPORT_UNVERIFIED_PER_DAY?: string;
  /** Optional Rate Limiting binding for the forecast routes (counts upstream locations). */
  FORECAST_LIMITER?: RateLimiter;
  /** Fine-grained GitHub token (Issues: read & write) to file reports as issues (secret). */
  GITHUB_TOKEN?: string;
  /** "owner/repo" for report issues (default benjcvd/wheretokite). */
  GITHUB_REPO?: string;
  /** KV namespace of the scheduled forecast scan (WHE-303). Unbound = no scan, all on demand. */
  SCAN?: ScanStore;
  /** Countries the scan covers (default: scan.ts SCAN_COUNTRIES; each adds ~2 Open-Meteo calls a spot a scan). */
  SCAN_COUNTRIES?: string;
  /** Of those, scanned every 6 h instead of 3 h (default: scan.ts SLOW_COUNTRIES; "" = none). */
  SCAN_SLOW_COUNTRIES?: string;
  /** "1" = the scan fetches wave height too (default: on demand, WHE-286). */
  SCAN_WAVES?: string;
}

export interface RateLimiter {
  limit(options: { key: string }): Promise<{ success: boolean }>;
}

export interface Deps {
  cache: Cache;
  fetch: typeof fetch;
  now: () => number;
  waitUntil: (p: Promise<unknown>) => void;
  /** App Attest settings for reports; tests swap in their own root. Default: Apple's root, this app. */
  appAttest?: Omit<AttestConfig, "now">;
  /** Reader of the scheduled scan (one per isolate); unset = no scan. */
  scan?: ScanReader;
}

let appleRoot: Uint8Array | undefined;
const defaultAppAttest = (): Omit<AttestConfig, "now"> => ({
  appId: DEFAULT_APP_ATTEST_APP_ID,
  rootDer: (appleRoot ??= pemToDer(APPLE_APP_ATTEST_ROOT_PEM)),
});

const FORECAST_ROUTES: Record<string, Endpoint> = {
  "/v1/forecast": "forecast",
  "/v1/archive": "archive",
  "/v1/marine": "marine",
};

const INGEST_ROUTES: Record<string, IngestKind> = {
  "/v1/diagnostics": "diagnostics",
  "/v1/feedback": "feedback",
  "/v1/report": "report",
};

// UTC day (days since epoch) this isolate last tried a quota alert: one GitHub check per
// isolate per day at most, however many 429s come in. Other isolates find today's issue.
let quotaAlertDay = -1;

/** Tests only: forget that a quota alert was tried today. */
export function resetQuotaAlert(): void {
  quotaAlertDay = -1;
}

function onUpstreamQuota(reason: string, env: Env, deps: Deps): void {
  console.warn(JSON.stringify({ kind: "upstream_quota", reason }));
  const day = Math.floor(deps.now() / 86_400_000);
  if (day === quotaAlertDay) return;
  quotaAlertDay = day;
  deps.waitUntil(
    fileQuotaAlert(reason, env, deps.fetch, deps.now()).then((url) => {
      if (url) console.log(JSON.stringify({ kind: "github_issue", url }));
    }),
  );
}

function methodNotAllowed(allow: string): Response {
  const res = apiError(405, "Method not allowed");
  res.headers.set("Allow", allow);
  return res;
}

export async function handle(request: Request, env: Env, deps: Deps): Promise<Response> {
  const path = new URL(request.url).pathname.replace(/\/+$/, "") || "/";
  try {
    const endpoint = FORECAST_ROUTES[path];
    if (endpoint) {
      if (request.method !== "GET" && request.method !== "POST") return methodNotAllowed("GET, POST");
      const limiter = env.FORECAST_LIMITER;
      // The IP is only the rate-limit key: it is never logged or stored. One key for the three
      // routes: a search uses forecast, marine and archive together.
      const key = `forecast:${request.headers.get("cf-connecting-ip") ?? "unknown"}`;
      return await handleForecast(request, endpoint, {
        ...deps,
        apiKey: env.OPEN_METEO_API_KEY || undefined,
        limit: limiter ? async () => (await limiter.limit({ key })).success : undefined,
        onQuota: (reason) => onUpstreamQuota(reason, env, deps),
        scan: deps.scan,
        scanMaxAge: SCAN_MAX_AGE_S,
      });
    }
    const kind = INGEST_ROUTES[path];
    if (kind) {
      if (request.method !== "POST") return methodNotAllowed("POST");
      // The IP is only the rate-limit key: it is never logged or stored.
      const ip = request.headers.get("cf-connecting-ip") ?? "unknown";
      for (const limiter of [env.INGEST_LIMITER, kind === "report" ? env.REPORT_LIMITER : undefined]) {
        if (limiter && !(await limiter.limit({ key: `${kind}:${ip}` })).success) {
          return apiError(429, "Too many requests");
        }
      }
      const after = kind === "report"
        ? async (payload: Record<string, unknown>, country: string | undefined, body: Uint8Array) => {
            // Genuine copies of the app prove it with App Attest (WHE-291). A forged
            // attestation is only logged; none at all (older versions) gets a smaller share.
            const attest = await checkReportAttestation(request.headers, body, { ...(deps.appAttest ?? defaultAppAttest()), now: deps.now() });
            if (attest.status === "invalid") {
              console.log(JSON.stringify({ kind: "github_issue_skipped", reason: `attestation_${attest.reason}` }));
              return;
            }
            const verified = attest.status === "verified";
            const url = await fileReportIssue(buildIssue(payload, country, verified), env, deps.fetch, deps.now(), verified);
            if (url) console.log(JSON.stringify({ kind: "github_issue", url, verified }));
          }
        : undefined;
      return await handleIngest(request, kind, console.log, after);
    }
    if (path === "/v1/catalog") {
      if (request.method !== "GET" && request.method !== "HEAD") return methodNotAllowed("GET, HEAD");
      return await handleCatalog(request, { ...deps, catalogUrl: env.CATALOG_URL });
    }
    if (path === "/v1/config") {
      if (request.method !== "GET" && request.method !== "HEAD") return methodNotAllowed("GET, HEAD");
      return handleConfig(env);
    }
    if (path === "/privacy") return privacyPage(env);
    if (path === "/support" || path === "/") return supportPage(env);
    if (path === "/v1/health") return json({ ok: true }, 200, { "Cache-Control": "no-store" });
    return apiError(404, `Unknown endpoint ${path}`);
  } catch (e) {
    if (e instanceof ApiError) return apiError(e.status, e.message);
    console.error(JSON.stringify({ kind: "internal_error", path, error: String(e) }));
    return apiError(500, "Internal error");
  }
}

/**
 * Cache API calls allowed per request (subrequest limit 50 on the free plan), lookups and
 * stores apart so lookups never starve the stores (WHE-284). Forecasts use one call per
 * 2-degree tile, about 4 to 12 for a 100-spot search. With the scan on, KV takes up to
 * SCAN_READS_PER_REQUEST + 1 more: 15 + 13 + 13 + 2 upstream + 3 rate limit = 46.
 */
export const EDGE_BUDGET = { reads: 20, writes: 20 } as const;
export const EDGE_BUDGET_WITH_SCAN = { reads: 13, writes: 13 } as const;
const _budgetCheck: true = (SCAN_READS_PER_REQUEST + 1 + EDGE_BUDGET_WITH_SCAN.reads + EDGE_BUDGET_WITH_SCAN.writes + 5 <= 50) as true;
void _budgetCheck;

/** "FR, es" → {"FR", "ES"}; unset → undefined (the defaults in scan.ts); "" → none. */
function countrySet(value: string | undefined): Set<string> | undefined {
  return value === undefined ? undefined : new Set(value.split(",").map((c) => c.trim().toUpperCase()).filter(Boolean));
}

// One per isolate, so the in-memory tier is shared by all requests the isolate serves.
let cache: TieredCache | undefined;
let scanReader: ScanReader | undefined;

export default {
  async fetch(request: Request, env: Env, ctx: ExecutionContext): Promise<Response> {
    cache ??= new TieredCache(caches.default);
    if (env.SCAN) scanReader ??= new ScanReader(env.SCAN);
    // The Cache API does nothing on *.workers.dev, and each call costs one of the request's
    // subrequests (50 on the free plan): keep room for the upstream fetches (<= 2) and the
    // forecast rate limit (<= 3 calls).
    const onWorkersDev = new URL(request.url).hostname.endsWith(".workers.dev");
    const budget = onWorkersDev ? { reads: 0, writes: 0 } : env.SCAN ? EDGE_BUDGET_WITH_SCAN : EDGE_BUDGET;
    return handle(request, env, {
      cache: cache.forRequest(budget),
      fetch: (input, init) => fetch(input, init),
      now: Date.now,
      waitUntil: (p) => ctx.waitUntil(p.catch((e) => console.error(JSON.stringify({ kind: "cache_put_error", error: String(e) })))),
      scan: env.SCAN ? scanReader : undefined,
    });
  },

  // Scheduled forecast scan (WHE-303): crons in wrangler.toml, one slice per invocation.
  async scheduled(controller: ScheduledController, env: Env, ctx: ExecutionContext): Promise<void> {
    if (!env.SCAN) return;
    const store = env.SCAN;
    const deps = {
      store,
      fetch: (input: RequestInfo | URL, init?: RequestInit) => fetch(input, init),
      now: Date.now,
      apiKey: env.OPEN_METEO_API_KEY || undefined,
      catalogUrl: env.CATALOG_URL || DEFAULT_CATALOG_URL,
      waves: env.SCAN_WAVES === "1",
      countries: countrySet(env.SCAN_COUNTRIES),
      slowCountries: countrySet(env.SCAN_SLOW_COUNTRIES),
      log: (line: Record<string, unknown>) => console.log(JSON.stringify(line)),
      onQuota: (reason: string) => onUpstreamQuota(reason, env, { cache: cache ??= new TieredCache(undefined), fetch, now: Date.now, waitUntil: (p) => ctx.waitUntil(p) }),
    };
    ctx.waitUntil(
      runScheduled(controller.scheduledTime, deps).catch((e) => console.error(JSON.stringify({ kind: "scan_error", error: String(e) }))),
    );
  },
} satisfies ExportedHandler<Env>;
