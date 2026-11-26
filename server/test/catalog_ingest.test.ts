import { beforeEach, describe, expect, it, vi } from "vitest";
import { etagMatches, resetCatalogState } from "../src/catalog";
import { handle, type Deps } from "../src/index";
import { MAX_INGEST_BYTES } from "../src/ingest";
import { MemoryCache } from "../src/util";

const ORIGIN = "https://api.test";
const CATALOG = JSON.stringify({ generatedAt: "x", spots: [{ id: "a" }] });

function makeDeps(fetchImpl: Deps["fetch"], now = () => 1_000_000_000_000): Deps {
  return { cache: new MemoryCache(100, now), fetch: fetchImpl, now, waitUntil: () => {} };
}

describe("catalog", () => {
  beforeEach(() => resetCatalogState());

  it("serves the catalogue with an ETag and answers If-None-Match with 304", async () => {
    const fetchImpl = vi.fn(async () => new Response(CATALOG));
    const deps = makeDeps(fetchImpl);
    const r1 = await handle(new Request(`${ORIGIN}/v1/catalog`), {}, deps);
    expect(r1.status).toBe(200);
    expect(await r1.text()).toBe(CATALOG);
    const etag = r1.headers.get("etag")!;
    expect(etag).toMatch(/^"[0-9a-f]{32}"$/);

    const r2 = await handle(new Request(`${ORIGIN}/v1/catalog`, { headers: { "If-None-Match": etag } }), {}, deps);
    expect(r2.status).toBe(304);
    expect(await r2.text()).toBe("");
    expect(r2.headers.get("etag")).toBe(etag);

    const r3 = await handle(new Request(`${ORIGIN}/v1/catalog`, { headers: { "If-None-Match": '"other"' } }), {}, deps);
    expect(r3.status).toBe(200);
    expect(fetchImpl).toHaveBeenCalledTimes(1); // cached for the hour
  });

  it("refetches after an hour, uses CATALOG_URL, and the ETag follows the content", async () => {
    let t = 1_000_000_000_000;
    let body = CATALOG;
    const fetchImpl = vi.fn(async (_url: string | URL | Request) => new Response(body));
    const deps = makeDeps(fetchImpl, () => t);
    const env = { CATALOG_URL: "https://example.com/spots.json" };
    const e1 = (await handle(new Request(`${ORIGIN}/v1/catalog`), env, deps)).headers.get("etag");
    body = JSON.stringify({ spots: [] });
    t += 3601_000;
    const e2 = (await handle(new Request(`${ORIGIN}/v1/catalog`), env, deps)).headers.get("etag");
    expect(fetchImpl.mock.calls[0][0]).toBe("https://example.com/spots.json");
    expect(e1).not.toBe(e2);
  });

  it("keeps serving the last good copy when the source breaks", async () => {
    let t = 1_000_000_000_000;
    let ok = true;
    const deps = makeDeps(vi.fn(async () => (ok ? new Response(CATALOG) : new Response("{broken"))), () => t);
    await handle(new Request(`${ORIGIN}/v1/catalog`), {}, deps);
    ok = false;
    t += 3601_000;
    const res = await handle(new Request(`${ORIGIN}/v1/catalog`), {}, deps);
    expect(res.status).toBe(200);
    expect(await res.text()).toBe(CATALOG);
  });

  it("502 when the source is unavailable and nothing is cached", async () => {
    const deps = makeDeps(vi.fn(async () => new Response("nope", { status: 404 })));
    expect((await handle(new Request(`${ORIGIN}/v1/catalog`), {}, deps)).status).toBe(502);
  });

  it("matches ETags weakly, in lists, and *", () => {
    expect(etagMatches('W/"abc"', '"abc"')).toBe(true);
    expect(etagMatches('"x", "abc"', '"abc"')).toBe(true);
    expect(etagMatches("*", '"abc"')).toBe(true);
    expect(etagMatches('"abd"', '"abc"')).toBe(false);
    expect(etagMatches(null, '"abc"')).toBe(false);
  });
});

describe("intake endpoints", () => {
  const deps = makeDeps(vi.fn());
  const post = (path: string, body: BodyInit, headers: Record<string, string> = {}) =>
    handle(new Request(`${ORIGIN}${path}`, { method: "POST", body, headers: { "Content-Type": "application/json", ...headers } }), {}, deps);

  it("accepts JSON, logs one compact line, returns 204", async () => {
    const log = vi.spyOn(console, "log").mockImplementation(() => {});
    const res = await post("/v1/feedback", JSON.stringify({ spotId: "a", day: "2026-10-19", score: 7, rating: 1 }));
    expect(res.status).toBe(204);
    expect(log).toHaveBeenCalledTimes(1);
    const line = JSON.parse(log.mock.calls[0][0] as string);
    expect(line).toMatchObject({ kind: "feedback", payload: { spotId: "a", rating: 1 } });
    log.mockRestore();
  });

  it("rejects invalid JSON and non-objects with 400", async () => {
    expect((await post("/v1/report", "{nope")).status).toBe(400);
    expect((await post("/v1/report", "42")).status).toBe(400);
  });

  it("rejects bodies over 64 KB with 413, whether declared or streamed", async () => {
    const big = JSON.stringify({ x: "a".repeat(MAX_INGEST_BYTES) });
    expect((await post("/v1/diagnostics", big)).status).toBe(413);
    // no Content-Length: a stream that turns out too big
    const stream = new ReadableStream({
      start(c) {
        for (let i = 0; i < 70; i++) c.enqueue(new TextEncoder().encode("a".repeat(1024)));
        c.close();
      },
    });
    const req = new Request(`${ORIGIN}/v1/diagnostics`, { method: "POST", body: stream, duplex: "half" } as RequestInit);
    expect((await handle(req, {}, deps)).status).toBe(413);
    // exactly at the limit is fine
    const ok = JSON.stringify({ x: "a".repeat(MAX_INGEST_BYTES - 10) });
    vi.spyOn(console, "log").mockImplementation(() => {});
    expect((await post("/v1/diagnostics", ok)).status).toBe(204);
  });

  it("405 for GET, 429 when the rate limiter says no", async () => {
    expect((await handle(new Request(`${ORIGIN}/v1/feedback`), {}, deps)).status).toBe(405);
    const env = { INGEST_LIMITER: { limit: async () => ({ success: false }) } };
    const res = await handle(new Request(`${ORIGIN}/v1/feedback`, { method: "POST", body: "{}" }), env, deps);
    expect(res.status).toBe(429);
  });
});

describe("reports as GitHub issues", () => {
  it("builds a safe issue from a spot report", async () => {
    const { buildIssue, catalogFileHint, sanitize } = await import("../src/github");
    const d = buildIssue({ kind: "Wrong ban or dates", spotId: "fr-wissant", spotName: "Wissant",
                           message: "Allowed all year @someone http://spam.example", appVersion: "1.0 (3)" }, "FR");
    expect(d.title).toBe("Wrong ban or dates: Wissant");
    expect(d.body).toContain("`fr-wissant`");
    expect(d.body).toContain("tools/spots/FR*.csv");
    expect(d.body).not.toContain("@someone");
    expect(d.body).not.toContain("http://spam");
    expect(d.labels).toEqual(["report", "spot"]);
    expect(catalogFileHint("bad")).toBeUndefined();
    expect(sanitize("a@b")).toBe("a@​b");
    const m = buildIssue({ kind: "A spot is missing", missingSpot: "Sant Martí, Barcelona" });
    expect(m.title).toBe("A spot is missing: Sant Martí, Barcelona");
    expect(m.labels).toEqual(["report", "missing spot"]);
  });

  it("files the issue when a token is set, and still answers 204 without one", async () => {
    const gh = vi.fn(async (_url: RequestInfo | URL, init?: RequestInit) =>
      init?.method === "POST"
        ? new Response(JSON.stringify({ html_url: "https://github.com/x/y/issues/1" }), { status: 201 })
        : new Response("[]"));
    const deps = makeDeps(gh as unknown as typeof fetch);
    const log = vi.spyOn(console, "log").mockImplementation(() => {});
    const body = JSON.stringify({ kind: "Wrong position", spotId: "es-castelldefels", spotName: "Castelldefels" });
    const req = () => new Request(`${ORIGIN}/v1/report`, { method: "POST", body, headers: { "Content-Type": "application/json" } });
    expect((await handle(req(), {}, deps)).status).toBe(204);
    expect(gh).not.toHaveBeenCalled();                        // no token: log only
    expect((await handle(req(), { GITHUB_TOKEN: "t" }, deps)).status).toBe(204);
    expect(gh).toHaveBeenCalledTimes(2);                      // count today's, then file
    expect(String(gh.mock.calls[0][0])).toContain("/issues?labels=report&state=all&since=");
    const [url, init] = gh.mock.calls[1];
    expect(String(url)).toBe("https://api.github.com/repos/benjcvd/wheretokite/issues");
    expect((init?.headers as Record<string, string>).Authorization).toBe("Bearer t");
    expect(JSON.parse(init?.body as string).title).toBe("Wrong position: Castelldefels");
    log.mockRestore();
  });
  it("stops filing at the daily ceiling, and fails closed when GitHub can't count", async () => {
    const now = Date.parse("2026-11-14T12:00:00Z");
    const recent = { created_at: "2026-11-14T08:00:00Z" };
    const old = { created_at: "2026-11-12T08:00:00Z" };     // updated today, created earlier
    let listing: Response = new Response("[]");
    const gh = vi.fn(async (_url: RequestInfo | URL, init?: RequestInit) =>
      init?.method === "POST" ? new Response(JSON.stringify({ html_url: "u" }), { status: 201 }) : listing.clone());
    const deps = makeDeps(gh as unknown as typeof fetch, () => now);
    const log = vi.spyOn(console, "log").mockImplementation(() => {});
    const posts = () => gh.mock.calls.filter(([, i]) => i?.method === "POST").length;
    const req = () => new Request(`${ORIGIN}/v1/report`, { method: "POST", body: '{"kind":"x"}' });
    const env = { GITHUB_TOKEN: "t", REPORT_ISSUES_PER_DAY: "3" };

    listing = new Response(JSON.stringify([recent, recent, old, old]));
    expect((await handle(req(), env, deps)).status).toBe(204);
    expect(posts()).toBe(1);                                   // 2 of 3 used: filed
    listing = new Response(JSON.stringify([recent, recent, recent]));
    expect((await handle(req(), env, deps)).status).toBe(204);
    expect(posts()).toBe(1);                                   // ceiling reached: logged only
    listing = new Response("boom", { status: 403 });
    expect((await handle(req(), env, deps)).status).toBe(204);
    expect(posts()).toBe(1);                                   // can't count: logged only
    log.mockRestore();
  });

  it("drops a repeated report before it counts against the daily ceiling", async () => {
    const { buildIssue, reportFingerprint } = await import("../src/github");
    const now = Date.parse("2026-11-14T12:00:00Z");
    const filed: { title: string; body: string; created_at: string }[] = [];
    const gh = vi.fn(async (_url: RequestInfo | URL, init?: RequestInit) => {
      if (init?.method !== "POST") return new Response(JSON.stringify(filed));
      filed.push({ ...JSON.parse(init.body as string), created_at: "2026-11-14T11:00:00Z" });
      return new Response(JSON.stringify({ html_url: "u" }), { status: 201 });
    });
    const deps = makeDeps(gh as unknown as typeof fetch, () => now);
    const log = vi.spyOn(console, "log").mockImplementation(() => {});
    const env = { GITHUB_TOKEN: "t", REPORT_ISSUES_PER_DAY: "3" };
    const req = (payload: object) => new Request(`${ORIGIN}/v1/report`, { method: "POST", body: JSON.stringify(payload) });
    const spam = { kind: "Wrong position", spotId: "es-castelldefels", spotName: "Castelldefels", message: "Pin is wrong" };

    for (let i = 0; i < 20; i++) expect((await handle(req(spam), env, deps)).status).toBe(204);
    expect(filed).toHaveLength(1);                             // 20 sends, one issue
    // Same text with other spacing, case, punctuation or app version: still a repeat.
    await handle(req({ ...spam, message: "  pin IS wrong!! ", appVersion: "1.1 (9)" }), env, deps);
    expect(filed).toHaveLength(1);
    // A different report still gets through, until the ceiling.
    await handle(req({ ...spam, message: "Beach is closed in summer" }), env, deps);
    await handle(req({ kind: "A spot is missing", missingSpot: "Sant Martí" }), env, deps);
    await handle(req({ kind: "A spot is missing", missingSpot: "Ebro delta" }), env, deps);
    expect(filed).toHaveLength(3);
    expect(log.mock.calls.map(([l]) => JSON.parse(String(l))).filter((l) => l.kind === "github_issue_skipped")
      .map((l) => l.reason)).toEqual([...Array(20).fill("duplicate"), "daily_cap"]);

    const a = buildIssue({ kind: "X", message: "Same" }, "ES");
    const b = buildIssue({ kind: "X", message: "Other" }, "ES");
    const c = buildIssue({ kind: "X", message: "Same", appVersion: "2.0" }, "FR");
    expect(reportFingerprint(a.title, a.body)).toBe(reportFingerprint(c.title, c.body));   // country, version ignored
    expect(reportFingerprint(a.title, a.body)).not.toBe(reportFingerprint(b.title, b.body));
    log.mockRestore();
  });

  it("applies the stricter report limiter only to reports", async () => {
    const deps = makeDeps(vi.fn() as unknown as typeof fetch);
    const log = vi.spyOn(console, "log").mockImplementation(() => {});
    const keys: string[] = [];
    const env = {
      INGEST_LIMITER: { limit: async () => ({ success: true }) },
      REPORT_LIMITER: { limit: async ({ key }: { key: string }) => { keys.push(key); return { success: false }; } },
    };
    const req = (path: string) => new Request(`${ORIGIN}${path}`, {
      method: "POST", body: "{}", headers: { "cf-connecting-ip": "1.2.3.4" } });
    expect((await handle(req("/v1/report"), env, deps)).status).toBe(429);
    expect((await handle(req("/v1/feedback"), env, deps)).status).toBe(204);
    expect(keys).toEqual(["report:1.2.3.4"]);
    log.mockRestore();
  });
});
