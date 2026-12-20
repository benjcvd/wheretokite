# WhereToKite vs MySpots and KiteSpot (WHE-553, 20 Dec 2026)

Public sources only: App Store and Google Play pages, the makers' websites, store reviews, the
apps' own store screenshots (viewed, not copied here). Neither app was installed. Store numbers
come from Apple's public lookup and search endpoints on 20 Dec 2026, saved in
[store-lookup-2026-12-20.json](2026-12-competitors/store-lookup-2026-12-20.json) and
[search-ranks-2026-12-20.txt](2026-12-competitors/search-ranks-2026-12-20.txt).

## Verdict

- **MySpots is the real competitor, KiteSpot is not.** MySpots tells French riders *when* their favourite spots work (free, alerts, Météo-France models); KiteSpot is a community spot guide with no forecast at all.
- **Our unique answer survives both:** nobody else takes "start point + drive time + my kites" and returns *where* to go, ranked. MySpots answers "when" for spots you already know; KiteSpot answers "what is this beach like".
- **We lose on trust signals and habit:** 0 ratings vs 23–92, no alerts while MySpots gives them free, no community. That makes alerts a weak Pro bet in France and makes ratings the first marketing job.

## Which apps these are

| Name asked | App found | Developer | Why this one |
|---|---|---|---|
| "MySpots" | **MySpots** ([App Store](https://apps.apple.com/fr/app/myspots/id1629321357), [Google Play](https://play.google.com/store/apps/details?id=myspots.land.kitistan)), site [kitistan.land](https://kitistan.land/) / myspots.io | Eric Chareyron, France | The only "MySpots" in Sports; every other hit is lifestyle, parking or freight ([search-ranks](2026-12-competitors/search-ranks-2026-12-20.txt), App Store search "myspots", es/fr/us) |
| "KiteSpots" | **KiteSpot – Find your spot** ([App Store](https://apps.apple.com/de/app/kitespot-find-your-spot/id6447624587?l=en-GB), [site](https://kitespotapp.com/)) | CMC Development GmbH, Munich (three brothers, self-funded, [about](https://kitespotapp.com/about-us/)) | No app is named "KiteSpots" with an s; this is the kite one. The other near match, "Spotara: Windsurf & Kite Spots", has 0 ratings |

Both are sold in every store I checked (fr, es, de, us) ([lookup](2026-12-competitors/store-lookup-2026-12-20.json)).

## Side by side

| | **WhereToKite** (main, v1.3.1) | **MySpots** | **KiteSpot** |
|---|---|---|---|
| Core promise | "Where should you kite today? … in one search" ([listing](../APP_STORE_CONNECT.md#3-store-listing-version-10)) | "Where the wind blows": conditions on your favourite spots, alert when it's on ([App Store](https://apps.apple.com/fr/app/myspots/id1629321357)) | "The #1 Kite and Wing App": the biggest hand-checked spot guide ([App Store](https://apps.apple.com/us/app/kitespot-find-your-spot/id6447624587)) |
| How you pick a spot | Ranked list of every spot within your drive, best 2 h window, map | Your favourites list, each with a 7-day red/green strip; map of spots with wind-sector rose; "list of spots that work" ([store screenshots](https://apps.apple.com/fr/app/myspots/id1629321357), [site](https://kitistan.land/)) | Map with clustered pins, filters by level / wind direction / water type (paid) ([store screenshots](https://apps.apple.com/de/app/kitespot-find-your-spot/id6447624587?l=en-GB)) |
| Personal fit | Weight, level, quiver → kite size per hour | Wind range filter (screenshot shows "14–40 kts"), no kite or weight ([screenshot 1](https://apps.apple.com/fr/app/myspots/id1629321357)) | Rider-ability tag per spot ([screenshot 4](https://apps.apple.com/de/app/kitespot-find-your-spot/id6447624587?l=en-GB)) |
| Forecast source | Open-Meteo blend of Météo-France, ECMWF, GFS (`Sources/KiteCore/Forecast.swift:220`) | AROME, ARPEGE, GFS, WRF; model picker; "ICON+GFS mix" on a spot page ([meteo page](https://kitistan.land/meteo), [screenshot 3](https://apps.apple.com/fr/app/myspots/id1629321357)) | **None.** Wind stats, links to webcams and wind stations added by users ([App Store notes 3.3.4](https://apps.apple.com/de/app/kitespot-find-your-spot/id6447624587?l=en-GB)) |
| Confidence | Badge from model agreement | Not stated | n/a |
| Live wind | No | "5000+ anémomètres" live map ([App Store notes 1.0.5](https://apps.apple.com/fr/app/myspots/id1629321357)) | Station links per spot |
| Tides, waves | Tide for tide-dependent spots; waves as a water filter | Tide range, currents, water height per hour ([site](https://kitistan.land/)) | Not stated |
| Spot coverage | 913 spots, 185 FR / 117 ES / 88 GB… (`Data/spots.json`); positions from OSM, beach direction measured | France + overseas, North America by model list; spot count not stated; riders can "Proposer un spot" ([meteo](https://kitistan.land/meteo), screenshot 2) | 7,000+ spots and 1,500+ centres in the screenshots, 9,500 "spots, schools & accommodations" in the text, "1000+ spots" on the site: three different numbers ([App Store](https://apps.apple.com/de/app/kitespot-find-your-spot/id6447624587?l=en-GB), [site](https://kitespotapp.com/)) |
| Safety rules | Storms, darkness, seasonal bans score 0; storm-ahead notice | Night filter, daily "vigilance sécurité" map ([site](https://kitistan.land/), screenshot 1) | Danger zones and local rules as text; generic "Play Nice" charter ([charter](https://kitespotapp.com/kitespot-charter/)) |
| Drive time | Real Apple Maps ETAs, filter up to 3 h | None (distance from you only) | "Drive To" route, paid ([App Store](https://apps.apple.com/de/app/kitespot-find-your-spot/id6447624587?l=en-GB)) |
| Alerts | None (WHE-17 parked) | **Free session push + e-mail alerts, 7 days ahead**, bell per spot ([site](https://kitistan.land/), [Play](https://play.google.com/store/apps/details?id=myspots.land.kitistan)) | Event reminders only |
| Offline | Keeps last result (WHE-147, in review) | Connection-loss handling (notes 2.9.0); offline not stated | Not stated |
| Community | None by choice (WHE-138 closed 2 Dec: no accounts) | None in app; Instagram/Facebook | Per-spot chat, reviews, photos, add/edit spots, events, points → free month or €50 voucher ([site](https://kitespotapp.com/)) |
| Onboarding / account | No account; profile on phone | E-mail registration ([privacy](https://kitistan.land/cgu)) | Account, Sign in with Apple (notes 3.3.5) |
| Design | Native iOS, light/dark | Dense dark UI, red/green bars and icons, Leaflet maps, French labels | Clean, marketing-grade, Google-Maps style |
| Price | Free, no ads, no IAP in v1 (`App/WhereToKite/Models/Plan.swift:47`) | Free; donations (Lydia, PayPal, "buy me a beer") ([site](https://kitistan.land/)) | Free + **KiteSpot PLUS €3.99/mo or €33.99/yr** (US $2.99/$29.99): filters, lists, routes ([App Store](https://apps.apple.com/de/app/kitespot-find-your-spot/id6447624587?l=en-GB), [site](https://kitespotapp.com/)) |
| Privacy label | Coarse location, usage, diagnostics, not linked ([§5](../APP_STORE_CONNECT.md#5-app-privacy)) | E-mail linked; precise location, device ID, usage not linked ([App Store](https://apps.apple.com/fr/app/myspots/id1629321357)) | Purchases linked; precise location, diagnostics not linked |
| Rating | **0 ratings** anywhere | FR 4.8 (23); Play 4.8 (57), 5K+ installs | DE 4.8 (92), US 4.9 (18), FR 4.3 (22); Play 5K+ per [APKCombo](https://apkcombo.com/kitespot/com.cmcdevelopment.kitespot/) (unofficial) |
| Platforms | iPhone | iPhone + Android | iPhone + Android |
| Languages | EN, ES, FR, PT | Store says EN; UI is French | 9 (EN FR ES DE IT EL PT DA RO) in-app, store says EN |
| Updates | v1.3.1, 10 Dec 2026 | v2.9.1, 2 Jul 2026; since Dec 2022 | v3.4.3, 7 Aug 2026; since Jun 2023 |
| Search rank FR "kitesurf" / "kitesurf spots" | 47 / 24 | **5 / 1** | 23 / 5 |
| Search rank ES "kite spots" | **3** | – | 5 |

Ranks: [search-ranks-2026-12-20.txt](2026-12-competitors/search-ranks-2026-12-20.txt). We are absent from the top 150–200 for "kitesurf" in GB and DE.

## Our 5 main strengths

1. **We answer "where", not "when".** Neither app takes a start point and drive time and ranks every reachable spot. MySpots needs you to already know and favourite the spots; KiteSpot gives no forecast at all. This is our pitch, and it's unshared.
2. **Personal kite fit.** Weight, level and quiver → a kite size and a score per hour. MySpots only filters a knot range (screenshot 1); KiteSpot tags spots by level.
3. **Safety as a rule, not a layer.** Storms, darkness and bans score 0 in the ranking ([listing](../APP_STORE_CONNECT.md#3-store-listing-version-10)). MySpots shows a night filter and a vigilance map but leaves the call to you; KiteSpot is text and a generic charter.
4. **Real drive times, free.** Apple Maps ETAs are a core filter for us; KiteSpot charges for "Drive To", MySpots has none.
5. **No account, lighter privacy label.** We collect no e-mail and only coarse location ([§5](../APP_STORE_CONNECT.md#5-app-privacy)); MySpots links your e-mail and takes precise location, KiteSpot needs an account for anything social.

## Our 5 main weaknesses

1. **Zero ratings.** Both rivals show 4.8 stars on 23–92 ratings. A rider comparing three listings picks the one with stars.
2. **No alerts, while MySpots gives them free.** "Tell me when it's on" is MySpots' whole promise, and four of its reviews praise exactly that ([App Store FR reviews](https://apps.apple.com/fr/app/myspots/id1629321357)).
3. **Weaker App Store reach in our home markets.** MySpots is #1 for "kitesurf spots" in France and #5 for "kitesurf"; we're #24 and #47, and missing in GB and DE ([ranks](2026-12-competitors/search-ranks-2026-12-20.txt)).
4. **No live wind and no community proof.** MySpots shows thousands of live stations; KiteSpot has per-spot reviews and photos. We show only a forecast, so nothing confirms "it's actually blowing" (decided by Ben: no accounts, WHE-138, 2 Dec; the argument here is trust, not social features).
5. **iPhone only, four languages.** Both rivals are on Android; KiteSpot speaks German, Italian, Greek, Danish too, in the countries where we list 68 DE, 59 IT and 38 GR spots (`Data/spots.json`).

## What to copy

- **MySpots' 7-day red/green strip per spot** on favourites: you see at a glance which days work. Our Favourites could show the same from data we already fetch (cost M; more forecast days per favourite = more Open-Meteo calls).
- **A one-tap bell per favourite** for alerts, when alerts come. MySpots proves the gesture; it fits our Favourites screen.
- **KiteSpot's "add your spot / suggest an edit" loop with a visible reward.** We already take reports; saying "your fix is live for everyone" back to the rider would build the same goodwill without accounts (S).
- **Localised subtitle** like MySpots ("Là où le vent souffle" / "Donde sopla el viento"): short, wind-first, one per language. Our ES/FR subtitles were still English in [the marketing audit](2026-12-marketing.md).
- **Store screenshots with one big claim each** (KiteSpot: "Discover", "Live data", "Get directions"). Ours should say "Where to go today", "Your kite size", "Real drive time".

## What to avoid

- **KiteSpot's inconsistent numbers**: 1,000 / 7,000 / 9,500 spots on the same day across site, screenshots and text. Our own EN text still says "600" while the catalogue has 913 (`Data/spots.json`); pick one number and use it everywhere.
- **Paywalling basics.** KiteSpot charges for directions and map filters; riders expect those free. Our Pro should sell something new, not lock what v1 gives.
- **MySpots' density.** Its spot page stacks model picker, tide, temperature, sky, map and rose on one screen (screenshot 3): the "shows too much" trap Ben's friend warned us about.
- **Promising "hand-checked" without showing it.** KiteSpot leans on "no AI, 10,000 hours"; we can say the same more credibly with "every beach direction measured", but only with a link that proves it.
- **Store metadata in one language while the app speaks several** (both rivals list "EN" only): it hides them from localised search. We list four; keep it.

## For marketing (WHE-552)

- Lead with the unshared answer: **"Where to kite today, within your drive."** Never "kite forecast": MySpots and Windy own that.
- France is MySpots' turf (free, French models, #1 on search, 7-day alerts). The Barcelona-to-Leucate plan should win **Spain first**, where we're already #3 for "kite spots" and MySpots is absent; treat France as a second step.
- **Ratings before spend**: the plan's "€0 until 20 ratings" is right; 20 is roughly MySpots' French count. Add the rating prompt (WHE-148) before the March push.
- KiteSpot is a **partner, not a rival**: a spot guide without forecasts. A cross-mention or a schools/hotels tie-in costs nothing and reaches its German base.

## For Pro (WHE-317)

- **Alerts as the Pro bet is weaker than it looked** ([Pro strategy](../PRO_STRATEGY.md#decide)): a French rider already gets them free from MySpots. They can still sell if ours are "where", not "when": "a spot within 90 min turns Go for your kites on Saturday" is something MySpots can't send.
- **Price anchor**: the only paid rival charges €33.99/yr for filters and lists. The proposed €14.99/yr sits well under it; there's room, but no evidence yet that riders pay for forecasts (MySpots lives on donations).
- **Don't paywall drive time or the ranking**: they are the product and our strongest edge over both apps.

## Limits of this review

- I didn't install either app: their screens are judged from 3 (MySpots) and 6 (KiteSpot) store screenshots and their texts.
- KiteSpot's Google Play page didn't load; the 5K+ installs is from APKCombo, not Google.
- MySpots' spot count and how its "condition scores" work aren't published ([data.gouv](https://www.data.gouv.fr/reuses/myspots-io) mentions scores without a method).
- Search ranks move daily and differ per device; treat them as a snapshot.
