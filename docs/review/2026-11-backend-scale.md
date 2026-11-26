# Server and scale audit (WHE-269)

App reviewer · 26 Nov 2026 · reviewed `main` at merge `f4f5aea`+ · evidence in
[2026-11-backend-scale/](2026-11-backend-scale/)

Method: read `server/src`, the forecast client (`Sources/KiteCore/Forecast.swift`,
`Confidence.swift`, `Recommender.swift`) and the app's networking (`App/WhereToKite/Models`).
Live Worker read as a normal client only: about 20 single-location requests, no load test,
nothing posted to `/v1/report` that could become an issue. Two throwaway probes (engine and
Worker cache) ran locally and are not committed as code.

## 1. Verdict

- **What breaks first is not the server, it's the forecast bill.** The shared cache barely
  works today, and buying the domain (WHE-3) **won't fix it on its own**: as coded, the shared
  cache is never written for a normal 100-spot app request (finding 2).
- **One safety hole**: when the model-agreement check fails (offline at the beach, quota hit),
  the "no Go beyond +3 days" and "models doubt it" caps silently vanish and a spot shows **Go 100**
  (finding 1).
- The rest holds up well: the server is locked to what the app sends (validation is live), the
  phone falls back to Open-Meteo on its own, and partial failures are told to the rider.

## 2. Findings, worst first

### 1. A failed model check turns "Worth a try" into "Go" · `safety` · sure (reproduced)

**What the rider sees.** Saturday is 5 days away. With the check working, the app says *Worth a
try, 69* (too early to promise a Go). If the check request fails, the same spot says **Go, 100**.
Same if the models only see 6 kn: Long shot 39 becomes **Go 100**.

**Evidence.** Engine probe, same forecast (18 kn all day), only the check's outcome differs
([probe output](2026-11-backend-scale/probe-failed-model-check.txt),
[probe source](2026-11-backend-scale/ReviewProbeTests.swift.txt)):

```
+5 days | check ok, models agree 18 kn        | grade 69  | Worth a try
+5 days | check FAILED (offline/429)          | grade 100 | Go
+5 days | check ok, models see 6 kn           | grade 39  | Long shot
+5 days | check FAILED, models would see 6 kn | grade 100 | Go
```

Cause: `Recommender.checkChance` gives up on any error ("A failed check changes nothing",
`Sources/KiteCore/Recommender.swift:377`), and both the +3 day hold-back
(`Sources/KiteCore/Chance.swift:136`) and the uncertain / unlikely caps live inside that check.

**When it happens for real.** The main forecast sits in the phone's 2 h disk cache, the check
does not: re-search on the beach with poor signal, or switch day, and only the check needs the
network. Also when Open-Meteo answers 429 or the check request times out on both routes.

**Why it matters.** It is exactly the case the +3 day rule exists for (WHE-81: Gos at +4/+5
came true far less often), shown with the app's strongest word, and nothing on screen says the
check didn't run.

**Smallest fix.** When the check fails, treat the outlook as *uncertain*: cap at 69 and say
"couldn't compare the models". The +3 day hold-back can also be applied from the lead time alone,
with no network. Before / after: today 100 → 69 (Worth a try) in both failed rows above. That is a
safety-rule change, so Ben decides. Cost: on a flaky network a real Go shows as Worth a try until
the next search. **Effort S.** Filed as its own `high` card for the Lead.

### 2. The shared cache is never written for a normal app request, even on a custom domain · `bug` · sure (reproduced)

**What breaks.** The Worker allows itself 40 Cache API calls per request (`server/src/index.ts`,
`EDGE_OPS_PER_REQUEST`). A 100-spot request spends all 40 on *lookups*, so the *writes* for the
missing spots get no budget and stay in that one instance's memory. Nothing ever lands in the
shared cache, so the next instance misses again.

**Evidence.** Local probe of the real `handleForecast` + `TieredCache`, with a fake shared cache
that counts calls ([output](2026-11-backend-scale/probe-edge-cache.txt),
[source](2026-11-backend-scale/probe-edge-cache.mts.txt)):

```
10 locations,  instance A: MISS 0/10,  edge writes 10 → instance B: HIT 10/10
100 locations, instance A: MISS 0/100, edge writes 0  → instance B: MISS 0/100, shared cache empty
```

The app sends up to 100 spots per request (`OpenMeteoProvider.batchSize`,
`Sources/KiteCore/Forecast.swift:194`), so only small requests (the 10-spot model check, tides)
would ever share.

**Why it matters.** WHE-3 asks you to buy a domain *because* it switches the shared cache on. As
coded, the forecasts, which are most of the cost, would still not be shared. Spend the money
after this is fixed, or together with it.

**Smallest fix.** Keep a separate budget for writes (for example 20 lookups + 20 writes), or
store one cache entry per upstream chunk instead of per spot, or raise the budget on the paid
Workers plan (much higher subrequest limit). Each needs a test at 100 spots (the repo's own rule).
Risk: the per-spot split exists so overlapping searches share; a per-chunk entry shares less.
**Effort S–M.**

### 3. Today's cache is per instance: identical requests miss within seconds · `fragile` · sure (live)

**Evidence.** The same one-spot request, 4 times in 3 seconds from Barcelona (all served by the
Madrid data centre, `cf-ray …-MAD`): MISS, MISS, HIT, MISS. Then 10 more, 1 s apart: 9 HIT, 1 MISS.
So about 1 in 3 identical requests reached Open-Meteo again. Riders across Europe land on
different data centres and different instances, so real hit rates will be lower.

**Why it matters.** It's the known WHE-3 problem, now measured: cost grows with riders, not with
spots. **Fix:** finding 2, then the domain. **Effort:** covered by WHE-3.

### 4. The same forecast is fetched under several cache keys · `fragile` · sure (code)

- The client fetches 7 days starting from the **searched** day
  (`CachedForecastProvider.window`, `Sources/KiteCore/Forecast.swift`). A rider searching Saturday
  and one searching today ask for overlapping days under different `start_date`s, so the server
  caches them separately (`start_date` is part of the key, `server/src/forecast.ts` `cacheKey`).
  Up to 7 copies of each spot per hour, per instance.
- The model check refetches wind the main forecast already holds (same three models, same cells,
  one day only, `Sources/KiteCore/Confidence.swift:197`): a second key, a second set of calls,
  and the network dependency behind finding 1.

**Smallest fix.** Always fetch "today to +6" whatever day is searched; compute the model check
from the per-model series already in the main response. Removes finding 1's trigger in most
cases and multiplies cache hits. Risk: the check currently uses whole-day hours of one day,
the main fetch is the same data, so results should not change; needs a before / after on a few
real days. **Effort M** (engine change, Forecast accuracy's area).

### 5. Open-Meteo: the free tier won't carry even 100 riders a day as things stand · `fragile` · fairly sure (estimate)

**Per cold search** (nothing cached), per spot: Météo-France on the beach cell + ECMWF/GFS on the
sea cell (2 requests) + wave height (89 % of spots) + tides (11 %). Open-Meteo counts each
location as a call, and more than 10 variables as more than one (their pricing FAQ: "15 weather
variables … 1.5 API calls"); the ECMWF+GFS request has 14. So about **3.2 calls per spot**, plus
about 20 for the model check. Spots in reach at 200 km: Barcelona 41, Montpellier 44, Amsterdam
70, Lisbon 14. A typical cold search is **about 150–250 calls**.

Free tier: 10,000 a day, 5,000 an hour, 600 a minute, "applied by IP addresses and application",
with a warning that shared hosting gets limited earlier; non-commercial only, and "apps that have
subscriptions" count as commercial. So Pro on sale = paid plan required, whatever the volume.
Paid plans: Standard 1M calls a month, Professional 5M, Enterprise 50M+; prices aren't shown on
the page (Stripe checkout only).

**When the quota is hit today**: the Worker passes the 429 on and files one GitHub issue a day
(none so far: `gh issue list --label quota` is empty); phones then go straight to Open-Meteo for 10
minutes on their own IP (`ServerFailover`, `Forecast.swift:78`). If that fails too, missing spots
get a banner "N spots couldn't be checked right now" (`ResultsView.swift:84`), or the search shows
an error. Honest, except for finding 1.

**Cut that costs nothing to riders**: wave height is fetched for every sea spot on every search,
though it only matters to riders who picked flat or wavy (WHE-221). That's about 28 % of the
calls. Risk: changing the preference then needs a refetch. **Effort S.**

### 6. One person can switch off app reports for everyone for a day · `fragile` · sure (code)

At most 15 reports a day become issues, all riders together (`REPORT_ISSUES_PER_DAY`,
`wrangler.toml`), and one IP may send 2 a minute (`REPORT_LIMITER`). One phone, eight minutes,
and every later report that day is only logged, while the app still shows "Sent"
(`AboutView.swift:216`, the Worker answers 204 either way, `server/src/index.ts`). The cap
protects GitHub and the Claude triage budget well; the cost is silent loss of real reports.
Concurrent reports can also slip a little past the cap (count, then file, no lock): minor.

**Smallest fix.** Drop exact duplicates (same text) before counting, and read the skipped
reports in Workers Logs (`github_issue_skipped`) on bad days. Device attestation (App Attest) is
the real fix but **Effort M**; the dedupe is **S**.

### 7. Riders behind one mobile carrier address share one forecast limit · `fragile` · plausible (not tested live)

The per-IP limit is 100 units a minute, 1 unit per 50 uncached locations
(`FORECAST_LIMITER`). A cold 100-spot search is about 7 units, so about 14 cold searches a minute
per address. Carriers put many phones behind one address (the README's own reason for the
server). On a windy Saturday morning in a kite town, riders past that get 429, and the phone
then spends its own (shared) Open-Meteo quota. Not reproduced: it would need a load test, which
the rules forbid. **Fix:** count only after the cache works (finding 2), then revisit the number.
**Effort S.**

### 8. Workers free plan runs out around 8,000 riders a day · `polish` · fairly sure (estimate)

About 8 Worker requests per search (2 forecast + 2 marine per 100 spots, 2–6 for the check,
catalogue). Free plan: 100,000 requests a day. 10,000 riders × 1.5 searches ≈ 120,000: over.
Past it, Cloudflare errors and phones fall back to Open-Meteo for 10 minutes. **Fix:** Workers
Paid, $5 a month for 10 M requests. **Effort S** (an account switch).

### 9. A hung Open-Meteo leaves the spinner up to a minute · `polish` · plausible (code only)

Forecast requests use `URLSession.shared` with no timeout set, so 60 s by default. The 3 s hedge
covers a slow server, not a slow Open-Meteo on the fallback route. **Fix:** a 20 s timeout on
forecast requests. **Effort S.** Not reproduced.

## Costs and limits as riders grow

Assumptions: 1.5 searches per rider per day, 70 % cold on the phone (2 h disk cache),
about 200 Open-Meteo calls per cold search, about 8 Worker requests per search. Orders of
magnitude, not quotes.

| Riders a day | Open-Meteo today (≈30 % server hits) | With a working shared cache* | Workers requests | GitHub Actions | Apple Maps ETAs |
|---|---|---|---|---|---|
| 100 | ~15,000 a day (over the free 10,000) | ~10–30k a day | ~1,200 (free) | Not tied to riders: ≤15 report issues, ≤20 triage runs a day | Per device (45 per search cap), no shared quota seen |
| 1,000 | ~150,000 a day (≈4.5 M a month: Professional) | ~50–100k a day (≈1.5–3 M a month: Professional) | ~12,000 (free) | same | same |
| 10,000 | ~1.5 M a day (≈45 M a month: Enterprise) | ~60–120k a day, roughly flat from here | ~120,000 (Paid, $5) | same | same |

\* Shared cache = domain + finding 2 + finding 4. It then grows with spots × refreshes per data
centre (1 h lifetime), not with riders. A 3 h lifetime would divide it by about 3 (models update
every few hours; your call with Forecast accuracy).

## 3. What to cut or merge (server side)

- **The separate model-check fetch**: compute it from the main forecast (finding 4).
- **Wave height on every search**: only when the rider picked flat or wavy (finding 5).
- **The searched-day start date** in the fetch: always start today (finding 4).

## 4. What is good and should not be touched

- **Parameter whitelist is live**: `hourly=temperature_2m` → 400, `apikey` from a client is
  stripped. Nobody can use your quota for other data.
- **Failover**: the phone hedges after 3 s and stays on Open-Meteo for 10 minutes, so a dead or
  blocked server costs riders a few seconds.
- **Partial failures are told**: missing spots get a banner; a failed search clears the old
  answer instead of showing the wrong day's Go.
- **Report intake hygiene**: mentions and links neutralised, fails closed when GitHub can't
  count, no IP logged, 64 KB cap, non-JSON refused (live: 400).
- **Catalogue**: ETag/304, a broken push can't replace a good catalogue (server and app gate),
  last good copy if GitHub is down. 754 spots, 735 KB.
- **Quota alarm**: one GitHub issue a day when Open-Meteo says 429, so you hear about it.
