# Pro: grade on one forecast model (WHE-240, 25 Nov 2026)

## What changes
- **Me > Forecast model** (Pro only; hidden on the free plan while `PaywallMode.freeOnly`): *WhereToKite mix (recommended)*, *Météo-France only*, *ECMWF only*, *GFS only*. One line under it: one model alone did worse than the mix in our tests.
- **Only the wind changes**: speed, gusts and direction come from the chosen model. Everything else still uses all three models: the grey band, the "models disagree" notes and arrows, the worse direction when models are >90° apart (WHE-231), storms (a storm any model sees is a storm), and the "chance you'll kite" badge. So disagreement still holds the grade back.
- **No extra requests**: the three models are already fetched for the mix; switching costs nothing.
- **Météo-France past day 3**: not in the mix there (WHE-87), so the mix stands in; the picker says so.
- **Spot page**: an orange line under the chart, "Wind: GFS only, your choice in Me", and the legend drops "average".

![picker](whe240-model-picker.png) ![spot page](whe240-model-spot-page.png)

## Before / after (`swift run kite --day tomorrow --slot afternoon --drive 90 --from … --model …`, run 25 Nov for 26 Nov)

| From | Mix (before, and default) | Météo-France | ECMWF | GFS |
|---|---|---|---|---|
| Leucate | La Palme 95 Go · Parc des Dosses 91 Go · Sète 72 Go | 97 · 92 · 74 | 97 · 94 · 71 | 94 · 89 · Marseillan 73 |
| Basque coast (Biarritz–Hendaye) | Hendaye 69 Worth a try · Saint-Jean-de-Luz 32 Long shot | Hendaye 69 · SJdL 35 | Laida 39 Long shot (Hendaye too light) | SJdL 69 · Hendaye 69 |

Basque coast shows the point: ECMWF alone says stay home, GFS alone says go. Hendaye under GFS still tops out at 69 because the models' check caps it (grade 94 → 69).
