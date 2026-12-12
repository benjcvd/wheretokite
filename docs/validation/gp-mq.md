# Guadeloupe and Martinique (WHE-530)

Build 12 Dec 2026: `GP.csv` 3 spots (2 basic, 1 Pro), `MQ.csv` 2 spots (1 basic, 1 Pro). No PROBLEMS, Apple Maps agrees 5/5. All five carry a "needs a ferry" flag (see For the Lead).

## Spots
| Spot | Tier | Sources | Pin |
|---|---|---|---|
| Saint-François (Raisins Clairs) | basic | guadeloupe-guadeloupe.com, Glissevolution guide, unplug-kitesurf.com | OSM beach w54699667 |
| Sainte-Anne (Bois Jolan) | basic | Glissevolution guide, unplug-kitesurf (Fun Kite Academy, Bois Jolan) | OSM kitesurfing spot n7241219176 (Anse du Belley) |
| Le Moule | pro | kite-and-windsurfing-guide, Glissevolution, Just'In Kite school | OSM beach w182100494 (Plage de l'Autre Bord) |
| Pointe Faula (Le Vauclin) | basic | Martinique Kiteschool, Airfly, UCPA, Breeza, Matosurf | OSM beach w482499736 |
| Anse Michel (Cap Chevalier) | pro | jumbocar-martinique, Aloe Location | OSM beach w483230281 |

## Candidates not added
| Place | Why not |
|---|---|
| Anse-Bertrand (GP) | Reef wave break, "high level of skill"; no school or second kite source found |
| Petite-Terre, La Désirade (GP) | Boat access only |
| Cap Est, Anse Petit Macabou (MQ) | Within ~3 km of Pointe Faula, same lagoon; mentioned in one source each |
| Pointe du Bout, Trois-Îlets (MQ) | One source only |
| Tartane / Caravelle (MQ) | Surf, no kite source |

Not done: Windy visitor comparison and a Windy marker count (Chrome not used in this ticket); Les Saintes, Marie-Galante, north Martinique.

## For the Lead
- New codes `GP` and `MQ`. Check the app accepts them (regions list, continent filter, forecast models) or move the rows to a `FR`-coded file.
- `ANCHORS_BY_COUNTRY` has no GP/MQ entry, so every spot reads "needs a ferry" and may be hidden. Add Pointe-à-Pitre (16.241, -61.533) and Fort-de-France (14.616, -61.059).
- Pointe Faula and Anse Michel are built as `sea`: with `lagoon` the pipeline picked a water polygon on the wrong side. They are reef-protected flat-water lagoons in reality, so the app doesn't count them as flat water until that is fixed.
