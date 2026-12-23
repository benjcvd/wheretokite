# Spain outside Catalonia: pins, water zone and winds (WHE-496)

Done 19 Dec 2026. Scope: the 85 live ES spots outside Catalonia and Aragón (Andalucía 28, Canarias 12,
Galicia 13, Comunitat Valenciana 11, Illes Balears 7, Cantabria 5, Asturias 4, Euskadi 3, Murcia 2).
Catalonia, the Ebro delta and northern Valencia were done in WHE-318 / WHE-246.

Method: rebuilt `ES.csv` with the current pipeline (it includes WHE-321, which pulls sea pins 30 m
landward; the bundled `Data/spots.json` of 1.3.2 is older), then drew the pin and the blue shore line
on Esri satellite imagery for **every one of the 85 spots** and looked at each. Wind lists (WHE-313)
and the Apple Maps direction check read from the same build. Spot lists, sources and Windy
comparison for these zones are in the November zone reports (`es-*.md`) and `docs/ES_COVERAGE_GAPS.md`;
not redone.

## Result

| Check | Result |
|---|---|
| Pin in the sea / lagoon | 2 of 85 (both Mar Menor): **fixed** |
| Pin inland of the beach (more than 50 m from water) | 10, all on a real beach or dune track; fine |
| Blue zone follows the real shore | Yes for 79; 6 have a small spike from a groyne or pier (see below), cosmetic |
| Apple Maps direction check | agrees 85 of 85 |
| Wind lists (open-sea / over-land) | 19 spots have one; each read against the picture, all plausible |
| Missing famous spots | None new; see `docs/ES_COVERAGE_GAPS.md` and the Nov zone reports |

## Fixed (before/after: `docs/review/whe-496/mar-menor-before-after.jpg`)

| Spot | Problem | Fix |
|---|---|---|
| Mar Menor – Los Nietos | Pin was the centre of the long beach outline, 99 m out in the lagoon, shore line drawn through the marina | Pin now on the beach at the town pier (`osm:n30661048`, a vertex of the Playa de Los Nietos outline). Facing NNE 19°, Apple Maps agrees, zone hugs the beach |
| Mar Menor – Los Narejos | Pin 295 m out in the water at the end of a pier (the beach outline is 2.7 km long, its centre is in the lagoon); zone was a pier outline | Pin on Playa Las Palmeras, on the Paseo Los Narejos beach near the schools (`osm:n1493331430`). Facing SE 139° (hint SE), Apple Maps agrees. Schools on the seafront: Insideout Kite, Aloha Wind & Kite Center, Sea Ryders ([yumping](https://www.yumping.com/en/kitesurfing/murcia/los-alcazares), [kite-and-windsurfing-guide](https://web.kite-and-windsurfing-guide.com/spots/kiteboarding-windsurfing-sup/los-narejos-costa-calida-mar-menor-spain.html)) |

Cause for both: lagoon spots are not pulled back by WHE-321 (sea spots only), and a long beach outline
has its centre off the beach when it curves. A lagoon version of the pull-back would stop this
class of error: card for the Lead.

## Looked at, left as is

| Spot | What the picture shows | Verdict |
|---|---|---|
| Tarifa – Punta Paloma | Pin 65 m up in the dune pines, above the beach; shore line has rock spikes to the west | ok (launch is the dune track), cosmetic |
| Matalascañas | Pin on the promenade edge 82 m from the water; OSM shore cuts across an exposed sand bar at low tide | ok, tidal beach |
| Ayamonte – Isla Canela, Punta Entinas, Gandía, El Perellonet, La Patacona | Pin 60–97 m inland on very wide beaches | ok, riders launch from the dry sand |
| Fuerteventura – Sotavento | Pin on the sand bar; zone is the ocean side (SE). The lagoon the World Cup uses is on the other (NW) side of the bar | **fixed (WHE-578)**: now two sides, ocean SE and lagoon NW; see TO_CONFIRM |
| Costa Teguise, Palmones, Almerimar, El Zapillo, Punta Prima | Small spike in the zone from a groyne or breakwater | cosmetic |
| Oyambre, Liencres, Dénia – Les Deveses | Pin at the water's edge / in the foam at low tide | ok, tidal or surf zone |
| Pollença – Sa Marina | Pin on the coastal road verge, bay to the east | ok |
| Majanicho, Pozo Izquierdo | Zone covers the small cove between breakwaters | ok, matches the spot |

Pictures of the less obvious ones: `docs/review/whe-496/punta-paloma-matalascanas-sotavento.jpg`.

## Not done

- No new web check of kite zones or bans: the November validation reports hold those sources.
- Windy not re-browsed (done per zone in November).
