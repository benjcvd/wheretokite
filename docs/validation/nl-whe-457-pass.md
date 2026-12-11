# Netherlands pins, water zones, winds (WHE-457), work in progress, 11 Dec 2026

Build on `NL.csv` (66 spots, 41 Pro-only): no PROBLEMS. Apple Maps direction check: agrees 61, corrected 2, uncertain 2, disagrees 1.
`docs/water-zone-audit.py` flags 19 of the live spots (mostly spikes from OSM lake/dike outlines, to be looked at one by one).

## Found so far
- **Strand Horst**: the OSM kite zone (w139584425, 52.3248 5.5685) is on the east bank of the Wolderwijd near the Drift Beachclub, but the build moves the pin about 900 m to a marina peninsula (Telstar Surf, 52.3181 5.5611) whatever the hint (NW, W, WNW). The water zone is a zigzag that crosses itself. Fix being tested: pin on a "Strand Horst Noord" beach element instead.
- **Elburg**: water zone is only 92 m long and self-crossing (tiny OSM outline), to check.

## Still to do
Remaining flagged spots (Paulinapolder, Breskens, Westkapelle, Domburg, Oostvoorne, Medemblik, Stavoren, Amstelmeer, Hindeloopen, Huisduinen, Workum, Makkum, Kornwerderzand, Texel Paal 17, Zuidlaardermeer, Delfzijl, Terschelling Groene Strand), missing spots, bans.

## Update: Strand Horst test result
Pinning on the beach element "Strand Horst Noord" (w74742293, 52.3227 5.5709) gives the same final pin (52.31805 5.56107) as the kite-zone element. The snap step moves the pin to the same NW-facing shore point in every case, so the CSV can't fix it. Needs a look at the snap in `tools/build_spots.py` (Lead card), or a `sector`/hint that avoids the snap. CSV left unchanged.
