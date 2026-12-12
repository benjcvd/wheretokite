# United Kingdom: pins, water zone and winds pass (WHE-517, 12 Dec 2026)

Method: fresh `build_spots.py` run on `GB.csv` (88 rows, 69 with an OSM beach outline), then a geometry audit
(`docs/water-zone-audit.py`, plus a side test: pin seaward of the shore line) and a satellite contact sheet
(Esri imagery, pin and shore line drawn) for the 22 flagged spots. Sources and rules were already checked in the
earlier regional passes (`gb-south.md`, `gb-southwest.md`, `gb-wales.md`, `gb-north-england.md`, `gb-east.md`, `gb-scotland.md`): not redone.
Not done: Windy/Windguru list comparison (covered by those passes), per-spot wind sector checks beyond the build's direction check.

## Fixed
| Spot | Problem | Fix |
|---|---|---|
| Tiree – Gott Bay | The place search put the pin in open ocean, no shore line at all (so no blue zone) | Pinned on the beach Tràigh Mhòr (`osm:w1134163843`): 30 m from shore, faces 160°, direction agrees |
| Bantham | Pin mid-estuary on the sand flats, 227 m from the shore line | Pinned on Bantham beach (`osm:w24650235`): 161 m (wide tidal sand), faces 292°, direction agrees |

## Looked at and left alone
- Pins "seaward" of the OSM line (Lancing, Shoebury, Tenby South, Frinton, Black Rock Sands, Fraisthorpe, Portstewart, Troon, Pettycur, Dunnet): on satellite all sit on intertidal sand. The UK coastline is the high-water mark, so this is expected, not a pin in the sea.
- Zigzag/spur shore lines (Perranporth, Watergate, Newgale, Felixstowe Ferry, Llandudno West Shore, Wallasey, Fleetwood, Machrihanish, Beadnell, Pettycur): a short spur at one end of the line, the pin and the main stretch follow the beach. No change.
- Exmouth (lagoon, pin in the Exe estuary off the Imperial ground) and Ryde Appley: fine.
- Weymouth – Portland Harbour: still `uncertain` (Apple water 348° vs OSM 29°), already in TO_CONFIRM; pin is on land behind Hamm Beach, harbour water to the north. Unchanged.

## Open
- Hoylake – Red Rocks: the OSM element is a tiny islet on the Dee sand flats; its shore line is 457 m and self-crossing, so the blue zone is poor. No better beach element found nearby (Overpass slow); needs a local pin source.
- Not looked at on satellite: the other 66 spots (no geometry flag).
