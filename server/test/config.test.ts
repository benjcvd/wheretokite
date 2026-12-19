import { describe, expect, it } from "vitest";
import { appConfig } from "../src/config";
import { handle, type Deps, type Env } from "../src/index";

const deps = {
  cache: { match: async () => undefined, put: async () => {} },
  fetch: async () => new Response("unexpected", { status: 500 }),
  now: () => 0,
  waitUntil: () => {},
} as unknown as Deps;

describe("GET /v1/config", () => {
  it("is empty when nothing is set: no block, no banner", async () => {
    const res = await handle(new Request("https://x/v1/config"), {} as Env, deps);
    expect(res.status).toBe(200);
    expect(res.headers.get("Cache-Control")).toBe("public, max-age=300");
    expect(await res.json()).toEqual({});
  });

  it("serves the minimum version, update link and banners by language", async () => {
    const env = {
      MIN_APP_VERSION: " 1.4 ",
      UPDATE_URL: "https://testflight.apple.com/join/abc",
      BANNER: "Forecasts delayed today",
      BANNER_FR: "Prévisions en retard",
      BANNER_ES: "  ",
      OPERATOR_NAME: "not a banner",
    } as Env;
    const res = await handle(new Request("https://x/v1/config"), env, deps);
    expect(await res.json()).toEqual({
      minVersion: "1.4",
      updateURL: "https://testflight.apple.com/join/abc",
      banner: { en: "Forecasts delayed today", fr: "Prévisions en retard" },
    });
  });

  it("drops malformed values instead of blocking everyone", () => {
    expect(appConfig({ MIN_APP_VERSION: "soon", UPDATE_URL: "javascript:alert(1)" })).toEqual({});
  });

  it("is read-only", async () => {
    const res = await handle(new Request("https://x/v1/config", { method: "POST" }), {} as Env, deps);
    expect(res.status).toBe(405);
  });
});
