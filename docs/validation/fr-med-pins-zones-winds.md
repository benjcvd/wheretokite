# French Mediterranean, Corsica and lakes: pins, water zones, winds (WHE-394, 11 Dec 2026)

Earlier source work (fr-narbonne … fr-lakes, fr-leucate, fr-med-directions) is not redone. This pass checks the drawn result for all **54 live spots** (13 more rows are archived).

Method: for each spot I drew the pin, the shore line the blue zone is cut from, and the sea-facing arrow on Esri satellite imagery, looked at every one, and ran the numeric checks of `docs/water-zone-audit.py` plus pin-side-of-shore and hint-versus-beach-direction. Apple Maps direction check from the build: 54 agree, 0 corrected, 0 disagree. `spot-check`: no PROBLEMS.

## Result
- **Pins:** all on or next to the beach or lake shore. 5 sit 55–97 m out in the water (Porto-Pollo, Calvi La Pinède, Algajola, Agde La Tamarissière, Port-Camargue Plage Sud); the 1.3.1 drawing fix covers them, and pin snapping is WHE-321.
- **Water zones:** 36 spots follow the shore cleanly. 18 are flagged "hairpin" by the audit; on satellite they are groynes, harbour walls and small piers in the line, not wrong shores. Worst four, still readable: Saint-Aygulf (zigzag at the Argens mouth groynes), Sète La Corniche and Marseille Pointe Rouge (line enters the harbour mouth), Mèze La Pinède (line loops around the pier). Needs the pipeline spur fix, not a catalogue change.
- **Winds:** hint is within 45° of the beach direction on 62 of 63 live rows. The exception was L'Île-Rousse (see below). Wide-open beaches and lagoons look right; Carteau and Figari already carry a manual sector.

## Fixed
| Spot | Problem | Change |
|---|---|---|
| L'Île-Rousse – Plage Napoléon | Beach faces NNE (24°) but the note recommended SW libeccio, which is offshore there. Single source (kite-and-windsurfing-guide.com). | Note rewritten: N–NE onshore, NW side-shore, SW offshore, one source only. Hint and tier unchanged. |

## Left as is, with a reason
| Spot | Observation |
|---|---|
| Six-Fours Le Brusc | Pin on the village waterfront at the harbour end of the Charmettes beach; ban 1 Jun–30 Sep already in place from earlier work (unsourced at official level, kept as worst case). |
| Marseille Pointe Rouge | Pin on the small beach inside the harbour mole; the real launch (tight slab) is there per the notes. |
| Marseillan Étang de Thau | Pin at the Maldormir canal mouth, matching the note; zone wraps the tip of the point. |
| Carteau, Piémanson, Espiguette, Beauduc, Maguelone… | Straight beach, clean zone. |

## Not redone
Windy and Windguru comparison: done in Nov 2025 for every zone (see each zone report); no new missing-spot search on this card.
