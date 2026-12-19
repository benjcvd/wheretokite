// GET /v1/config (WHE-145): a few app settings that change without an app release.
// Set as Worker variables (Cloudflare dashboard > wheretokite-api > Settings > Variables,
// or [vars] in wrangler.toml + deploy). Unset = no block, no banner.
//   MIN_APP_VERSION  e.g. "1.4": older copies show a full-screen "please update".
//   UPDATE_URL       App Store or TestFlight link for the "Update" button.
//   BANNER           one-line notice above the results, in English (the fallback).
//   BANNER_FR, BANNER_ES, BANNER_PT…  the same notice in other app languages.

import { json } from "./util";

export interface ConfigEnv {
  MIN_APP_VERSION?: string;
  UPDATE_URL?: string;
  BANNER?: string;
  [key: `BANNER_${string}`]: string | undefined;
}

const VERSION = /^\d+(\.\d+){0,3}$/;

export function appConfig(env: ConfigEnv): { minVersion?: string; updateURL?: string; banner?: Record<string, string> } {
  const out: { minVersion?: string; updateURL?: string; banner?: Record<string, string> } = {};
  const min = env.MIN_APP_VERSION?.trim();
  if (min && VERSION.test(min)) out.minVersion = min;
  const url = env.UPDATE_URL?.trim();
  if (url && /^(https|itms-apps|itms-beta):\/\//.test(url)) out.updateURL = url;
  const banner: Record<string, string> = {};
  for (const [key, value] of Object.entries(env)) {
    if (typeof value !== "string" || !value.trim()) continue;
    if (key === "BANNER") banner.en = value.trim();
    else if (/^BANNER_[A-Z]{2}$/.test(key)) banner[key.slice(7).toLowerCase()] = value.trim();
  }
  if (Object.keys(banner).length) out.banner = banner;
  return out;
}

/** Five minutes at the edge and on the phone: a change reaches riders within minutes. */
export function handleConfig(env: ConfigEnv): Response {
  return json(appConfig(env), 200, { "Cache-Control": "public, max-age=300" });
}
