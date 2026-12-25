# Session handoff

Read this first in a new session, then `docs/TODO.md` (what's pending) and
`tools/spots/TO_CONFIRM.md` (spot questions). Last updated 2026-10-25.

## Spot improvement, 25 Dec: WHE-595 (Valencia, Murcia, Balearics, eastern Andalusia)
- Finished on atlas/t/whe-595, waiting for Ben's look: 26 -> 54 live spots. Report: docs/validation/complete-es-med.md.
- Tricky: Calp's town rules only allow S, SSW and SW wind. The row can't say that, so SE still scores there (see "For the Lead" in the report). Ibiza and Formentera are encoded as closed all summer, wider than the town ordinances, on purpose.
## Spot improvement, 25 Dec: French Atlantic south (WHE-599), in review, not merged
- 44 → 55 live. Riskiest fixes: Les Sables-d'Olonne archived (banned all year), Hendaye closed 1 May-8 Nov, Le Pointeau schools-only in summer, Saint-Jean-de-Monts moved from the pier to La Davière. Hourtin reopened all year. Report: `docs/validation/complete-fr-southwest.md`.
- **Why Hourtin changed:** the State leaflet reads like a winter-only rule; the order itself opens the marked zone all year. Read the scanned order, not the leaflet.
- **Before the push:** regenerate the AROME id list, and check the scan budget: WHE-599, 600 and 601 together add 41 French spots, about 700 calls a day.

## Lead, 24 Dec evening: pushed (resume here)
## Lead, 25 Dec night: version 1.5 archived (resume here)
- Ben asked for the new version (+0.1), texts and build. 1.4 has been live since 24 Dec. **1.5 (1) is archived on this Mac** (Organizer), merged into local main, **not uploaded, not pushed**. In it: every finished complete review (1,083 spots), tide times 30 min later and lagoon delays (WHE-583, 584), Sotavento's shore (WHE-609), refreshed AROME coverage (WHE-605, 606). Not in that archive: northern Spain (WHE-597), merged into main right after it.
- **Store pages: English, Spanish, French, Portuguese (Portugal) only.** Ben never created the German, Dutch or Brazilian pages. The texts start from the live ones because he edits them when pasting (name "Where To Kite", no place names, "On kite où"): fetch them again (itunes.apple.com/lookup) before writing the next version. The app itself keeps German and Dutch: I read his message as being about the store pages.
- **Push the spot list before 1.5 goes live.** A phone takes the newest list by date: if CI or anyone rebuilds the old one after 25 Dec, it would replace the new spots in 1.5.
- **main is ahead of the 1.5 (1) archive:** northern Spain takes the list to 1,093 spots. Riders get it with the list push, or in a rebuilt 1.5 (2) if Ben wants it bundled.
- **Two things block that push (WHE-608).** 1.4 apps refuse a list where the Hourtin ban disappears (`CatalogGate.lostBans`). And the preload would cost 8,702 calls a day against Ben's 8,000 ceiling, so one server test is red on purpose: he chooses, don't relax it.
- FR-atlantic.csv, ES.csv and PT.csv conflict in git because zones share a file: merge them row by row, keyed by country and name. When combining built lists, key islands by id and name (Sardinia, Cuba and Ireland share ids with others).

## Lead, 24 Dec evening: pushed (resume here)
## Lead, 25 Dec: spot preview on Ben's iPhone (resume here)
- Ben asked for the new spots on his phone. Branch `preview/spots-25dec` (worktree /private/tmp/wtk-phone) merges every finished complete review (WHE-592 to 596, 598 to 601) and carries a rebuilt `Data/spots.json`: 1,083 spots. Debug build installed on his iPhone; the live list is untouched and nothing is merged to main or pushed. WHE-597 is unfinished and left out.
- FR-atlantic.csv and ES.csv conflict in git because the zones share a file; no row was edited twice, so a row-by-row merge works. Reuse the preview branch when he says merge.
- Publishing is blocked by two things (card publish-spots-blockers): the app's gate refuses a list that loses the Hourtin ban, and the preload would pass the 8,000-call ceiling.

## Lead, 24 Dec evening: pushed
- **Pushed with Ben's OK (WHE-585):** main is at cd5b718, with Product and Spot improvement merged and the 947-spot list built on the Mac. This replaces every "nothing is pushed" line below. The CI catalogue build it triggered may hit its 2 h limit again; that's harmless, the list is already in the commit.
- **1.4 (4) is submitted to Apple** (Ben, 24 Dec). It doesn't have the tide work (WHE-570, 579, 582) or the short no-spot line (WHE-581): those go in the next version. On 1.4 (4), Sotavento gets only its ocean side from the pushed list, because old apps ignore `tidalSides`.
- **Scan list (WHE-586): deployed 24 Dec 18:31**, version b9365133 (before: 2fd9a94c). Ben chose to stop at Portugal: FR, ES, MA, MU, CH, BR, PT, no Italy, to keep calls free in case another country takes off. I kept France: his reply didn't name it, but he said to stop after Portugal in a list that starts with it. Checked after the first scan (19:00 to 20:00 UTC): 346 of 362 spots fresh, full `X-Scan-Hits` for MU, CH and BR, about 6,020 calls a day computed from the stored tiles. Tile 20_0 (Ebro delta to Castelldefels, 16 spots) missed its Météo-France job at 19:04 UTC, cause not looked up in the logs; it retries at 22:04 UTC and goes on demand meanwhile. The commit isn't pushed. The scan notes further down about 15 countries are superseded.
- **Not merged:** atlas/forecast-accuracy (changes gusts on days 0-3 in Forecast.swift) and atlas/france-atlantic-spots (Les Hemmes de Marck pin, WHE-543). They weren't in what Ben approved.
- **Live and checked at 18:31:** the server serves the 947-spot list. GitHub CI for the push was still running and the catalogue build still queued: look at both (`gh run list`). If the build commits a new `Data/spots.json`, pull before anything else.
- **The latest commits on main aren't pushed** (seven-country scan list and handoff updates). Ben's "yes" covered the spot-list push only, so ask before pushing again.
- **Finished since the merge, not on main:** Brazil (WHE-590: Atins, Lagoinha), Portugal (WHE-591: Tróia, Murtosa pin moved; in review) and tide times 30 min early (WHE-583; in review, waits for Ben's OK since it changes grades at every tide spot). WHE-583 and WHE-591 both edit PT.csv. If WHE-583 goes in for all spots, Alcochete's 60 min delay must shrink by the same amount. Merge them together, then one rebuild.
- **Gotchas from this merge:** `git merge --ff-only main` fails on atlas/spot-improvement (it has moved on), so it needs a real merge of main. The full rebuild took about 20 min while a ticket ran its own build; its log looks frozen for most of that, check CPU time with `ps`. Tests read the real catalogue and the default scan list, so rerun them after changing either.
- Ben's PNG copies of the store screenshots are in `git stash` ("Ben's PNG copies..."); Product's set took their place.

## Lead, 24 Dec, later
- **Where I stopped:** three questions asked twice, still unanswered: deploy the 15-country scan list (WHE-586)? merge, test and push the spot and tide fixes (WHE-585)? was 1.4 (4) submitted to Apple? Nothing is pushed or deployed. He asked for the list, but hasn't said yes to the deploy.
- **After the scan deploy:** follow the `deploy-worker` skill, then look for `scan_slice` lines and the day's call total after the next scan (UTC 01, 04, ... 22), and an `X-Scan-Hits` above 0 on a Mauritius search. New countries are only served once their first scan has run.
- **Italy is my choice, not Ben's:** he had dropped it, I put it back (1,019 calls a day, in reach of Swiss and French riders) and told him. If he objects, take IT out of `SCAN_COUNTRIES`.
- **Calls follow the number of spots**, about 17 a day each. The scan test assumes 7 % saved by shared grid cells; if it fails after spots are added, re-measure with `server/scripts/scan_probe.py` before dropping a country. The probe can hit Open-Meteo's per-minute limit (429); it retries by itself.
- **Canaries (WHE-589, now "done" on the board, not merged by me):** El Cotillo added, Pozo Izquierdo and Teguise rules now in the warnings. Spot improvement says it did not check every pin on satellite, which the card asked for. I haven't reviewed that branch.
- **Suggested to Ben, no answer:** a United States spot ticket (biggest market, only 3 spots). No card exists.
- Ben chose a new forecast scan list: keep France, Spain and Morocco, then Mauritius, Switzerland, Brazil and Portugal in that order, stopping at 80 % of Open-Meteo's 10,000 free daily calls. Those fit at 5,970, so he asked for the most relevant others up to 8,000: Italy, Egypt, South Africa, Cape Verde, US, Mexico, Dominican Republic, Colombia (I chose them; 7,576 in all, room for about 24 new spots). Greece and Great Britain go on demand. The scan now uses the local day in the Americas and Mauritius, not the Paris one. The code is on main, **not deployed**: it waits for his OK. A server test holds the 8,000 ceiling.
- The live Worker is 2fd9a94c (22 Dec), the same server code as main before this change, so the deploy changes only the list and the local-day rule.
- The scan reads the catalogue from GitHub, so spots that aren't pushed (Yvonand, Portalban, the corrected Le Morne) are neither scanned nor shown until WHE-585 is done.
- Ben expects traffic from Switzerland and Mauritius soon: their spot cards come first, then the Canaries, Brazil and Portugal.

## Lead, 24 Dec
- **Nothing is pushed.** main is 29+ commits ahead of origin, and riders still get the old spot list (942 spots, Le Morne on the wrong shore). I asked Ben three times whether to push and he hasn't answered; the question is now on the board ("Send the corrected spots to riders").
- **Finished work waits outside main.** atlas/spot-improvement: 39 hidden spots (WHE-573), two more Mauritius spots (WHE-575), 32 summer-closure lines (WHE-574). atlas/product: PNG screenshots (WHE-561), short "no spot" line (WHE-581), tide unknown capped at Worth a try (WHE-570), Dosses on the south shore (WHE-572), Sotavento lagoon at 0.55 m (WHE-579), Alcochete tides (WHE-582).
- **1.4 status is unclear.** Ben uploaded 1.4 (4) and WHE-565 is marked done, but nothing I have seen says it was submitted to Apple. Product then advised against submitting (4), because it shows Sotavento's lagoon without the tide rule. Ask him before archiving 1.4 (5). The pushed list matters for (4) as well: once a `sides` lagoon without `tidalSides` is public, old apps can show the dry-lagoon Go; `tidalSides` is ignored by older apps, so push only after merging WHE-579.
- **When merging:** Localizable.xcstrings by JSON key, never git's text merge (Product's notes). Rebuild the full catalogue on the Mac (about 10 min with a warm cache; the CI build has timed out twice), because Alcochete, Dosses, the closures and the new spots only reach the app through `Data/spots.json`. Leave the review-only UI tests off main. `python3 tools/check_store_texts.py` after any store text edit.
- **Uncommitted files in docs/store/6.9 are not mine.** PNG copies of screens 1 to 4 and deleted JPEGs 5 and 6, there since the night of 23 Dec. App Store Connect refused the JPEGs, and WHE-561 has the full PNG set on atlas/product. They may block that merge: look at them before replacing anything.
- **Worker:** any deploy needs Ben's OK. WHE-579 changes the scan plan (tides for `tidalSides`), harmless until deployed. Scanned every 3 h until the new list is deployed: FR, ES, PT, MA, GR, IT, GB; waves and water temperature on demand.
- Reminder of open advice: the feature review's three ideas (WHE-567: nearest working spot on a longer drive, say when all four days are flat, a Share button) have no cards. That card was closed without Ben picking any in this conversation.

## Lead, 23 Dec evening
- WHE-580 (Mauritius hidden from searches) was a false alarm: `access: ferry` plus an `island` outline is the normal, working state for an island country. Only ferry spots with no island are hidden (WHE-573), so Mauritius needs no road anchor. Checked with real searches from five places on Mauritius and one on Rodrigues.
- Ben: coverage is worldwide now, so no store text says "Europe and Morocco" any more, and `check_store_texts.py` flags it if it returns. Ben has uploaded 1.4 (4).
- **1.4 (4) is the last archived build** (uploaded by Ben). It has no alerts and the new spot list: 944 spots, built on the Mac, with Le Morne, Long Bay, Punta Chame, Poé, Gâvres and Sotavento changed, and Yvonand and Portalban added. Spot improvement and App reviewer branches are merged; `ReviewTabsTests.swift` was left off main on purpose.
- The store texts had gone stale: they promised wave height under each hour (removed in WHE-554) and missed spot search, the Weather tile, temperatures and beach groups. All seven languages are fixed.
## Product, 24 Dec: tide delays inside lagoons (WHE-584, review)
16 spots (Wadden Sea, Arcachon, Paulinapolder, Murtosa) got their own tide delay, 20 to 150 min, in the CSV `tide` column. Measured against official gauges and tables; evidence and the spots left alone for lack of an official source: docs/review/whe-584/lagoon-delays.md. Nothing changes in the app until `Data/spots.json` is rebuilt (CI or the Lead). Tricky: near Harlingen the source answers differently a few hundred metres apart, so don't move that point.

## Product, 24 Dec: tide unknown (WHE-570)
- A tide spot with no tide data is now Worth a try at best (69) and says "Tide not checked", where it used to skip the tide rule and could show Go 100 at low water. Waiting for Ben's OK on the rule. Not in 1.4 (4).
- Alcochete had no tide data (the only one of 88). WHE-582 reads it off Belém, 60 min later (`tidePoint` in the catalogue), measured on the official 2026 table: see `docs/review/whe-582/alcochete-tide.md`. It needs both a new build and a rebuilt `Data/spots.json`; no Worker deploy. Older apps ignore the field and stay capped.
- Found on the way: the tide model runs about 30 min early at every open-coast Portuguese port. Not corrected. If it is one day, take the same minutes off Alcochete's 60.

## Lead, 23 Dec evening (resume here)
- WHE-580 (Mauritius hidden from searches) was a false alarm: `access: ferry` plus an `island` outline is the normal, working state for an island country. Only ferry spots with no island are hidden (WHE-573), so Mauritius needs no road anchor. Checked with real searches from five places on Mauritius and one on Rodrigues.
- Ben: coverage is worldwide now, so no store text says "Europe and Morocco" any more, and `check_store_texts.py` flags it if it returns. Ben has uploaded 1.4 (4).
- **1.4 (4) was the build to submit, until WHE-579 (below).** It has no alerts and the new spot list: 944 spots, built on the Mac, with Le Morne, Long Bay, Punta Chame, Poé, Gâvres and Sotavento changed, and Yvonand and Portalban added. Spot improvement and App reviewer branches are merged; `ReviewTabsTests.swift` was left off main on purpose.
- The store texts had gone stale: they promised wave height under each hour (removed in WHE-554) and missed spot search, the Weather tile, temperatures and beach groups. All seven languages are fixed.
- Screenshots were not reshot: no clean Go day near Barcelona before 27 Dec. The spot page shot predates the Weather tile, so it shows two tiles where the app now shows three.
- Sotavento's dry lagoon (WHE-579, 24 Dec): fixed on its ticket branch. The lagoon side counts only from a 0.55 m sea level, the closest match to the school's 2025-26 tables, and is published in `tidalSides`, which older apps ignore. 1.4 (4) doesn't have it: don't submit that build. See `docs/review/whe-579/lagoon-tide-rule.md`.
- Ben withdrew Go alerts from the app ("we're not ready for it"). `GoAlerts.isAvailable` is false: no switch, no background check, no stored search origin, and the background keys are gone from Info.plist. The code stays for WHE-557; the comment in `GoAlerts.swift` says how to bring it back. The 1.4 (2) archive still has alerts, never upload it.
- Ben asked for three critical reviews on Opus 5.6: code (WHE-566), features (WHE-567) and spots (WHE-568), high-impact changes only, "don't invent some". All three are done and merged, chosen because it didn't build any of it. Each report is one page, at most 5 recommendations, in `docs/review/2026-12-23-*.md` on its ticket branch.
- Models: I pinned the App reviewer to `claude-opus-5-6` in Atlas's agent settings (it was the generic `opus`). Atlas's setting is passed as `--model` on each run. To change it: POST `/api/agent-config` on 127.0.0.1:4747 with project `wheretokite`, header `x-atlas: 1`.
- Gotcha: a card set to ready starts by itself with its note as the instruction, so no dispatch is needed. Atlas runs at most 4 tickets at once.

## Lead, 21 Dec
- I deployed the Worker from atlas/t/whe-563 with Ben's OK (version 4fdc72f6). It allows `temperature_2m` and `sea_surface_temperature`, and the scan's mf and waves jobs now carry them. A 100-spot live check returned 200, with 0/100 scan hits until the next cron slice. The live server now runs WHE-563's code, which isn't on main yet, so merge that branch before any other Worker deploy or the next deploy will undo it. Rollback: `npx wrangler rollback`.
- WHE-562 (App Store badge on /support and /privacy) is still not deployed.
- Direction from Ben (21 Dec): focus on the free app and on traffic. Pro (WHE-317) is parked as an open discussion. The idea he liked is one-week trip planning with the odds of each spot working. He rejected ads and search limits, and dropped the in-app rating prompt (he'll ask his contacts for reviews himself).
- Open with Ben: WHE-552, the marketing plan (four choices in `docs/MARKETING_PLAN.md#1-decide`). I recommended keeping the "Europe and Morocco" positioning for WHE-556's question.
- Where I stopped: Product is installing an integration build on Ben's phone (product branch plus finished ticket branches 554, 555, 557, 560, 561, 562 and 563). Spot improvement has WHE-564 (Penthièvre and Gâvres two-sided spots: Gâvres's locator is the village tip, not the Grande Plage). Next: merge the reviewed ticket branches into main (merge-workstream skill), then 1.4 submission once Ben pastes the WHE-560 texts.
- main has several local commits that aren't pushed. Push only after Ben's OK, and build the full catalogue locally first (see 19 Dec).

## Lead, 20 Dec
## Product, 21 Dec: WHE-555 spot search (review)
- Pull-down "Find a spot" on Kite and Favorites searches the whole catalogue; a spot outside the results opens scored on its own (favourite-style run, no drive limit). Hidden until pulled, as Ben wanted it discreet. Also filled 15 missing de/nl strings that had turned LocalizationTests red.
## Product, 20 Dec: WHE-557 free Go alerts (review)
- Built entirely on the phone: iOS background refresh reruns the rider's last search for today (before the session) and tomorrow and posts a local notification for the best Go, once a day. Chosen over server push because it needs no APNs key, no account, no scoring port to TypeScript, sends nothing new off the phone, and its forecasts come from the scan cache (no extra Open-Meteo calls). Cost: iOS decides when it runs, and a force-quit app gets no checks. Ben must OK that trade-off.
- Gotcha: the app now has an Info.plist (background keys). Its version keys point at $(MARKETING_VERSION): without that, xcodegen writes 1.0 and it wins.
## Product, 21 Dec: WHE-560 store page for 1.4 (review)
- Version is 1.4 (1). The store texts for every language now live in one place, [Version 1.4: paste this](docs/APP_STORE_CONNECT.md#version-14-paste-this); the WHE-330 audit points there. `python3 tools/check_store_texts.py` checks lengths, keyword repeats, "900", Europe and Morocco, Pro mentions and stray non-Latin letters (it caught a Cyrillic "е" on the first run). Run it after any edit.
- What's New lists only what's merged since 1.3.2 (waves, 4-day strip, next good day, offline, German/Dutch, chart VoiceOver). Beach groups (WHE-27) aren't merged: their lines wait at the end of the section. Temperatures were never built.
- The 16 newest app strings had no German or Dutch; added here so the "now in German and Dutch" line is true. New strings since WHE-144 must get de/nl too.
## Product, 21 Dec: WHE-561 store screenshots (review)

New 1.4 set in `docs/store/6.9/<en|es|fr|pt>/`, six captioned screens from a clean Go day
(Riumar, Wed 23 Dec, from Barcelona). Reshoot with the `store-screenshots` skill: the test is
language-proof and `tools/store_captions.py` holds captions and order. Found and fixed a score
ring that showed 100 as "1…". "Before you go" lines are English in every language.

## Product, 20 Dec (WHE-551)
- Traffic measurement proposal in `docs/TRAFFIC_TRACKING.md`, waiting on Ben's pick. Key point: server-only counting misses searches answered from the phone's forecast cache, and riders can't be counted without an ID unless the phone flags its first search of the day / week. The repo is public, so the weekly numbers can't go in a GitHub issue.
## Product, 19 Dec: WHE-310

The spot page now has a day strip (the plan's days, same hours, from the forecast the search already cached). It's in review. The open question is whether tapping a day should open that day's page; for now it doesn't. The strip hides itself when the page came from an older result than the current one.

## Lead, 19 Dec (resume here)
## Product, 20 Dec: WHE-142 waves tile (review)
- Ben: nothing that costs extra Open-Meteo calls. So only a Waves tile on the spot page (`SpotRecommendation.waveSummary`, `SeaState.swift`), shown when the search already has wave height (sea spot + flat/wavy choice). Air/water temperature and swell would each need a call per page view: left out. Study kept in docs/WAVES_TEMPS_STUDY.md.
## Lead, 20 Dec (resume here)
- Marketing has started. WHE-552 has a plan draft in `docs/MARKETING_PLAN.md`, and the WHE-330 audit report was copied onto main so its links work. WHE-551 (traffic numbers, without any outside tracking tool) is with Product. WHE-553 (MySpots / KiteSpots comparison) is with the App reviewer, and the plan's positioning gets revised once it lands.
- The plan's key gate is the Open-Meteo paid plan (WHE-12) plus the domain (WHE-3), both before the March push. A busy weekend on the free quota would break searches.

## Lead, 19 Dec
- main is 6 commits ahead of origin and nothing is pushed: 1.3.2 handoff notes, the WHE-321 sea-pin fix, and the private.coffee Overpass fallback. Push only after Ben's OK. Before that push, build the full catalogue locally: pin moves change about 30% of positions, so the CI catalogue build would time out.
- Overpass, 17 Dec: overpass-api.de refused connections and mail.ru returned 504, so private.coffee was added as a third endpoint (`OVERPASS_ENDPOINTS`). Workstreams were told to merge main to get it.
- WHE-3 (domain) parked on 19 Dec, at Ben's question: still relevant but not urgent, since the scan already serves 7 countries. Unpark it at launch or when Open-Meteo calls near 10,000 a day, with WHE-12.
- Lead cards: none open. WHE-317 (Pro offer) is waiting on Ben.

## Lead, 17 Dec
- WHE-321: the build now pulls pins that sit in the sea (within 300 m) to 30 m inland (`pull_ashore` in `tools/build_spots.py`), with guards against piers and rocks. Spain and France: 94 of 302 pins moved, with no facing or Apple-check changes. The commits are local on main and wait for Ben's OK. Before pushing, build the full catalogue locally: about 30% of pins get new positions, so the CI build would hit its 2 h limit.
- Gotcha: when Overpass is overloaded it sometimes returns an empty answer with no error remark, and the build caches it (Valdoviño's beach lookup; deleted). A beach length that disappears after a rebuild is usually this.
- Gotcha: never `pkill -f <pattern>` in the same shell command line that contains the pattern: it kills its own shell.

## Lead, 9 Dec
- Catalogue rebuilt locally (the CI run kept hitting its 2 h limit) and pushed: 795 spots. It drops Hungary (Siófok archived), and phones refuse a download that loses a country compared with their bundled list. So 1.3 build 1 must never ship: the build number is now 1.3 (2), CI is green, and Ben archives and submits build 2 (WHE-307).
- WHE-303 forecast scan is live (Worker c1a7c919, SCAN KV 87afa4d7…, cron every 3 h from 01:00 UTC, 7 countries, about 8,700 Open-Meteo calls a day). Not yet seen running: check the logs for scan_slice lines, X-Scan-Hits > 0 on a Spain search and the daily call count. Lever if the quota bites: SCAN_SLOW_COUNTRIES="GB". Rollback: `npx wrangler rollback`.
- Gotcha: Xcode's licence needs re-accepting (`sudo xcodebuild -license`, Ben only). Until then git, python3 and swift fail; prefix commands with `DEVELOPER_DIR=/Library/Developer/CommandLineTools` (swift test still fails: no XCTest there, so CI runs the tests).
- Gotcha: /v1/forecast rejects forecast_days; use start_date/end_date in test requests.
- WHE-311 parked by Ben. Product is on the Xcode 27 work and has been told to merge main.

## Working with Ben
- Ben is the kite domain expert (rides around Barcelona). Claude builds the code and explains
  the decisions; Ben decides on spots, rules and product.
- Ben writes in English or French; answer in the language of his message.
- Ben reviews and merges; he wants processes automated, with his review as the only manual step.
- Run at most ~2 subagents at a time (usage limits).

## Hard rules
- Signing: since 2026-10-22, Ben commits `DEVELOPMENT_TEAM = YMM4B4C582` in
  `App/WhereToKite.xcodeproj/project.pbxproj`. It isn't in `App/project.yml`, so `xcodegen`
  drops it: check it's still there after a regeneration.
- `.atlas/` (board, stream notes) is Atlas working state, gitignored. Keep the board up to date
  as described in `CLAUDE.md`.
- Project overview, layout, commands and rules: `CLAUDE.md`.
- Competitor data (Windy, Windguru, Kite Croissant…): look at it like a visitor, as a benchmark
  only. Never scrape, never read their internal APIs or page code, never copy positions or
  lists into the catalogue. Every spot is located from OpenStreetMap through our pipeline.
- Accepting consent banners, publishing anything public (releases, pages) and account actions
  need Ben's explicit OK.
- Test server changes at real size (a 100-spot forecast request), not with 2 spots.
- Don't send Ben's email anywhere.

## What exists
- **App** (`App/`, SwiftUI, XcodeGen): version 1.0, `PaywallMode.freeOnly` (Pro hidden).
  Free plan: 1 own spot, 3 h drive, top 5, 4 days ahead; water sector, second side and tide
  rule are free; "Next good window" and score weights are Pro.
- **Engine** (`Sources/KiteCore`): scoring, safety (thunderstorm, dark, seasonal bans = score 0;
  rain −15% from 2 mm/h, −40% from 5 mm/h), tides, next good window. CLI in `Sources/kite`.
- **Catalogue**: 618 spots (307 free, 311 Pro), 54 with bans, 29 countries.
  Source of truth: `tools/spots/*.csv` → `python3 tools/build_spots.py` → `Data/spots.json`.
  Rules in `tools/spots/README.md` (famous spots only; tiers basic / pro / archived; `banned`
  column; Catalan beaches banned 1 Jun–30 Sep outside authorised zones, applied by default).
- **Server** (`server/`, Cloudflare Worker) — live at
  `https://wheretokite-api.wheretokite-api.workers.dev` and used by the app (`AppConfig.serverURL`).
  Forecast / archive / marine proxy with a per-location cache, `/v1/catalog` (from GitHub
  `main`), `/v1/report` → GitHub issue, `/v1/feedback`, `/v1/diagnostics`, `/privacy`,
  `/support`. Deploy: `cd server && PATH=~/.local/node/bin:$PATH npx wrangler deploy`.
  Secrets set: `GITHUB_TOKEN` (Issues on the repo). Not set yet: `OPEN_METEO_API_KEY`,
  `OPERATOR_NAME` / `CONTACT_EMAIL` vars. Free plan limit: 50 subrequests per request →
  the cache makes at most 40 Cache API calls per request (none on workers.dev).
- **GitHub automation** (`.github/`):
  - `report-triage.yml`: a `report` issue (filed by the server as Ben) → Claude checks the claim
    with sources → PR editing `tools/spots/` only, or a comment (closed / needs-human /
    app diagnosis). Prompt in `.github/triage/prompt.md`. Add the `triage` label to re-run.
    Daily cap 20. Secret `CLAUDE_CODE_OAUTH_TOKEN` (Ben's subscription).
  - `claude-followup.yml`: Ben comments `@claude …` on an issue or PR.
  - `catalog-build.yml`: push to `tools/spots/**` on main → rebuild and commit `Data/spots.json`
    (refuses if the Apple Maps check is unavailable or the spot count drops > 10%).
  - CI starts from the `osm-cache` release (snapshot of `tools/.osm_cache`); refresh it after big
    catalogue changes (command in `server/README.md`, needs Ben's OK: it's public).
  - Verified end to end on 2026-10-21 (issue #1 closed with sources).
- Node is in `~/.local/node/bin`; `gh` is logged in as benjcvd with the `workflow` scope;
  Wrangler is logged in to Ben's Cloudflare account; the Claude Chrome extension is connected.

## Decisions taken
- No user accounts (Apple ID holds purchases, iCloud for own spots, anonymous install id for
  alerts). Sign in with Apple only for community features / Android later.
- Pro sold through the App Store (StoreKit 2), Small Business Program (15%).
- Costs at ~10K free users ≈ €40–45/month (mostly fixed: Open-Meteo plan, Cloudflare) + Apple
  €99/yr + domain; a custom domain is needed for the shared cache before scaling.
- Every launch is its own spot for now; sub-spots / grouping is an open design question
  (proposal in `docs/TODO.md`).

## Where we stopped (2026-10-22)
- Barcelona-area benchmark vs Windy done; 24 spots added (commit 1aed7f2). Open questions
  for those are in `TO_CONFIRM.md`; Ben has no answers yet: keep them flagged as is.
- Next on Claude's side: App Store text and screenshots for TestFlight.
- Next on Ben's side: name + contact email for the privacy policy, Apple Developer account,
  domain.
- Web-verified pass on the wave-2 countries still to do (fresh session = fresh web budget).
- Team (2026-10-24): a Lead (Ben's main session: board, merges, anything public) and three
  workstreams so topics run in parallel without touching the same files: **Spot improvement**
  (catalogue only, Sonnet, one region per card, commit then stop, because long runs hit usage
  limits and lost work twice), **Release** (store page, privacy answers, TestFlight; no
  features) and **App** (app, engine, server; `backend-engineer` as its server helper). Roles
  in `.claude/agents/`, skills in `.claude/skills/` (`merge-workstream`, `deploy-worker`,
  `store-screenshots` added); not committed yet. Release and App still have to be created in Atlas.

## Where we stopped (2026-10-23)
- Spot improvement merged into main (c261e03): Portugal and Morocco web-verified, 4 PT spots
  added, Moroccan spots routed from Moroccan cities (they were all `access: ferry`, so hidden).
- App fix (6994a96): searches keep spots on the origin's continent (`Continent` in
  `DriveTime.swift`), otherwise Tarifa would get Tangier as a 40 min drive.
- Pushed on 2026-10-25; CI rebuilt the catalogue (cadff53, 626 spots, 9 in Morocco) and the server serves it.
- v1 / App Store: the list of what's missing is on the board (`v1-*`, `tf-*` cards): privacy
  contact, App Store Connect app, EU trader status, App Privacy answers, store text and
  screenshots (Claude), archive and upload.
- 2026-10-25: v1 ships in English, Spanish and French (Ben's call), with a Language row in
  the Me tab that opens iOS's per-app language setting (chosen over a flag: flags are
  countries, and iOS's picker also switches dates and the store page). The contact email is
  necessary (GDPR, App Review) but the repo is public, so it's a Wrangler secret and the
  pages write it as HTML character references; the deploy itself is blocked for Claude, so
  Ben runs it.
- 2026-10-25 16:30: from Ben's connection, the Worker's two IPs (188.114.96.5 / .97.5) timed
  out while other Cloudflare sites answered: probably a Spanish ISP block during football
  matches (unconfirmed). The app has no fallback yet, so Spanish riders could lose search on
  weekend afternoons; Product has a card to fall back to Open-Meteo directly.

## Where the Lead stopped (2026-10-25, 23:45)
- Everything is merged and pushed (main d9fd046) and the Worker is deployed with the privacy
  text about the direct Open-Meteo fallback. Team setup (`.claude/`) is committed. Deploys and
  pushes worked for Claude tonight after Ben's OK.
- Server fallback (WHE-50, Product): after 3 s without an answer the phone also asks
  Open-Meteo directly and keeps the first answer, then skips the server for 10 min. Cause:
  Spanish ISPs block shared Cloudflare IPs during LaLiga matches (parked card on a real fix).
  To check the live Worker during a block: `curl --resolve <host>:443:104.21.48.1 …`.
- Free plan is now 4 forecast days (Ben: "2 days is shit"); Pro keeps 7. Store texts in
  EN/ES/FR say "four days ahead".
- Screenshots (WHE-9, review): Ben wants real forecast days, not archived ones. The test
  `StoreScreenshotsTests` uses the live forecast from Barcelona; `TEST_RUNNER_SHOTS_DAY=N`
  picks day N (0–3). Dedicated simulators "Shots 6.9" / "Shots 6.3" (don't share the booted
  ones with workstreams). Current set: Wed 28 Oct, Leucate top, 8 per size in `docs/store/`.
  Ben is uploading them; `07-add-spot-map.png` was rejected as "invalid dimensions" though it
  is 1320×2868 (probably dragged from the 6.3 folder): a JPEG copy sits next to it.
- `xcodegen` drops `DEVELOPMENT_TEAM` (happened again tonight): re-add it after every regen.
- Next for v1: Ben finishes the screenshots, Spanish/French store pages (WHE-49), Windguru
  check (WHE-51), then the first TestFlight build (WHE-10).

## Product stopped (2026-10-26, 20:10)
- Forecast confidence is now per spot (WHE-54, in review): the models are compared at the top
  10 spots in one request, after ranking, instead of at the start point. Why: on 27 Oct the
  check said "High" from a calm Barcelona while the question was Sant Pere, 2 h away. Spots
  where the models disagree lose up to 15 % (`ScoringRules.agreementFactor`), which Ben must OK
  since it touches ranking. Tricky: the start area no longer leaves the phone for this check,
  so the privacy texts over-declare (safe, left as is).
- Model backtest (WHE-58, in review), 27 Oct: [docs/MODEL_BACKTEST.md](MODEL_BACKTEST.md). Against
  official stations, the beach grid cell beats the offshore one for every model, and a mean of
  AROME, ICON and ECMWF beats "best match". Ben decides whether the app switches. Tricky: the
  stations are on land, so the absolute bias is not the water's.

**Forecast accuracy, 27 Oct.** The second look at the 3-model blend (WHE-61) found it reads too
low for riders: ECMWF's "beach" cell sits 11–17 km inland, and the blend's win on error comes
mostly from matching land stations that read low. Recommended to Ben: AROME and ICON on the beach
cell, ECMWF on its sea cell. Waiting for his pick before any app change; WHE-58 stays unmerged.
Torroella de Montgrí has no wind sensor, so Pals has no close station. Wind measured on the water
(buoys) is the missing piece.

**Forecast accuracy, 31 Oct.** The 28 Oct station check (WHE-60) couldn't run: Meteocat's open
feed has a network-wide hole from 26 Oct evening to 30 Oct. Checked 26 and 30 Oct instead from
the day-ahead forecast archive: two light days, a tie between setups; the old offshore cell
called a false go at Sant Pere on 30 Oct, and the WHE-61 pick read a few knots high that day.
Windy-day evidence still has to come from the buoys card (WHE-62).

**Forecast accuracy, 1 Nov.** The Spain/France backtest (WHE-72, in review) scored five setups
against 36 shore masts and 86 weaker stations over 8 Aug–30 Oct (AROME's day-ahead archive
starts 8 Aug). Option 1 (AROME + ICON beach, ECMWF sea) wins on error and false alarms in France
and mainland Spain but reads far too low in the Canaries (no AROME; ICON and ECMWF coarse), so
the recommendation is Option 1 with the Canaries kept on best match; Ben's answer there settles
WHE-61. Tricky: the Météo-France mirror on data.gouv froze in June (use the OVH bucket);
Open-Meteo silently drops out-of-range models from multi-model requests; ECMWF's sea cell is
~13 km out, so any "cap the sea cell" rule sends it back inland. Still no water truth (WHE-62).

**Forecast accuracy, 1 Nov.** Buoys settled the level question (WHE-62, in review). Open
Copernicus buoy data, no account. Offshore (Begur, Tarragona) the models are right; 2.3 km off
Canet every setup reads low, and the 3-model beach mix is the lowest (about 4.5 kn on the best
2 h, half the go days missed). The land stations were reading low because of shelter. That
reverses the WHE-61 pick: the recommendation is now to keep today's best-match sea-cell setup and
test an AROME-first blend on the sea cell next. Weak spot: only one near-shore buoy, in France;
there's no open wind measurement on the water near Barcelona.

**Forecast accuracy, 1 Nov.** WHE-63 replayed 42 afternoons (20 Sep–31 Oct, 150 min from
Barcelona) through the app's real ranking, forecast a day ahead (`kite --replay`, fed by
`tools/backtest/replay.py`). Today's offshore best-match setup says "go" on almost every day and
most of its checked picks had no wind; the beach-cell setups are much better on that, at the cost
of a few missed days. Tricky: the absolute hit rates swing with the land-vs-water gap, which only
buoys (WHE-62) can settle, and half the top picks (Roussillon, L'Estartit, Pals, Fangar) have no
station at all. Open question to Ben on Riumar in mestral; easterlies at Torredembarra are under-read
by AROME and ICON (new card).

**Forecast accuracy, 31 Oct (later).** Option 1 is built (WHE-61, commit 6e9894c on the
forecast branch): AROME and ICON on the beach cell, ECMWF on its sea cell, two Open-Meteo
requests per batch merged before the blend, forecast cache key v4. Verified live at Salou
(app value = hand mean). Not on main until Ben says yes. Tricky: the confidence badge still
reads ECMWF on the beach cell; and a failed request for either cell fails the whole batch on
purpose, so the app never shows a blend missing a member.

**Forecast accuracy, 1 Nov (later).** WHE-78 tested "AROME 1.3 on the sea point for 2 days, then
best match" (in review, recommend not shipping). AROME stops at 2 days, so days 2+ are today's
setup; and on the day-before forecast, best match already *is* AROME 1.3 at Sant Pere, the POEM
spots, Hyères and Brittany, so WHE-62's near-shore buoy win was today's setup all along. At the
other 24 spots it reads 2–3 kn high on masts and ~1 kn high at open-sea buoys: more go days caught,
half of them false, worst in Catalonia. The open choice is still today's setup vs option 1.
Tricky: the previous month's Copernicus buoy file appears late; `buoys.py` falls back to daily files.

**Forecast accuracy, 1 Nov (WHE-84).** The 24 % Spain Go hit rate came from the Catalan Meteocat
masts, which read about half the forecast in every direction while the Begur and Tarragona buoys
agree with the models. Height, time base, averaging and the go/offshore rules were checked and
cleared. With those masts out of the truth, a Go tuned to 85 % per day ahead (one method
everywhere) lands at 82–97 % on unseen weeks in France, southern Spain (days 0–1) and at the buoys;
a separate 70 % "Most likely" band doesn't hold up. Catalonia itself stays unverified (no wind
measured on the water near its beaches). Tricky: Open-Meteo's daily quota is shared across agents.
Run the backtests with `BACKTEST_OFFLINE=1` to use the cache only.

**Forecast accuracy, 2 Nov (WHE-86).** The Catalan ports publish no open wind data (Puertos del
Estado serves sea level only). But Barcelona airport and Meteocat's Port of Barcelona
harbour-mouth mast read the same wind, and that settles WHE-84's question: the other Meteocat
masts are sheltered, not broken. Against those two open masts the forecast is about 2.5 kn too
light. A Go almost always comes true (98 %), but it catches only 13 % of the real go days.
Empordà and the Ebro delta still have no open sensor. Tricky: the Open-Meteo quota resets at
01:00 CET, and `whe86.py` buffers its output until the end.

**Forecast accuracy, 2 Nov (WHE-80).** One correction learned from measurements and applied the
same way at every spot doesn't help riders. On average the forecast is already level at the
trusted stations. Each station is off by its own few knots, and one rule for all spots can't
know which. The textbook version cuts the error a little only by pulling strong winds down
(storms would look milder), so it's ruled out for safety. With a fair Go cut-off, no correction
catches the most real go days. The only real gain is a correction per spot from its own
station's past misses, which exists only where an open, trusted station sits next to the spot.
Tricky: an error gain from a correction tied to the forecast speed is regression to the mean;
always check the 25 kn+ hours.

**Forecast accuracy, 2 Nov (WHE-81).** "Chance you'll kite" checked against Ben's refined bar:
labels Go / Probably / Long shot / No, every day ahead (today to +5), grouped by place, sea and day
type, one method everywhere. The agreement rule (4 models' margin above 12 kn and their spread, one
fit for all) passes on all masts at every lead and fails, reported not tuned, in Catalonia (masts
measure a go on 3 % of days), on +4/+5 in the Mediterranean (too sure), and on sea-breeze days, but
only through Catalonia. The ECMWF ensemble fails everywhere except the Atlantic. Islands, lagoons,
Tarifa/Calais and the buoy have too few days. Tricky: AWS's ECMWF bucket throttled to a crawl, so
`ens_fetch.py` uses the Google Cloud mirror. This study used up Open-Meteo's free daily limit on this
machine once: Previous Runs with 12 variables over 38 sites is heavy.

**Forecast accuracy, 2 Nov (WHE-87).** Which source for each day ahead (0–5): 9 Open-Meteo sources
× beach/sea point + mixes, 32 trusted sites, 84 days (`tools/backtest/whe87.py`, `whe87_checks.py`).
Today's "best match" turns out to be an unnamed, place-dependent model (mostly ICON-EU in Spain in the
archive). One rule wins at every lead: mean of `meteofrance_seamless` (beach point) + `ecmwf_ifs` +
`gfs_seamless` (sea point); Météo-France drops out from day 4. Real gain days 0–1, tie 2–3, slight
gain 4–5, strong days read stronger. Only dissent: the POEM near-shore buoy, where AROME is better.
Report only; waiting for Ben's pick. Open-Meteo's archive answered "no data" while overloaded:
the script never caches refusals.

**Forecast accuracy, 5 Nov (WHE-79).** Tarragona easterlies (Torredembarra, Altafulla, Creixell), Jan–4 Nov:
the easterly is right at open sea (Tarragona buoy); the WHE-63 misses came from the ICON beach cell, 5 km inland.
Today's WHE-87 mix is ~0.5 kn low on easterlies and ties the best alternative over the year, so no app change
is proposed. The ICON land cell still feeds the confidence badge: relevant to WHE-71. `tools/backtest/whe79.py`.
## Lead, 31 Oct: Spain/France reliability task force
Ben's top priority: forecasts and spots in Spain and France must be reliable before he shares
the app with riders in Barcelona (testers' build = card WHE-70). Ben asked to **finish the work
in progress before starting anything new**; WHE-75 (side-offshore) and the session-length card
wait in the backlog on purpose.
- **Forecast setup.** Lead recommended WHE-61 option 1 (AROME + ICON on the beach cell, ECMWF on
  its sea cell): land stations read ~15 % below open water, so setups that "win" by matching them
  under-read; ECMWF's nearest cell is 11–17 km inland; averaging smooths strong-wind peaks.
  Forecast accuracy built it (unmerged). Ben wants proof first: WHE-72 tests 5 setups on the main
  ES/FR spots against masts at the water's edge (buoys = level check only) and where to read the
  forecast (pin / 500 m / 1 km / sea cell). Its result settles WHE-61. Don't merge before.
- **Scoring (WHE-64, Ben's calls):** gusts soften by rider level *and* session intensity
  (WHE-73); storms: hours with a storm stay 0, add a "Storm from 4 pm" alert instead of a heavy
  penalty (WHE-74); side-offshore for advanced riders only, profile setting, pure offshore always 0
  except lagoon-type spots (WHE-75, backlog); ask the session length instead of a fixed 2 h
  (backlog). Sant Pere Tramontana question (finding 6) still open for Ben.
- Spain 96 spots, France 141. Verified-pass cards per region: WHE-65/66 running, Languedoc,
  south-east Spain, French Atlantic in backlog.
- Gotcha: Meteocat's open feed has a hole 26 Oct 18 UTC → 30 Oct (no 28 Oct check possible).

## Lead, 1 Nov: freeze on new work
Ben: no new ticket is started until the five in progress are finished: WHE-72 → WHE-62 → WHE-63
(Forecast accuracy) and WHE-65 → WHE-66 (Spot improvement). Nothing else goes to `ready`. The
Lead hands over the next card in each chain when the one before it ends. WHE-74: Ben keeps 80 %
on the hour before a storm.

## Lead, 1 Nov evening: forecast accuracy, where it stands
- Five setups tested on 36 ES/FR shore masts (WHE-72): Option 1 (AROME+ICON beach cell, ECMWF sea
  cell) best, 2.6 kn error vs 3.0 today, false "go" 25 % vs 35 %; better at 26 of 36 spots; much
  worse in the Canaries and at Tarifa. Buoys (WHE-62) say the water is windier than land masts, so
  every beach setup may read low. The three-model beach mix (WHE-58, b5aa464 on atlas/product, on
  Ben's phone) reads too low: drop it; strip it before merging WHE-54.
- Ben: **no per-spot or per-region methods**, one method everywhere. He finds the numbers bad.
  Lead's literature check: our error matches published day-ahead station scores (~2 m/s RMSE);
  the next lever is one statistical correction learned from all masts + buoys (MOS, ~10–20 %),
  card WHE-79 (todo, waits for WHE-78 and Ben's go). Ben put WHE-78 (AROME-first, sea point) in
  progress himself; its result + WHE-79 decide the setup. Nothing ships before Ben picks.
- Freeze still on: start nothing else without Ben. 14 cards in review; Lead's grouping for him:
  forecast (58/60/61/62/63/72), scoring OKs (73 numbers, 74 wording; 80 % pre-storm hour decided),
  Catalan spots in one map session (59/65/66 + WHE-2; Riumar in 63 and 66; Castelldefels in 66
  and WHE-77), then WHE-54, Greece last. Branches with reports to merge (docs/tools only):
  atlas/t/whe-62, whe-63, whe-72, atlas/forecast-accuracy.
- Gotcha: Atlas reverted the Lead's `ready` edits on `doing` cards; the per-spot numbers came
  from `/tmp/whe72spot/perspot.py` run on the whe-72 worktree's `.cache` (temporary).

## Lead, 1 Nov late: the likelihood label
- Ben's goal: avoid wrong gos and missed gos; the grade stays, a plain label goes next to it.
- WHE-81: a simple agreement rule (how far 4 models sit above the rider's minimum, and how much
  they disagree) beat running the scoring on 50 ensemble members (the ensemble was overconfident).
- WHE-84: Spain's terrible score came from the Catalan weather-service masts (farm, school,
  wetland sites) reading ~half the wind; the buoys off Begur and Tarragona agree with the models.
  Ben picked: Go only at the 85 % cut-off per day ahead, one method everywhere, those masts out of
  the truth. "Most likely" (70 %) didn't hold, so the labels are Go / Not sure / No.
- Open: no trustworthy beach-level measurement in Catalonia yet (harbour sensors card queued).
- Where the Lead stopped (1 Nov, 23:58): WHE-82 (label in the app, Product) and WHE-86 (Catalan
  harbour sensors, Forecast accuracy) queued as ready. Then WHE-70 TestFlight. Still to merge to
  main: study branches atlas/t/whe-62/63/72/78/81/84 (tools + reports only), atlas/product (drop
  b5aa464 first), spot branches atlas/t/whe-65/66 + atlas/spot-improvement (ES.csv notes conflict
  on the 5 Catalan zone rows: take whe-66's text, keep whe-65's Sant Pere note).
- Ben on Windy: looking at their site to stay close is fine; we still never copy their pins.
  WHE-83 found Windy's 33 Catalan markers all covered or unconfirmed; 2 questions for Ben.
- docs/catalan_spots_map.html (uncommitted) is a one-off map Ben used to review Catalan pins.

## Lead, 2 Nov afternoon: decision label and forecast per day
- Ben built an old copy (`/Users/ben/Documents/claude_projects/wheretokite`, main of 27 Oct) by mistake. Ticket
  builds live under `atlas-dev/data/worktrees/wheretokite-849ae358c260/tickets/<ticket>/App/`; open them for him
  with `open …/WhereToKite.xcodeproj` and check DerivedData `WorkspacePath` when "the change isn't there".
- WHE-82, Ben's call: the label is the **overall decision read off the final grade**, not the wind chance alone.
  Four levels: Go 70–100, Worth a try 50–69, Long shot 20–49, No go 0–19 (ES Go / Merece la pena / Poco probable /
  No go; FR Go / Ça vaut le coup / Peu probable / No go). Chance caps stay (uncertain ≤ 69, unlikely ≤ 39); ranking on
  the grade, so Go always comes first. The spot page shows one plain sentence per level. Product is building; Ben
  checks on his phone.
- Models per day ahead (Le Goulet, 2 Nov run): best match = AROME to ~+2 (Wed 10:00), ARPEGE (Météo-France
  seamless) to ~+4 (Fri 13:00), then an unnamed global model (neither ICON nor ECMWF). ICON-EU to ~+5, ECMWF all
  week. Ben wants the exact, best source for each day ahead: WHE-87 (Forecast accuracy) tests all candidates per
  lead 0→+5; nothing ships before he picks.
- WHE-80 (one MOS correction): failed, recommend shipping nothing (Ben to confirm). WHE-81/86 picks still open
  (option 1 recommended on both). WHE-65 finished, waits on Ben's Palamós answer.
- Freeze still on for anything else. Next for the Lead: once WHE-82 and WHE-87 are approved and the Catalan answers
  are in, merge and prepare WHE-70.
## Product: Barcelona scoring check (2026-10-31)

WHE-64 is in review with [the report](docs/SCORING_CHECK_BCN.md#findings-worst-first). No rule changed. The ranking is sensible on Llevant, Mestral and the Empordà thermal, but four things would embarrass us with Barcelona testers: a top pick ending an hour before a thunderstorm, a "gusty" flag that fires on almost every hour (the forecast's gusts average 1.77× the mean, the rule expects 1.4×) and halves every score, side-offshore spots still listed, and marginal spots showing the wrong reason. Each fix waits on Ben's pick and becomes its own card with a before/after.

## Product: storm alert (2026-10-31, WHE-74)

Ben chose not to penalise storms ahead much: the spot now says "Storm from 4:00 PM" (card, top card, spot page) when a storm starts during the session, the rest of the slot or within 2 h after the window, and only the hour just before a storm is docked (×0.8). Storm hours still score 0. Rules in `ScoringRules.stormAlertHoursAfter` / `preStormFactor`. In review: Ben to OK the 80 % and the wording. Not handled: a storm just *before* the window.

## Product: gusts by level and intensity (2026-10-31)

WHE-73 is in review with [the before/after](docs/GUSTS_BY_LEVEL.md#before--after-on-the-whe-64-days). Gust tolerance is now judged against the forecast's normal gust ratio (~1.75× the mean) and graded by level and intensity; the gust limit and the "overpowered" margin rise with intensity for intermediate and advanced riders, never for beginners; mean-wind limits are untouched. "Gusty" shows only when it costs ≥10 %. Side effect to keep in mind: good days now bunch near 100 for intermediates, so the score separates spots less. If Forecast accuracy changes the blend or calibrates gusts, revisit the tolerances in `ScoringRules`.

## Product: chance to kite (2026-11-02, WHE-82)

Each top spot now carries Go / Not sure / No from the four weather models (WHE-81 method, WHE-84 cut-offs tuned so a Go came true ~85 %). It replaces the models-disagree penalty and the confidence badge. Not sure caps the grade at 69 and No at 39 so a high grade never says No; this re-ranks marginal days (24 Oct: La Palme 97 → 69). In review: Ben tests on his phone and settles the wording. Unproven in Catalonia (no trustworthy ground truth there). The CLI's `--server` flag goes through the Worker when Open-Meteo's per-IP quota is spent.
Ben's first test (2 Nov): a "Not sure" ranked above a "Go" confused him. The ranking is now verdict first (Go, Not sure, No, unchecked), then grade; the top card follows the same order.
Then Ben's final rule (same day): the label reads off the final grade (Go 70+, Maybe 40–69, No under 40); the wind chance only caps the grade (uncertain ≤ 69, unlikely ≤ 39); ranking is on the grade again. Colours and headings use the same bands so the app never says two things.
Final shape (Ben, 2 Nov): five levels off the grade (Go 70+, Worth a try 55, Coin flip 40, Long shot 20, No go), each with its own colour; the big card's heading is gone because it repeated the label.
Then four levels (Ben dropped Coin flip): Go 70+, Worth a try 50–69, Long shot 20–49, No go; the spot page shows Ben's sentence per level, or the safety reason for a No go. The big card shows from 50.

**Forecast accuracy, 2 Nov (WHE-88).** Built Ben's WHE-81 pick on top of Product's WHE-82 grade
levels (this branch merges atlas/product). `GoPolicy` in `Sources/KiteCore/Chance.swift` holds a
models-agree Go back to "Worth a try" beyond +3 days, with a reason in `KiteChance.goHeldBack` that
the app doesn't show yet (needs a small Product card). Ben: all app logic must be global, no
regional rules, so the Catalonia hold was removed.

## Lead, 2 Nov evening: everything merged locally, TestFlight next

All three workstreams are merged into local `main` (a2ba377). Ben's decisions today: WHE-80 ship nothing, WHE-86 dropped, WHE-81/88 models-agree with no Go beyond +3 days (global, no Catalonia rule), WHE-87 three-model mix, Palamós to Pro, WHE-59 approved. For spot facts Ben doesn't know: research online (Windy only as a visitor, to see which beach riders use; pins always from OSM, never copied from Windy, which Ben accepted), otherwise assume the worst. This is now in the Spot improvement role. Ben tested main on his iPhone ("looks clean"). Gotcha: Xcode kept building old copies of the project; they are renamed `*-OLD` and the only project is `atlas-dev/projects/wheretokite`. Install to the phone with `xcodebuild … -destination 'platform=iOS,name=Ben Iphone' -allowProvisioningUpdates` + `xcrun devicectl device install app`. Main has **not been pushed since 27 Oct**, so the bundled catalogue stays stale until the push and the CI rebuild. Next: WHE-75 (side-offshore, a safety rule, Product building it, Ben approves the angles), then push on Ben's word, then the TestFlight upload (WHE-70).

**Lead, 2 Nov late.** Main pushed on Ben's word (128 commits); the catalogue CI rebuilt `Data/spots.json` (630 spots) and was pulled back. Ben approved the WHE-75 limits (0 from 100° unless the rider accepts side-offshore, advanced-only warning to 130°, 0 for all beyond); merged, 105/105 tests. The project now lives in `claude_projects/wheretokite`: if `swift test` complains about a module cache path from `atlas-dev`, delete `.build/arm64-apple-macosx/debug/ModuleCache`. The TestFlight archive is at `/tmp/wtk-whe70/WhereToKite.xcarchive`; the upload waits for Ben's OK (WHE-70). The WHE-75 merge is not pushed yet.

**Lead, 3 Nov: France and Spain validation before launch.** Ben wants every French and Spanish spot checked by hand and compared with Windy before launch, slowly. Split into 30 zones of at most about 9 spots (`tools/spots/validation/zones.json`), one card each for Spot improvement. Method in `tools/spots/validation/README.md`; status per zone in `status.csv`; map from `python3 tools/validation_map.py` → `docs/validation_map.html`. Only Catalonia counted as validated (WHE-65/66/83/59/2). The old France audit of 8 Oct predates the sourced method, so it doesn't count. A zone becomes `validated` only when the Lead merges it; regenerate the map after each merge. WHE-68/69/92 were replaced; WHE-91 (Italy, Greece, Germany) is on hold.

**Lead, where I stopped (3 Nov 17:30).** Main is ahead of GitHub by the WHE-75 merge and the docs/validation commits; push only on Ben's word. WHE-70: Ben uploads the TestFlight build himself from the Organizer archive "WhereToKite 03-11-2026 WHE-70" with `docs/TESTFLIGHT_UPLOAD.md`; close the card when he says it's live. Validation queue: WHE-67 (Roussillon) and Valencia and the Balearics zone cards are `ready` for Spot improvement; after merging each zone, set its `status.csv` line to `validated`, run `python3 tools/validation_map.py`, commit, and move the next 1–2 zone cards to `ready` (order: the rest of Spain and the Mediterranean, then the Atlantic going north, lakes last). Each ticket worktree starts from main at creation, so older ones need `git merge main` first.

## France and Spain validation merged (5 Nov, Lead)
- 22 zone cards merged into main locally (not pushed): Spain 164 spots, France 191 (Atlantic 133,
  Med 58). Combined spot check clean. Held for Ben: WHE-79, WHE-92, WHE-108; still running:
  WHE-101, WHE-117, WHE-124.
- Rules settled this week: Windy-only markers go in as Pro unless a listed reason applies
  (unrated ones need a local source, else archived); duplicates only under 1 km on the same
  water and facing; the build falls back to curl when the system Python can't reach Overpass.
- Merge gotcha: ticket branches overlap heavily (each starts from atlas/spot-improvement). On a
  row conflict, keep the version from the zone that owns the row; union TO_CONFIRM sections.

## Where the Lead stopped (6 Nov, 00:25)
- Main has 137 commits not on GitHub (validation merge). My `git push` is blocked by the
  permission guard: Ben runs it in Terminal (WHE-134). After the push, watch
  `catalog-build.yml`, `git pull` its `Data/spots.json` commit, then propose the osm-cache refresh.
- Ben's call (6 Nov): no TestFlight round. Ship v1.0 straight to the App Store; the Barcelona
  riders test it informally. Order: WHE-77 (weekday bans, safety rule, Ben reviews) → fresh
  archive → WHE-70 submit steps.
- Still to merge: WHE-79 ticket branch (docs only, decision "ship nothing"), WHE-101 Huelva
  (now on atlas/spot-improvement), WHE-117 Normandy east (review), WHE-124 when done.
  Spot improvement was told to merge main into its branch first.
- France Med spots is fully merged with no cards: Ben can archive it. France Atlantic spots
  only holds WHE-108 (Tarnos question). Ben wants role classes instanced per ticket, not more
  workstreams: new zone cards go to `spot-improvement`.
- Check before marking a ticket merged: a ticket's commit can miss its CSV edits (WHE-115's
  only had a stray file; Atlas later committed "remaining changes"). Compare the report and
  the CSV, not just the branch.

## Lead, 6 Nov: v1.0 archive ready, backlog tidied

The validated France and Spain catalogue is on GitHub and live (751 spots). On 6 Nov, GitHub refused every git push for about half an hour ("fatal error in commit_refs", even for an empty branch) while its API worked. It cleared by itself, so if it happens again, just wait and retry. Bans can now name days of the week (WHE-77, `06-01..09-30 sat,sun`, the field must be quoted in the CSV): Castelldefels is closed on summer weekends and on 24 Jun, 15 Aug and 11 Sep. Its local holidays aren't known yet. Letty was fixed with an OSM pin on the UCPA (north shore) rather than a manual facing, which keeps the "positions from OSM only" rule intact. The catalogue build now cancels an older run when a newer push arrives, and it rebases before pushing. The osm-cache snapshot was refreshed the same day. The 1.0 archive (main 30498ab) is in Xcode's Organizer; Ben uploads and submits it (WHE-70), since Xcode can't use his Apple account from an agent session. The old docs/TODO.md is retired: its ideas are parked cards.

**Product, 11 Nov (WHE-160).** Offshore is now the rider's choice under Level, capped by level: beginner none, intermediate opt-in to 110°, advanced default 120° (or opt out). Built on atlas/t/whe-160 (f54f9b3, a38cf46), before / after in docs/OFFSHORE_SETTING.md. Safety rule: not to be merged until Ben OKs the angles. The new choice uses a new profile key so the 31 Oct opt-in is not revived.

**Product, 12 Nov (WHE-160).** Ben OK'd the angles but wants no degrees on screen: the choice is now two picture cards (beach drawing, green / orange / red fan) with plain titles, b30dd74. Waiting on his OK of the look, then merge.

**WHE-146 (11 Nov):** GitHub CI added (`.github/workflows/ci.yml`): every push and PR runs server tests and typecheck, engine tests, and the iPhone build with unit tests. UI tests stay manual because they hit the live server. The `macos-26` runner label is only proven once the first push runs.

**Product, 11 Nov (WHE-165).** Phones and the catalogue CI now refuse a spot list that keeps under 90% of the spots, loses a banned spot or a whole country (`CatalogGate` in KiteCore, one rule for both; CI calls `kite --check-catalog`). On atlas/t/whe-165 (5b25602), in review. A deliberate removal of a ban or a country needs the catalogue workflow run by hand with `allow_drop`, and phones only take it after the next app release.

## Lead, 9 Nov 00:25: 1.0 resubmitted, waiting for Apple

On 6 Nov evening, "Next good window" was fixed (WHE-136): it now confirms a day with the full search, models' chance cap included. On 6 Nov the Product branch turned out to hold WHE-75 (tighter side-offshore rule) and WHE-89 ("Looks promising"), both marked done but never merged. They're merged now (bdfd577). Lesson: before any archive, run `git rev-list --count main..atlas/<id>` for every workstream and look at what isn't merged. Apple's 2.1 "Information Needed" on the 25 Oct submission was answered on 9 Nov with build 2 (bdfd577) and a screen recording. The reply text is in docs/APP_REVIEW_REPLY.md, and the version is now Waiting for Review, set to auto-release. Gotchas: uploading failed until Ben accepted Apple's new Program License Agreement; after edits, the resubmit button only turns on once "Update Review" has been clicked on the version page. The App Review Notes field is still empty (optional fix). Next: handle Apple's verdict; WHE-137 (message for start points outside coverage) is queued for 1.1 with Product.

## Lead, 11 Nov: Ben's first-use feedback, an outside reviewer

Ben used 1.0 and showed it to a kiter friend, whose verdict was "good, but almost too much information; focus more on the wind". That is now the standing direction for the spot page: one grade per spot, and the hour by hour shows wind (knots, gusts, direction, short warnings) with no grade per hour. Product has five cards queued from Ben's list (hour by hour, My hours editable on the home screen, every kite that works plus a kite switch on the chart, Google Maps directions, a full-screen spot map). They all touch the spot page, each in its own section, so expect small merge overlaps in `SpotDetailView.swift`. On "dynamic wind" on the map, the Lead's call is an arrow per hour and no animated flow: one forecast point per spot can't justify particles. The text at the bottom of a spot is the catalogue's curation note (`notes` in `Data/spots.json`, plus sentences the build appends such as "orientation less certain"); it leaks internal remarks, and 1.0 shows it. The app hides it from 1.1; whether to stop publishing it now for 1.0 riders waits on Ben (hazard tips would go with it). A new workstream, **App reviewer** (`.claude/agents/app-reviewer.md`), is an independent outside eye: read-only on product code, reports in `docs/review/`, and the Lead turns the findings Ben picks into cards. Its first report is the "wind first" review; a technical audit follows.

**Lead, 11 Nov 22:40.** Ben picked "stop publishing the notes" (WHE-157): `build_spots.py` no longer exports the CSV `notes` column or its own "irregular shoreline" sentences; pushed on his pick and rebuilt by CI (751 spots, no notes, bans intact). The notes remain curation memory in the CSVs. If rider tips come back, they need their own rider-facing column. The 1.0 bundle still carries the old notes until a phone's first catalogue refresh.

## Where the Lead stopped (11 Nov, 22:45)

Main is on GitHub up to the catalogue rebuild without notes (1d94bc6); only handoff commits are local. Nothing from today's Product tickets is merged yet. Each sits on its own ticket branch (`atlas/t/whe-152` hour by hour, `whe-153` My hours, `whe-154` kite switch, `whe-155` Google Maps, `whe-156` full-screen map, `whe-160` offshore choice), all marked done, all touching the spot page in different sections: merge them one at a time, build after each, and expect small overlaps in `SpotDetailView.swift` and the string catalogues. Check what exists with `git branch -a --no-merged main` (remember the 6 Nov lesson: "done" doesn't mean merged). WHE-160 changes a safety rule and must not be merged until Ben approves the angles, the open one being 110° for intermediates who opt in ([proposal](OFFSHORE_SETTING.md)). WHE-155 added a line about Google to the privacy page, which only goes live with a Worker deploy, on Ben's word. Ben then tests the lot on his iPhone before anything is called 1.1.

The App reviewer's technical audit ([report](review/2026-11-11-tech-audit.md), on `atlas/t/whe-159`, docs only) produced three cards Ben picked, now with the Lead: today's search ignores the clock (WHE-161, safety, first), the forecast server relays anything for anyone (WHE-162, before any paid Open-Meteo key), and report spam (WHE-163). They are meant for Product once the spot-page tickets are merged, to avoid more parallel edits. The "wind first" review (WHE-158) was still running: read its report when it lands and turn only the findings Ben picks into cards. Spot improvement still holds unmerged Huelva, Murcia and Normandy-east work on `atlas/spot-improvement`; Ben was offered zone cards for the UK and the Netherlands (the largest unvalidated countries) and hasn't answered. Apple's verdict on 1.0 is still pending.

Gotchas: Atlas starts `ready` cards of one workstream in parallel on per-ticket branches, not one after the other, so don't queue cards that edit the same lines. `git push` worked for the Lead tonight. Ben's pick of an option whose text names the push counted as his word for that push only.

## Lead, 11 Nov 23:00: audit follow-up, everything merged

Ben asked for an outside audit (summary in chat). He picked: fix the clock bug (WHE-161), fix the server (domain WHE-3, Open-Meteo plan WHE-12, lockdown WHE-162), and stop work sitting unmerged (CI on every push, catalogue gate on phones). All workstream branches are merged into local main, including all 30 France/Spain zones now validated; Product's WHE-160 (offshore choice) is the one thing held back, waiting on Ben's angles: merge `atlas/product` only after he says yes. Main is not pushed: the push rebuilds the catalogue (new Basque, Landes, Huelva, Murcia, Normandy rows) and needs Ben's word. Product has four cards queued in parallel (clock, server lockdown, CI, catalogue gate) on separate files. On "done isn't merged": the Lead now runs `git rev-list --count main..<branch>` for every workstream at the end of each session, and CI will catch the rest. Open on Ben's side: willingness to pay (talk to riders first, then a trial), and storing "How was it?" answers so accuracy in Catalonia can be measured from real sessions.

## Where the Lead stopped (12 Nov, 11:00)

Main is pushed (catalogue rebuilt by CI to 772 spots, 60 with bans; osm-cache snapshot refreshed on Ben's OK). Ben's calls: Pro spots stay Pro (no "all spots free"); next spot priority Portugal → Italy → Morocco, now 7 zone cards (zones in `tools/spots/validation/zones.json`, map now covers PT/IT/MA). The two Portugal north/Lisbon cards were queued `ready`; feed the rest two at a time and merge each zone (set `validated` in status.csv, rerun `python3 tools/validation_map.py`). Product's branch `atlas/product` holds, unmerged on main: WHE-165 spot-list guard, WHE-161 clock fix, WHE-162 server lockdown, plus WHE-160 offshore choice (now redesigned as two beach-drawing cards, waiting on Ben's look). Merge the first three on their own (cherry-pick the ticket merge commits, or wait for Ben's yes on WHE-160 and merge the whole branch); WHE-162 needs a Worker deploy on Ben's word. Ben will buy the domain (WHE-3) and Open-Meteo plan (WHE-12) later. Open from the audit: willingness to pay (talk to riders, then a trial), storing "How was it?" answers as accuracy ground truth. An uncommitted Xcode-generated change sits in `App/WhereToKite/Localizable.xcstrings`: not ours, leave it or let Product commit it.

## Lead, 14 Nov 15:05: report spam guard (WHE-163)

Committed on main, not pushed or deployed. Cloudflare's rate limiter can't do "per hour" (60 s
is the longest window), so the per-IP limit on reports is 2 a minute and the real guard is a
global ceiling: the Worker counts today's `report` issues on GitHub before filing and stops at
15 (fails closed if GitHub doesn't answer; the report is still in Workers Logs). The triage
workflow now labels `triaging` before it counts, so a burst can't all slip under the cap.
Goes live with a Worker deploy plus a push of main, both waiting on Ben's OK.

## Lead, 15 Nov 22:45: spot push on hold, Windy passes queued

Ben said **don't push yet**: wait until the spot work for the rest of Europe lands, then merge
`atlas/spot-improvement` (35+ commits ahead), push, and deploy the report spam guard
(WHE-163, commit 2cd278e) in one go. Before pushing, rerun spot-check on NL.csv and DE.csv
(Overpass was down during WHE-180 and WHE-206).
Benchmark: Windy is the standard. The 14 Nov Windguru zones found almost no kite-tagged
spots, so Greece, Germany and the Netherlands got Windy follow-up cards (WHE-201 to 208 plus
North Holland and Wadden); WHE-183 Friesland was switched to Windy. The remaining Windguru
cards (Denmark onwards) should switch to Windy too: Ben was asked but hasn't answered.
Turkey added (WHE-200, 4 spots); it still needs a zone in zones.json. Albania is the only
real European gap (asked Ben; no answer).
Gotcha: Ben moves cards to done himself; trust the board's column, not the "tell the Lead
to merge" line in notes. PT/IT/MA cards (WHE-166 to 172) are done = approved (asked Ben to
confirm): set their zones to `validated` in status.csv at merge.

## Lead, 16 Nov 00:20: every spot free, doubtful ones archived
Ben decided that spots are no longer a Pro feature: the free plan will show every active spot
(316 basic + 456 pro today; free users saw only 41 %, 22 % in Spain). Pro will sell features
(range, 7 days, next window, weights, alerts), not spots. The `tier` column stays in the data and
the gate stays a switch. Doubtful pro rows (no source, club/permit, banned or tolerated, no launch,
minor lake) move to `archived`, so they never ship. Sweeps run per area (FR Atlantic, FR Med, Spain,
rest); Product flips the free plan and checks the 150-location server limit and Open-Meteo load.
Trigger: Cayeux had been hidden as a "duplicate" of Le Crotoy although it works at the opposite tide.
Also built the Product branch onto Ben's iPhone (15 Nov, not merged to main yet).

## Lead, 16 Nov 15:45: where I stopped
Ben approved the level wording; WHE-216 (four sessions, no "yesterday" card, distinct wind cards,
level lines) is done. The archive sweeps (WHE-211 to 214), every-spot-free (WHE-215) and the
Croissant report (WHE-217) went through Ben's review and are done on the board. **None of the
workstream branches are merged into main yet**: Product (atlas/product + atlas/t/whe-215, whe-216)
and the spot streams. Next session: run merge-workstream on each, then push only with Ben's OK.
Every-spot-free makes each search ~3× the Open-Meteo calls, so WHE-12 (paid plan) is more urgent.
Open question to Ben: give WHE-218 (opposite wind directions averaged into a fake onshore wind,
safety) to Forecast accuracy (my recommendation). WHE-164 should go to Product.
Gotcha: `App/WhereToKite/Localizable.xcstrings` shows modified in main from an Xcode build; check
the diff before committing it.
**Product, 12 Nov (WHE-161).** Today's search now only counts the hours you can still reach (now + drive, rounded up); hours before that score 0 as "too late", and when nothing is left the app says "This session is over" and offers tomorrow. On `atlas/t/whe-161` (d184ea8, ffddff7), before / after in [docs/TODAY_CLOCK.md](TODAY_CLOCK.md). Safety rule: merge only after Ben OKs it. Open choice: no rigging time is added after arrival.

**Product, 12 Nov (WHE-162).** The forecast server now relays only what the app and CLI ask for (allow-listed variables, models and dates, 150 places max) and limits each IP to about 5,000 Open-Meteo places a minute, counting only cache misses. Built on atlas/t/whe-162 (f0821db), checked with the real CLI at 165 spots. Not deployed: waits for Ben's OK. From now on a new forecast variable or model in the app needs the Worker deployed first (`RULES` in `server/src/forecast.ts`).

## Product: every spot free (16 Nov, WHE-215)

Ben made every active spot free. `Entitlements.free.proSpots` is now true; the switch and the `tier` field stay so a later plan can bring the gate back. Worst case at 180 min is 95 spots in reach (Nantes), under the app's 100-per-request batch and the server's 150 cap, so nothing had to be split. The cost is Open-Meteo quota: about 3× more locations per uncached search, which makes WHE-12 and WHE-3 (shared cache) more pressing at launch. Store text says "more than 600 spots": recheck once the archiving cards land.

## Product, 16 Nov: WHE-216 search trim (review)

The app now offers four sessions (Evening left the app, the engine keeps it for the CLI; a saved Evening becomes My hours 17–20). The "How was it?" card is switched off, not deleted (`FeedbackStore.promptEnabled`). The offshore picture cards finally look different, and each level carries one line on what the rider can do: Ben still has to OK that wording. Installed on his iPhone.

## Product, 16 Nov: WHE-219 one-word reason on not-kiteable rows (review)

Each row of "Not kiteable" now ends with a tag: red for safety rules (Storm, Banned, Offshore, Dark) and Too late, grey for wind or tide. The word comes from the scored hours with the same safety-first order as before, so nothing about scoring changed; the only engine tweak is that the fallback no longer picks a random flag. Ben has to OK the ES/FR words.

## Product, 17 Nov: WHE-164 failed search no longer shows the old answer (review)

A failed search used to leave the previous result under the new day or drive (the reviewer's
safety finding 1). The error branch of `SearchModel.run` now drops the result, so only the
"Search failed" card shows. We chose clearing over greying: nothing to misread, at the cost of
losing the old list on a flaky connection. `SearchModelTests` covers it via a new test init.
**Forecast accuracy, 16 Nov (WHE-57).** Each spot now knows which models are behind its hours
(`SpotRecommendation.forecastSource`, e.g. "AROME 1.3 km · ECMWF 9 km · GFS"); the app caption
next to the confidence badge is still to do (App). Météo-France seamless hides which model it
uses: measured, it's AROME HD up to now + ~43 h inside AROME's footprint, ARPEGE 11 km after that
and outside it. The footprint is irregular, so `tools/backtest/arome_coverage.py` writes a
per-spot list; re-run it when spots are added (new spots read "Météo-France" until then).

**Forecast accuracy, 16 Nov (WHE-71).** The chance to kite reads ECMWF on its beach cell (15 km inland, 2.6 kn light) although its cut-offs were tuned with ECMWF on the sea cell: about 25 % fewer Go days than designed, each a bit more reliable. Built ECMWF-on-sea in `Confidence.swift` (31913a3, two requests merged per search); waiting for Ben's pick. Caveat: November alone (16 days) shows the sea-cell Go at 72–77 %, so re-check before trusting the 85 % promise.

## Lead, 17 Nov 13:15: everything merged and pushed for 1.1 testing
1.0 has been live on the App Store since 9 Nov. On Ben's "push", every workstream branch was merged into main
(Product with every-spot-free, wind-first page, clock fix, offshore choice, server lockdown; WHE-164; all spot
streams; forecast-accuracy WHE-57/71; App reviewer) and pushed. WHE-188 (south-west England) stays unmerged on
its ticket branch, still in review. Conflicts: the forecast rate limiter took namespace 1003 (1002 is the report
limiter); in FR-mediterranean.csv and FR-atlantic.csv the validated row texts were kept and the WHE-211/212
archiving applied on top. The Worker is NOT deployed: the new app works with the live one (it had no allowlist
yet), and deploying the lockdown + spam guard still waits on Ben's word. Ben's calls: the Open-Meteo free tier is
fine while non-commercial (roughly 50–100 cold searches a day); no domain needed for 1.1 (about €10 a year, needed
before real traffic). WHE-218 went to Forecast accuracy. An Xcode-generated xcstrings change sits in `git stash`.

## Product, 17 Nov: WHE-151 message outside Europe and Morocco (review)

A start point with no spot within 500 km (US, Iceland, Russia, also Kyiv) now gets "Outside the area we cover" instead of "allow a longer drive". The rule is a distance to the nearest spot rather than a drawn outline, so it follows the catalogue on its own (Canaries, Dakhla) and counts the rider's own spots. Threshold is `Recommender.coverageKm`; the card only appears when the list is empty.

## Product, 17 Nov: WHE-221 flat or wavy water, good or any weather (review)

The chill-to-intense style is gone from the app; Search options open on Water (Flat / Wavy / Either) and Weather (Good weather only / Any weather). Each hour keeps a share of its score, like the tide rule, never above 100 %, so safety zeros stay 0. Water uses the catalogue's water type plus Open-Meteo Marine wave height (its own request, so tides can't suffer); weather uses the existing weather code and rain. The rule and before / after are in docs/WATER_WEATHER_SETTING.md and wait on Ben's OK. The Worker's future allow-list must carry `wave_height` (added on this branch).


**17 Nov 14:35.** Main (74710fe) installed on Ben's iPhone as a Debug build over the App Store 1.0. The
catalogue build failed on an Overpass 504 (island lookup near Corfu) after an hour; rerun once. If it fails
again, warm `tools/.osm_cache` locally and refresh the osm-cache snapshot (needs Ben's OK, it's public).
WHE-151 (out-of-area message) and WHE-189 (Wales) wait on Ben's review before merging.
**17 Nov 16:20.** Worker deployed on Ben's OK (lockdown WHE-162 + spam guard WHE-163, version 3ba01a14;
forecast limiter namespace 1003). 1.0 phones' params pass the allowlist. `wrangler dev` dies in the agent
shell (IPC closed), so real-size checks ran against live. Paris "few spots" = the free 3 h cap (Channel coast is
3h00–3h25 by road), not tiers. Ben's last round before 1.1 became high cards for Product (flat/wavy + weather
preferences replacing "any style" — scoring rule to Ben first; Score label; Kite tab options; Directions picker
each time; Wind hour by hour; drop Sides/face/kites; quota alert; Paris drive hint). Kite tab and spot page
cards are queued one at a time to avoid merge clashes. Catalogue build: local warm-up running.

## Product, 17 Nov: WHE-222 Score label (review)

Result cards, the top card, the spot page and the score sheet now show a small "SCORE" caption above the number (ES "Nota", FR "Score"); map pins stay bare. One shared `ScoreCaption` view in `Components.swift`. Screenshot test needs `TEST_RUNNER_SHOTS_DAY=1` late in the day.

## Product, 17 Nov: WHE-225 "Wind hour by hour" (review)

The spot page's hourly section is renamed and redrawn as a small table: one line per hour with the wind in a coloured pill (same colours as the chart), gusts, direction and kite aligned in columns; warnings get a second line only when there is one. The per-row bar went because the chart just above already shows it. Screenshots in `docs/review/whe225-*`.

## Product: forecast quota alert (17 Nov, WHE-227)

An Open-Meteo 429 now makes the Worker file one "Forecast quota hit: <day>" GitHub issue per UTC day, and log `upstream_quota`. Because the issue is filed with Ben's token, GitHub won't email him about it, so `.github/workflows/quota-alert.yml` comments on it to trigger the email. Waiting on Ben's OK to deploy the Worker. Details in `server/README.md`, "Forecast quota alert".

## WHE-223 (2026-11-18)

The Kite tab's top options are now a 2×2 grid of labelled tiles (Rider, From, Max drive, Water & weather), each with its own sheet; the old single "options" sheet is gone and My hours lives only on the session strip. In review with before/after shots in docs/review/. Two UI tests (language relaunch, spot map slider) already fail on the base branch: new card.

## Lead, 18 Nov 21:30: where I stopped
Catalogue published on Ben's option 1 (allow_drop): f2fa1e0, 741 spots, bans 60 → 39 (21 archived spots + Saunton Sands, whose unsourced summer ban WHE-188 removed). 1.0 phones refuse it (their gate) and keep the bundled list; 1.1 bundles it. The workflow now pulls with `--autostash` and saves the map cache even on failure (a failed run used to waste an hour). Product has a card to stop the gate counting archived spots. The latest main is not yet on Ben's iPhone (phone unreachable at 21:30); next step: install, then archive 1.1. Gotcha: the agent permission guard blocks `npx wrangler deploy`; Ben runs it from Terminal (`cd ~/Documents/claude_projects/wheretokite/server && PATH=~/.local/node/bin:$PATH npx wrangler deploy`), then the Lead checks live. Live Worker: version 6e0f6d1f (18 Nov, waves + quota alert).

### 18 Nov 19:20
Worker deployed by Ben from his Terminal (version 6e0f6d1f; the agent guard blocks `wrangler deploy`, so hand him the command). Live check passed: 100-spot forecast MISS then HIT, wave heights flow. The note below is otherwise current.

### 18 Nov 09:15
1.0 live since 9 Nov. Main (638f162, pushed) holds every workstream, including Product's WHE-223 option tiles and
WHE-226 spot-page cleanup; the same build is on Ben's iPhone (Debug). Ben's WHE-221 calls: sky = middle model for
"good weather only" (storm safety still reads the gloomiest model, `skyCode` vs `weatherCode`), wave cuts as proposed.
Ben OK'd the Worker deploy (WHE-232: wave heights in the allow-list + quota alert) but the agent permission guard
denied `wrangler deploy`; until it runs, Flat / Wavy scores without waves. The catalogue build (WHE-229) was still
running on 2d9374e. Next: deploy + live 100-spot check, then archive 1.1 for Ben to upload from Xcode. Gotchas:
`wrangler dev` dies in the agent shell (test live, rollback ready); `tools/.osm_cache` is a symlink to
/Users/ben/Documents/wheretokite/tools/.osm_cache (tar with -h); `gh run watch` drops on network blips, poll
`gh run view --json status` instead; an Xcode-generated xcstrings change is in `git stash`.

## Lead, 18 Nov 23:45: 1.1 archived
Ben tested main on his iPhone and asked to release. Last fix before the archive (WHE-236): when only the gusts are over the rider's limit, the gust number (hour list) and gust dot (chart) go red instead of the wind, and the chart colours follow the kite picked. The gust limit itself is unchanged; the knife-edge case (11:00 passing at exactly 37.0 kn between two failing hours) was left as is on Ben's word. Version 1.1 build 3 (92783fc, pushed) is in Xcode's Organizer; `xcodebuild -exportArchive` upload still fails with "Failed to Use Accounts", so Ben uploads and submits with docs/store/RELEASE_1.1.md (What's New in three languages). Store screenshots still show the 1.0 layout.

## Lead, 19 Nov 11:30: where I stopped
1.1 (3) uploaded by Ben after midnight; he was filling the 1.1 page (build 3, What's New from docs/store/RELEASE_1.1.md). Not yet confirmed submitted (WHE-235). Apple's "iOS 27 SDK from April 2027" message is a warning only; card queued for Product. Ben's question on models led to two decisions: WHE-238 (Product, doing): spot page shows a note when the models hold the grade back, a low–high model band on the chart, and the model names (Ben picked options 1 + 3). WHE-239 (Forecast accuracy, doing): the "will there be wind" check still uses the pre-WHE-87 set (best match ≈ ICON-EU, Météo-France, ICON, ECMWF) while the bars use Météo-France + ECMWF + GFS; Ben wants one set. It needs a re-tune of the cut-offs (~85 % Go hit rate), so it's a backtest first, then a branch to merge after Ben's review. WHE-238's band/model line must match whatever WHE-239 settles: merge WHE-239 first if both land together. Gotchas: `xcodebuild -exportArchive` upload fails ("Failed to Use Accounts"), so Ben uploads from Organizer; archives go to ~/Library/Developer/Xcode/Archives/<date>; the version lives in both App/project.yml and project.pbxproj.

## Forecast accuracy: one model set (WHE-239, 19 Nov), in review
On branch atlas/t/whe-239 the wind check (ConfidenceEstimator) uses the forecast's own models and cells:
MF seamless beach, ECMWF 9 km and GFS sea, MF dropped from day 4. `Scoring.chanceTuning` is re-fitted
(`tools/backtest/whe239.py`, report section in `docs/MODEL_BACKTEST.md`). Against the shipped check on unseen
weeks it's a tie at days 0–3, and from +4 fewer kite days get capped. Abroad, Go stays reliable in the
Netherlands and Greece, but day 1 catches ~10 points fewer kite days; Morocco fails with both checks (weak
airport truth). The old check counted Météo-France twice in France (best match = AROME). KiteChance API is unchanged.
Ben said go; merged into main on 19 Nov.

## Product, 19 Nov: WHE-238 models disagree on the spot page (review)
When the model check caps a grade, the spot page now opens with a one-line note ("Models disagree: 11–19 kn" / "Only 1 of 4 models sees enough wind") naming each checked model's best 2 h. The wind chart has a grey low–high band from the blend's own models, and a line naming them. Merged after WHE-239, so the note and the band now read the same three models. No scoring change. Screens in `docs/review/whe238-*`; waiting on Ben's OK of the look.

## Lead, 20 Nov 00:05: models agree on one set, disagreement shown
Merged into main (local, not pushed; main ahead of origin): WHE-239 (wind check on the forecast's own 3 models MF + ECMWF 9 km + GFS, MF out from day 4, cut-offs re-tuned, Go still ~85 %) then WHE-238 (spot-page note when models cap the grade, grey low–high band, model line). Ben's principle (19 Nov): one tested way of measuring per day; grade = forecast of that mix + confidence from model agreement. Pro card added: rider picks their own model (low, after launch). New card: Morocco Go only 65–74 % true (Forecast accuracy, todo).
Ben then asked (WHE-242, Product, doing, branch atlas/t/whe-242, includes WHE-231): explain the grey band (legend line), 'Ruled out' → 'No go: <reason>', and show the models' direction spread. 'ENE–SE' text was judged unreadable: Product is redoing it as one small arrow per model, red where offshore; map fan kept only if clean. WHE-231 rule decided 20 Nov: keep scoring the worse direction (data: those hours kiteable 25 %, offshore 19 %, rare 0.1–0.2 %). WHE-231 + WHE-242 merge together after Ben OKs the look. Gotcha: the WHE-242 ticket worktree had uncommitted map-fan edits; install builds from a clean detached worktree at the committed sha (git worktree add --detach /tmp/x <sha>), then remove it. iPhone device id D0A016F7-8F1B-5BBD-BC50-A175D58185E7.

## Product, 19 Nov: WHE-231 worse direction when models disagree (review)

`Scorer.score(_:side:)` now scores a disagreeing hour (`modelsDisagreeOnDirection`, >90°) with each model's direction plus the blend and keeps the worst, flagged `models disagree on direction`; `wind` stays the blended hour, so the arrow and the reason can differ. `mainProblem` returns that flag instead of "offshore" when every offshore hour is offshore only because of it → `NoGoReason.directionUnclear` ("Unsure direction", red, counted as safety). In live forecasts it only ever lowers grades, mostly Worth a try → No go when one model says offshore. Before/after in docs/review/whe231-before-after.md. Waits on Ben's OK of the rule.

WHE-242 (Product, review, b9d0913 on atlas/t/whe-242, contains WHE-231): Ben found the grey model band and "Ruled out" unclear. The band now has its own legend line with the model count, "Ruled out" became "No go: <reasons>" (storm, ban, too late, dark, unsure direction, offshore, tide), and hours where the models are 45°+ apart show one small arrow per model, red when offshore (round 2: Ben found the first "ENE–SE" text unreadable on the phone) and the spot map draws a labelled fan of the models' directions over the beach (Ben asked to try both places; a mini fan on each hour's arrow was tried and dropped). Display only, no scoring change. Before/after: docs/review/whe242-before-after.md. Merge after WHE-231.

## Lead, 20 Nov 10:30: WHE-242 + WHE-231 shipped into 1.1 build 4
Ben approved the model arrows on his phone and asked to drop the compass letters before onshore/offshore (the hour rows and the results line now show only "side-onshore" etc., with the compass point only when the beach angle is unknown). Merged to main (f4a9d67), tests green, pushed. Build 1.1 (4) is archived; `xcodebuild -exportArchive` still fails with "Failed to Use Accounts", so Ben uploads from the Organizer and swaps build 3 for 4 on the 1.1 page (WHE-235).

## Product, 20 Nov: WHE-243 wind readability study

Design study only, in review: [options and recommendation](review/whe243-options.md#recommendation). Recommended: hour list A3 (one arrow, the scored direction, plus a tap-to-open "models disagree" badge), map B4 (one arrow per model, no fan). A vector field was rejected: one forecast point per spot, so every arrow would be the same. Two real inconsistencies found, both wait on Ben's pick: arrows split at 45° while "the worse one counts" starts at 90° (red arrow on rideable hours), and the map arrow takes the average direction but the worse model's colour. Mock-up code lives on the throwaway branch `atlas/t/whe-243-mockups`.
Round 2 (same day): Ben picked A3 and B4. The field of arrows was tested and gets messy once the models disagree, so B4 it is. Both are built on the ticket branch and in review; the 45°/90° safety question is still open.

## Lead, 20 Nov 17:15: 1.3 build 1 archived
Ben said "ready to release 1.3". I merged WHE-243 (one arrow plus a ≠ badge per hour that opens each model's wind; the spot map names each model's arrow), tests are green (engine 199, app unit tests), and I set the version to 1.3 (1), skipping 1.2 on Ben's word, then archived. What's New in three languages: docs/store/RELEASE_1.3.md. The upload from the command line still fails ("Failed to Use Accounts"), so Ben uploads from the Organizer (WHE-235). Still open from Product: should the worse model count whenever any model says offshore (now only past 90° of disagreement)? It's a safety rule, so Ben decides.

## Lead, 21 Nov 13:40: back to 1.2
Ben corrected the version number: it is 1.2, not 1.3. I re-archived it as 1.2 (1), deleted the 1.3 archive, and renamed the release doc to docs/store/RELEASE_1.2.md. Ben uploads it from the Organizer (WHE-235).

## Lead, 25 Nov: Catalonia and the pin fix published
Merged WHE-246 (Catalonia validated against Windy: 31 live spots, all free) and cherry-picked only the re-pin commit of WHE-247: the two Catalonia branches overlapped, and WHE-246 is the later one. The pin fix (WHE-245) moves a pin onto the shore when it sits 100-300 m inland, but only if the beach direction holds within 10° and the pin moves less than 500 m. Pushed on Ben's OK; the catalogue build published 754 spots (891917f). The live /v1/catalog still showed 741 right after, because of the server cache (about 1 h). Arc count (WHE-266): 70 % of sea spots are straight, 81 clearly are not. Ben approved storing arcs for the non-straight ones (<150° or >210°), with a report before publishing; not started yet.

## Lead, 25 Nov 19:50: resume point
- 1.2 is live on the App Store. Spot changes reach 1.1+ apps through the server catalogue (about 1 h after the GitHub rebuild), with no app release. 1.0 refuses new catalogues (its ban gate).
- Main is pushed and clean. Catalogue 891917f: 754 spots, Catalonia 31.
- Decisions: the paid Open-Meteo plan is on hold (Ben, 23 Nov); domain first when it matters. Expansion order: USA, Brazil, Australia, then South Africa, Egypt, Mexico ([EXPANSION.md](EXPANSION.md)), all waiting on WHE-265 (road anchors), WHE-255 (open the app outside Europe) and WHE-256 (models outside Europe). Map arrows split at 20° (WHE-268, Product); the hour-list ≠ badge stays at 45°; the 90° safety rule is unchanged.
- In flight: App reviewer is auditing the backend/scalability (WHE-269) and UX/bugs (WHE-270). Product's WHE-240 (Pro picks one model) waits on Ben's OK of the wording. Lead's next steps: WHE-266 (arcs, approved, report before publishing), then WHE-265.
- Gotchas: two workstream branches on the same zone conflict in the CSV; take the later one and cherry-pick fixes (that's what was done for WHE-246/247). `gh run watch` can die on a GitHub 500: poll `gh run view` instead. `.atlas/` is gitignored, so commit board changes never.

## Lead, 26 Nov: road anchors outside Europe (WHE-265)
The build now has road anchors for EG, ZA, AU, BR, MX and US, and the kite-object search runs one Overpass box per region (a single worldwide query times out; the Europe box is unchanged so its cache still holds). ZA, EG, BR, US and AU rebuilt with 0 ferry spots; Morocco unchanged. Committed on main (4d06ba4), not pushed. A new country needs its own anchors and, if outside the boxes, a new box. Next for the Lead: WHE-266 (arcs).

## Forecast accuracy, 26 Nov: one fetch per spot (WHE-285)
The forecast now always asks for today to +6 whatever day is searched, so every rider hits the same server cache key per spot, and each hour keeps every model's own wind (`HourlyWind.modelReadings`, tagged with the cells in `DayForecast.modelCells`). The model check (`ConfidenceEstimator.estimates`) reads that instead of fetching again; it only goes to the network for a query without a usable forecast (other provider, other cells). Live at real size (100 spots near Barcelona, d0–5): identical score, models and chance on all 600 spot-days, zero check requests; the old check alone hit Open-Meteo's per-minute cap when run back to back. Phone cache key bumped to v6. Not pushed. WHE-271 (Go when the check fails) builds on it: the check can now only fail where there is no forecast at all.

## Lead, 27 Nov: open water per spot (WHE-266)
`tools/measure_sectors.py` measures each sea spot's open water from the shoreline in front of the pin. The first count, made from the pin itself, was badly wrong: pins sit inland, so slanted rays hit the beach and straight beaches read as coves. Breakwaters were making straight beaches look like coves too, so land under 80 m across is see-through. That same rule breaks estuary jetties (Ouistreham, Saint-Brevin), which is why points aren't proposed automatically: they relax safety. Report in docs/validation/sectors.md; nothing written to the CSVs until Ben chooses (`tools/apply_sectors.py`).

## Lead, 27 Nov 10:35: resume point
- Main has 9+ local commits, not pushed: WHE-265 (road anchors and kite-object boxes outside Europe), the reviewer reports merged, and WHE-266 (sector tools and report). Push only on Ben's OK.
- Waiting on Ben: WHE-266 (apply the 89 coves, skip the 5 points: recommended) and WHE-271 (confirm the cap when the model check can't run).
- Ready to merge: atlas/t/whe-285 (Forecast accuracy: one fetch per spot) and Product's branch (WHE-255 world opening, WHE-276, WHE-277, WHE-281…). Use merge-workstream. Merge 285 before working on WHE-271.
- New card: Waze in the Directions menu (Product, todo). Ben writes in French at times; Atlas wants replies in English.
- Gotchas: Overpass needs a User-Agent (406 otherwise), and a single worldwide query times out: use one box per region. Long builds: run them in the background, the 10-minute foreground limit kills them.

## Lead, 3 Dec 18:30: resume point

- **Main has 2 unpushed Lead commits**: `7e6a0ee`, where a failed model check caps the top spots at Worth a try (WHE-271, safety; engine flag `chanceUnchecked`), and `18c10ed`, the exposure measure and its report (WHE-266). Earlier unpushed: `e15fb60` (sectors pass). Nothing pushed without Ben's OK.
- **Scale decisions (3 Dec)**: Ben expects about 20 riders at launch. Open-Meteo free tier (WHE-12) and the domain (WHE-3) are parked until traffic grows. Estimate: 20–40 first searches a day ≈ 2–8k of the 10k free calls.
- **Open water per spot (WHE-266)**: Ben rejected "cove = fewer winds". In a cove a cross wind drifts you onto the far shore, so it's safe, only gusty. The new measure (`tools/measure_exposure.py`) works per wind: open sea within 2 km downwind = dangerous; land within 1 km downwind at 115–150° off the beach = cross-cove, gusty. It found 58 stricter spots and 92 cross-cove ones. Ben marked the card done, but **open question:** did he OK Product building the scoring change (stricter = 0, cross-cove = gust penalty of about −30 %)? Ask before dispatching. Gotcha: plain crossing parity breaks on OSM coastlines; use the way orientation (land on the left).
- **WHE-285 is not on main**: it's merged into `atlas/forecast-accuracy` only. Merge that branch (merge-workstream skill) when Ben asks.
- **In flight**: Leucate deep check (WHE-298, France Med: Dosses re-pinned to the south shore, Aqualand added as Pro, in review). Kite Croissant audit (WHE-299, App reviewer, in review: Croissant is better for a French weekend planner, we win on the instant answer and outside France). Spot map arrow and glow (WHE-294/295, Product).
- **Backlog cleaned 2 Dec (WHE-293)**: closed the stale old ideas, the rest stays parked on purpose.

## Lead, 4 Dec 11:20: bent shores (WHE-304), in review
- The build now lets the straight 150 m of shore at the pin set the beach direction when the 400 m average sees a bend (dyke, point), within 10–45° of the average and 45° of the hint. La Palme 267° → 296°.
- 33 of 753 spots move; list in `docs/validation/SHORE_BEND_WHE-304.md`. Committed on main locally (0b92b43), not pushed: pushing triggers the catalogue rebuild, so wait for Ben's OK on the list.
- Baseline note: a full local build fails to locate `lv-riga-vakarbulli` (Overpass hiccup), so don't publish a locally built `Data/spots.json`; let CI build it.

## Lead, 4 Dec 19:40: 1.3 prep, catalogue rebuild stuck
- WHE-304 is pushed (b7a4bf9), but its catalogue build failed: Riga Vakarbulli's OSM relation r12637847 was deleted on 3 Dec ("multipolygon cleanup"), so the build couldn't locate the spot. That's why `lv-riga-vakarbulli` "could not locate" earlier: it wasn't an Overpass hiccup. The fix is on main (locator `osm:w120031448`, same pin, same 315°), not pushed: the push was blocked pending Ben's OK.
- 1.3: nothing merged yet. Product's branch is 98 commits ahead and includes main. Forecast accuracy (WHE-285) and the App reviewer branch still need merging. Spot improvement holds half-done work (WHE-259 Brazil, WHE-300 beach length): leave it out. The Worker deploy must come before the app (WHE-291 attestation, WHE-284 cache). Card WHE-307 (`release-1-3`).
## Forecast accuracy, 30 Nov: Go in Morocco (WHE-241)
WHE-239's poor Morocco Go rate came from the airports, not the forecast. Against satellite wind over the sea (Copernicus ASCAT, free, no account), Dakhla airport reads 3.6 kn above the sea and Essaouira 3.5 kn below. At the spots Morocco ties Spain/France. Over open sea the models read about 1.5 kn high off Morocco, partly the satellite's own bias over cold water. Recommendation: change nothing, keeping Ben's one-model-set rule. Report: docs/MODEL_BACKTEST.md (WHE-241 section). Tools: tools/backtest/ascat.py (reads single cells remotely through netCDF4; use processes, not threads) and whe241.py.
On iOS 26 the glass Start button is see-through, so the disclaimer showed behind it while scrolling. Bottom accept buttons now sit on a solid strip (`acceptBar()`), also used by the terms sheet. The "No spot in reach" text names the start point the result was searched from (`SearchModel.resultStart`), not one picked since. In review.

## Product, 27 Nov: app open outside Europe (WHE-255)
The engine and app no longer assume Europe and Morocco. The out-of-coverage message lists
what the catalogue covers (Europe as one area, then each other country), so a new country
appears in it as soon as its spots ship. The road check has separate mainlands for the
Americas, Australia and North Africa up to Egypt and Sinai, and Météo-France is labelled
ARPEGE 25 km outside Europe. Still open before the US launch: the forecast blend and
confidence outside Europe (Forecast accuracy), and the US spots themselves.

**WHE-237 (27 Nov):** Xcode 27 (27.2) is out and Apple requires the iOS 27 SDK for uploads from April 2027. CI's macOS jobs now run on GitHub's `xcode-27` runner label (labels are per Xcode version, not per macOS); the first push proves it. Ben's Mac still has Xcode 26.6: release archives keep using it until he installs Xcode 27, then the local build, UI tests and any deprecation fixes follow.
## Product, 3 Dec: Brazilian Portuguese (WHE-257)

The app ships a fourth language, `pt-BR` (informal "você", kite terms kept in English as Brazilian riders use them, "terral" next to offshore where it helps). It's the first region-coded localization, so Me → Language now matches ids by language as well as exactly. The store text (section 3d of the App Store doc) promises Brazil spots: paste it only once WHE-259 is live. In review for the wording.

**WHE-291 (3 Dec):** app reports now carry an App Attest proof (fresh key per report, Worker checks it against Apple's pinned root with no storage, `server/src/attest.ts`). Reports without proof, from older versions or scripts, get at most `REPORT_UNVERIFIED_PER_DAY` (5) of the 15 daily issues. It only takes effect after a Worker deploy, and it hasn't yet been tested against a real attestation from Apple: the first report from an iPhone build will tell (its issue footer must not say "copy not verified").

## Product, 4 Dec: real shore on the spot map (WHE-305, review)
The catalogue build now traces the OSM shore 800 m each way from each pin (`shore`, ≤16 points) and the spot map's water glow is bounded by it, so La Palme's glow corners at the dyke instead of cutting it with a straight edge. Older catalogues, second sides and small-lake discs keep the wedge. Coordinate lists are written on one line, so `Data/spots.json` gets smaller overall (735 → 611 KB) despite the new field. Live once merged and CI rebuilds the catalogue; the Worker serves it, no app release needed beyond this build's decoding (older apps ignore the field).

## Lead, 4 Dec 21:00: everything validated merged locally, Croissant ideas in progress
- Merged into main, not pushed: Forecast accuracy (WHE-285, 256, 241), App reviewer (Croissant report), France Med, Spot improvement (US, AU, EG, ZA, MX and the second passes) and Product (all of 1.3). Conflicts: LV.csv (kept Spot improvement's Vecāķi, archived Vakarbuļļi row moved to OSM way w120031448) and Models.swift (kept both sides' new fields). Engine 234, server 69 plus typecheck, app build and full catalogue (794 spots, 34 countries, no PROBLEMS) all green. `docs/HANDOFF.md` now merges with union (`.git/info/attributes`).
- Croissant ideas: wedges (WHE-301), Before you go (WHE-302 app box, WHE-308 notes), gusts in the headline and the 4-day strip go to Product, then a phone build for Ben. "Next good day for free" waits on Ben (Pro decision of 16 Nov).
## Product, 5 Dec: favorites (WHE-306, review)
Star on every spot page, new Favorites tab (2nd of four) ranking only the starred spots for its
own day and session, with no drive limit (KiteCore `SearchRequest.anyDistance`: no continent,
island or drive filter). Start point, water and weather follow the Kite tab. Favorites live on
the phone only, so privacy texts don't change. Open question for Ben: 4th tab vs a section in
My spots. Screens in `docs/review/whe306/`.

## Product, 5 Dec: scheduled forecast scan (WHE-303, review)
A Worker cron now fetches FR, ES, PT and MA (339 spots) every 3 h into KV, and searches read it first. Measured ~5,600 Open-Meteo calls a day, so the 4 h fallback isn't needed. Most of the saving comes from dropping sunrise/sunset from the ECMWF+GFS request (the app never reads them there); grid-cell grouping only saves 13 % because Météo-France's 1.3 km cells are rarely shared. It's off until the Lead creates the SCAN KV namespace and uncomments the blocks at the end of `server/wrangler.toml`. Watch the 10 ms CPU limit on the slice with the densest tile. Evidence: `docs/review/whe303/README.md`.
## Lead, 5 Dec 21:25: one phone build with everything validated
- Test builds had been per ticket, so Ben never saw the pieces together (the chart fix WHE-312 was only on its own build). Merged into main locally: Product (WHE-306 favourites, 309 gusts tag, 312 chart above the hours plus dots), Spot improvement (WHE-300 beach length), France Med (WHE-298), WHE-302 and 308 (Before you go). Conflicts: SpotDetailView order is now chart, hours, Before you go. In FR-mediterranean.csv I kept France Med's pins and notes and added 308's column. Engine 242 tests green, catalogue clean (795 spots).
- Phone: full catalogue bundled with generatedAt 2026-12-31, debug build installed via devicectl, `Data/spots.json` restored. Left out: WHE-301 (shape scoring, waits on Ben's OK on the gust penalty) and WHE-303 (timer, server).
- Lesson: from now on, install one combined build from main, not one per ticket.

## Lead, 5 Dec 21:45: 1.3 (1) archived
- Merged WHE-301 (wind wedges and shape scoring; it only bites once WHE-313 writes the shape fields into the catalogue). Engine 250, server 69, app 47 tests, all green. Version 1.3 (1), What's New in docs/store/RELEASE_1.3.md, archived in the Organizer.
- `git push origin main` was blocked by the auto-mode permission guard (twice today), so main is 220+ commits ahead of origin. The archive bundles the old committed `Data/spots.json`; riders get the notes and new countries from the server once CI rebuilds after the push. The Worker deploy (WHE-291 attestation, WHE-284 tile cache) must go out before 1.3 is live.

## Lead, 5 Dec 21:55: pushed and deployed
- Ben said push and deploy. Main pushed (7951e31). Worker f7242a68 deployed after a local 100-spot check (200, then 100/100 cache hits). The deploy skill's sample request is stale: the server wants `start_date`/`end_date`/`timezone=auto`/`models`, not `forecast_days`.
- Gotcha: right after the deploy the Worker seemed dead from this Mac. It was the LaLiga block in Spain (188.114.96.5 and .97.5 unreachable). Checking with `curl --resolve <host>:443:104.18.32.1` showed it was fine. I rolled back for nothing, then restored f7242a68. Live repeated requests show 0/100 shared-cache hits: the Cache API does nothing on workers.dev, as WHE-284 expected until the custom domain arrives. New card about the Spain block.

## Lead, 8 Dec: resume point
- **1.3**: main pushed, Worker f7242a68 live, 1.3 (1) archived. Waiting on Ben to upload, test one report from TestFlight and submit (WHE-307). **The catalogue build for the 1.3 push was cancelled**: rerun `gh workflow run catalog-build.yml` first thing and watch it. Until it passes, riders don't get US/AU/EG/ZA/MX, the Before you go notes, shore traces or the WHE-304 directions.
- **Open decisions for Ben**: WHE-311 (next good day free, my pick: yes), WHE-303 (timer scan of FR/ES/PT/MA, built by Product, waits on his OK and a deploy). WHE-313 (Spot improvement writes the spot-shape fields so WHE-301's cove/spit scoring takes effect) is todo.
- **New risk**: WHE-314, the LaLiga Cloudflare block in Spain. The server is unreachable from Spanish providers on match nights.
- **Gotchas**: install ONE combined build from main on Ben's phone, never per ticket (he missed the WHE-312 fix that way). `git push` can be blocked by the auto-mode guard unless Ben says so explicitly in that message. The deploy skill's sample request is stale (use start_date/end_date/timezone=auto/models=best_match). Live shared cache shows 0 hits on workers.dev (expected until the custom domain). `.git/info/attributes` makes HANDOFF merge with union.

## Product, 5 Dec: scheduled forecast scan (WHE-303, review)
A Worker cron now fetches FR, ES, PT and MA (339 spots) every 3 h into KV, and searches read it first. Measured ~5,600 Open-Meteo calls a day, so the 4 h fallback isn't needed. Most of the saving comes from dropping sunrise/sunset from the ECMWF+GFS request (the app never reads them there); grid-cell grouping only saves 13 % because Météo-France's 1.3 km cells are rarely shared. It's off until the Lead creates the SCAN KV namespace and uncomments the blocks at the end of `server/wrangler.toml`. Watch the 10 ms CPU limit on the slice with the densest tile. Evidence: `docs/review/whe303/README.md`.

**WHE-237 done (9 Dec):** this Mac now runs macOS 27.2.1 with Xcode 27.2 (Xcode 27.2 needs macOS 26.6+; the licence must be accepted once or even git stops working). The app builds with the iOS 27 SDK without warnings after small main-actor/Sendable fixes. iOS 27's accessibility reports a `DisclosureGroup` header as a disclosure triangle, not a button, which may matter for UI test queries. `testKiteSwitchOnWindChart` is flaky against the live forecast. The spot-map slider and Not kiteable UI tests fail on iOS 26.5 too: separate card.
## Lead, 9 Dec 17:35: 1.3 approved

1.3 (2) was approved by Apple on 9 Dec (archive built by the Lead, uploaded and submitted by Ben). The scan is confirmed working (90 areas, 525 spots, refreshed every 3 h, no quota alert). LaLiga blocks need no work: the 3 s fallback to Open-Meteo already covers them, and Ben accepts the rest. Reports do arrive (#6, #8 were Ben's tests from 1.2); the app still says "sent" when the server drops a report after accepting it (not carded, Ben's call). Pro: [plan](PRO_STRATEGY.md) waits for Ben's picks (WHE-317). Product's Xcode 27 clean-up (WHE-237) is still unmerged on `atlas/product`. Main has local docs commits not pushed.

Later on 9 Dec: 1.3 auto-released (live within ~24 h). Waiting on Ben's yes for three small things asked twice: push main's local docs commits, merge `atlas/product` (Xcode 27 clean-up, WHE-237) into main, close test issues #6 and #8. Gotchas: Cloudflare dashboard in Chrome isn't signed in, and the wrangler OAuth token can't read Workers Logs (observability API says auth error), so past server logs are out of reach; `wrangler tail` works live only. Agents can archive the iOS app themselves (`xcodebuild archive … -allowProvisioningUpdates` into `~/Library/Developer/Xcode/Archives/<date>/`); the upload stays with Ben.

## Product, 9 Dec 21:50: water zone when the pin is in the sea (WHE-320, review)
The blue zone fell back to a straight wedge on 135 spots because their pin sits out in the sea, so every seaward ray started in the water. Rays now start just inland of the nearest shore point, with a check that keeps the old start when the result points inland or is a sliver (Calonge's jagged harbour trace stays a wedge until WHE-318 cleans the trace). 6 wedges left of 791. Version 1.4 (1) was uploaded to TestFlight from the command line: `xcodebuild -exportArchive` with `destination upload` works now (it used to fail with "Failed to Use Accounts"). Don't pipe it into `head`: that kills the upload.

## 9 Dec, late: 1.3.1 ready

The water-zone fix (WHE-320) is merged on local main with a map legend for the wind ring, as version 1.3.1 (1) (Ben wanted a patch number, not 1.4). Not pushed yet. Ben approved it on his phone; it was installed straight from the Mac with `devicectl`, because the TestFlight Internal group has no testers and CLI uploads skip the automatic hand-out. The 1.4 (1) build in TestFlight is dead: never attach it. Steps are in `docs/store/RELEASE_1.3.1.md`. Xcode's re-sorted `Localizable.xcstrings` on main was set aside (copy in `/tmp/Localizable.main-uncommitted.xcstrings`; it only held stale markers).

Weekend forecast check against Windy's model comparison (Leucate, Sat 12 and Sun 13): our blend sits inside the spread of the models on Saturday and about 2–3 kn above their middle on Sunday, which the app already flags as uncertain. Our ECMWF-only run reads 22–23 kn where Windy's ECMWF shows 17–21: worth a look by Forecast accuracy (grid point or resolution).

## 11 Dec: one card per country

Ben asked for a card per country of the world. 36 covered-country checks (France split Atlantic/Med for its two workstreams, Spain minus the Barcelona area done in WHE-318) are high and ready, so they run first, one at a time per workstream. 169 uncovered countries and territories are in the backlog: famous kite destinations at normal, the rest at low. They replace WHE-319; its audit (docs/water-zone-audit.md on atlas/t/whe-319) is input. WHE-313 (open-sea and cross-cove winds per spot) is pushed and goes live with the next catalogue rebuild. New countries will need app-side coverage work (regions list, forecast models outside Europe): the spot workstreams flag it, the Lead routes it.

Gotchas from 9–11 Dec. Ben tests on his iPhone, which is paired with the Mac: build `-configuration Release -destination 'id=00008150-00016D4002E8C01C'`, then `xcrun devicectl device install app`. Each install replaces the previous one, so build from a temporary worktree that holds every branch he's testing (installing plain main wiped WHE-325 once). The TestFlight Internal group has no testers, and CLI uploads skip automatic distribution. The Lead's `xcodebuild -exportArchive` upload is denied by the permission check, so Ben distributes from Xcode's Organizer. Don't re-sort `Localizable.xcstrings`: append new keys in place, or the diff covers thousands of lines. Ben prefers native iOS UI (he kept the system Directions menu). Open for Ben: submit 1.3.1, the marketing audit (WHE-330), the model-mix study (WHE-329) and the ECMWF/offshore grid point (WHE-323), all in review.
## 10 Dec: AROME 1.3 vs 2.5 (WHE-327, Forecast accuracy)

The 9 Dec side note that Friday at L'Escala came from AROME 2.5 km was wrong. Open-Meteo's single-runs API (it keeps every past run, `run=` parameter) shows Météo-France "seamless" is AROME 1.3 km for hours 7–48 of every run, fades to ARPEGE over 49–51 h, then ARPEGE; 2.5 km is never used (72 runs at L'Escala, plus Leucate and Ostend). The card label "AROME 1.3 km" is right; no app change. Tool `tools/backtest/whe327.py`, report section in `docs/MODEL_BACKTEST.md`. Branch atlas/t/whe-327 (2829605): tools + report only.

## 13 Dec: 1.3.2 archived

The five workstreams with work (all but App reviewer) merged and pushed. The catalogue CI run hit its 2 h limit again, so the Lead committed a full local build (913 spots, 79 countries, gate OK) with the 1.3.2 version bump (d766d8a, CI green). 1.3.1 has been live since 10 Dec. The 1.3.2 (1) archive is in the Organizer; Ben uploads and submits with docs/store/RELEASE_1.3.2.md. The catalogue CI time limit is the recurring gotcha: a warm osm-cache snapshot would fix it, but refreshing it is public, so it needs Ben's OK.

## 16 Dec: board repaired, stalled cards restarted

The board file got corrupted around 22:43–22:45: several writers saved it at once and their text interleaved. Atlas then showed an empty board. The Lead rebuilt the seven damaged cards (WHE-495, 502, 509, 518, 526, 534, 543); a copy of the broken file is in /tmp/board-broken-2333.json. Statuses that were lost were set from the evidence: the three country cards back to todo, WHE-518 to done (its work is on main). Gotcha: write the board atomically (temp file, then `os.replace`) and re-validate the JSON. Ben was asked whether to add a write guard in Atlas itself and hasn't answered. The 14 stalled `doing` cards were moved back to `ready` so Atlas restarts them; Spot improvement runs its 12 in sequence. 1.3.2 (1) still waits on Ben's upload (WHE-547). The osm-cache refresh, which would stop the catalogue CI hitting its 2 h limit, also waits on his OK.

## Product, 19 Dec: one-side labels in the catalogue build (WHE-545)

A hint like `SW:Roanoke Sound:bay` used to crash the build (only multi-side hints were reduced to a direction). Now any labelled or bay single shore is published as one `sides` entry, which the engine already scores as flat water. Jockey's Ridge can switch to it once merged.

## Product, 20 Dec: German and Dutch (WHE-144)

The app ships `de` and `nl` alongside es, fr and pt-BR (informal du / je, kite jargon kept in English, compass in local letters: O for east, Z for south in Dutch). Translations were made by Claude with no native review yet, so the card is in review. Store texts are in sections 3e and 3f of the App Store doc; Me → Language reads them from the bundle with no code change.
## Product, 20 Dec: VoiceOver audio graph for the wind chart (WHE-149)

The spot page's wind chart now carries a chart descriptor, so VoiceOver reads a one-line summary, speaks each bar (wind, gusts, fit for the kite shown) and offers Play audio graph from the rotor. No visual change. Waiting on Ben to try it with VoiceOver on his phone.
## Product: offline result (2026-12-20, WHE-147)
With no network the app no longer shows a bare error: the forecast cache serves its last copy of each spot (up to 3 h old; older and the search fails, per Ben), the search still runs on the phone, and an orange "Offline: forecast from 3 h ago" line sits above the results and favourites. Tricky part: the model check reuses the cached forecast, so a Go can still show on old data; Ben is asked on the card whether to cap it. Safety rules are untouched.
## Product, 20 Dec: remote settings dropped (WHE-145)

A server-set "please update" screen and banner were built (a32fd6d) and then reverted: Ben doesn't want a blocking update screen (bad experience), and a banner alone wasn't worth it. If ever needed again, cherry-pick a32fd6d.
## Product, 19 Dec: a shore for every side (WHE-544)

Two-sided spots (sandbars, spits) draw a plain half disc per side: per-side OSM shores were tried and dropped after Ben saw El Trabucador on his phone (marsh zigzags vs a straight bay edge). Kept: a corner fix in `MapWind.rayStart` that gives Imperia, Los Nietos and Calonge their real shore.

**Product, 20 Dec (WHE-556).** Store texts now use one spot count everywhere: "over 900 spots, most of them in Europe and Morocco" (913 total, 773 there). A KiteCore test fails if the catalogue drops below 900, so the claim cannot go stale silently. Still open with Ben: whether to keep selling "Europe and Morocco" now that the catalogue covers 79 countries.
## Product, 19 Dec: nearby launches, study only (WHE-27)
The old "merge under 2 km" rule would only touch 6 pairs (the build already rejects same-facing launches under 1 km). The real problem is neighbours crowding the results list (Tarifa, The Hague coast). Recommendation: group them on the list at search time, catalogue and ids untouched. Waiting on Ben's pick; see docs/review/whe27-subspots.md.
20 Dec: Ben picked option 1. Built and installed on his phone (35e226f): launches of the same beach fold under the best result as "+N nearby"; display only, in review.

**Product, 21 Dec (WHE-562).** `/support` and `/privacy` now carry Apple's App Store badge (inlined SVG, so the pages still make no third-party request), the Smart App Banner and a meta description; the README opens with the store link. Links use the id-only URL so the coming rename doesn't break them. Waiting on Ben's OK to deploy the Worker.
**WHE-563 (21 Dec)**: the spot page keeps 4 tiles; Weather adds "Air 16°" (Météo-France, free in its request, today + 3 days), Waves adds "Water 15°" (same marine request as the waves). The Worker must be deployed before this app build reaches anyone: the live allowlist refuses `temperature_2m` and the search would fail.

**23 Dec, Lead.** 1.4 is merged (Product + WHE-564 spots), pushed, and archived as **1.4 (2)**. The build number went up because a dead 1.4 (1) already sits in TestFlight. The Worker is deployed with the App Store button (WHE-562). The GitHub catalogue build timed out twice on slow Overpass mirrors (cancelled at 15 min, then again at 2 h), so the 942-spot list was built on the Mac and committed (79d54da). If it keeps timing out, the workflow needs a warm cache (an `osm-cache` refresh is public: ask Ben). Ben uploads from Organizer and pastes texts and screenshots: WHE-565.
Not done yet: the Product and Spot improvement worktrees haven't been synced with main since the 1.4 merge (`git -C <worktree> merge --ff-only main` or a normal merge), and WHE-560/561/564 are still in review until Ben has submitted the release and checked Gâvres. A phone install of a combined build: temporary detached worktree, merge the branches in, run `tools/build_spots.py` (symlink `tools/.osm_cache` from the main folder so the cache is reused), set `generatedAt` to a future date so the bundled list beats the server's copy, build Release for `id=00008150-00016D4002E8C01C`, `xcrun devicectl device install app`, then remove the worktree.

**Spot improvement, 25 Dec (WHE-601).** Normandy to Dunkirk reviewed on satellite, 43 → 57 live spots. The clean build and Apple's "agrees" had hidden 11 misplaced pins (Ouistreham sat on the ferry terminal). Summer closures from guides are "Before you go" lines, never `banned`. Tricky: near a river mouth the shore line follows the creek, so pin a few hundred metres away. Report: `docs/validation/complete-fr-channel.md`.
**25 Dec, Spot improvement (WHE-596).** Complete review of Tarifa, Málaga, Cádiz, Huelva and the Canaries: 35 → 58 live spots, seven pins moved, official Málaga, Chiclana and Cádiz rules added. Tricky bit: Apple Maps "agrees" with pins on the wrong beach, so only the satellite look counts. Report: `docs/validation/complete-es-south.md`.
