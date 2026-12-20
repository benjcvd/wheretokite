# WHE-27: nearby launches — study (19 Dec 2026)

## What the data says

Measured on today's `Data/spots.json` (913 spots), counting pairs on the same water whose beaches face within the given angle:

| Rule | Pairs | Spots involved | Biggest group |
|---|---|---|---|
| < 2 km, facing < 30° (the old proposal) | 6 | 12 | 2 |
| < 3 km, facing < 30° | 18 | 32 | 3 |
| < 5 km, facing < 30° | 61 | 103 | 6 |

The build already rejects same-water, same-facing launches under 1 km (`DUP_RADIUS`), so the old 2 km rule would only touch 6 pairs:
Cuxhaven Grimmershorn / Kugelbake, La Grande-Motte / Grand Travers, Carnac Grande Plage / La Trinité Men Du, Larmor-Plage Kerguelen / Toulhars, Sainte-Barbe / Kerhillio, Isla Verde / Punta Las Marias.

Biggest groups at 5 km: The Hague coast (Hoek van Holland → Scheveningen, 6), Tarifa (Balneario, Los Lances, Punta Paloma, Valdevaqueros), Grand Travers / Carnon / Boucanet, Carnac–Erdeven, Dunkirk → Bray-Dunes.

## Why a data merge is the wrong fix

- Those groups are places riders name and choose on purpose: nobody wants Valdevaqueros folded into Los Lances.
- Merging changes spot ids: favourites, reports and stored searches point at the old ids.
- Each launch scores differently on the same day (facing, sector, tide, bans), so a "parent" spot would need its own scoring rule.
- The real pain is on the results list: 4 Tarifa rows in the top 5 push out a different area. That matters most once the free plan is capped at 5 results.

## Options

1. **Group neighbours on the results list (recommended).** The best launch keeps its row; the others in the group show under it as "+1 nearby: Gwithian 6", tap to expand. Built (WHE-27). Tarifa stays 4 rows: its launches are 4-5 km apart. Computed in the engine at search time, no catalogue change, ids untouched. Group = same water, under 3 km, facing within 30°. The map keeps every pin. A capped list counts a group as one row.
2. Merge in the catalogue (the old card idea): sub-spots in the CSV, one row in the app. Most work, renames ids, and hides choices riders make.
3. Leave it; Spot improvement archives the few truly redundant rows (e.g. one of the two Larmor-Plage launches).

Option 1 and 3 combine well.
