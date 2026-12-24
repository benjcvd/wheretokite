# Alcochete tide times (WHE-582)

The tide model (Open-Meteo Marine) has no water at Alcochete, 20 km up the Tagus estuary. The app
now reads it off Belém (38.70, -9.21) and moves it **60 minutes later** (since WHE-583: 30 for the
source's clock, applied everywhere, plus 30 of its own).

## Official source

[Tabela de Marés 2026, vol. I](https://loja.hidrografico.pt/ln/web/wp-content/uploads/2023/11/TabelaMare_I_2026_signed.pdf)
(Instituto Hidrográfico), p. 3-3: at Alcochete high water is 10 min after Lisbon port, low water
at the same time, range about 10 % larger. Lisbon's daily times are on pp. 2-55 to 2-58 (UTC).

## Delay behind the model, all of 2026

| Tide | Tides compared | Median | 5 to 95 % |
|---|---|---|---|
| High | 703 | 80 min | 69 to 88 |
| Low | 703 | 57 min | 48 to 63 |

No seasonal drift. One delay is used, set by low water, since the rule is `not-low`. High water
times are therefore about 20 min early.

## Effect on the rule

Hours from 8:00 to 20:00 UTC, 2 Jan to 29 Dec 2026 (4,344), against the official tide (cosine between high
and low water):

| Delay | Too low, but counted fully | Fine, but blocked |
|---|---|---|
| 0 | 70 | 128 |
| 30 | 0 | 3 |
| 45 to 90 | 0 | 0 |

## Before and after (`kite`, 75 kg, 9/12 m, intermediate, full day)

| Day | Before | After | Official low (local) |
|---|---|---|---|
| 2 Jun 2026 | 69, Worth a try, 9:00 to 18:00 | 79, Go, 12:00 to 18:00 | 10:48 |
| 9 Jun 2026 | 69, Worth a try, 9:00 to 18:00 | 90, Go, 9:00 to 14:00 | 16:33 |
| 16 Sep 2026 | 69, Worth a try, 9:00 to 18:00 | 78, Go, 14:00 to 18:00 | 12:43 |

Not checked: how much water is really on the flats at a given tide. The `not-low` rule itself
is still an open question in `tools/spots/TO_CONFIRM.md`.

## Also found: the model is about 30 min early everywhere on this coast

Median official minus model, high / low water, 703 tides each: Viana 29 / 31, Leixões 33 / 33,
Peniche 32 / 31, Cascais 31 / 29, Sines 33 / 32, Lagos 34 / 33, Faro 51 / 40. The cause isn't
known. If this is ever corrected for every spot, **take the same minutes off Alcochete's 60**.

## Redo it

Scripts in this folder, run in this order with the PDF at `/tmp/whe582/dl/t2026.pdf` (needs
`pypdf`): `extract_table.py`, `compare_lisbon.py`, `check_rule.py`, `compare_ports.py`.
