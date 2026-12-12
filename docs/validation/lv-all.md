# Latvia: pins, water zone, winds, missing spots (WHE-428, 11 Dec 2026)

Scope: `LV.csv`. Earlier pass: [baltic-finland.md](baltic-finland.md) (WHE-198, Windguru). This pass adds the Windy visit and a local-language source.
Counts: live 4 → 8. Free 3 (Vecāķi, Liepāja, Ventspils), Pro 1 → 5 (Pāvilosta + Vakarbuļļi revived + Pumpuri, Lilaste, Saulkrasti new), archived 2 → 1 (Bulduri).
Build on `LV.csv`: exit 0, no PROBLEMS, Apple Maps agrees 8/8, water-zone audit 0 flagged of 8. New pins are 30–53 m from the shore (Saulkrasti 1 m, on the sand).

## Checked on the OpenStreetMap map and the build
- **Pins**: Vecāķi (26 m from shore), Liepāja (30 m), Ventspils (15 m), Pāvilosta (59 m) all sit on the beach, none in the sea or a harbour. Pāvilosta's pin is on the open beach north of the river mouth (looked at on OSM), not at the piers.
- **Water zone**: `docs/water-zone-audit.py` flags 0 of 4: no hairpin, no self-crossing, lines 1.1–2.5 km long. Pāvilosta's line follows the beach NE of the river mouth.
- **Winds**: Liepāja faces W (260°), Ventspils WNW (289°), Pāvilosta NNW (332°, the coast north of the river mouth runs NE to SW), Vecāķi NNW (330°). Apple Maps agrees on all. Surfshop.lv's guide gives R/ZR/DR (W, NW, SW) for Liepāja, Pāvilosta, Ventspils (hard to get out through the shore break) and ZA–DR for Vecāķi: consistent with our notes.
- **Bans**: none encoded; no official text found. Unchanged.

## Windy, as a visitor (11 Dec)
Latvian coast markers, name and stars read on hover: Pāvilosta 4★, Liepāja 3★, Jūrmala 3★, Bērzciems 3★, Lilaste 2★, Saulkrasti 2★, Bulļi 1★, Garciems 1★ (more markers inland, ignored). **8 coast markers: 2 matched (Liepāja, Pāvilosta), 3 added Pro, 3 left out.** Our Vecāķi and Ventspils are not on Windy.

| Windy marker | Ours |
|---|---|
| Pāvilosta, Liepāja | matched |
| Jūrmala 3★ | **added (Pro)** as Jūrmala – Pumpuri `osm:r12639907`. Sources: [Surfshop.lv guide](https://surfshop.lv/labakas-kaitosanas-kaitfoila-un-vingfoila-vietas-latvija-kur-doties/) (Pumpuri and 36. Līnija, NW to NNE, all levels), [VĒJĀ school](https://veja.lv/pages/apmacibas) (lessons go to Jūrmala when the wind suits) |
| Lilaste 2★ | **added (Pro)** `osm:w931203243`. Surfshop.lv (N, W, SW, wide wild beach, driftwood, paid parking) |
| Saulkrasti 2★ | **added (Pro)** as Saulkrasti – Rūķīši `osm:r14726540`. Surfshop.lv lists four Saulkrasti spots, Kolors / Rūķīši for twintip and waves. Elvi, Koklītes and Jūras priede not added: same town, one entry enough for now |
| Bērzciems 3★ | left out: Surfshop.lv and Boardside call it Latvia's lagoon for beginners, but **no OSM beach or kite element exists there** (checked the OSM map around the village), so it can't be pinned. Revive when someone maps it |
| Bulļi 1★, Garciems 1★ | left out: no local source found |

**Vakarbuļļi** (archived in WHE-198 for lack of a kite source) is now **Pro**: the Surfshop.lv guide names it as a kite spot (NNW, N, W winds; lifeguards in summer; lumpy water). The pin `osm:w120031448` is unchanged.

**Gap line**: Windy has 8 coast markers vs our 8 live spots; Bērzciems is the one real gap (no OSM element). The same Surfshop.lv guide names 22 spots; not on Windy and not added (one local shop source, famous-only rule): Engure, Mērsrags, Ragaciems, Kolka, Roja, Salacgrīva, Svētciems, Tūja, Užava, Vitrupe, Daugavgrīva (= Vakarbuļļi side), Kapteiņu osta, Ķīšezers lake. Engure (VĒJĀ school base) and Mērsrags (lagoon like Bērzciems) are the best second-pass candidates.

## Not done
- Pins of the three new spots not seen on satellite; they come from OSM beach elements.
- Surfshop.lv is a shop's guide (one source); VĒJĀ and the Windy rating are the second leg for Jūrmala only.
