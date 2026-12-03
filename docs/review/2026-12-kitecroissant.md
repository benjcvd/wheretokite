# WhereToKite vs Kite Croissant: which is better, and what to learn (WHE-299)

3 Dec 2026 · App reviewer · `main` at 7e6a0ee · free plan · evidence in
[2026-12-kitecroissant/](2026-12-kitecroissant/)

Croissant was used as a visitor only, in Chrome (web planner, spot pages, App Store page): no
scraping, no API. Their page used a saved profile (78 kg, 9 and 12 m, "Confirmé", Paris). Our app
ran in the simulator, French, new rider, Saturday 5 Dec, from Paris and from Narbonne. Earlier,
deeper comparison: [croissant-planner.md](croissant-planner.md) (16 Nov).

**Big change since 16 Nov:** Croissant now has a free iPhone app ("Croissant - Kite & Wing", 1
rating, 2.6 MB, so most likely their website in an app shell) ([09](2026-12-kitecroissant/09-app-store-page.jpg)).
They are no longer "a website"; they compete with us directly on the App Store, in France.

## Verdict

**For a French rider today, Croissant is the better product overall; WhereToKite is the better
instant answer, and the only one outside France.** Open our app and you know in about 5 seconds
where to go this afternoon within an hour, with one kite size. Croissant takes a tap and ~15 s,
but it answers the questions we can't: which day this fortnight, what's dangerous at this spot,
why nothing works. When the wind is local, both agree: Saturday at Étang de La Palme, both say
14–16 kn NW in the afternoon on a 12 m ([10](2026-12-kitecroissant/10-lapalme-saturday-croissant.jpg),
[21](2026-12-kitecroissant/21-wtk-narbonne-saturday.png)). We lose on everything around the wind:
spot knowledge, "when", and what happens when the answer is no. Croissant suits the French
weekend tripper who plans. We suit the rider who lives near the coast and decides on the day,
and anyone in Spain, the UK, Germany, the Netherlands, Italy and the rest.

## Where each one wins

| | Winner | Why (evidence) |
|---|---|---|
| **Finding a spot** | **WhereToKite** (today) · Croissant (this weekend / later) | We answer on launch, no form ([21](2026-12-kitecroissant/21-wtk-narbonne-saturday.png)). Croissant covers 14 days and says "next slot: Tue 15 Dec" when the weekend is dead ([03](2026-12-kitecroissant/03-weekend-nothing-reasons.jpg)) |
| **Forecast trust** | **Tie**, different strengths | Same wind on the same day (above). We check the models against each other and say when they disagree. Croissant shows gusts in orange on every hour, tags far days "Prévision à confirmer", and names the model (GFS) ([04](2026-12-kitecroissant/04-next-slot-map.jpg), [05](2026-12-kitecroissant/05-next-slot-list.jpg)) |
| **Spot info** | **Croissant**, by far | Satellite map with the good wind sectors drawn on it, "À vérifier avant de partir": excluded sector and why, dangers, summer zones, parking, train ([07](2026-12-kitecroissant/07-spot-sectors-map.jpg), [08](2026-12-kitecroissant/08-spot-forecast-safety.jpg)). Filters by level, flat/waves, tide, school ([06](2026-12-kitecroissant/06-spots-catalogue.jpg)). Our spots have a name, a position and a direction; 52 of 754 have a ban, none has hazard text |
| **Design** | **WhereToKite** for clarity, Croissant for warmth | Our first screen is one big answer. Theirs has a mascot, a community, events, a game; nice brand, much more to read. Some of their spot texts leak raw data ("coordonnées 44.8983°N", "fiabilité 25 %", "5.7–6.4 m/s") |
| **Speed** | **WhereToKite** | Answer on launch (engine: 13 spots ranked in 4.3 s). Croissant: tap, map with spots appearing, ~15 s ([02](2026-12-kitecroissant/02-weekend-loading.jpg)) |
| **Coverage** | **WhereToKite** | 754 spots in 30 countries + Morocco vs 198 in France and Switzerland. In France it's even: 185 vs ~195 |
| **Price** | **Croissant** | Both free. Ours caps the free plan at 4 days, 3 h of driving, 5 results, and keeps "next good window" for Pro. Theirs shows 14 days, 4 h 48 drives, the next slot, a weekly email, all free |

## The 5 things to learn or fix, ranked

### 1. Never leave a rider at "nothing": give the reason and the next good day · `confusing`
- **Croissant**, Paris, this weekend: "Rien de navigable ce week-end", then one line per spot with
  the reason ("15 kt from NW, outside the spot's good directions", "you'd arrive after the slot
  ends"), then a button: "Voir le prochain créneau, mardi 15 décembre" ([03](2026-12-kitecroissant/03-weekend-nothing-reasons.jpg)).
- **Us**, Paris, Saturday, default 1 h drive: "Aucun spot à portée. Accept a longer drive or pick
  another start" ([20](2026-12-kitecroissant/20-wtk-paris-saturday.png)). No reason, no next
  day: that card is Pro-only (`App/WhereToKite/Models/Plan.swift:34`, `App/WhereToKite/Views/ResultsView.swift:125-127`).
  Not kiteable spots sit behind "Pas navigables (12)" with no reason on the row
  ([22](2026-12-kitecroissant/22-wtk-narbonne-map.png)).
- **Why it matters**: in winter this is the screen riders see most often. It's where Croissant
  shines and we stop.
- **Smallest fix**: a one-word reason on each not-kiteable row (too light / wrong direction /
  storm / banned). The engine already has them (S). Then show the next good day for free in v1
  (S if Ben opens `nextWindow` to free; it costs up to 3 more forecast calls per no-wind search).
  **Decided by Ben** (Pro sells "next window", HANDOFF 16 Nov). New argument: v1 ships free only,
  and the direct competitor now gives exactly this for free, on the App Store.

### 2. Per-spot safety notes, written for riders · `safety`
- **Croissant**, Leucate: "Secteur ouest plein (250–280°): offshore direct… exclu", "Tramontane
  offshore pushes you out to sea, safety boat needed", summer zones and dates
  ([08](2026-12-kitecroissant/08-spot-forecast-safety.jpg)).
- **Us**: nothing of the kind in the catalogue (fields: name, position, direction, water type).
  The offshore rule protects from the wind; nothing tells the rider about the jetty downwind or
  the summer lane.
- **Fix**: a short, sourced "Before you go" box on the spot page, region by region, held to the
  same sourcing rule as `banned`. **Effort L** (catalogue work). A wrong note is worse than none.

### 3. Show the wind sectors on the spot map · `polish`
- **Croissant** draws the good wind sectors as wedges on a satellite photo of the beach, with
  "Vent sûr ONO à N, NE à SSE" ([07](2026-12-kitecroissant/07-spot-sectors-map.jpg)). One
  glance tells you why a wind works or not.
- **Us**: the spot map shows arrows for the forecast wind, not which directions the spot accepts.
  Spot improvement just measured open-water sectors per spot (WHE-266), so the data is coming.
- **Fix**: draw the accepted sector as a wedge under our arrows. **Effort M**, once WHE-266 lands.

### 4. Gusts belong in the headline · `safety` · `clutter`-neutral
- Same Saturday at La Palme: Croissant colours the 21–24 kt gusts orange on each hour
  ([10](2026-12-kitecroissant/10-lapalme-saturday-croissant.jpg)). Our top card says
  "13–17h 14–16 kn · Aile de 12 m" with no gusts ([21](2026-12-kitecroissant/21-wtk-narbonne-saturday.png)).
  Our engine knows them: "14–15 kn (gusts 21) … 12 m" (CLI, same search), and 21 kn is above
  the 12 m top of range shown at onboarding (11–20 kn).
- **Fix**: add "gusts 21" to the headline wind, in orange when above the kite's range. **S.**
  Same root as WHE-158 finding "gusts shown contradict the Go".

### 5. Plan the week, not just today: a small strip per spot · `confusing`
- Croissant's result rows show 5 hours of wind per day, coloured, and favourites get a
  two-week strip ([05](2026-12-kitecroissant/05-next-slot-list.jpg), App Store shot 5 in
  [09](2026-12-kitecroissant/09-app-store-page.jpg)). We show one day, one slot.
- **Fix**: a 4-day strip on the spot page only (keep the results screen focused on today). **M.**
  Costs forecast calls (Open-Meteo quota, WHE-12); keep it to the free plan's 4 days.

## What not to copy

Their community, events, game, shop, carpool and budget are a brand, not a wind answer. Each
would add a screen and break the "focus on the wind" brief. Their long spot texts are partly
machine-written and leak raw numbers: if we write notes (point 2), keep them to 3 sourced lines.

## What is good on our side and should not be touched

- Answer on launch from where you are, no form: our clearest edge.
- One kite size and one window per spot, in big type.
- The model check and "models disagree": Croissant doesn't do it.
- Coverage beyond France: the reason a Spanish, British or Dutch rider would pick us.

## Notes and limits

- One like-for-like day only (Sat 5 Dec). Both apps agreed on it. The 16 Nov report has two days
  where Croissant oversold; I didn't see that this time.
- Side observation, low confidence: for the same search a few minutes apart, the app showed
  **75 Go** and the CLI **69 Worth a try** (`kite --from 43.1843,3.0036 --day 2026-12-05 --slot
  afternoon --drive 60 --server …`). Could be a forecast refresh or a profile difference; worth a
  look by Product if it repeats.
- Walkthrough swipes panned the inline map instead of scrolling the page (screenshots of the
  spot page didn't open): a test artefact here, but riders scrolling with a thumb on the map hit
  the same thing.
