# Tide delays inside lagoons and the Wadden Sea (WHE-584)

Inside tidal flats and lagoons, high and low water come later than the source (Open-Meteo) says,
on top of the 30 minutes already corrected everywhere (WHE-583). 16 spots now carry their own delay.

## The 16 delays

Hours: daytime hours when the app was wrong about the tide rule (said open while the gauge said shut,
or the reverse), before → after, at the tested step nearest the delay.

| Spot | Delay | Measured at | Wrong hours, before → after |
|---|---|---|---|
| Harlingen | 150 min | Harlingen gauge, 1 km | 488 → 31 of 1508 |
| Delfzijl | 100 | Delfzijl gauge, 1 km | 306 → 41 of 1508 |
| Texel – Dijkmanshuizen | 70 | Oudeschild gauge, 3 km | 203 → 40 of 1495 |
| Terschelling – Groene Strand | 70 | West-Terschelling gauge, 1 km | 176 → 9 of 1482 |
| Ameland – Waddenzee | 55 | Nes gauge, 1 km | 108 → 13 of 1469 |
| Paulinapolder | 20 | between Vlissingen (about 5) and Terneuzen (30) | not measured at the spot |
| Dagebüll | 70 | Dagebüll gauge, 0.5 km | 53 → 1 of 377 |
| Sylt – List (Königshafen) | 70 | List harbour gauge, 2 km | 41 → about 2 of 377 |
| Sylt – Hörnum Möwennest | 50 | Hörnum gauge, 2 km | 25 → about 1 of 377 |
| Husum – Dockkoog | 50 | Husum gauge, 2 km | 28 → 3 of 338 |
| Nordstrand – Holmer Siel | 45 | official table at the spot: 0 to 9 min before Husum | table only |
| Föhr – Nieblum | 40 | between Wittdün (30) and Wyk (about 55) | not measured at the spot |
| Norddeich | 20 | Norderney gauge; table at the spot within 10 min of it | 7 → 0 of 364 |
| Arcachon – La Hume, Andernos | 50 | Eyrac gauge, 4 and 9 km | 32 → 0 of 377 |
| Murtosa | 135 | official table, Cais do Bico, 1.3 km | 1394 → 37 of 4589 |

- Dutch gauges: March, June, September and November 2026; the best delay moves by 10 to 15 min at most between months.
- German gauges and Arcachon: 23 Nov to 22 Dec 2026 only (WSV keeps 31 days). In the official German
  tables the delay varies by 5 to 16 min between quarters, so one figure holds all year. Arcachon
  wasn't checked in other seasons.
- Murtosa: the table puts high water 1 h 19 to 1 h 37 and low water 1 h 56 to 2 h 41 after Aveiro.
  One delay can't fit both: 135 suits low water, which its `not-low` rule depends on.
- The official times of high and low water alone give delays up to 35 min longer than the gauges
  (the model's turning points are off by more than its rise and fall). The gauges win: they test every hour.

## Left alone

- **20 min or less, not worth it**: Tossens, Wremen, Dorum, Schillig, Neuharlingersiel, Dornumersiel, Sahlenburg,
  Kugelbake, Büsum, Vrouwenpolder.
- **Rømø (Sønderstrand, Lakolk)**: List harbour is 70 min late, but the official table puts the open
  side of Sylt 50 to 90 min before it. The beaches face the open side: no correction.
- **No official time found, so nothing set**: Lagoa de Óbidos, Lagoa de Albufeira, Alvor, Fuseta,
  Dakhla – Dune Blanche, Bénodet (lagune du Letty), Poole Harbour, Borth – Ynyslas, Newburgh (Ythan).

## Before and after (`kite`, 75 kg, 9/12 m, intermediate, full day)

| Day | Spot | Before | After | Official tide (local) |
|---|---|---|---|---|
| 9 Jun 2026 | Harlingen | 76, Go, 11:00 to 17:00 | 81, Go, 13:00 to 18:00 | low 11:01, high 16:31 |
| 9 Jun 2026 | Dagebüll | 74, Go, 16:00 to 18:00 | 92, Go, 9:00 to 11:00 | high 8:44, low 15:10 |
| 14 Jul 2026 | Delfzijl | 27, Long shot, no window | 59, Worth a try, 13:00 to 15:00 | high 12:37 |
| 20 Aug 2026 | Dagebüll | 43, Long shot, 15:00 to 16:00 | 0, No go | low 14:12 |
| 14 May 2026 | La Hume | 64, Worth a try, 12:00 to 18:00 | 64, Worth a try, 13:00 to 18:00 | |
| 2 Jun 2026 | Murtosa | 78, Go, 12:00 to 16:00 | 63, Worth a try, 14:00 to 17:00 | |

## Redo it

From the project root, with any cache folder, in this order: `official.py DIR` (official tables),
`gauges.py DIR` (gauges, about a minute), `checks.py DIR` (seasons, neighbours), `murtosa.py DIR`.
The last two need the Portuguese table text from `docs/review/whe-582/extract_table.py`.
Sources: BSH (gezeiten.bsh.de), WSV Pegelonline, Rijkswaterstaat, IOC sea level monitoring,
Instituto Hidrográfico. The tables are only compared here, not republished.

Near Harlingen the source answers differently for points a few hundred metres apart: keep the point
in the CSV as it is, or measure again.
