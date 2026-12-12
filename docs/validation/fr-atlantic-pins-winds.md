# French Atlantic and Channel: pins, water zone and winds (WHE-393, screening)

Done 11 Dec 2026. Screening of all 132 live spots in `FR-atlantic.csv` (build rerun with the
WHE-313 wind lists; 127 sea spots measured, 5 lakes skipped). Method: for every spot, pin position
against the OSM shoreline, direction check, open-sea and cross-cove winds; then satellite
(Esri imagery with the OSM shore and the pin drawn) for every flagged spot. **No CSV change in this
pass**: nothing found was fixable inside the catalogue alone (see section 5).
Pictures: `docs/review/whe-393/`.

## 1. Pins on the sea side of the shore: 45 of 127

The pin sits seaward of the OSM coastline for 45 spots. Most are 1–50 m (a beach outline that runs
a little past the high-water line): harmless, and WHE-320 already draws the blue zone correctly.
These are the ones clearly off the beach (pictures `pins-in-sea-1..3.png`):

| Spot | Pin → shore | What the satellite shows |
|---|---|---|
| Saint-Jean-de-Monts – Estacade | 127 m | pin is on the end of the pier |
| Carnac – Saint-Colomban | 112 m | pin in the water off the cove |
| Brest – Moulin Blanc | 97 m | pin in the marina bay, the beach is the strip behind |
| Calais – Blériot-Plage | 96 m | pin about 90 m out in the sea |
| Oléron – Plaisance | 91 m | pin on the sand flat, tide out |
| Dieppe | 88 m | pin in the sea in front of the pebble beach |
| Châtelaillon-Plage | 84 m | pin in the shallows |
| Sarzeau – Penvins | 83 m | pin in the sea, rocks below |
| Le Havre | 74 m | pin in the water off the beach |
| La Turballe – Pen Bron | 72 m | pin in the sea |
| Plouhinec – Mesperleuc'h | 70 m | pin in the sea over rocks |
| Fouras – Plage Nord | 63 m | pin in the bay, beach behind |
| Barneville-Carteret | 179 m | pin on the drying sand (tide flat); huge beach polygon: acceptable |
| La Trinité – Men Du | 191 m | pin mid-bay on the drying flat; the sand beach is 200 m north |

On tide flats (Oléron, Île de Ré, Barneville) the pin is on sand at low tide, which is where
people launch: not a bug.

**This is exactly WHE-321** (pipeline: pull pins on the water side of the coastline to about 30 m
landward). Re-pinning these by hand would be undone or doubled by that card, and most have no
better OSM element. Left for WHE-321; then rerun this screening and compare these 14.

## 2. Spots whose own pin is the problem

| Spot | Problem | Suggested fix |
|---|---|---|
| **Les Hemmes de Marck** | The pin (OSM kite node `n7141980706`) is at the head of a small creek inlet about 1 km **inland** of the real beach, with dunes and marsh between. The "shore within 30 m" is the creek, hence the wide cross-cove list (115–145° and 210–240°) and a V-shaped shore drawing. Picture: `hemmes-de-marck-pin-inland.png`. | Pin on the actual beach (OSM has no beach outline within 2.5 km; use a `q:` search), then rerun the winds. Overpass was down for the whole session, so not done. |
| **Gâvres** | The pin is on the rocky west tip of the village (`w1347551172`, small beach), not on the Grande Plage de Gâvres (`r15787524`, SW-facing, where the Tangurukite and You Kite schools and the tourist office point). Apple Maps is `uncertain` (Petite Mer side too). The Nov report said the pin was on the Grande Plage. | Check the school addresses, then move to the Grande Plage, or keep it as La Caserne and rename. Left as is until checked. |
| Mesquer – Sorlock | Pin on the narrow road of the Merquel spit (W cove on one side, tidal bay on the other). Apple Maps `disagrees`. One source, no school. | Probably archive (one source, ambiguous shore: worst-case rule). Needs a second source. |
| Cherrueix | Pin on the dyke road, shore 15 m. Apple `disagrees`, but a dyke facing N onto the Mont-Saint-Michel bay is right. | Keep. |
| Gravelines – Petit-Fort-Philippe | Pin on the sand at the Aa mouth by the jetty, not on the town beach; the notes say the kite zone is "the north dunes side". Apple `uncertain`. | Check the town order's map before moving. |
| La Hume (Arcachon) | Pin on the sand tip beside the harbour channel; fits the notes. | Keep. |

## 3. Wind lists (WHE-313)

27 sea spots get a list. "Stricter" = open sea downwind of a rideable wind (scores 0 for that
wind); "cross-cove" = land downwind, so only gusty.

| Spot | Stricter | Cross-cove | Read |
|---|---|---|---|
| La Teste – La Salie | 185° | | Plausible: Bassin entrance |
| Oléron – Gatseau | 235° | | Plausible: point |
| Châtelaillon-Plage | 340–0° | | Plausible: the Pointe |
| Fromentine | 345–350° | | Plausible: causeway / estuary |
| Saint-Jean-de-Monts – Estacade | 125° | | Unreliable: pin on the pier |
| Saint-Brevin (Les Pins, Le Pointeau) | 150°, 190° | | Plausible: Loire estuary |
| Mesquer – Sorlock | 260–290° | 45–60° | Unreliable, see section 2 |
| Ouistreham – Riva-Bella | 90–125°, 325° | | Plausible: Orne mouth and jetty |
| Saint-Jean-de-Luz | | 175–195° | Plausible: bay closes to the north |
| La Hume | | 65–95° | Plausible: basin |
| Fouras Nord | | 105–125° | Pin in the sea: recheck after WHE-321 |
| Assérac – Pont-Mahé | | 350–5° | Plausible |
| Trégunc, Bénodet – Letty, Crozon (Morgat, Goulien), Brest – Moulin Blanc, Primel-Trégastel, Jonville-Réville, Cayeux – La Mollière | | one band each | Coves and bays; look right on the satellite. Moulin Blanc: recheck after WHE-321 |
| **Les Hemmes de Marck** | | 115–145°, 210–240° | **Wrong**: caused by the inland creek pin (section 2) |
| Gravelines – Petit-Fort-Philippe | | 90–110° | Plausible if the pin stays at the Aa mouth |

Not measured: the 5 lakes, Penthièvre and Gâvres (two sides), Men Du (Apple Maps direction).

## 4. Direction check

Apple Maps: agrees 124, corrected 2 (Men Du, Lac du Der), uncertain 3 (La Hume, Gâvres,
Gravelines), disagrees 3 (Sorlock, Cherrueix, Les Hemmes de Marck). Only Sorlock is a real doubt.

## 5. Why nothing was edited

- 14 pins: WHE-321 handles them for the whole catalogue.
- Les Hemmes de Marck and Gâvres need a school address or an OSM lookup; Overpass returned
  502/504 for the whole session.
- Not yet looked at one by one: the ~80 spots with no flag (pin within 50 m of the shore,
  direction agrees). The screening says nothing is wrong, but nobody has looked at each on a map.

## 6. Next

Regional cards (todo): after WHE-321 lands, rerun this screening, fix the section 2 spots first,
then go through each region's unflagged spots on satellite, with before/after pictures here.
