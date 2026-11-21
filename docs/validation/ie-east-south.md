# Validation: Ireland east and south, and Northern Ireland (zone `ie-east-south`, WHE-193)

Date: 2026-11-21. Method: [validation method](../../tools/spots/validation/README.md#windguru-instead-of-windy-from-14-nov) (Windguru instead of Windy).
Zone = 19 spots (12 in `IE.csv`, 7 in `GB.csv`). Counts: live 19 → 19 (free 10 → 9, Pro 9 → 10), archived +1 (Ballynamona, new). No spot removed.

Limits (said plainly): 6 web searches, snippets only, no page reads. Pins are the unchanged OSM elements, **not re-checked on satellite**; Apple Maps agrees on every spot except Tramore (uncertain: OSM faces SW, Apple 183°, our hint `S` matches Apple). No `banned` encoded: no official page found. Only the Dollymount and Northern Ireland spots got a dedicated source check; the Northern Ireland spots (Portstewart, Newtownards, Tyrella, Ballyholme, Cranfield) were **not re-verified one by one** and keep their earlier notes. Stopping point: the card stays in `doing` for that second pass.

| Spot | Verdict | Sources | Notes |
|---|---|---|---|
| Dollymount Strand | fixed (notes) | [IKSA beach guide](https://iksa.ie/beaches-weather/beach-guide/east/dollymount-beach); [Dublin City Council waterbird study](https://www.dublincity.ie/sites/default/files/2023-06/171110_dollymount-waterbird-study_final.pdf); [Visit Dublin](https://visitdublin.com/guides/kitesurfing-dublin) | Designated launch area, leash, 200 m from swimmers (IKSA code, 2008). Bird protection area; cars reported banned (Afloat, undated). Pure Magic Watersports teaches |
| Poolbeg, Sutton Burrow, Portmarnock | ok (kept) | [Visit Dublin](https://visitdublin.com/guides/kitesurfing-dublin) (Kitesurfing Dublin lessons at Dollymount, Portmarnock, Burrow, Poolbeg) | Tide notes unchanged, not re-sourced |
| Rush South Beach | ok (kept, weak) | [Visit Dublin](https://visitdublin.com/guides/kitesurfing-dublin) | Named in Dublin spot lists only |
| Bettystown | ok (kept) | [Kite and Windsurfing Guide](https://web.kite-and-windsurfing-guide.com/spots/kiteboarding-windsurfing-sup/bettystown-eastern-ireland-ireland.html) | One guide, no school |
| Brittas Bay | ok (kept) | [Kite and Windsurfing Guide](https://web.kite-and-windsurfing-guide.com/spots/kiteboarding-windsurfing-sup/brittas-bay-eastern-ireland-ireland.html) | S wind clean cross-shore; no school |
| Lady's Island Lake | fixed (notes) | [Kite and Windsurfing Guide](https://web.kite-and-windsurfing-guide.com/spots/kiteboarding-windsurfing-sup/lady-s-island-lake-eastern-ireland-ireland.html); [BirdLife](https://datazone.birdlife.org/site/factsheet/ladys-island-lake-iba-ireland/text) | Bird site, avoid north. Reported rock injury in May, lake sometimes drained |
| Rosslare Strand | ok (kept) | [Kite and Windsurfing Guide, South and East](https://kite-and-windsurfing-guide.com/en/continents/countries/regions/the-south--east) | Listed as a south-east option |
| Duncannon | fixed (notes) | [Discover Ireland: Hooked Kitesurfing](https://www.discoverireland.ie/wexford/hooked-kitesurfing) | School teaches from the beach: best sourced of the east coast |
| Tramore | fixed (free → Pro) | none | No kite school or kite source found; only surf and forecast sites. Moved to Pro, noted unconfirmed |
| Garrylucas | fixed (notes) | [Kite and Windsurfing Guide](https://www.kite-and-windsurfing-guide.com/en/continents/countries/regions/the-south--east) | Kite Sport Centre lessons and rental, S–W winds |
| Portstewart, Newtownards, Tyrella, Ballyholme, Cranfield | kept, not re-verified | [Kite and Windsurfing Guide: Northern Ireland](https://kite-and-windsurfing-guide.com/en/continents/countries/regions/northern-ireland); [Strangford Lough](https://strangfordlough.org/things-to-do/activities/on-water/kitesurfing-windsurfing/) | Portstewart W–SW and Ballyholme launch from yacht club/car park match guides |
| Benone | fixed (notes) | same guide | Empty note filled: long beach shared with Castlerock, W–N winds; no school |
| Cloughey | fixed (notes) | [Visit Ards and North Down: The Kitesurf Academy](https://www.visitardsandnorthdown.com/things-to-do/the-kitesurf-academy-p756651) | IKO school teaches here and at Ballyholme, Millisle, Wardens Bay |

## Windguru, both ways (browsed as a visitor, 21 Nov, map)

Windguru markers in the zone named or tagged as a kite beach: **0 readable**. Matched: 0. Added: 0. Left out: 0.
Dublin to Wexford map: plain forecast points (South Drogheda, Portmarnock, Killiney Beach, Bray, Greystones), none kite-tagged. Clusters were not expanded one by one, and the south coast and Northern Ireland were **not browsed**: this is not a full sweep.

| Windguru marker we don't have | Result |
|---|---|
| none kite-named | nothing to add |

Not on Windguru as kite: all our spots. Gap line: no gap measurable; Windguru gives forecast points, not kite spots.

## Extra candidate

Ballynamona (East Cork, E winds): [Unplug](https://www.unplug-kitesurf.com/spots/ballycotton-ireland) and [Kite and Windsurfing Guide](https://www.kite-and-windsurfing-guide.com/en/continents/countries/regions/the-south--east) only, no local school or club found. Added as `archived` (the 22 Oct note said probably Pro; not enough local source).

Build: `spot-check` on `IE.csv` and `GB.csv`, no PROBLEMS. Apple Maps: IE agrees 32 / uncertain 1 (Tramore); GB agrees 87 / uncertain 1 (not in this zone).
