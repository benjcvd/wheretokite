# Validation: Australia (card WHE-260, `world-spots-au`)

Date: 2026-11-22. New file `tools/spots/AU.csv`. Method: [validation method](../../tools/spots/validation/README.md#the-method-slowly-one-spot-at-a-time), adapted to a new country (no earlier work to read).

Limits, said plainly: 11 web searches plus one page read (Kite and Wing WA locations list). Sources are mostly kite schools, shops, directories and the Western Australian kite association, whose pages say they set no rules. I found **no official council or state ban text**, so no row carries a `banned` rule. Most guide pages are 5 to 10 years old. Pins come from OSM elements through `tools/osm_lookup.py`; not checked on satellite. Windy read in Chrome as a visitor (names and stars only). Windy stars mix surf and kite, so pure surf names were ignored.

## Spots added (14 rows: 7 basic, 6 Pro, 1 archived)

| Spot | Tier | Pin | Sources and notes |
|---|---|---|---|
| Safety Bay (Perth) | basic | `r6934651` | [Kite and Wing WA locations](https://kiteboardingwa.org.au/locations/), [WA Surf school](https://www.wasurf.com.au/blogs/news/where-can-i-learn-kitesurfing-perth-why-safety-bay), [SoulKite WA guide](https://soulkiteaustralia.com/blogs/news/best-kitesurfing-spots-in-western-australia). Windy 4 stars |
| Lancelin Bay | basic | `w370184625` | Kite and Wing WA, [spot guide](https://web.kite-and-windsurfing-guide.com/spots/kiteboarding-windsurfing-sup/lancelin-bay-perth-western-australia-australia.html). Windy 4 stars |
| Pelican Point (Perth) | **archived** | `n2082925103` (cape node) | Build check failed: OSM says the shore at the pin faces ESE, hint W, and I could not settle the direction. Kept for reference. | Kite and Wing WA [page](https://kiteboardingwa.org.au/locations/pelican-point/): not for beginners, onshore, rig on grass, bird zone. [KiteBud](https://www.kitebud.com.au/locations/pelican-point/). Windy 3 stars |
| Leighton Beach | pro | `w30832296` | Kite and Wing WA list, SoulKite guide. Windy 4 stars |
| St Kilda West Beach | basic | `w45767258` | [SHQ Boardsports guide](https://www.shq.com.au/pages/kitesurf-spot-guide-melbourne-surrounds), [Kite Republic](https://www.kiterepublic.com.au/kiteboarding/kiteboarding-lessons/), [The Zu](https://www.thezu.com.au/kiteboarding-lessons-melbourne/). Windy "St Kilda Marina" 5 stars |
| Altona Beach | basic | `w488787815` | SHQ guide, [AUSWatersports](https://www.auswatersports.com.au/post/kitesurfing-spots-melbourne). Windy 3 stars |
| Frankston Beach | pro | `w43975790` | SHQ guide (advanced; NW and SW wind). Windy "Frankston" 4 stars |
| Dolls Point (Sydney) | basic | `n910343398` | [Kitepower Sydney](https://www.kitepower.com.au/pages/kitesurfing-sydney) (school at Dolls Point), [Kitesurfing Handbook NSW](https://kitesurfing-handbook.peterskiteboarding.com/kitesurfing-locations/australia/new-south-wales) (notes an exclusion zone near the airport). Windy has no "Dolls Point" marker; it shows Brighton Le Sands (3), Wanda (3), see below |
| North Haven (Adelaide) | pro | `w81624060` | [xtremespots](https://www.xtremespots.com/board-sports/kiteboarding-kitesurfing/north-haven-beach-adelaide-south-australia-australia/), [kite-and-windsurfing-guide Adelaide](https://web.kite-and-windsurfing-guide.com/australia/australia0/adelaide-south-australia0.html). Windy 4 stars |
| Goolwa Beach | pro | `w120287154` | [Spot guide](https://web.kite-and-windsurfing-guide.com/spots/kiteboarding-windsurfing-sup/goolwa-beach-adelaide-south-australia-australia.html), [Kitesurfing Handbook SA](https://kitesurfing-handbook.peterskiteboarding.com/kitesurfing-locations/australia/south-australia), [breeza](https://breeza.io/spots/australia/goolwa-hindmarsh-sa). No kite school found; Windy only "Murray Mouth" 1 star. Pro on guides alone |
| Sandgate (Brisbane) | basic | `w1498428299` | [SurfConnect guide](https://surfconnect.com/pages/location-guides), [Briskites](https://briskites.au/pages/brisbane-kitesurf-spots-map-best-beginner-to-advanced-locations), Seabreeze forum. Windy 4 stars |
| Wellington Point | pro | `w51252574` | unplug-kitesurf and Briskites (intermediate to advanced, council rule on rigging above high tide, not encoded). Windy 4 stars |
| Cotton Tree (Maroochy) | basic | `w30142439` | [Freedom Kite Mag spot guide](https://www.freedomkitemag.com/spotguide_cotton_tree-maroochydore_qld/), [Australian Kiteboarding](https://australiankiteboarding.com.au/c-kiteboarding/cotton-tree-kitesurfing.html), national events held there. Windy "Cotton Tree" 5 stars |
| Yeppoon (Farnborough) | pro | `w304165539` | [Yeppoon Kitesurfing School](https://sites.google.com/site/yeppoonkitesurfingschool/home/beaches), [wind-hounds](https://wind-hounds.com/sailing-spots/queensland/yeppoon-farnborough-beach/). Windy "Yeppoon" 5 stars. One school only: Pro |


## Windy, both ways (browsed 22 Nov as a visitor)

Windy shows about 75 kite-layer markers in the areas I read (Perth to Esperance 18, Melbourne and Geelong 19, Sydney to Newcastle 14, Adelaide 4, south-east Queensland 12, Yeppoon and Bundaberg 3, plus a few unread). I did not read Tasmania, northern Queensland, the Northern Territory or the far north of WA (the map showed no kite markers north of Yeppoon in the Queensland view, none in Townsville or Cairns). Matched to ours: 12 of our 14 rows (Windy has no Dolls Point marker and no Goolwa Beach marker). Added as Pro: 6 (Leighton, Frankston, North Haven, Goolwa on guides, Wellington Point, Yeppoon); Pelican Point archived. Left out: the rest, with these reasons.

| Windy marker (stars) | Outcome |
|---|---|
| Trigg (5), Pinnaroo Point (4), Crazy Waves (3) | left out: Perth north-coast wave beaches. Kite and Wing WA lists Pinnaroo (intermediate and expert, waves) but no school or sheltered water; not added. Candidate for a later Pro pass |
| Woodman's Point (4) | left out: one source says the City of Cockburn banned kiting there in 2013 and consulted on a tern-nesting exclusion zone in 2021; guides still list it. Status unclear, worst case assumed |
| Lucky Bay (4) | left out: no source found, no OSM beach identified |
| Mandurah (4) | left out: no local source read |
| Jurien Bay (3), Green Head (2), Wedge Island (2), Ledge Point (2), Horrocks (2), Point Moore (2), Dongara (2) | left out: no source in this pass. Dongara South Beach appears in the Kite and Wing WA list (beginner to expert): good Pro candidate |
| Dunsborough (5), Margaret River Rivermouth (5), Jasper Beach (1) | left out: surf and wave sites, no kite source read. Dunsborough (5 stars) deserves a source check |
| Esperance (3) | left out: no source |
| Altona (3), St Kilda Marina (5), Frankston (4) | ours |
| Hampton (4), Brighton area, Rickett (3), Aspendale (3), Keast Park (2) | left out: no source read; Hampton (4) is a Pro candidate |
| Point Henry (1), Lake Conneware (1), 13th Beach (1), Point Danger (2), Ocean Grove (4), Bells Beach (4), Rye Front Beach (3), Point Leo (4) | left out: Bells and 13th Beach are surf; Ocean Grove, Rye and Point Leo not sourced |
| Palm Beach (3), Narrabeen (4), Manly (5), Bondi (5), Maroubra (5), Wanda (3), Blacksmiths (3), Wollongong (2) | left out: Sydney surf beaches; Sydney Harbour and the eastern beaches are reported closed to kiting (source garbled) |
| Brighton Le Sands (3) | left out: no OSM element for the Le Sands shore; the nearest named beach (Lady Margaret) is 2 km south. Covered in Dolls Point notes |
| The Bend (4), The Entrance (3) | left out: no source (central coast NSW) |
| Seacliff (3) | left out: no OSM beach found, one old guide |
| Waitpinga (2), Murray Mouth (1) | left out: surf and 4x4 only |
| Cotton Tree (5), Sandgate (4), Wellington Point (4), Yeppoon (5) | ours |
| Scarborough (3), Skirmish Point (1), Jumpinpin (3), The Spit Ocean (5), Currumbin (5), Duranbah (5), Neptunes Aquarium (3) | left out: Scarborough no source; others surf |

**Gap:** Windy shows far more markers than we have (14 of about 75 read). Cause: Windy's layer mixes surf and kite, much of it surf; I stopped at 11 searches. The best Pro candidates for a next pass are Hampton, Dunsborough, Dongara, Pinnaroo Point and Mandurah.

## Pipeline note

`tools/build_spots.py` has no Australian anchor in `ANCHORS_BY_COUNTRY`: without one every Australian spot would get `access: ferry` (routed from Europe). That needs a code change, so it is a card for the Lead.

## Check result

`build_spots.py` on `AU.csv`: no PROBLEMS. Apple Maps direction check: 12 agree, 1 uncertain (Cotton Tree: river mouth, harmless). All 13 built spots get `access: ferry` for lack of an Australian anchor (see above).

## WHE-341 pass (2026-12-11)

- Re-built all AU spots: no PROBLEMS, Apple Maps direction check agrees on 14 of 15 (Cotton Tree still uncertain: river mouth, harmless). Every pin sits on or within 30 m of the OSM shore, every water zone is a 1.6 km stretch of the real coastline; none crosses land. Winds match the school and guide notes. No bans changed (still no official source).
- Added as Pro from the "best candidates" list: **Hampton Beach** (Windy 4 stars; [Kiteforum](https://se.kiteforum.com/kitesurf/spot/port_phillip_bay___hampton_beach) / [Unplug](https://www.unplug-kitesurf.com/spots/port-phillip-bay-hampton-beach-australia), [Seabreeze thread](https://www.seabreeze.com.au/forums/Kitesurfing/Newbies-Tips-Tricks/newbie-at-hampton-wind-direction)) and **Dongara South Beach** (Windy 2 stars; [Seabreeze](https://storm.seabreeze.com.au/forums/Kitesurfing/Western-Australia/Kiting-in-Dongara), [Unplug](https://www.unplug-kitesurf.com/spots/south-beach-australia), Kite and Wing WA list). Both pinned from OSM, Apple Maps agrees.
- Still open: Dunsborough, Mandurah, Pinnaroo Point, Coronation Beach (Geraldton), Tasmania and north Queensland are not checked.
- Limits: 2 searches this pass; pins not checked on satellite.
