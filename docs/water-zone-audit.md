# Blue water zone: first audit of the whole catalogue (9 Dec 2026)

Method: `docs/water-zone-audit.py <Data/spots.json>` reads each non-archived spot's `shore`
line and flags: a hairpin turn above 120°, a self-crossing line, a line under 500 m, a pin
more than 300 m from the line, a line whose normal is more than 50° off `seaFacingDeg`, no shore.

Result on the catalogue built from main: **189 of 795 spots flagged** (185 hairpins, 7 self-crossing,
4 short, 4 normal off, 1 with no shore: `gb-tiree-gott-bay`). Barcelona-area (Catalonia, Ebro,
Roussillon) spots are in the count; WHE-318 owns them.

By country: FR 46, ES 34, NL 19, IT 16, GB 13, GR 12, DE 11, PT 6, HR 4, IE 4, AT 3, SE 3, others 1–2.

## Cause (checked on `nl-westkapelle`, `it-torre-canne`, `gb-beadnell-bay`, `nl-strand-horst`)
Not wrong pins. The OSM coastline includes groynes, jetties, harbour walls and breakwaters as
part of the line. `shore_trace` in `tools/build_spots.py` follows the line 800 m each way, so it
walks out along a groyne and back: the zigzag Ben saw at L'Escala. The fix is in the pipeline
(skip or cut spurs: stop the walk at a hairpin, or drop spurs shorter than a few hundred metres,
then add this check to the build). That is WHE-318's job (same code); this card reuses it.

## Next, once WHE-318 lands
Rebuild, rerun the audit, then review the remaining flags by region with satellite imagery
(real wrong stretch, inland-lake outlines, sand bars with two sides).

## Update 10 Dec: what WHE-318 found
WHE-318 closed with a different main cause: pins sitting in the sea (135 spots, 15 near Barcelona).
The drawing fix (WHE-320, in 1.3.1) handles it for the whole catalogue, and pin snapping for the
rest is WHE-321 (pipeline). So the catalogue-wide pin problem needs no separate pass here.

The groyne / jetty hairpins above (185 spots) are a separate, still unverified suspicion: nobody
has looked at them in the app yet. Check 5 samples (nl-westkapelle, it-torre-canne,
gb-beadnell-bay, nl-strand-horst, L'Escala) in the simulator on 1.3.1 before changing any code.
