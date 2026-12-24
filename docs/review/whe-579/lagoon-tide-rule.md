# Sotavento lagoon: tide rule proposal (WHE-579)

Status: proposal, 24 Dec 2026. Nothing is built; scoring rules need Ben's OK.

## The problem

The lagoon fills only around the full and new moon, not at every high tide. The school on the
beach, René Egli, publishes the dates, times and depths:
[2026 table](https://www.rene-egli.com/fileadmin/user_upload/lagunenzeiten/Lagunenzeiten-2026_en.pdf).

Real afternoons from today's engine (75 kg, 9 and 12 m, intermediate), all scored on the lagoon
side. The school lists no water on any of them:

| Day | Wind | App today | With the rule |
|---|---|---|---|
| 17 Sep 2026 | N 17 kn | 100, Go | lagoon closed |
| 18 Sep 2026 | N 14 kn | 100, Go | lagoon closed |
| 18 Oct 2026 | N 13 kn | 69, Worth a try | lagoon closed |
| 20 Dec 2026 | NNE 16 kn | 97, Go | lagoon closed |

"With the rule" is worked out from the sea levels, not from a run: the highest afternoon level on
those days was 0.22 m. The hour would then be scored on the ocean side, where these winds are
offshore or side-offshore.

## The rule

1. A tide rule can belong to one side of a spot. The ocean side is unaffected.
2. The lagoon side counts only in hours when the forecast sea level is at least **0.60 m** above
   mean sea level. Other hours score 0 on that side, with the reason "tide too low".
3. No tide data: the lagoon side stays closed.

The existing "around high tide" rule doesn't work here. It compares each hour with that day's own
high and low water, so it also opens on weak tides that never reach the lagoon.

## How it was checked

Open-Meteo sea level (what the app uses) against the school's table, 1 Jan to 23 Dec 2026. A day
"opens" when two hours in a row between 10:00 and 19:00 pass. "Good" = the school lists 50 cm or
more at the deepest points.

| Rule | Opens on dry days | Keeps good days |
|---|---|---|
| Existing "around high tide" | 155 of 178 | 142 of 142 |
| At least 0.50 m | 9 of 178 | 137 of 142 |
| At least 0.55 m | 2 of 178 | 125 of 142 |
| **At least 0.60 m** | **0 of 178** | **111 of 142** |

The level was picked on June to December, then checked on January to May. At 0.60 m it is open
about 3 hours on a good day.

## Limits

- The table is the school's estimate, not a measurement. 50 cm as "enough water" is our choice.
- 2026 only. The sea levels are past model data; a forecast several days out can differ a little.
- 0.60 m still opens on 7 of 37 days listed under 50 cm.
- The sand bar moves: compare again with the school's 2027 table.
- Apps without the new engine ignore the rule. Any spot list with the lagoon side shows the false
  Go in those versions, including 1.4 (4). The list published on 23 Dec (942 spots) doesn't have
  the lagoon side yet.

## Rerun

The two scripts next to this file read sea levels saved in `/tmp/whe579/` from
`marine-api.open-meteo.com/v1/marine` (`latitude=28.12&longitude=-14.25&hourly=sea_level_height_msl`):
`sea.json` for 1 Jun to 24 Dec, `sea1.json` for 1 Jan to 1 Jun, both in GMT.
