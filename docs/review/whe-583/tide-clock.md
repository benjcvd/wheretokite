# Tide times ran 30 minutes early (WHE-583)

Open-Meteo's sea levels (`sea_level_height_msl`) are about 30 minutes early on open coasts
everywhere. The app now moves every level **30 minutes later**
(`OpenMeteoProvider.seaLevelEarlyMinutes`).

## How it was measured

Real tide gauges ([IOC sea level monitoring](https://www.ioc-sealevelmonitoring.org)) against
Open-Meteo at the same place: the delay that best lines the two curves up. 30 days,
23 Nov to 22 Dec 2026, in steps of 3 min. These are readings, not official tide tables.

| Coast | Delay of the real sea behind the source |
|---|---|
| France, Channel and Atlantic (16 gauges) | 30 to 36 min, Brest 42 |
| Spain (Gijón, Santander, Huelva, Vigo) | 30 to 33 |
| Portugal (Cascais) | 30; official tables at 7 ports (WHE-582): 29 to 34, Faro 40 to 51 |
| UK (19 usable gauges) | 24 to 42, Lowestoft 9 |
| North Sea, open side (Vlissingen, Heligoland) | 33 to 36 |
| Ireland (Ballyglass, Castletownbere) | 33 |
| New Zealand (Auckland, Wellington) | 33 to 36 |
| Islands and Caribbean (Azores, Hawaii, Ascension, Bocas del Toro) | 24 to 42; St Croix 12, but its tide is only 0.4 m |

Same result in June 2026 and December 2025 on about a dozen gauges (27 to 42 min).
A steady half hour on every ocean looks like a time-stamp error in the source, not a tide-model
error. That cause is an inference: I found nothing published about it.

## Places that run later still (not corrected here)

Behind the source, before the 30 min: Harlingen 159, Delfzijl 123, Arcachon 87, Hörnum 78,
Borkum 75, Den Helder 63, Manukau 60, Terneuzen 57, Cuxhaven 54, Terschelling 48. The gauges are
inside tidal flats, rivers or bays, where the tide arrives later than at sea. Lagos reads 150
(its gauge disagrees with the official table, 34): not used.

## What changed

- Every tide level is moved 30 min later, with a curve through the four nearest hours so that
  high and low water keep their height. The request itself is unchanged, so the server's stored
  tides still serve it. Only the level at midnight on the first day is estimated.
- Alcochete's own delay goes from 60 to 30 min: the total stays 60.
- Phones drop forecasts cached with the old clock.

## Before and after (`kite`, 75 kg, 12/17 m, intermediate, full day)

| Day | Spot | Before | After |
|---|---|---|---|
| 2 Jun 2026 | Hillion – Bon Abri | 56, Worth a try, 16:00 to 18:00 | 37, Long shot, no window |
| 2 Jun 2026 | Saint-Malo – Le Sillon | 100, Go, 10:00 to 16:00 | 100, Go, 11:00 to 16:00 |
| 2 Jun 2026 | Cherrueix | 86, Go, 9:00 to 11:00 | 89, Go, 9:00 to 12:00 |
| 9 Jun 2026 | Hillion – Bon Abri | 77, Go, 14:00 to 17:00 | 88, Go, 14:00 to 18:00 |
| 9 Jun 2026 | Penthièvre | 66, Worth a try, 13:00 to 18:00 | 66, Worth a try, 14:00 to 18:00 |

## Sotavento lagoon (WHE-579)

Its 0.55 m level was picked on the old clock. Against the school's tables: right on 91.5% of days
before, 90.7% now, and it opens on 1 dry day instead of 2 (of 206). On the new clock 0.52 m would
score 92.4% (3 dry days). Left at 0.55 m, the more cautious of the two.

## Redo it

`python3 lag.py DIR START END` (needs numpy; its header says what DIR holds). Run it again if tide
times look half an hour **late**: the source may have fixed its clock, and the correction must go.
`shift_sea.py` prepares the sea levels for `docs/review/whe-579/compare.py`.
