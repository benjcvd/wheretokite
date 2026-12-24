# Sotavento lagoon: tide rule (WHE-579)

Status: built on 24 Dec 2026 at **0.55 m**. Ben asked for the option that matches past data best.

## The problem

The lagoon fills only around the full and new moon, not at every high tide. The school on the
beach, René Egli, publishes the dates, times and depths each year:
[2026 table](https://www.rene-egli.com/fileadmin/user_upload/lagunenzeiten/Lagunenzeiten-2026_en.pdf).
The app could say Go on days the school lists as dry.

## The rule

1. The lagoon side counts only in hours when the forecast sea level is at least **0.55 m** above
   mean sea level. Other hours score 0 on that side, with the reason "tide too low".
2. No tide data: the lagoon side is left out.
3. The ocean side is scored as before, at any tide.

The existing "around high tide" rule doesn't work here: it compares each hour with that day's own
high and low water, so it also opens on weak tides that never reach the lagoon.

## Which option matches the past best

410 days, 8 Nov 2025 to 24 Dec 2026: Open-Meteo sea level (what the app uses) against the
school's 2025 and 2026 tables. A day "opens" when two hours in a row between 10:00 and 19:00 pass.
A day is right when it opens with 50 cm or more listed at the deepest points, or stays closed
with less.

| Rule | Days right | Opens on dry days | Opens under 50 cm | Keeps good days |
|---|---|---|---|---|
| Existing "around high tide" | 44.9% | 177 of 206 | 49 of 49 | 155 of 155 |
| High tide, day's range from 1.8 m | 90.2% | 3 of 206 | 12 of 49 | 130 of 155 |
| Level from 0.50 m | 90.7% | 9 of 206 | 19 of 49 | 145 of 155 |
| **Level from 0.55 m** | **91.5%** | **2 of 206** | **11 of 49** | **133 of 155** |
| Level from 0.60 m | 89.3% | 0 of 206 | 7 of 49 | 118 of 155 |

Picking the level on half of the months and scoring it on the other half gives 0.55 or 0.54 m,
right on 90 to 92% of days. The first proposal (0.60 m) was the more cautious choice, not the more
accurate one. The two dry days 0.55 m opens, 23 Sep and 6 Oct 2026, are each the day before the
school lists 60 cm.

## Real days, before and after

Engine runs, 75 kg, 9 and 12 m, intermediate, full day:

| Day | School | Before | After |
|---|---|---|---|
| 17 Sep 2026 | dry | 100, Go, lagoon | 0, No go, tide too low |
| 20 Dec 2026 | dry | 97, Go, lagoon | 69, Worth a try, ocean side 11:00 to 13:00 (NE, cross-shore) |
| 26 Nov 2026 | 80 cm at 14:22 | not run | 100, Go, lagoon 13:00 to 16:00; other hours "tide too low" |

## Limits

- The table is the school's estimate, not a measurement. 50 cm as "enough water" is our choice.
- Past model levels, not forecasts made days ahead: those can differ a little.
- The history starts in November 2025, so this is about one year.
- The sand bar moves: run it again with the school's 2027 table.

## In the spot list

The lagoon is published in `tidalSides`, not in `sides`. App versions that don't know the rule
ignore it and keep the ocean side only, so they can't show the false Go. Exception: 1.4 (4), whose
own bundled list has the lagoon without the rule until it downloads a newer list.

## Rerun

`python3 docs/review/whe-579/compare.py DIR`, with the files its header describes. Sea levels:
`marine-api.open-meteo.com/v1/marine?latitude=28.12&longitude=-14.25&hourly=sea_level_height_msl&timezone=GMT`.
