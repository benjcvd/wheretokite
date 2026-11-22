# United States: Outer Banks, North Carolina (card WHE-258, `world-spots-us`)

Date: 2026-11-22. New file `tools/spots/US.csv`, first region only. 8 web searches; Windy browsed as a visitor in Chrome (hover on every kite marker from Kill Devil Hills to Ocracoke). Pins are OSM elements, none typed.

Rules: Cape Hatteras National Seashore is NPS land; kiteboarding is listed by [NPS](https://www.nps.gov/caha/planyourvisit/kite-boarding-and-wind-surfing.htm) at Haulover (Canadian Hole), Kite Point, Salvo Soundside access and Springer's Point (Ocracoke). Rules live in the superintendent's compendium, whose kite text I did not find. Nothing encoded as `banned`.

| Spot | Tier | Verdict | Sources and notes |
|---|---|---|---|
| Canadian Hole (Haulover) | basic | added | [NPS](https://www.nps.gov/caha/planyourvisit/kite-boarding-and-wind-surfing.htm), [REAL Watersports guide](https://www.realwatersports.com/blogs/news/the-5-best-spots-for-kiteboarding-in-cape-hatteras), [KOA guide](https://koa.com/campgrounds/outer-banks-west/blog/quick-guide-kiteboarding-in-the-outer-banks_c6490bfa-e19a-4aad-95e8-efe94379861c/). Windy "Kite Point" 4★ is 700 m south, same water. Pin `osm:w694622617` (beach, 250 m from the OSM bay node) |
| Salvo Day Use Area | basic | added | NPS (Salvo Soundside access), REAL Watersports guide (SDA), [Kite and Windsurfing Guide](https://web.kite-and-windsurfing-guide.com/spots/kiteboarding-windsurfing-sup/sda-cape-hatteras-north-carolina-usa.html). Windy "SDA" 4★. Pin `osm:n3334245497` (attraction node on the shore) |
| Nags Head – Jockey's Ridge Sound Side | pro | added | [Nags Head guide](https://nagsheadguide.com/things-to-do/nags-head/kiteboarding), [Outer Banks Vacations](https://outerbanksvacations.com/node/668). Windy "Jockey" 2★. Pro: lessons are on Hatteras, not here |

## Windy, kite markers Kill Devil Hills to Ocracoke (visitor, 22 Nov 2026)

13 markers read by hover. Ours after this pass: 3 rows covering 4 markers.

| Windy marker (stars) | Ours |
|---|---|
| Kite Point 4★ | Canadian Hole (700 m, same water) |
| SDA 4★ | Salvo Day Use Area |
| Jockey 2★ | Jockey's Ridge Sound Side (Pro) |
| Avon 5★ | **not added yet**: a famous-sounding marker, but no local source read this session; second look |
| Frisco Woods Campground 4★ | **not added yet**: REAL Watersports says Frisco has sound and ocean kite spots; no pin chosen; second look |
| Rodanthe Oceanside 4★ | **not added yet**: ocean-side marker, no local source read |
| Cape Point 3★ | **not added yet**: ocean-side, waves, no source read |
| Ferry Docks 2★, Hatteras Inlet 1★ | **not added yet**: downwinder start points |
| Oregon Inlet South Side 2★, Ranger Station 1★, Chicamacomico House 1★ | **not added yet**: low-rated, no local source read |
| Campground Soundside 2★ (Ocracoke) | **not added yet**: no source read; NPS lists Springer's Point on Ocracoke |

Gap: 13 Windy markers against 3 of our rows. Most of the gap is unrated or low-rated markers and ocean-side spots I did not source this session (search budget), plus Avon and Frisco, which need a second pass. Corolla (Whalehead Club, Currituck Sound) is in KOA and a school page, but the school may be closed: not added.

## Build
`spot-check`: no PROBLEMS, Apple Maps agrees 3/3. All three come out `access: ferry` (no car route): false flag, the road check is Europe-only (WHE-255). Jockey's Ridge: the pipeline snaps the pin to the sound shore about 2 km south of the beach element (facing SW, hint changed W to SW); same shore, position within a couple of km.
