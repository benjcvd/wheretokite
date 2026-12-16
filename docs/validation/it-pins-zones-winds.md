# Italy: pins, water zones, winds (WHE-416, 17 Dec 2026)

Scope: the 59 `IT.csv` rows (17 free, 42 Pro). Source checks and the Windy sweeps were done in earlier cards ([it-sardegna](it-sardegna.md), [it-south](it-south.md), [it-north-centre](it-north-centre.md), [it-north-pass2](it-north-pass2.md)); not redone.

Method: every pin, blue shore line and sea-facing arrow drawn on Esri satellite imagery and looked at one by one (59 of 59), plus `docs/water-zone-audit.py` and hint-versus-beach-direction. Apple Maps direction check: 58 agree, 1 uncertain (Imperia, 37° apart, tiny cove beside the harbour mole, left), 0 disagree. `spot-check`: no PROBLEMS.

## Fixed
| Spot | Problem | Fix |
|---|---|---|
| Talamone | Located by name, so the pin sat on the rock of the old fortified village, next to the harbour. | Pin now on the OSM beach tagged `sport=kitesurfing` ("Kite surf beach", 2 km east in the gulf), 30 m from the shore, faces SSW (200°). Hint SSW. |
| Castiglione della Pescaia | Hint said W but the Rocchette beach faces SSW (194°); the note put Marina di Grosseto "8 km south" (it is about 7 km south-east). | Hint SW; note corrected, and says SW is onshore, NW side-offshore. |

## Checked, left as is
- **Pins**: all on or within 0–93 m of the beach or lake shore; none in the sea or inside a harbour. Pins on a narrow strip by a harbour or river mouth (Imperia, Marina di Ravenna, Albenga, Voltri) are on the real kite beach.
- **Water zones**: the audit flags 16 spots for small spikes (groynes, jetties, river mouths). On satellite none crosses land or the open sea, except Punta Trettu below. Marina di Ravenna's line runs along the harbour mole for a short stretch: cosmetic.
- **Winds**: hint within 45° of the beach direction on 58 of 59 rows (Torre Canne, Malcesine, Lesina at 42–44° are fine). Open-sea and cross-cove cases look right.
- **Bans**: none changed; none without an official source.

## Open (needs the pipeline, not the catalogue)
- **Punta Trettu**: the locator snaps the cape to the edge of a small salt pond 600 m away. The pin is on the road by the lagoon (right place) but the blue zone wraps the pond and the beach direction reads NNE (23°); riders use the lagoon east of the pin. Hints E or ESE do not move it. Card for the Lead.
