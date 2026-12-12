# Basque, Landes, Gironde, Charente: pins and winds (WHE-540)

Done 12 Dec 2026. All 29 live spots (3 Basque, 9 Landes, 9 Gironde, 12 Charente-Maritime minus the
archived) checked on Esri satellite imagery with the pin (red) and the OSM shore (yellow) drawn,
one by one. Wind lists re-measured with `tools/measure_exposure.py` on a fresh build (25 sea spots;
the 4 lakes have none). Pictures in `docs/review/whe-540/`. **No CSV change**: no pin needed moving
by hand (WHE-321, not yet merged, will pull the few pins left in shallow water).

## 1. Pins

| Spot | Pin | Verdict |
|---|---|---|
| Hendaye | In the surf zone, ~27 m out; the OSM coastline here is drawn well out to sea, the beach is right behind | Keep |
| Saint-Jean-de-Luz | On the sand of the Grande Plage | Keep |
| Anglet – La Madrague, Tarnos, Hossegor Sud, Seignosse Estagnots, Moliets, Mimizan, Biscarrosse | On the sand, in front of the car park / access | Keep |
| Lac de Cazaux – Navarrosse | On the beach beside the harbour | Keep |
| Lac de Sanguinet – Port de l'Estey | On the harbour's tip (marina node); the lake shore it finds is a ~20 m islet, so the blue zone will be tiny | Keep (nothing better in OSM), note for the Lead |
| La Teste – La Salie | On the wet sand; the OSM coastline is 80 m out in the sea (offset), not the pin | Keep |
| La Hume, Les Arbousiers, Andernos – Le Bétey | On the basin beach / sand tip | Keep |
| Lacanau Océan, Lac de Lacanau, Lac d'Hourtin | On the sand | Keep |
| La Palmyre, Oléron – Gatseau, Plaisance, Les Huttes, Châtelaillon, Île de Ré (4 spots), La Rochelle – Aytré | On sand or on the drying tide flat, where riders actually launch at low tide | Keep |
| **Fouras – Plage Nord** | **~60 m out in the shallows** (the OSM beach outline is an arc whose centre is in the water); the beach is behind | Left for WHE-321: no other OSM element for this beach, and coordinates can't be typed |

## 2. Winds (5 spots flagged in WHE-393, plus the rest)

| Spot | List | Read |
|---|---|---|
| La Teste – La Salie | stricter 185° | Right: a south wind runs along the beach straight into the Arcachon pass and the sandbanks |
| Oléron – Gatseau | stricter 235° | Right: SW wind blows you across the Maumusson pass |
| Châtelaillon-Plage | stricter 340–0° | Right: north wind runs along the bay, open water 2 km downwind |
| Fouras – Plage Nord | gusty 105–125° | **Doubtful.** Land is only ~1 km downwind (the Pointe de la Fumée), with the pin 60 m in the water. Re-measure after WHE-321 |
| Saint-Jean-de-Luz | gusty 175–195° | Right: the bay closes to the north, wind comes off the town |
| La Hume | gusty 65–95° | Right: the basin is enclosed, wind comes over the dunes |
| Oléron – Plaisance | none | Right: straight beach, pin on the flat |
| the other 17 sea spots | none | Straight ocean beaches: today's rule applies |

## 3. For the Lead

- Fouras Plage Nord: re-run the build after WHE-321, then re-check its 105–125° list.
- Sanguinet – Port de l'Estey: the water zone will be a very small shape (pin on a marina point).
- Hendaye and La Salie: OSM coastline sits in the sea; pins are fine on the satellite.
