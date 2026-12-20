# Waves, swell, water and air temperature: how to add them cleanly (WHE-142)

**Outcome (20 Dec, Ben): build only what costs no extra API call.** Shipped: a Waves tile on the spot page (height range over the best window + flat / choppy / wavy, on the flat / wavy lines of `ScoringRules`), shown only when the search already downloaded wave height, i.e. a sea spot searched with a flat or wavy water choice. Not in the hourly table. Air, water temperature and swell stay out (each needs extra calls). The rest of this file is the original study.

Original study: Goal: give riders the "what will it feel like" numbers
without cluttering a results list and spot page that are built around one question:
*is there wind I can ride?*

## 1. The proposal in one picture

One compact row on the **spot page only**, under the existing Best window / Drive tiles,
reusing the same tile style (`Fact`). Values are for the **best window** (or the searched
hours when there is no window).

```
┌──────────────┬──────────────┐
│ 🕐 Best window│ 🚗 Drive      │   ← existing
│ 14–16h       │ 45 min       │
├──────────────┴──────────────┤
│ 🌡 Air 23°   💧 Water 19°   🌊 Waves 0.8 m · 6 s │   ← new, one line
└─────────────────────────────┘
```

- **Air**: max air temperature in the window.
- **Water**: sea surface temperature (sea spots only).
- **Waves**: significant height and period. When swell dominates, the tile reads
  "Swell 1.2 m · 11 s from NW" instead (one tile, not two).
- A tile with no data is simply left out: lakes and lagoons lose Water and Waves, so the
  row shrinks to Air alone (or disappears if the air temperature is missing too).

## 2. What stays untouched (so it doesn't get messy)

- **Results list**: no new numbers. The rows stay score / window / drive.
- **Wind hour by hour**: no new columns. The table is already five columns on a small
  iPhone.
- **Scoring and safety**: unchanged. These numbers are shown, never scored. (The existing
  flat / wavy choice keeps using wave height as it does today.)
- **Search speed and quota**: unchanged. See section 3.

## 3. Where the data comes from, and what it costs

| Number | Source (Open-Meteo, through our Worker) | Fetched when |
|---|---|---|
| Waves, period, swell height / period / direction | Marine API: `wave_height`, `wave_period`, `swell_wave_height`, `swell_wave_period`, `swell_wave_direction` | Spot page opens |
| Water temperature | Marine API: `sea_surface_temperature` | Spot page opens |
| Air temperature | Forecast API: `temperature_2m` | Spot page opens |

- **Lazy, one spot at a time**: the spot page makes one marine request and one forecast
  request for that single spot. A search fetches about 100 spots per request, so a page
  view costs about 1 % of a search. Adding these variables to the search itself would make
  every search heavier for numbers only the opened spot shows: rejected.
- The Worker caches them like everything else, so riders opening the same spot share
  one fetch.
- **Worker change first**: its allowlist (`server/src/forecast.ts`) only accepts the
  variables the app uses today. Adding the new ones needs a Worker deploy *before* the app
  version that asks for them. Older apps are unaffected.
- **Privacy**: nothing new leaves the phone (same spot coordinates already sent for the
  forecast). No change to the manifest, the `/privacy` page or the App Store answers.

## 4. Build plan (about one session)

1. KiteCore: `SpotConditions` (air, water, waves, swell) + a one-spot fetch on the
   existing provider + a summary over the window hours. Unit tests with recorded
   responses, offline.
2. Worker: extend the marine and forecast allowlists, tests, deploy (Lead, after your OK).
3. App: the tile row on the spot page, hidden while loading and when empty; strings in
   every shipped language; a UI test.
4. `swift run kite` prints the same row, for checking real days.

## 5. Decisions for you

1. **Where to show it**
   - a. Spot page only, one row (recommended)
   - b. Also a small "19° water" chip on each result row
2. **Wetsuit hint** under the water temperature ("4/3 mm" at 16–19°, etc.)
   - a. Not now: keep the numbers plain (recommended; it's a promise we'd have to get right)
   - b. Yes, with a simple table you approve
3. **Units**: °C only for now (recommended; coverage is Europe + Morocco), or follow the
   phone's setting (°F for some UK / US phones).
4. **When**: build it now, or leave the card in todo until after launch (it was parked on
   6 Nov as not needed for launch).
