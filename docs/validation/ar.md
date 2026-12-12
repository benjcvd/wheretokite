# Argentina: first pass (WHE-339), 12 Dec 2026

`tools/spots/AR.csv`, 3 spots. Build: no PROBLEMS, Apple Maps agrees on 3/3 directions.

| Spot | Pin (OSM) | Tier | Sources |
|---|---|---|---|
| Villa Gesell | `r17203698` beach, 3 km south of the town centre | basic | kitejungle.com Argentina list (Kite Gesell school); kiteforum.com Villa Gesell spot page |
| Monte Hermoso | `r11029013` beach, faces S | basic | welcomeargentina.com kitesurf page; kitejungle.com list |
| Punta Rasa | `r11052374`, build moved it to the E-facing shore | pro | wannakitesurf.com; unplug-kitesurf.com (strong wind, flat bay side; offshore SSW risky, a fatal accident reported by infozona.com.ar) |

## Not added (worst case kept out)
- Lago Los Molinos / Los Espinillos (Córdoba): school and flat water confirmed (infonegocios.info, kitejungle), but OSM gave no lake or shore element to pin.
- Las Grutas, Mar del Plata (Playa Grande), Necochea, Pinamar/Cariló, Puerto Madryn, Rada Tilly, Cabra Corral: one source at best, no local source read.

## Not done
- Windy comparison in Chrome was not run in this pass. Second pass should do it and look at the Patagonia coast.

## For the Lead
- All 3 spots get `access: ferry` (no AR road anchor in `build_spots.py`), same as BR/MX/AU.
- App regions and forecast models for Argentina are untested.
