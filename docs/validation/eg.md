# Egypt: new country (card WHE-262, `world-spots-eg`)

Date: 2026-11-21. New file `tools/spots/EG.csv`. About 17 web searches; guides read in Chrome; Windy browsed as a visitor in Chrome (hover on every kite marker from Suez to the Sudan border road, plus Sinai). Pins come from OSM elements through the pipeline, none typed. **Overpass was down for most of the session** (connection refused / 504), so the build check may not have finished: see "Build" at the bottom.

Rule that matters here: Egypt has no public kite-zone decree we could find. One destination guide says kiting is only done from a kite centre because of local rules; another says Coast Guard rules ban kiting after 5 pm at hotels and resorts (not confirmed on an official page). Not encoded as `banned` (needs an official source); the access rule is in the row notes.

| Spot | Tier | Verdict | Sources and notes |
|---|---|---|---|
| El Gouna – Mangroovy Beach | basic | added | [IKO Red Sea Zone](https://www.ikointl.com/school/egypt/el-gouna/redseazone) (northern Mangroovy), [Kite Jungle](https://kitejungle.com/kite-places/egypt/el-gouna-mangroovy-beach), [KBC safety rules](https://www.kiteboarding-club.com/en/el-gouna/safety-while-kitesurfing-at-the-kbc/) (600 m safety zone around a station), [Kite and Windsurfing Guide](https://www.kite-and-windsurfing-guide.com/en/continents/countries/regions/red-sea-west-coast). Windy 5★. Pin `osm:w376419810`, beach at the northern tip |
| Hurghada – Kite Marine / Golden Beach | basic | added | [IKO Kite Marine](https://www.ikointl.com/school/egypt/hurghada/kite-marine), OSM club "Kite Lagoon Golden Beach" 200 m away, [Kitespot Hurghada](https://locations.thekitespot.com/locations/kitesurf-hurghada-egypt), guide lists Seahorse Bay "in the north of Hurghada, main beginner area". Windy "Al Ahia" 4★ is this stretch. Pin `osm:w588146760`; the beach is beside the schools, not individually checked on satellite |
| Soma Bay | basic | added | [IKO Tornado Surf / 7Bft](https://web.kite-and-windsurfing-guide.com/spots/kiteboarding-windsurfing-sup/7bft-kitehouse-west-shore-red-sea-egypt.html), [Kempinski kite centre](https://www.kempinski.com/en/hotel-soma-bay/overview/destination/kite-surfing-centre), [Kitespot Safaga/Soma Bay](https://locations.thekitespot.com/locations/kitesurf-safaga-soma-bay-egypt). Windy 5★. Pin `osm:w1126435686` |
| Wadi Lahami (Hamata) | basic | added | [IKO centre](https://www.ikointl.com/school/egypt/marsa-alam/wadi-lahmi-kitesurfing-center), [Oona's Divers](https://oonasdivers.com/Kitesurfing-Wadi-Lahami-Southern-Red-Sea-Egypt), Kite and Windsurfing Guide (Lahami Bay). Windy "Hamata" 5★ + "Lahami Bay" 2★ (same area). Pin on the OSM kitesurfing centre node |
| El Naaba | pro | added | [Unplug](https://www.unplug-kitesurf.com/spots/el-naaba-egypt), OSM "ProCenter Tommy Friedl El Naaba", [routri guide](https://routri.com/pl/travel-inspiration/marsa-alam-kitesurfing-spots-and-wind-planner-guide). Windy 4★. Pro: remote, 30 km north of Marsa Alam |
| Ras Sudr | basic | added | [IKO Ras Sudr](https://www.ikointl.com/es/destinos/kitesurfing-egypt/spots/ras-sudr), [IKSurf](https://www.iksurfmag.com/travel-guides/africa/egypt/ras-sudr/), [Kiteforum](https://se.kiteforum.com/kitesurf/spot/Ras_Sudr), schools Kite Buzz, Soul, Fly. Windy "Ras Sudr" 3★. **Pin is weak**: OSM has no beach or kite element at the kite strip, so I used a beach-resort polygon on the same straight shore (`osm:w724390438`); direction is safe, position is within a couple of km |
| Dahab – Kite Lagoon | basic | added | [IKSurf Dahab](https://www.iksurfmag.com/travel-guides/africa/egypt/dahab/), [cdws](https://cdws.travel/kitesurfing-destinations/dahab), [dahab101](https://dahab101.pages.dev/activities/kitesurfing) (kiting in the main bay is prohibited, marked lagoon for kites). Windy "Dahab" 5★. Pin `osm:n517352577` (OSM "Laguna" bay, sport=wind_surfing) |
| Sharm El Sheikh – Nabq Bay | pro | added | [IKO Kite Junkies](https://www.ikointl.com/it/content/kite-junkies) (Regency Plaza, Nabq), Kite Addicts, The Kite Bubble. Windy "El Nabq" 4★. Pin `osm:w1112754270`, a resort beach strip near the school |

## Windy, kite markers in Egypt (visitor, 21 Nov 2026)

About 21 kite markers read by hover. Ours: 8 rows covering 11 markers.

| Windy marker (stars) | Ours |
|---|---|
| El Gouna 5★ | El Gouna – Mangroovy Beach |
| Al Ahia 4★ | Hurghada – Kite Marine / Golden Beach |
| Soma Bay 5★ | Soma Bay |
| Hamata 5★, Lahami Bay 2★ | Wadi Lahami |
| El Naaba 4★ | El Naaba (Pro) |
| Ras Sudr 3★ | Ras Sudr |
| Dahab 5★ | Dahab – Kite Lagoon |
| El Nabq 4★ | Nabq Bay (Pro) |
| Tawila 5★, Geisum Island 3★ | **left out**: islands in the Gulf of Suez reached by boat/cruise only (reason: only access by boat) |
| Makadi Bay 4★ | **left out**: no school or OSM element found at Makadi (a search found no Makadi kite centre); no pin possible |
| Safaga 4★ | **left out**: Tornado Surf is listed at Safaga but I found no OSM element at the launch; Soma Bay and Abu Soma next door are covered |
| Marsa Alam 5★ | **left out**: only [KiteMood](https://www.ikointl.com/school/egypt/red-seamarsa-alam/kitemood-marsaalam) found, no position; El Naaba and Lahami cover the area. Second look |
| Blue Lagoon 3★, Wadi El Gimal 2★ | **left out**: no local source read; second look |
| Zaafarana 3★ | **left out**: [Cairo360](https://www.cairo360.com/?p=1245117) says the kite centre there closed; no OSM element |
| Ramada 2★ | **left out**: same Ras Sudr strip as our Ras Sudr |
| Tobia Island 1★, Ras Mohamed 1★ | **left out**: island / reserve, not kite spots |

Gap: after this pass we have 8 rows against about 21 Windy markers; the main gap is Gulf of Suez islands and small unrated south-coast markers, plus Makadi, Safaga and Marsa Alam, which need a pin source (second look).

## Build
See the commit message / card note for whether `spot-check` finished. Direction notes (hints E / W) are expectations; the pipeline decides.

## Build check (2026-11-22)

`build_spots.py` ran with Overpass back: no PROBLEMS, Apple Maps directions agree on all 7 built spots.
- **Dahab – Kite Lagoon archived.** Every OSM pin for the lagoon (Laguna, Baby Bay, Laguna Beach) lands on a shore facing N or W, not the sea side. No safe pin without a hand-checked kite-zone map, so it is archived rather than guessed.
- **Ferry flag is wrong** for El Gouna-area spots (Hurghada, Soma Bay, Wadi Lahami, El Naaba): the road router has no Egypt data, so they read as "needs a ferry". Needs a pipeline fix (Lead card).
- Ras Sudr pin is still a resort polygon on the kite strip (97 m from shore).

## WHE-384 pass (11 Dec 2026): pins, water zone, winds, missing spots

- **Pins**: `build_spots.py` on `EG.csv`, no PROBLEMS. Apple Maps agrees on all 8 built spots (was 7; Makadi added). All pins sit on an OSM beach, beach resort or kite-centre element near the shore. Not re-checked on satellite. Known weak pin: Ras Sudr (resort polygon, 97 m from shore, OSM has no kite-strip element), unchanged.
- **Water zone** (`docs/water-zone-audit.py`): 2 of 8 flagged for a spike in the shore line, Wadi Lahami (149°, a small spur) and Hurghada Kite Marine (169°, a jetty/pier drawn as a hairpin). Both are small and the zone still hugs the shore; a smoother shore line would be a pipeline fix (not mine). No screenshot: nothing visibly wrong in the numbers.
- **Winds**: Red Sea coast faces E, the usual NNW–N wind is side-shore to side-onshore, so the E hints are right. Hurghada reads NE (46°) because the north-Hurghada shore bends NW–SE, which is still onshore to side-on for NNW. Ras Sudr faces W (Gulf of Suez), NW wind side-onshore. Unplug lists Makadi Palace for N, NNE, NE. Open-sea / cross-cove rule (WHE-313): none of these are coves.
- **Missing spots**: only **Makadi Bay – Makadi Palace** added as Pro. Sources: [Unplug Makadi Palace](https://www.unplug-kitesurf.com/spots/makadi-palace-egypt) (shallow, flat to chop, lifeguards, N–NE wind), [Star Surf Egypt](https://starsurfegypt.com/) (kite lessons at Makadi hotels). Pin `osm:w674038237` (beach 213 m from the hotel). Windy marker "Makadi Bay" 4★ (21 Nov).
- **Still left out**: Safaga (no pin), Marsa Alam / Blue Lagoon (Kitemood sits at the Blue Lagoon resort lagoon, ~1 h from the airport, but still no OSM element at the lagoon), Wadi El Gimal (a Sportif listing says windsurf/SUP, not kite), Zaafarana (centre closed), Tawila / Geisum (boat only), Ramada (same strip as Ras Sudr), islands and reserves. Dahab stays archived (pins still face N/W; checked again with `osm_lookup`, same three elements).
- **Windy, as a visitor (11 Dec)**: opened the kite layer over the Red Sea coast; the marker clusters match the 21 Nov table, which I did not re-hover one by one (about 21 markers; ours now 9 rows including archived Dahab, covering 12). Gap: roughly 9 markers uncovered, mostly boat-only islands, unrated south-coast markers and places with no pin source.
- **Counts**: free 5, Pro 3, archived 1 (was free 4, Pro 2, archived 1 → 7 rows; now 9 rows).
- Open: the Egypt rule that kiting is only from a kite centre is not confirmed by an official page; the pipeline's ferry flag, previously wrong, now reads 0.
