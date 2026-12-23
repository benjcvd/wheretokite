# How riders find WhereToKite: store, web and word of mouth (WHE-330)

App reviewer, 10 Dec 2026. Live listing checked: **Where To Kite**, id `6826693245`, version 1.3
(released 9 Dec), stores GB, ES, FR, PT, BR, DE, IT, NL, MA. Evidence is in
[2026-12-marketing/](2026-12-marketing/). Nothing was changed, posted or sent anywhere.

## 1. Verdict

- **Today nobody finds the app unless they already know its name.** It ranks #1 for "where to kite"
  and nowhere in the top 150 for "kitesurf", "kite forecast", "kiteboarding" or "wind forecast",
  in any country. It has 0 ratings, and no forum, blog, Reddit thread or school mentions it.
- **The store page works against you in three of four languages.** The subtitle is English in
  the Spanish, French and Portuguese stores, the screenshots are English everywhere, and the
  English text says "two days ahead" (it's four) and "600 spots" (it's 754).
- **The cheapest fixes ride along with 1.3.1** (WHE-322): name, subtitle, keywords and text cost
  nothing, need no code, and only change when a version is submitted. **Get the Open-Meteo plan
  sorted before any push for riders** (see [Risks](#6-risks-before-you-push-for-riders)).

## 2. What a rider sees today

### App Store search (ASO)

Apple's public search API (the same index as the App Store's search, though the iPhone's order can
differ slightly), 10 Dec. Full output: [search-ranks.txt](2026-12-marketing/search-ranks.txt).

| Store | Search | Where To Kite | Top results |
|---|---|---|---|
| GB | where to kite | **#1** | (its own name) |
| GB | kitesurf / kitesurfing / kiteboarding | not in top 150 | Winds Up, IKO, Duotone Academy |
| GB | kite forecast | not in top 186 | Veer, Windfinder, 4Shor, GoSalty |
| GB | kite spots | #89 | FALA, GoSalty, Kite Sessions |
| GB | wind forecast | not in top 191 | Windy.com, PredictWind, Windfinder |
| ES | spots kite | #44 | Kite Sessions, GoSalty, Sociedad del Viento |
| ES | viento kite / kitesurf viento | #33 / #51 | Sociedad del Viento, Windfinder, Wisuki |
| ES | kitesurf / previsión viento | not listed | Wisuki, Winds Up |
| FR | spot kite | #24 | GoSalty, Kite Sessions, Kite & Windsurfing Guide, Croissant |
| FR | météo kite / vent kite | #27 / #36 | Mantaradar, La mouette, Météo⁺ |
| FR | kite / kitesurf | #160 / #114 | Windfinder, Duotone |
| FR | où kiter | no app at all | (empty: nobody owns it) |
| BR, PT | kite, kitesurf, vento kite | not listed or #111 | Windfinder, ALTO Wind, Kitesurf the World |

What the store page holds (live, fetched 10 Dec; [live-listing.txt](2026-12-marketing/live-listing.txt),
[live-subtitles.txt](2026-12-marketing/live-subtitles.txt), [screenshots](2026-12-marketing/live-screenshots.jpg)):

| Field | GB | ES | FR | PT / BR |
|---|---|---|---|---|
| Name | Where To Kite | same | same | same |
| Subtitle | Best kite spot for your day | **English** | **English** | **English** |
| Description | English | Spanish | French | **English** (no Portuguese page) |
| Screenshots | 8, English, no captions | **same English set** | **same** | **same** |
| Ratings | 0 | 0 | 0 | 0 |

Category Sports, then Weather: right. The spaced store name "Where To Kite" is a happy accident: it
is why the app wins "where to kite". Keep the spaces.

### Web search (SEO)

- Searching "WhereToKite" finds **only the public GitHub repo** (`benjcvd/wheretokite`, "Know where
  to kite on the next days") and its issues, among them three server alerts titled "Forecast quota
  hit". A general search for "WhereToKite app" finds nothing; Google offered lookalikes (Which Kite,
  Kite & Windsurfing Guide).
- "where to kite today Barcelona" returns travel blogs and kiteforum spot pages, no app.
- **There is no landing page.** The Worker's root `/` serves the support page; `/support` and
  `/privacy` are English only, on a `workers.dev` address, with **no App Store link** (0 matches for
  `apps.apple.com`), no sitemap and no description tag.
- Name clash: a Telegram bot called "Where To Kite" is listed on GitHub's kitesurfing topic.

### Mentions

None found: no Reddit thread, kiteforum.com post, blog, school page, directory or magazine. Searches
in English, French and Spanish ("best kitesurfing apps 2026", "application kitesurf quel spot",
"reddit kitesurfing app which spot") list Windy, iKitesurf, Windfinder, Wisuki, KiteOn, Kite &
Windsurfing Guide, Surfr. Medium confidence: Facebook groups can't be searched from outside.

### Competitors, as a visitor ([competitors.txt](2026-12-marketing/competitors.txt))

| App | Ratings | Langs | Pitch |
|---|---|---|---|
| Windy.app | 14,381 · 4.7 | 16 | Wind, waves, tides for every wind sport |
| Windy.com | 13,754 · 4.8 | 14 | Weather maps, models |
| Windfinder | 6,733 · 4.8 | 7 | Wind and weather map, tides |
| Wisuki (ES) | 7,434 · 4.6 | 18 | "Find the best spots for the conditions you like" |
| **FALA** | 0 | 2 | "Find where to kite, when it blows, and which of your kites to pump up" |
| **GoSalty** | 0 | 1 | "Tells you when to go, where to launch and which kite to rig" |
| **Croissant** (FR) | 1 | 1 | "You have a slot, a car and an urge to ride": wind, tide, real drive time |
| Sociedad del Viento (ES) | 1 | 5 | Spot forecast plus live station |
| KiteSpot | 8 · 5.0 | 1 | Hand-checked spot guide |

The big apps answer "what's the wind"; nobody big answers "where should I go". But **at least three
new apps (FALA, GoSalty, Croissant) launched in 2026 with almost your exact promise**, and FALA and
GoSalty put "Kite", "Wind" and "Spots" in their names. Nobody has ratings yet: the race for the
"where to kite" slot is open, and it's won on name, ratings and first screenshots.

## 3. Findings, worst first

**1. Spanish, French and Portuguese stores show an English subtitle and English screenshots** · `bug`
- Rider sees: a Spanish kiter searching "viento kite" gets "Best kite spot for your day" under the
  name, then English screens.
- Evidence: `"subtitle":"Best kite spot for your day"` on the ES, FR and BR pages while their
  descriptions are localised; the screenshot files are byte-identical in GB, ES and FR (same MD5).
  Sure: high.
- Why it matters: Apple indexes the subtitle for search; the English one adds no Spanish or French
  keywords. The ready subtitles in [the App Store doc](../APP_STORE_CONNECT.md#3b-store-listing-in-spanish)
  were never entered.
- Fix: enter localised name and subtitle per language (App Information → language menu) with 1.3.1.
  Effort S.

**2. Invisible on every word a rider types** · `confusing`
- Evidence: table above; GB "kitesurf", "kite forecast", "kiteboarding": not in the top 150.
- Why: the name says nothing about wind or kitesurf, the subtitle has no "forecast", and 0 ratings
  and few downloads give Apple nothing to rank on.
- Fix: name "Where To Kite: Wind & Spots", subtitle "Kitesurf forecast for your day", new keywords
  ([texts below](#5-ready-to-paste-store-texts)). Effort S. Risk: Apple rejects names stuffed with
  keywords (guideline 2.3.7); three plain words are well within what competitors use.

**3. The English page states wrong facts** · `bug`
- Evidence: live GB text "Up to three hours' drive and **two days** ahead" (free plan is 4 days,
  `App/WhereToKite/Models/Plan.swift:38`, and the ES/FR texts say four); "More than **600**" (754
  active spots in `Data/spots.json`); no coverage area at all (the doc's "Europe and Morocco" was
  dropped), so a rider in Brazil or the US downloads it and finds nothing.
- Fix: corrected text below. Effort S.

**4. Zero ratings, and the app never asks** · `fragile`
- Evidence: 0 ratings in every store; no `requestReview` / `SKStoreReview` anywhere in
  `App/WhereToKite`.
- Why: ratings are the strongest ranking and trust signal after the name. Every competitor with
  traffic has thousands.
- Fix: ask for a rating (Apple's own prompt, max 3 times a year) after a rider opens a spot from a
  Go result for the second time. Product card. Effort S–M. Risk: asking on a bad day gets 1 stars;
  only ask after a Go.

**5. The first screenshot shows a Go next to a warning, on an old screen** · `confusing`
- Evidence: [live-screenshots.jpg](2026-12-marketing/live-screenshots.jpg), image 1: "GO KITE · 75"
  with "gusty, overpowered in gusts" under it; screen 2 "Great 75" with gusts 32 kn on a 9 m. The
  set shows the removed Evening session, three tabs (1.3 has four), no Favorites, no Before you go.
  No captions. Two of eight slots go to adding a private spot.
- Why: search results show only the first three images; they are the whole pitch. A kiter reads
  "Go" plus "overpowered" as "this app contradicts itself".
- Fix: new set with the `store-screenshots` skill on a clean Go day; caption each ("Where to kite,
  ranked in seconds", "The wind you'll get, hour by hour", "Matched to your kites"), in EN/ES/FR.
  Effort M.

**6. No Portuguese store page although the app speaks Portuguese** · `polish`
- Evidence: PT and BR stores show the English description; app languages include PT. Portugal has
  27 spots (Guincho, Peniche, Fonte da Telha…).
- Fix: a Portuguese (Portugal) page that promises Portugal, not Brazil (text below); the pt-BR page
  in [the doc](../APP_STORE_CONNECT.md#3d-store-listing-in-brazilian-portuguese) still waits for
  Brazil spots. Effort S.

**7. The web points nowhere** · `clutter`
- Evidence: Worker `/` = support page; no App Store link on `/support` or `/privacy`; the only
  indexed result is the GitHub repo with public "Forecast quota hit" issues (#4, #5, #7).
- Fix: App Store badge and Smart App Banner tag (`<meta name="apple-itunes-app" content="app-id=6826693245">`)
  on `/support`; a one-line description and the store link in the repo's About and README; send the
  quota alerts somewhere private. Effort S (Worker deploy). Making the repo private would hide all
  of it but costs Actions minutes (macOS runners bill 10×), so I don't recommend it.

**8. Small text slips** · `polish`
- FR "What's new": "Itinéraire avec Waze**..**" (double full stop). ES opens with "¿Dónde navego
  hoy?": correct Spanish kite slang, but "¿Dónde hago kite hoy?" matches what riders search.
  The app is "WhereToKite" in its own text and "Where To Kite" in the store: harmless, pick one
  in new copy (I used the store spelling). Effort S.

## 4. The 10 highest-impact fixes, ranked by gain for the effort

| # | Fix | Gain | Effort | Who |
|---|---|---|---|---|
| 1 | Localised subtitle in ES/FR/PT (finding 1) | High | S, with 1.3.1 | You, paste |
| 2 | New name + subtitle + keywords, 4 languages (2) | High | S, with 1.3.1 | You, paste |
| 3 | Correct the English text: 4 days, 750+, Europe and Morocco (3) | Medium | S, anytime for promo text, with 1.3.1 for the rest | You, paste |
| 4 | Ask for a rating after a good session (4) | High, slow | S–M, next release | Product |
| 5 | New first three screenshots, captioned, per language (5) | High | M | Release / Product |
| 6 | Portuguese (Portugal) page (6) | Low–medium | S | You, paste |
| 7 | Store link + Smart App Banner on `/support`, repo README, quota alerts private (7) | Low–medium | S + deploy | Backend |
| 8 | Seed three local places: two Barcelona/Leucate kite Facebook groups, two schools (Castelldefels, Leucate) with a QR card, one honest r/Kiteboarding post | High for the first 100 riders | Your time, free | You |
| 9 | One-page site on your own domain, EN/ES/FR, with the store badge (ties to parked WHE-3) | Medium | M, ~€15/year | Product + you |
| 10 | Spot pages on the web ("Castelldefels kite: which winds work, bans, before you go"), no live forecast to spare the quota | High in 6 months | L | Later card |

Not recommended now: Apple Search Ads (costs per tap before you have ratings or proven screenshots),
a press push (no rating, no landing page to land on), naming competitors anywhere (App Review
rejects it).

## 5. Ready-to-paste store texts

**Moved (WHE-560).** The texts that were here are now in
[Version 1.4: paste this](../APP_STORE_CONNECT.md#version-14-paste-this), the one source of truth
for the store page: name, subtitle, keywords, promotional text, description and What's New in
English, Spanish, French, Portuguese (Portugal), Portuguese (Brazil), German and Dutch, checked by
`python3 tools/check_store_texts.py`. They keep this audit's name and subtitles, "over 900 spots,
most of them in Europe and Morocco" (WHE-556), "¿Dónde hago kite hoy?" in Spanish, and drop
"kite" from the keywords (the name already has it).

### Screenshot captions (first three images)

| # | Screen | EN | ES | FR | PT |
|---|---|---|---|---|---|
| 1 | Results, a clean Go | Where to kite, ranked in seconds | Dónde hacer kite, en segundos | Où kiter, en quelques secondes | Onde fazer kite, em segundos |
| 2 | Spot page, wind + gusts | The wind you'll get, hour by hour | El viento que tendrás, hora a hora | Le vent que tu auras, heure par heure | O vento que vais ter, hora a hora |
| 3 | Wind vs your kite | Matched to your kites | Según tus cometas | Selon tes ailes | À medida dos teus kites |

## 6. Risks before you push for riders

- **Forecast capacity.** The server already logged three Open-Meteo refusals (GitHub issues #4, #5,
  #7; the 8 Dec one is "Too many concurrent requests", a burst limit, not the daily quota) with
  almost no public riders. Phones fall back to Open-Meteo directly, so searches keep working, but
  the free tier is non-commercial and 10,000 calls a day. Items 8–10 above could bring hundreds of
  riders on a windy weekend. The plan card (WHE-12) is parked: unpark it before posting anywhere.
- **Overpromising coverage.** Anything you post reaches riders outside Europe; the app returns
  nothing for them. Always say "Europe and Morocco".
- **Name change.** Apple may question a new name; "Where To Kite" alone stays safe if they do.
  Ratings and search history carry over, the app id doesn't change.
- **A rating prompt on a bad day.** Only ask after a Go; otherwise it buys 1 stars.

## 7. What needs you

| What | Time / cost |
|---|---|
| Paste the name, subtitles, keywords and texts from [Version 1.4: paste this](../APP_STORE_CONNECT.md#version-14-paste-this) in App Store Connect while preparing 1.4 (add Portuguese (Portugal) as a language) | ~30 min, free |
| Say yes or no to a rating prompt in the app (Product card) | 1 min |
| Say yes to new captioned screenshots per language (Release / Product, `store-screenshots` skill) | 1 min, then ~20 min review |
| Unpark the Open-Meteo plan (WHE-12) before any public post | decision; ~€29/month for their standard plan, check their pricing page |
| Posts: two Barcelona/Leucate kite Facebook groups, one r/Kiteboarding post, QR cards for two schools you know (only you can post or talk to them; I contact nobody) | ~2 h, free (cards ~€20 printed) |
| Domain for a landing page (WHE-3, parked) | ~€15/year |
| Optional later: Apple Search Ads once you have ~20 ratings | from ~€5/day, stoppable anytime |

## 8. What is good and should not be touched

- The promise. "Where should you kite today? One search." is the clearest pitch in the category;
  the big apps sell forecasts, not answers. Keep it as the first line.
- The spaced store name: it already wins its own search.
- Native-sounding, informal Spanish and French texts that read like riders talk (tu, "on ride où").
- "No account, no tracking, no ads": competitors with logins and paywalls can't say it.
- The safety paragraph and the disclaimer: they belong on the page.
