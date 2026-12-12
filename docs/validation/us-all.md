# United States check (WHE-518, 12 Dec 2026)

Scope today: the 3 Outer Banks (North Carolina) spots, the only US rows. The rest of the US is not in the catalogue yet (see "Next").
Build: `spot-check` on `US.csv`, no PROBLEMS; Apple Maps agrees on all 3.

| Spot | Verdict | Notes / sources |
|---|---|---|
| Canadian Hole (Haulover) | ok | Pin on the Haulover day-use area, sound shore, faces W; checked on satellite. Listed by NPS (Cape Hatteras kiteboarding page), Real Watersports guide, outerbanks.com |
| Salvo Day Use Area | ok | Pin on the soundside day-use area, faces WNW; checked on satellite. NPS lists it, Real Watersports guide |
| Nags Head – Jockey's Ridge Sound Side | fixed | The build pinned it on a canal in the Nags Head housing estate, 2 km from the park (the sound is OSM coastline, not a water polygon, so a lagoon/lake row snapped to the canals). Now `sea` row on the park beach (35.96046, -75.64023, faces SW, Apple Maps agrees). NC State Parks lists kiteboarding at the Soundside Access, 330 W Soundside Rd. Stays Pro. The water is flat: a one-side `bay` label would be right but the build rejects it (card for the Lead) |

Before/after: the old pin sat in the middle of houses (Google satellite at 35.9447, -75.6226); no screenshot saved, coordinates above.

## Windy (visitor, coarse look, 12 Dec)
About 15 kite markers along the Outer Banks (Kill Devil Hills, Nags Head, Rodanthe/Waves, Salvo, Avon, Frisco, Hatteras, Ocracoke). Names not hovered one by one.
- Matched: Haulover, Salvo; Nags Head by area.
- Not added today: Waves/Rodanthe (same sound as Salvo, 3 km; Kitty Hawk Kites school), Kite Point (700 m from Canadian Hole, same water), Frisco Sandy Bay (NPS + Real Watersports list it; needs an OSM pin, Overpass was too slow today), Avon, Hatteras village, Ocracoke Springer's Point (ferry access).
