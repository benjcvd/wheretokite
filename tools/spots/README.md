# Spot catalogue sources

One CSV per country (ISO 3166-1 alpha-2 file name, e.g. `FR.csv`). `tools/build_spots.py`
reads every `*.csv` here and writes `Data/spots.json`. Lines starting with `#` are comments.

Only **well-known** spots belong here: places with established kitesurf use (kite schools or
clubs, a kite zone, listed by several independent spot guides). Users add their own low-key
spots in the app.

## Columns

`country,region,name,water,locate,hint,notes,sector,tide,tier,banned,before_you_go`

- `country`: ISO code (also restricts the Nominatim search).
- `region`: human-readable area shown in the app ("Côte d'Opale").
- `name`: spot name as kiters know it. The id is derived from country + name, so renaming
  changes the id.
- `water`: `sea` | `lagoon` | `lake`. sea → orientation from OSM `natural=coastline`;
  lagoon/lake → from the nearest OSM `natural=water` polygon (falls back to the coastline).
- `locate`: coordinates are never typed. Either
  - `osm:<n|w|r><id>`: an OpenStreetMap element, its centre (best: the beach
    `natural=beach` way, or a `sport=kitesurfing` feature), or
  - `q:<text>`: a Nominatim search restricted to `country`; beach / natural features are
    preferred over streets or bus stops of the same name. Quote the field if it has a comma.
- `hint`: rough direction from the beach to the open water (16-point compass: N, NNE, NE…).
  Used to pick the right shore on sandbars / isthmuses, to sanity-check OSM, and as the
  tie-breaker when OSM and Apple Maps disagree. The published direction comes from map data.
  Spots kitable from several shores list one side per direction separated by `|`:
  `DIR:label[:water]`, e.g. `NW:North Sea side|SE:Grevelingen side:lake` (the first side's
  water must be the row's). Water `bay` marks a sheltered, flat side of a sea spot (oriented
  from the coastline like `sea`, published as the side's `waterType: bay`; use `lagoon` / `lake`
  for those). A single shore can carry a label too, e.g. `SW:Roanoke Sound:bay` for a sea spot
  on flat sound water. A side that is dry most of the time takes a fourth part, the lowest sea
  level (m above mean sea level, Open-Meteo) at which it has water, e.g. `NW:lagoon side:lagoon:0.55`
  (Sotavento, how it was measured: `docs/review/whe-579/lagoon-tide-rule.md`); not on the first
  side. It is published in `tidalSides`, which app versions before the rule ignore. The app counts bay, lagoon and lake sides as flat water. Each hour is scored on the side where the wind works best.
- `notes`: curation memory, **not published** since 11 Nov 2026 (internal remarks leaked into the app). Tide dependence, seasonal bans / summer zones, level
  (e.g. "waves, experienced riders"), access. Quote the field if it has a comma.
- `sector` (optional, default 180): width in degrees of open water seen from the launch.
  180 = straight beach; < 180 = cove / narrow bay (side winds blow off the land);
  > 180 = point or headland (the shore curves, so more wind directions work);
  360 = small lake or spot kitable from any side.
- `tier` (optional): `basic` (default), `pro` or `archived`; see "Famous spots only" below.
- `before_you_go` (optional, empty by default): the app's "Before you go" box. Up to 3 short
  lines separated by ` | `, each under 70 characters, English: level, hazards (jetties, rocks,
  shipping lanes, summer zones) and winds to avoid. Same sourcing rule as `banned`: a real
  source per line (club, school, town or harbour page; never Windy, Windguru or Kite Croissant
  texts), no filler, no line without a source. Published as `beforeYouGo` (`[String]`), left
  out when empty. Rows may stop at `banned`: the column is read as empty.
- `banned` (optional): when kiting is NOT allowed (official bans, summer bathing zones), as
  `MM-DD..MM-DD [HH:MM-HH:MM]` rules separated by `;` — e.g. `06-15..09-15 11:00-19:00` (15 June
  to 15 September, 11 to 19 h) or `07-01..08-31` (all day in July–August). Ranges may wrap over
  the new year (`11-01..02-28`). Add days of the week to limit a rule to them: `06-01..09-30 sat,sun`
  (summer weekends, all day; quote the field, it has a comma); a public holiday is a one-day range (`08-15..08-15`). Those hours score 0 in the app. Keep the human explanation in
  `notes`. Only encode bans you are confident about.
- `tide` (optional): when the spot works, for spots that genuinely depend on the tide
  (tidal flats, bays that dry out, shallow lagoons, sandbars that cover): `high` (around
  high water), `low` (around low water), `mid`, `not-low` (anything but low water),
  `not-high`. Leave empty when any tide works or there is no tide. The app fetches the
  tide forecast for these spots and scores hours outside the window as 0.
  Where the tide reaches the spot later than the model says (lagoons, estuaries, the Wadden
  Sea), or the model has no water there, add the point to read (the spot itself if the model
  covers it) and the delay in minutes: `rule:lat:lon:minutes`,
  e.g. `not-low:38.70:-9.21:30` (Alcochete). It is published as `tidePoint`. The app
  already corrects the 30 minutes the source runs early everywhere, so leave them out. Measure the delay
  against official tide tables or gauges, as in `docs/review/whe-584/lagoon-delays.md`; never guess it.

## Checking a file

    python3 tools/build_spots.py --curated tools/spots/FR.csv --out /tmp/fr.json --review /tmp/fr-review.md

prints, for those rows only: where each spot was located, the computed direction, the Apple
Maps cross-check (`agrees` / `corrected` / `uncertain` / `disagrees`), whether a ferry is
needed, and PROBLEMS (exit code 1). Network responses are cached in `tools/.osm_cache/` and the
public services are rate-limited across all running builds, so several checks can run at once.

The build also stops (PROBLEM) when a pin ends up more than 400 m outside the OSM element in
`locate`: it usually means the pin landed on another shore. Check it on satellite, fix the row
(hint, water type, element), or, if the move is intended, add the id and the reason to
`tools/spots/PIN_MOVES_OK.txt`.

A country may be split into several files (`FR-atlantic.csv`, `FR-mediterranean.csv`) so
regions can be curated independently; each spot must appear in exactly one file.

## Curation guidelines

What makes a spot "well known" (include it):
- Established kitesurf use confirmed by **at least two independent sources**: kite schools /
  IKO-VDWS centres / clubs operating there, national federation or regional site lists,
  local kite associations, kite spot guides and travel guides (e.g. Windfinder / Windguru
  spot pages, globalkitespots, kiteworldwide, magazine spot guides), local authority pages
  describing a kite zone.
- Kitesurfing allowed at least part of the year. Exclude spots banned all year. Mention
  seasonal bans / summer-only zones / permits in `notes`.
- One row per launch that kiters treat as a separate spot. Launches less than 1 km apart,
  on the same water and facing the same way, are one spot (the build rejects them); pick the
  main launch. Launches on different water (sea and lagoon or lake), or whose beaches face
  45° or more apart, are separate spots at any distance (the build keeps them with a warning).
- Skip pure wave-surf beaches, harbours, and places only reachable by boat (downwinder
  destinations).

How to fill a row:
- Prefer `osm:` ids of the actual launch beach (`natural=beach`) or a kite school / club
  feature (`sport=kitesurfing`) — use `python3 tools/osm_lookup.py near <lat> <lon>` and
  `python3 tools/osm_lookup.py search "<name>" <CC>`. Use `q:` only when it resolves to the
  beach itself.
- `hint`: the direction you expect from the beach to the water. For lagoons, flat-water
  bays, lakes, think about where riders actually launch.
- Use multi-side hints only for spots genuinely ridden from several shores (isthmus,
  sandbar with sea + lagoon). Use `sector` for coves (< 180), points (> 180) and small
  lakes ridden from any shore (360).
- `notes`: one or two short sentences a rider needs: flat / chop / waves, tide window,
  level, seasonal restrictions. No marketing.

Then run the check for the file(s) and fix every PROBLEM; review spots whose direction is
`uncertain` / `disagrees` (tidal flats drawn as land and lakes behind a beach are common
harmless causes — say so in the report).

## Famous spots only (trimming)

The catalogue lists **renowned** spots, not every beach where someone kites:
- Keep spots with a national or international reputation among kiters (a travelling kiter
  from elsewhere in the country would know the name), plus the main spot of each distinct
  kite area so every coast stays covered.
- Within ~10 km keep the best-known spot. Keep a second one only if it offers clearly
  different conditions (flat lagoon vs ocean waves, a coast facing other wind directions)
  and is famous in its own right. Mention alternative launches in the kept spot's notes.
- Drop local or secondary beaches, school-only spots next to a famous one, club / permit
  spots and minor lakes.

Each spot has a `tier` (last column):
- `basic` (or empty): the famous spots, shown to everyone.
- `pro`: extra spots for Pro users (secondary beaches, launches near a famous spot).
- `archived`: kept for reference but never built (permit / members / paid-only spots,
  uncertain reputation). A `# pro: …` / `# archived: …` comment above such rows gives the reason.
