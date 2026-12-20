# El Trabucador: why the sea area looks wrong (WHE-538)

Picture: [before-shore-trace.png](2026-12-trabucador/before-shore-trace.png). Brown = OSM coastline, red = the `shore` line
we publish, blue dot = the pin. The bar is about 250 m wide here.

## Findings
- **Catalogue is right.** Pin on the bar, two sides declared (bay: NW 306°, sea: SE 126°, both agree with Apple Maps).
  `ES.csv` row 8 needs no change.
- **Only the bay shore is published** (`spot.shore`). `MapWind.shore(_:side:)` returns it for the first side only, so the
  sea side (SE) has no shore: the app falls back to a plain wedge from the pin, ignoring the east coast 190 m away.
- **The bay shore is too coarse.** The west coast is very ragged (salt marsh, mud flats); the 16-point cap forces a large
  simplification and the red line cuts straight across inlets (zigzag in the picture), so the lit water has spikes.
- **Pin is mid-bar** (78 m from the bay shore, ~190 m from the sea shore), so neither side looks across its own shore.

## Fix needed (code, out of the catalogue's scope)
1. Build: trace a shore for every side (`sides[].shore`), from that side's own located point (`_side_pts`).
2. App/KiteCore: `MapWind.shore(_:side:)` uses the side's shore, and the ray start uses the side's point.
3. Optional: raise the point cap (or a tighter tolerance) on ragged coasts.
Splitting the row in two spots was rejected: it changes the id (favourites) and merges two kinds of advice.

## After the fix (WHE-544)
First try: a traced shore for each side ([after-whe-544.png](2026-12-trabucador/after-whe-544.png)). Ben found it still
wrong on the phone: OSM follows the salt-marsh zigzags, while the satellite shows a straight bay edge along the bar.
Final: two-sided spots (11, sandbars and spits) draw a plain half disc on each side, no traced shore:
[app-half-disc-whe-544.png](2026-12-trabucador/app-half-disc-whe-544.png).
Kept: the corner fix in the map's ray start, which gives Imperia, Mar Menor (Los Nietos) and Calonge their real shore
instead of the plain wedge ([other-spots-whe-544.png](2026-12-trabucador/other-spots-whe-544.png); Trabucador's row there is obsolete).
