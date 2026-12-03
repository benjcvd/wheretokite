// WhereToKite API (Cloudflare Worker). See ../README.md.

import { handleCatalog } from "./catalog";
import { type Endpoint, handleForecast } from "./forecast";
import { handleIngest, type IngestKind } from "./ingest";
import { type AttestConfig, checkReportAttestation, DEFAULT_APP_ATTEST_APP_ID, APPLE_APP_ATTEST_ROOT_PEM, pemToDer } from "./attest";
import { buildIssue, fileQuotaAlert, fileReportIssue } from "./github";
import { type PageEnv, privacyPage, supportPage } from "./pages";
import { ApiError, apiError, type Cache, json, TieredCache } from "./util";

export interface Env extends PageEnv {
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
 * 2-degree tile, about 4 to 12 for a 100-spot search.
 */
export const EDGE_BUDGET = { reads: 20, writes: 20 } as const;

// One per isolate, so the in-memory tier is shared by all requests the isolate serves.
let cache: TieredCache | undefined;

export default {
  async fetch(request: Request, env: Env, ctx: ExecutionContext): Promise<Response> {
    cache ??= new TieredCache(caches.default);
    // The Cache API does nothing on *.workers.dev, and each call costs one of the request's
    // subrequests (50 on the free plan): keep room for the upstream fetches (<= 2) and the
    // forecast rate limit (<= 3 calls).
    const onWorkersDev = new URL(request.url).hostname.endsWith(".workers.dev");
    return handle(request, env, {
      cache: cache.forRequest(onWorkersDev ? { reads: 0, writes: 0 } : EDGE_BUDGET),
      fetch: (input, init) => fetch(input, init),
      now: Date.now,
      waitUntil: (p) => ctx.waitUntil(p.catch((e) => console.error(JSON.stringify({ kind: "cache_put_error", error: String(e) })))),
    });
  },
} satisfies ExportedHandler<Env>;
