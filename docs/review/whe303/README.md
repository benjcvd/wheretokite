# WHE-303: scheduled forecast scan, measured

A Worker cron fetches France, Spain, Portugal and Morocco (339 spots, 47 two-degree tiles)
every 3 h and stores it in KV. App searches read the stored scan before the caches. Code:
`server/src/scan.ts`. Setup: the end of `server/wrangler.toml`.

## Open-Meteo calls (measured 5 Dec 2026)

Open-Meteo weighs each location by variables × models / 10 (at least 1).

| Request | Spots | Fetched after grouping | Weight | Calls a scan |
|---|---|---|---|---|
| Météo-France, beach cell (6 hourly + sunrise/sunset) | 339 | 326 | 1.0 | 326 |
| ECMWF + GFS, sea cell (6 hourly × 2 models, no daily) | 339 | 286 | 1.2 (was 1.6) | 343 |
| Tides (sea level) | 33 | 32 | 1.0 | 32 |
| **Scan total** | | | | **~700** |
| Waves, only if `SCAN_WAVES=1` | 310 | 254 | 1.0 | +254 |

- **Every 3 h: ~5,600 calls a day** (8 scans), 44 % under the 10,000 free limit. With waves
  in the scan it would be ~7,600 a day, so waves stay on demand (WHE-286: only riders who pick
  flat or wavy need them).
- The same spots fetched the way the app does today would cost 914 a scan (7,300 a day), or
  1,224 with waves (9,800 a day).
- Where the saving comes from: grouping saves 13 % (spots rarely share every model's cell:
  Météo-France's is 1.3 km). Most of it comes from sending the ECMWF + GFS request without
  sunrise / sunset. The app takes those from the Météo-France request (`OpenMeteoProvider.merge`),
  so it never reads them from this one.
- The Worker's own scan code, run against real Open-Meteo: 761 calls on the first scan (every
  spot fetched alone, to calibrate), 689 on the next. At most 9 subrequests per cron invocation
  (limit 50), and 5.5 MB in KV (limit 1 GB).

Numbers: [probe-live.json](probe-live.json), produced by `python3 server/scripts/scan_probe.py`.

## The grouping doesn't change the wind the app shows

- Two spots share one fetch only if their answers were **identical**: same timezone and UTC
  offset, the same hourly series (every model, every hour of the week) and, for Météo-France,
  the same sunrise and sunset. Each spot is fetched with its own coordinates and the cell rule
  the app uses (Météo-France on the beach cell, ECMWF and GFS on the sea cell, WHE-87), so
  Forecast accuracy's grid-point choice is untouched.
- **Check on other model runs**: the groups found on the 5 December forecast were re-checked on
  the 20 November historical forecast. Result: **0 differences over 66 grouped spots** (13
  Météo-France, 53 ECMWF + GFS). The groups come from shared grid cells, not chance.
  [probe-check-2026-11-20.json](probe-check-2026-11-20.json).
- In the Worker, groups are rebuilt from scratch about once a week per tile. A new spot joins a
  group only once its own answer matched, and a spot is fetched alone again if its partner
  leaves the catalogue.
- Worker test "every spot still gets its own answer" (`server/test/scan.test.ts`): over the
  full catalogue, what the scan serves equals what the route answers for each spot alone
  (except the ECMWF + GFS sunrise, which the app doesn't use).

## Limits

- **KV free plan**: 1,000 writes a day. The scan uses 47 writes a scan plus the plan, about 380
  a day. Reads: 1 plan read per isolate every 10 min, plus 1 per tile every 5 min.
- **50 subrequests a request**: a search spends at most 15 KV reads, so the shared-cache
  budget drops from 20 + 20 to 13 + 13 when the scan is on (46 in all).
- **10 ms CPU per cron invocation**: about 11 spots a slice, about 5 to 7 ms locally. The
  densest tile (26 spots) measures about 13 ms locally, upstream decoding included. If the
  logs show CPU errors on that slice, the fix is finer tiles for the scan.
- **Freshness**: an answer is up to 3 h old (4 h at most, then on demand), against 1 h for
  the on-demand cache. AROME lands about 3 h 50 after its run time, ECMWF about 6 h 40, GFS
  about 7 h 20 (Open-Meteo `meta.json`, 4 Dec). Scanning at UTC 01, 04, …, 22 picks up each new
  AROME run, and every other scan picks up new ECMWF and GFS runs.
- **Dates**: the scan files answers under today to +6 in Paris time. Between Paris midnight
  and the 01 UTC scan, and in Portugal at 23:00–24:00 local after the 22 UTC scan in summer,
  searches go on demand as before.

## More countries or more often? (Ben, 5 Dec)

Measured per country (scan without waves, grouping included):

| Add | Spots | Calls a scan | Day total every 3 h |
|---|---|---|---|
| (today: FR, ES, PT, MA) | 339 | ~700 | ~5,600 |
| + Great Britain | 88 | +208 | ~7,300 |
| + Italy + Greece | 85 | +183 | ~7,100 |
| + Italy + Netherlands | 115 | +254 | ~7,600 |
| + Netherlands + Germany | 134 | +302 | ~8,000 (too close) |

- **Every 2 h instead of 3 h**: ~8,400 a day for the same four countries, over the 8,000 line.
  It gains almost nothing: Météo-France AROME updates every 3 h and ECMWF / GFS every 6 h, so
  one 2 h scan in three would download the same runs again.
- Adding a country is a setting (`SCAN_COUNTRIES` in `wrangler.toml`), no code change.
- **Speed for riders**: a search covered by the scan gets its forecasts straight from the
  Worker's storage instead of waiting for Open-Meteo. That saves about 0.5–1 s on a cold
  search, and the 25 s Open-Meteo stalls seen during the live test can't reach riders. Drive
  times (Apple Maps) and scoring on the phone take the same time as before.
