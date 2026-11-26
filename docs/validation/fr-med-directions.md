# French Med and Corsica beach directions (WHE-248, 21 Nov 2026)

Scope: the 53 live spots of `FR-mediterranean.csv` (Data/spots.json as built on this branch).

## What Windy can and cannot tell us
Browsed as a visitor (kite markers on `p:kitespots`, Le Grau-du-Roi / Espiguette stretch, then a marker click).
A kite marker opens only the ordinary point forecast (wind table, wind arrows by hour). It shows
no beach orientation, no sector and no wind rose for the spot. **Windy cannot confirm a beach direction**, so
the comparison asked for in the card is not possible as written. Positions are not read off its map (rule).

## What was checked instead
- `directionCheck` (Apple Maps, independent of OSM) on all 53: **51 agrees, 1 uncertain, 1 disagrees**.
  Both exceptions are the ones WHE-244 already settled: Marseillan Étang de Thau (303° vs 261°, same side,
  lagoon shore) and Le Barcarès Parc des Dosses (273°, open lagoon lies west; Apple reads the harbour channel).
- Build direction against the CSV `hint` (compass word of the expected facing): 44 of 53 within 30°.
  Nine are 32–44° off, which is normal for a coarse word, with one exception:

| Spot | Build | Hint | Verdict |
|---|---|---|---|
| L'Île-Rousse – Plage Napoléon | 24° (NNE) | NW (70° off) | Keep. The bay opens north to north-east, the build agrees with Apple. The hint word is the loose one. Onshore wind is N–NE, tramontane/mistral (NW, W) is side-shore. |
| Pinarellu 122°, Lozari 327°, Agde Tamarissière 218°, Carteau 52°, Saint-Aygulf 98°, Maguelone 143°, Port-Camargue Sud 270°, Boucanet 215° | | | 32–44° from the hint word, all Apple `agrees`. Kept. |

- The 13 spots WHE-244 flagged: the 11 wide-beach pins sit 100–270 m inland but their direction agrees with
  Apple (no change needed); the two exceptions above are settled. The pin offset is a build fix
  (`SNAP_IF_FARTHER` 300 → 100), a card for the Lead.

## Result
No direction changed. No CSV edit. Nothing to fix through locators or sectors from this check.
Only two CSV rows carry a `sector` (Figari 120, Carteau 140); no other spot has one, so there is nothing
on the sector side to compare.

## Limits
Without a source for the orientation other than OSM and Apple Maps, a full "against Windy" check has no basis.
A real second source would be the schools' own spot pages (which wind they ride at each beach): that is a longer
job, spot by spot, and the zone reports (`fr-*.md`) already hold those sources for each spot.
