# WhereToKite API (Cloudflare Worker)

A small backend between the iOS app and Open-Meteo, plus the spot catalogue and an inbox for
anonymous feedback.

**Why it exists.** The app used to call Open-Meteo straight from each phone, one location per
spot per search. Mobile carriers put many phones behind one IP (CGNAT), so Open-Meteo's free
per-IP quota (600 calls/min, 10,000/day, where each location counts as one call) runs out
quickly once there are many users. A paid Open-Meteo key can't ship inside the app either.
Every user gets the same forecast, so the Worker keeps one shared cache. The number of
Open-Meteo calls then grows with the number of distinct spots, days and models, not with the
number of users.

## API

The base URL is wherever you deploy it, for example `https://wheretokite-api.<you>.workers.dev`
or `https://api.yourdomain.com`.

| Method | Path | What it does |
|---|---|---|
| GET, POST | `/v1/forecast` | Same as `api.open-meteo.com/v1/forecast` |
| GET, POST | `/v1/archive` | Same as `historical-forecast-api.open-meteo.com/v1/forecast` (what the models forecast for past days) |
| GET, POST | `/v1/marine` | Same as `marine-api.open-meteo.com/v1/marine` |
| GET | `/v1/catalog` | The spot catalogue (`Data/spots.json` on `main`), with ETag and 304 support |
| POST | `/v1/diagnostics`, `/v1/feedback`, `/v1/report` | Anonymous JSON (64 KB max), written to the logs. Returns 204 |
| GET | `/v1/config` | App settings changed without a release: minimum version, banner (WHE-145) |
| GET | `/v1/health` | `{"ok":true}` |

### Forecast endpoints (`/v1/forecast`, `/v1/archive`, `/v1/marine`)

These return the same JSON as Open-Meteo and take its parameters, but only the ones the app
and CLI send, so the app only swaps the host. Anything else is refused (400), so nobody can use
the server to spend its Open-Meteo quota on other data:

| Parameter | Allowed |
|---|---|
| `hourly` (forecast, archive) | `wind_speed_10m`, `wind_gusts_10m`, `wind_direction_10m`, `weather_code`, `cape`, `precipitation` |
| `hourly` (marine) | `sea_level_height_msl` |
| `daily` | `sunrise`, `sunset` |
| `models` | `best_match`, `meteofrance_seamless`, `ecmwf_ifs`, `ecmwf_ifs025`, `gfs_seamless`, `icon_seamless` |
| `wind_speed_unit` · `cell_selection` · `timezone` | `kn` · `land`, `sea`, `nearest` · `auto` |
| `start_date`, `end_date` | Required. At most 16 days apart, at most 16 days ahead; forecast and marine from 3 days ago, archive from 2021 |

`hourly` is required; `daily`, `models`, `wind_speed_unit` and `cell_selection` only on
forecast and archive. **A new variable or model in the app must be added here (`RULES` in
`src/forecast.ts`) and deployed before the app version that sends it.** Older app versions
keep working. Parameters can be sent as a query string (GET) or as an
`application/x-www-form-urlencoded` body (POST). Several locations go in comma-separated
`latitude`/`longitude`. One location returns an object. Several return an array in request
order, and every element after the first has `location_id` set to its index, as Open-Meteo
does.

How the cache works:

1. The request is split into locations. Each location gets a cache key made of the endpoint,
   every other parameter (sorted, trimmed, repeated keys merged, `apikey` removed) and the
   coordinates rounded to 4 decimals (about 11 m). Per-location values of `timezone` and
   `elevation` are part of that location's key.
2. Each key is looked up in an in-memory LRU, which belongs to one Worker instance and is
   instant. Locations still missing are then looked up in the Cloudflare Cache API, which is
   shared by every instance in a data centre. There the locations are grouped by 2-degree
   square ("tile"): one entry per tile holds all its cached locations, so a 100-spot search
   costs about 4 to 12 Cache API calls instead of 100. Every Cache API call is a subrequest
   (50 per request on the free plan): a request may make 20 lookups and 20 stores, counted
   apart so lookups never use up the stores.
3. Only the missing locations go to Open-Meteo, at most 100 locations per upstream request,
   with the requests sent in parallel. Each location is kept in memory, and each tile that
   gained a location is stored again with what it already held plus this request's locations.
4. The response is put back together in the caller's order.

Each location stays cached for **1 hour** on forecast and marine, because Open-Meteo updates
as model runs arrive, some of them hourly. On archive it stays cached for **24 hours**.

Response headers:

- `X-Cache: HIT | MISS | PARTIAL`, plus `X-Cache-Hits: 3/4`.
- `Cache-Control: public, max-age=N`, where N is the time left before the oldest location in
  the response expires.

Limits and errors. Errors use Open-Meteo's shape, `{"error":true,"reason":"..."}`:

- 400: missing coordinates, non-numeric coordinates, out-of-range coordinates, more than 150
  locations (the app sends at most 100), a parameter or value outside the table above, or a
  `format` other than JSON.
- 429: over the per-IP limit (`FORECAST_LIMITER` in `wrangler.toml`), with `Retry-After: 60`.
  It counts what goes to Open-Meteo: one unit per 50 locations missing from the cache, 100
  units a minute, shared by the three routes; cache hits are free. A cold app search uses
  about 25. The app falls back to Open-Meteo directly on any server error. The IP is only the
  counter key, never logged. Without the binding there is no limit.
- 404: unknown path. 405: wrong method. 413: POST body over 64 KB. 415: a POST body that is
  not form-encoded.
- Errors from Open-Meteo are passed through unchanged (status and body), and nothing is cached
  for them. If Open-Meteo can't be reached the Worker returns 502, and 504 after 25 s.

### Scheduled scan (WHE-303)

Every catalogue spot of France, Spain, Portugal, Morocco, Greece, Italy and Great Britain (512
spots, 90 two-degree tiles) is fetched every 3 h, the whole week each time, by a cron and stored in KV (binding `SCAN`, one value per tile). The forecast
route reads it before the caches: a search whose request matches what the app sends for today
to +6 (Paris date) is answered from the scan, `X-Scan-Hits: n/N`. Everything else (other
countries, user spots, other dates, the archive, waves unless `SCAN_WAVES=1`) goes on demand as
before. A scanned answer is served for 4 h at most.

- **Timing**: UTC 01, 04, …, 22, a cron every 2 minutes: minute 0 rebuilds the plan from the
  catalogue, minutes 1–59 scan one slice of tiles each (<= 50 subrequests, about 10 ms CPU).
  Météo-France AROME runs land about 3 h 50 after their run time (00, 03 … UTC), ECMWF 6 h 40,
  GFS 7 h 20, so each scan has the latest AROME and every other one new ECMWF / GFS.
- **One fetch per grid cell**: spots of a tile whose answers were identical (timezone, hourly
  series, and for Météo-France sunrise / sunset) share one fetch. Groups are rebuilt from scratch
  about weekly; a new spot joins a group only once its own answer matched.
- **ECMWF + GFS request without `daily`**: the app reads sunrise / sunset from the Météo-France
  request, so the scan drops them there (12 variables, 1.2 calls a location instead of 1.6).
- **Cost, measured on 5 Dec 2026** ([probe](scripts/scan_probe.py), [numbers](../docs/review/whe303/README.md)):
  about 8,700 Open-Meteo calls a day (France, Spain, Portugal and Morocco alone: about 5,600).
- Setup and switching off: see the comments at the end of `wrangler.toml`.

Upstream. When the secret `OPEN_METEO_API_KEY` is set, the Worker calls the customer endpoints
(`customer-api.open-meteo.com`, `customer-historical-forecast-api.open-meteo.com`,
`customer-marine-api.open-meteo.com`) with `apikey=`. Otherwise it calls the free endpoints.

### `GET /v1/config`

A few app settings that change without an app release, read by the app each time it comes to
the front (cached 5 minutes). Set them as Worker variables: Cloudflare dashboard >
wheretokite-api > Settings > Variables and Secrets (applies at once), or `[vars]` in
`wrangler.toml` and a deploy. Unset or malformed = no block, no banner.

| Variable | Effect |
|---|---|
| `MIN_APP_VERSION` | e.g. `1.4`: older copies show "Update WhereToKite" instead of the app. Use it when a release scored a dangerous day as good. |
| `UPDATE_URL` | The "Update" button's link (App Store page, or TestFlight while in beta). No link = no button. |
| `BANNER` | One line above the results, in English (also the fallback for other languages). Delete it to remove the banner. |
| `BANNER_FR`, `BANNER_ES`, `BANNER_PT` | The same line in French, Spanish, Portuguese. |

Answer: `{"minVersion":"1.4","updateURL":"https://…","banner":{"en":"…","fr":"…"}}`, or `{}`.

### `GET /v1/catalog`

Fetches `CATALOG_URL`, which defaults to
`https://raw.githubusercontent.com/benjcvd/wheretokite/main/Data/spots.json`, and caches it
for 1 hour. The response carries `ETag` (part of the SHA-256 of the content). A request with
`If-None-Match: <etag>` gets `304 Not Modified` and no body.

To update the catalogue, push to `main`. Apps see the change within about an hour, with no
app release. If the fetched file is not valid JSON with a `spots` array, it is ignored and
the last good copy keeps being served, so a broken push can't break the app.

### Intake: `POST /v1/diagnostics`, `/v1/feedback`, `/v1/report`

- The body must be a JSON object or array of at most 64 KB. Otherwise you get 400 or 413.
- Each accepted request is logged as one line:
  `{"kind":"feedback","bytes":59,"country":"FR","payload":{...}}`. The response is 204.
- No IP address is logged.
- **Rate limit:** 20 requests per minute per IP per endpoint, through the
  [Rate Limiting binding](https://developers.cloudflare.com/workers/runtime-apis/bindings/rate-limit/)
  (`[[ratelimits]]` in `wrangler.toml`). Requests over the limit get 429. The IP is used only
  as the counter key. To turn the limit off, delete that block.
- **Reports** (`/v1/report`) have a second, stricter limit: 2 per minute per IP
  (`REPORT_LIMITER`; 60 s is the shortest window Cloudflare offers). On top of that, at most
  `REPORT_ISSUES_PER_DAY` (default 15) reports become GitHub issues per rolling 24 h, all users
  together: before filing, the Worker counts today's `report` issues, and if the ceiling is
  reached or GitHub can't answer, the report is only logged (`github_issue_skipped`). A report
  that repeats one from the last 24 h (same kind, spot and text, ignoring case, spacing,
  punctuation, country and app version) is dropped before counting (`reason: "duplicate"`), so
  one phone resending the same text can't use up the day. The app still gets 204. The triage workflow has its own cap (20 runs a day, counting runs in progress).
- **Genuine copies only** (App Attest, `src/attest.ts`, WHE-291). The app makes a fresh
  Secure Enclave key per report, has Apple attest it with SHA-256 of the exact body as client
  data, and sends `X-App-Attest-Key` + `X-App-Attest` (base64). The Worker checks the chain to
  Apple's pinned App Attestation root, the nonce (binds the body), the key id, the app id
  (`YMM4B4C582.com.benjcvd.wheretokite`), counter 0 and the environment; no storage needed.
  A forged attestation is only logged (`reason: "attestation_<why>"`). A report with no
  attestation (older versions, scripts) is filed only while fewer than
  `REPORT_UNVERIFIED_PER_DAY` (default 5) such issues exist today (`reason: "unverified_cap"`);
  their footer says "copy not verified". Set it to `"0"` once old versions are gone.

## Deploying (owner)

1. Create a free Cloudflare account at https://dash.cloudflare.com/sign-up.
2. Install Node.js LTS (https://nodejs.org). Then, in this folder:
   ```sh
   cd server
   npm install
   npx wrangler login          # opens the browser to authorize
   npx wrangler deploy         # prints https://wheretokite-api.<subdomain>.workers.dev
   curl https://wheretokite-api.<subdomain>.workers.dev/v1/health
   ```
3. Optional, for a paid Open-Meteo plan:
   ```sh
   npx wrangler secret put OPEN_METEO_API_KEY   # paste the key; it is stored encrypted, never in git
   ```
   To go back to the free endpoints, run `npx wrangler secret delete OPEN_METEO_API_KEY`.
4. **Custom domain, recommended for production.** Cloudflare documents the shared Cache API
   as working on custom domains. On a `*.workers.dev` address, don't count on the shared
   cache. Only the per-instance memory cache is certain to work there, which helps much less.
   - Add a domain to Cloudflare (any registrar; Cloudflare Registrar sells them at cost).
   - Uncomment the `routes` line in `wrangler.toml` with e.g. `api.yourdomain.com`, then run
     `npx wrangler deploy` again.
   - To check that the cache works, send the same request twice. The second response should
     have `X-Cache: HIT`.
5. Point the app's base URL at the Worker.

Checks:

- Run the tests with `npm test`.
- Run a local server with `npx wrangler dev`, then use `http://localhost:8787/v1/...`. It uses
  real Open-Meteo, and its cache is stored in `.wrangler/`.

## Costs

- **Workers Free:** 100,000 requests/day, 10 ms CPU per request. This Worker uses very little
  CPU. Cache API and Rate Limiting are included at no cost.
- **Workers Paid:** $5/month for 10 million requests/month, then $0.30 per extra million.
- **Open-Meteo** has two kinds of quota:
  - The free tier is for non-commercial use and limited per IP, and every Worker call comes
    from Cloudflare's IPs. That is fine for testing. In production, use an API key (plans:
    https://open-meteo.com/en/pricing).
  - With the cache, Open-Meteo calls ≈ distinct (spot × day × model × parameter set) per hour
    in each Cloudflare data centre. That number does not depend on the number of users. A
    catalogue of 300 spots searched for 3 days costs at most about 900 calls/hour per data
    centre, however many people search.

## Logs

- In the dashboard, go to **Workers & Pages → wheretokite-api → Logs**. Workers Logs is
  enabled in `wrangler.toml`. Filter on `kind` (`feedback`, `report`, `diagnostics`,
  `catalog_error`, `internal_error`).
- For a live stream, run `npx wrangler tail` (or `npm run logs`). Add `--format json` for
  output a script can read.


## App reports as GitHub issues

"Report an issue" in the app posts to `/v1/report`. With a `GITHUB_TOKEN` secret the Worker
files each report as an issue on `GITHUB_REPO` (default `benjcvd/wheretokite`), labelled
`report` + `spot` / `missing spot` / `app`, with the spot id and which `tools/spots/` file to
edit. Mentions and links in the text are neutralised. Without the token, reports are only logged.

1. GitHub → Settings → Developer settings → Fine-grained tokens → Generate: repository access
   "Only select repositories" → `wheretokite`; permissions → Repository → Issues: Read and write.
2. `npx wrangler secret put GITHUB_TOKEN` and paste it.

### Forecast quota alert

When Open-Meteo answers 429 (daily, hourly or per-minute quota hit), the Worker passes the
error on (phones then ask Open-Meteo directly for 10 minutes), logs `upstream_quota` and files
one `Forecast quota hit: <day>` issue per UTC day (label `quota`) with the same `GITHUB_TOKEN`.
Before filing it checks today's issues by title, so only one is filed per day; each isolate checks
at most once a day. Because the issue is filed as you, `.github/workflows/quota-alert.yml` adds a
github-actions comment: that is what makes GitHub email you.

### From report to fix, automatically

1. The issue triggers `.github/workflows/report-triage.yml`. Claude checks the claim against
   independent sources, edits the `tools/spots/` CSV, validates the build and opens a PR
   (`report/<issue>`, "Closes #n") with its sources. Otherwise it answers the issue: closed
   when nothing needs changing, `needs-human` when unsure, a diagnosis for app problems.
2. You review the PR and merge it. To change it, comment `@claude …` on it
   (`claude-followup.yml`; only your comments trigger it).
3. The merge triggers `catalog-build.yml`, which rebuilds and commits `Data/spots.json`. The
   Worker serves it within an hour and the apps download it on their next launch.

Triage runs only on `report` issues filed by the Worker (as you), or when you add the `triage`
label to an issue. It stops at 20 a day. Claude only gets read access plus edits to
`tools/spots/` during triage, because the report text comes from anonymous users.

Setup: run `claude setup-token` (uses your Claude subscription), then
`gh secret set CLAUDE_CODE_OAUTH_TOKEN` and paste the token.

GitHub builds start from the `osm-cache` release (a snapshot of `tools/.osm_cache`), because
public OSM servers refuse hundreds of queries from GitHub's machines. Refresh it after big
catalogue changes:
`tar -czf osm-cache.tar.gz -C tools .osm_cache && gh release upload osm-cache osm-cache.tar.gz --clobber`
