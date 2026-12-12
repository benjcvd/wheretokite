# North Brittany and Cotentin: pins and winds on satellite (WHE-542)

Done 12 Dec 2026, after WHE-321 (the pipeline now pulls pins to about 30 m inside the shore). Build rerun on
`FR-atlantic.csv` (131 live spots, no PROBLEMS), sector measure (`measure_sectors.py`) on the 28 spots of
Ille-et-Vilaine, Côtes-d'Armor, north Finistère and the Cotentin / Calvados / Seine-Maritime coast, and every pin drawn on Esri
satellite with the OSM shore. Method as in WHE-393.

## Result

One fix, one pin left as is, 26 spots confirmed.

| Spot | Verdict | Why |
|---|---|---|
| **Jonville (Réville)** | **fixed** (hint E → S) | The OSM element `n13993449146` is "Plage de la Vierge", the village beach at Réville, a south-facing bay with moorings. The E hint made the build look for an east-facing shore, so it snapped the pin 900 m west onto a creek-mouth spit with a V-shaped shore: facing 122°, "no open water in the beach direction", Apple Maps flag. With hint S the pin stays on the beach: facing SSW 205°, Apple Maps agrees, wind list becomes a 140° cove (SE to W open, plausible for the bay). |
| Siouville-Hague | kept, noted | Pin (`w210570710`, "Plage du Platé") is on the rock reef at the foot of the sand, about 60 m west of the dry beach, 44 m from the OSM line. The only other beach elements nearby are a small rocky pocket cove 635 m north (tried: worse, facing 326°) and two beaches 1 km south. Harmless for the water zone (open sea to the west, direction W agrees). Left. |
| Barneville-Carteret, Vauville, Quiberville, Anneville, Étables, Utah Beach, Saint-Lunaire, Saint-Cast | confirmed | Far from the OSM line (57–179 m) only because the shore is drawn at low water or the beach is wide: pin is on dry sand, a slipway or the dune edge. |
| Saint-Michel-en-Grève, Santec, Sciotot, Erquy, Hillion, Cherbourg – Collignon, Merville, Agon, Saint-Malo – Le Sillon, Cherrueix, Lancieux, Keremma, Saint-Jacut, Lannion, Landéda, Lampaul | confirmed | Pin on the beach, the promenade or the dune edge in front of the water. Le Sillon at high tide: the pin looks about 50 m in the sea because the OSM line is drawn at low water: harmless. |

## Winds (sector measure at 500 m, 1 km)

- Cove lists proposed: Hillion 145°, Lancieux 125°, Étables 140°, Lannion – Beg Léguer 135°, Jonville 140°. All match the shape
  of the bay on the satellite.
- Straight coast (no list): Cherrueix, Saint-Jacut, Erquy, Keremma, Saint-Michel, Agon, Anneville, Merville, Barneville, Utah,
  Sciotot, Siouville, Vauville, Cherbourg, Quiberville, Landéda.
- Unstable measure (no list, engine uses the straight default): Saint-Cast, Saint-Lunaire, Saint-Malo, Santec, Lampaul, Primel-Trégastel. Beaches with a headland
  that closes the water at 1 km: leaving the default is the safe side.
- Primel-Trégastel: the guide's best wind (NE) is offshore on this W-facing beach; already worded in the notes ("experienced kiters only").

## Direction check (Apple Maps)

Cherrueix `disagrees` (a dyke facing N onto the Mont-Saint-Michel bay is right, kept, as in WHE-393). All other spots of these
zones agree.

Counts: live spots 131 → 131. Pictures not kept (drawn on the fly); method in `docs/validation/fr-atlantic-pins-winds.md`.
