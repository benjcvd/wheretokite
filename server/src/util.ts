export class ApiError extends Error {
  constructor(
    public status: number,
    message: string,
  ) {
    super(message);
  }
}

export function json(body: unknown, status = 200, headers: Record<string, string> = {}): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json; charset=utf-8", ...headers },
  });
}

/** Open-Meteo's error shape. */
export function apiError(status: number, reason: string): Response {
  return json({ error: true, reason }, status, { "Cache-Control": "no-store" });
}

/** Reads a request body, refusing (413) anything over `maxBytes` without buffering it all. */
export async function readLimited(request: Request, maxBytes: number): Promise<Uint8Array> {
  const declared = Number(request.headers.get("content-length") ?? "NaN");
  if (Number.isFinite(declared) && declared > maxBytes) {
    throw new ApiError(413, `Body larger than ${maxBytes} bytes`);
  }
  if (!request.body) return new Uint8Array();
  const reader = request.body.getReader();
  const parts: Uint8Array[] = [];
  let size = 0;
  for (;;) {
    const { done, value } = await reader.read();
    if (done) break;
    size += value.byteLength;
    if (size > maxBytes) {
      await reader.cancel().catch(() => {});
      throw new ApiError(413, `Body larger than ${maxBytes} bytes`);
    }
    parts.push(value);
  }
  const out = new Uint8Array(size);
  let offset = 0;
  for (const p of parts) {
    out.set(p, offset);
    offset += p.byteLength;
  }
  return out;
}

export interface CachedEntry {
  body: string;
  /** Epoch milliseconds. */
  fetchedAt: number;
  etag?: string;
}

/** Key-value cache of response bodies (keys are URLs). */
export interface Cache {
  /** Memory tier, then the shared tier (remembered in memory when found there). */
  get(key: string): Promise<CachedEntry | undefined>;
  /** Both tiers. */
  put(key: string, entry: CachedEntry, ttlSeconds: number): Promise<void>;
  /** Memory tier only: free, no subrequest. */
  getLocal(key: string): CachedEntry | undefined;
  putLocal(key: string, entry: CachedEntry, ttlSeconds: number): void;
  /** Shared tier only, not remembered in memory (for large grouped entries). */
  getShared(key: string): Promise<CachedEntry | undefined>;
  putShared(key: string, entry: CachedEntry, ttlSeconds: number): Promise<void>;
}

/** Cache API calls one request may make, lookups and stores counted apart. */
export interface EdgeBudget {
  reads: number;
  writes: number;
}

/**
 * Two tiers: a small in-memory LRU per Worker instance (free, instant, but per isolate and lost
 * on eviction) in front of the Cloudflare Cache API (shared by every instance in a data centre).
 *
 * Note: the Cache API only works on a custom domain; on *.workers.dev it is a no-op, which
 * leaves only the in-memory tier.
 */
export class TieredCache implements Cache {
  private memory = new Map<string, CachedEntry & { expiresAt: number }>();
  /** Edge (Cache API) operations left for the current request; Infinity = no limit. */
  private budget: EdgeBudget = { reads: Infinity, writes: Infinity };

  constructor(
    private edge: globalThis.Cache | undefined,
    private maxEntries = 4000,
    private now: () => number = Date.now,
  ) {}

  /**
   * A view for one request that shares the memory tier but makes at most `budget.reads` lookups
   * and `budget.writes` stores in the Cache API: each call counts as a subrequest, and Workers
   * allow 50 per request on the free plan (1000 paid). Separate budgets, so lookups can never
   * starve the stores (WHE-284). Past a budget, lookups are misses and stores stay in memory.
   */
  forRequest(budget: EdgeBudget): TieredCache {
    const view = Object.create(this) as TieredCache;
    view.budget = { ...budget };
    return view;
  }

  private takeEdge(kind: keyof EdgeBudget): globalThis.Cache | undefined {
    if (!this.edge || this.budget[kind] <= 0) return undefined;
    this.budget[kind] -= 1;
    return this.edge;
  }

  getLocal(key: string): CachedEntry | undefined {
    const m = this.memory.get(key);
    if (!m) return undefined;
    this.memory.delete(key);
    if (m.expiresAt <= this.now()) return undefined;
    this.memory.set(key, m); // most recently used goes last
    return m;
  }

  putLocal(key: string, entry: CachedEntry, ttlSeconds: number): void {
    this.memory.delete(key);
    this.memory.set(key, { ...entry, expiresAt: entry.fetchedAt + ttlSeconds * 1000 });
    while (this.memory.size > this.maxEntries) {
      this.memory.delete(this.memory.keys().next().value!);
    }
  }

  async get(key: string): Promise<CachedEntry | undefined> {
    const local = this.getLocal(key);
    if (local) return local;
    const found = await this.readEdge(key);
    if (found && Number.isFinite(found.ttl)) this.putLocal(key, found.entry, found.ttl);
    return found?.entry;
  }

  async put(key: string, entry: CachedEntry, ttlSeconds: number): Promise<void> {
    this.putLocal(key, entry, ttlSeconds);
    await this.putShared(key, entry, ttlSeconds);
  }

  async getShared(key: string): Promise<CachedEntry | undefined> {
    return (await this.readEdge(key))?.entry;
  }

  async putShared(key: string, entry: CachedEntry, ttlSeconds: number): Promise<void> {
    const edge = this.takeEdge("writes");
    if (!edge) return;
    const headers: Record<string, string> = {
      "Content-Type": "application/json; charset=utf-8",
      "Cache-Control": `public, max-age=${ttlSeconds}`,
      "X-Fetched-At": String(entry.fetchedAt),
      "X-Ttl": String(ttlSeconds),
    };
    if (entry.etag) headers.ETag = entry.etag;
    await edge.put(new Request(key), new Response(entry.body, { headers }));
  }

  /** One Cache API lookup; `ttl` is NaN when the stored entry didn't say. */
  private async readEdge(key: string): Promise<{ entry: CachedEntry; ttl: number } | undefined> {
    const edge = this.takeEdge("reads");
    if (!edge) return undefined;
    const res = await edge.match(new Request(key));
    if (!res) return undefined;
    const fetchedAt = Number(res.headers.get("x-fetched-at"));
    const ttl = Number(res.headers.get("x-ttl"));
    const entry: CachedEntry = {
      body: await res.text(),
      fetchedAt: Number.isFinite(fetchedAt) ? fetchedAt : 0,
      etag: res.headers.get("etag") ?? undefined,
    };
    return { entry, ttl: Number.isFinite(ttl) ? ttl : NaN };
  }
}

/** In-memory only (tests, or when no edge cache exists). */
export class MemoryCache extends TieredCache {
  constructor(maxEntries = 4000, now: () => number = Date.now) {
    super(undefined, maxEntries, now);
  }
}

export async function sha256Hex(text: string): Promise<string> {
  const digest = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(text));
  return [...new Uint8Array(digest)].map((b) => b.toString(16).padStart(2, "0")).join("");
}
