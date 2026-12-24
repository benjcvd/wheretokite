# Leucate area deep check (WHE-298, 3 Dec 2026)

Scope: Barcarès to Port-la-Nouvelle, seven spots plus the markers Windy shows. Earlier first passes are in
[fr-roussillon](fr-roussillon.md) and [fr-narbonne](fr-narbonne.md); this one re-checks pin, facing, winds and
rules spot by spot. Main source: the Leucate tourist office spot map 2026-27
([PDF](https://www.tourisme-leucate.com/app/uploads/leucate/2026/05/Carte-des-spots-leucate-2026-27.pdf)),
which gives for each Leucate spot the NW (tramontane) and SE (marin) wind as offshore / onshore.
It does not cover Le Barcarès (other commune), so Dosses and 3 Colonnes rest on other sources.

## The Dosses contradiction, settled
Ben's flag: catalogue said Dosses faces W (273°) but guides say the tramontane is offshore there.
**The catalogue was wrong, the guides are right.** The pin was the centre of the "Parc des Dosses" marsh
polygon, a headland that sticks out west from the Barcarès strip. Satellite (Google Maps, 3 Dec): the launch
(old kite-school parking, Park Sea Jump wake park, restaurant Le Sunset) is on the **south shore** of that
headland and the open lagoon lies **south**, not west. A NW wind then blows from the land over the launch to the
water: offshore, flat water, exactly as the guides say (wind "pushes you towards the water", wake-park cables on
the left facing the water, small launch area slightly sheltered by the dunes).
Fix: pin moved to `osm:w63248394` (Téléski du Barcarès, on the south shore at the parking), hint W → S. Build now reads 191.6°, matching Apple Maps (192°) and the satellite (second pass, after Ben said the orientation still looked off; first try `w739431500` gave 238°). The build still reads
238° (WSW) there because the shore curves at the pin, Apple Maps reads 192°; the real shore at the parking is about 190°.
Both are in the south-west quadrant, so the check stays `uncertain`, explained. 238° makes the NW wind look
side-on to the app when it is really offshore: slightly generous, but there is no better OSM element on that shore
(the marsh polygon gave 261° and `disagrees`).

## Per spot
| Spot | Before | After | Pin / facing | Winds and rules | Sources |
|---|---|---|---|---|---|
| Le Barcarès Parc des Dosses | W 273°, pin in the marsh | S, pin `w739431500` on the south-shore launch, 238° build / 192° Apple | see above | Tramontane NW offshore, flat, 30 kn+, experts; wind can drop or swing in summer and send you to the far shore; wake-park cables to the left; Natura 2000. Éole and the UCPA Coudalère base are windsurf-first (Éole access closed by works since 2024, not a kite launch): removed from the note | [vvanat guide (Aug 2025)](https://vvanat.fr/blog/parc-des-dosses-kitesurf/), [Kite & Windsurfing Guide](https://web.kite-and-windsurfing-guide.com/spots/kiteboarding-windsurfing-sup/les-dosses-etang-de-leucate-occitanie-pyrenees-mediterranee-france.html) (says "onshore", no wind named, older text), [tourisme-pyreneesorientales](https://www.tourisme-pyreneesorientales.com/en/blog/kitesurfing-in-the-pyrenees-orientales/), Windy ★5, satellite |
| Le Barcarès 3 Colonnes | E 96° | unchanged | sea beach, Apple agrees | marin SE onshore (waves), tramontane offshore | checked 2 Nov (fr-roussillon); vvanat guide: favoured by SE wind; Windy ★2 |
| Leucate Le Goulet | archived | stays archived | Leucate village, lagoon | map 2026-27 gives NW offshore, slalom / freeride, windsurf school on site; the map text names no kite zone | [map](https://www.tourisme-leucate.com/app/uploads/leucate/2026/05/Carte-des-spots-leucate-2026-27.pdf), tourist office top-spots page (2 Nov). I could not read the practice icons on the PDF |
| Coussoules / La Franqui | ESE | unchanged | beach polygon, build 99°, Apple agrees; pin 241 m inland (known pin-offset build issue, same forecast cell) | map: NW offshore flat "freestyle / freeride", SE onshore wave spot; KSL kite zone beside the old lifeguard post, windsurf zone north; in season ride outside supervised zones beyond 300 m; La Franqui exit channel is on the cliff side (map card "La Franqui") | map 2026-27, OT guides 2024-26, Windy "La Franqui" ★5 (two markers) |
| Les Pilotis | E, note "check summer rules" | E, note now states the rule | beach, 102°, Apple agrees | NW offshore flat but irregular, SE onshore (bump and jump, waves); in season only beyond the bathing zone; Le Galion next door is open off season only | map 2026-27, Windy ★3 |
| Étang de La Palme | W 267° | unchanged, note fixed | WHE-296 pin check holds. Satellite: dyke bends (upper part faces about 240°, lower part about 297°), pin sits at the bend, 267° is the average. Looks inland on a base map that draws the salt pans as land | tramontane NW is **side-onshore** (blows along the dyke), not straight onshore; marin SE offshore; schools Ebkite, Infinikite and Big Air Coaching on the dyke | [leaflet](https://crtlr.media.tourinsoft.eu/upload/Les-Sports-de-glisse---Les-spots-de-La-Palme.pdf), Google satellite (school pins on the dyke), Windy ★5 |
| Port-la-Nouvelle | ESE 116° | unchanged | beach, Apple agrees | checked in fr-roussillon / fr-narbonne, not redone | Windy marker "Port La Nouvelle" |
| **Port-Leucate Aqualand** (new, Pro) | missing | added `osm:w41291981`, E 98°, Apple agrees | long sea beach, pin near Port-Leucate | SE marin onshore moderate to strong; NW offshore and irregular; experienced riders; in season only outside supervised zones beyond 300 m; Corrège lagoon spot beside it is closed to kites (road) | map 2026-27 ("the sea spot of Port-Leucate", kiter photo), Windy ★4 |

Rules: the only official text found is the Leucate beach-police order of 2024
([A2024-008](https://tourisme-leucate.com/app/uploads/leucate/2024/07/A2024-008-Surveillance-et-police-des-plages-2024.pdf),
scanned, 13 pages, I read only the first page: it cites the préfectoral order on speed sports in the 300 m strip and the 2023
beach plan). I did not find a dated kite ban, so no `banned` rule is encoded; the in-season 300 m / supervised-zone wording
stays in notes.

## Windy, as a visitor (3 Dec, `p:kitespots`, 11 markers in the area)
| Windy marker | Stars | Ours |
|---|---|---|
| Étang de La Palme | 5 | matched |
| Port La Nouvelle | 4 | matched (not re-read this session, from fr-roussillon) |
| La Franqui (two markers) | 5, 5 | matched: Coussoules / La Franqui |
| Les Pilotis | 3 | matched |
| Les Dosses | 5 | matched |
| Les 3 Colonnes | 2 | matched |
| Aqualand | 4 | **added (Pro)** |
| La Mine, Étang de Leucate | 5 | left out: tourist office lists it for windsurf / SUP only (already decided, fr-roussillon) |
| Étang de Leucate (west shore, Salses side) | 3 | left out: no named launch or OSM element; unchanged reason |
| Cap Coudalère | 4 | left out: UCPA windsurf-first base (OSM tags it windsurf only), no wind source or public kite launch found; worst case. Asked in TO_CONFIRM |
Counts: 11 markers, 8 matched or added (7 + Aqualand), 3 left out. Ours → Windy: every live spot of ours has a marker except Le Goulet (archived).
Windguru was not checked this session.

Before → after in the area: 6 live (4 free, 2 Pro) + Le Goulet archived → 7 live (4 free, 3 Pro, Aqualand new) + Le Goulet archived.


## Update 3 Dec: Ben's pins kept
Ben's 23 Nov choices (WHE-247) stay: Dosses on the SurfOne shore (`w739431500`, hint NW) and La Palme hint WNW. My two re-pins (south shore, 192°) overrode them and looked off to Ben; reverted. Build with these pins: Apple Maps agrees 54/54, no PROBLEMS. Notes no longer claim a south-shore launch or an offshore tramontane for Dosses.

## Update 24 Dec: Dosses launch settled on the south shore (WHE-572)
The page called the tramontane both "onshore" and "off the land". It is **offshore at the launch**:
- Satellite (Google Maps, 24 Dec): the SurfOne building, the kite school, the parking and the wake park are all on the south shore of the headland, open water to the south (Dins d'Illes basin).
- The [vvanat guide](https://vvanat.fr/blog/parc-des-dosses-kitesurf/) and [kitesurfing.it](https://www.kitesurfing.it/Kitespot/barcares) (similar text, so not independent) put the launch at that parking and call the wind offshore. The [Kite & Windsurfing Guide](https://web.kite-and-windsurfing-guide.com/spots/kiteboarding-windsurfing-sup/les-dosses-etang-de-leucate-occitanie-pyrenees-mediterranee-france.html) says "onshore" without naming a wind.
- Cause: the hint NW made the build move the pin about 300 m from SurfOne to the headland's west shore (298°), the main lagoon side that Before you go says not to launch from.

Fix: `osm:w63248394` (wake park, same shore as SurfOne), hint S. OSM reads 271°, Apple Maps 192° overrules it (`corrected`), as the satellite shows. The SurfOne element itself read 238° on 3 Dec, which would still pass a NW wind as side-on.
This replaces the 23 Nov pin; Ben confirmed the south-shore launch on 24 Dec.
