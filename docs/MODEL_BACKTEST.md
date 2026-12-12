# Which forecast model predicts the real wind best? (WHE-58, WHE-61, WHE-72, WHE-78, WHE-81, WHE-84, WHE-86, WHE-80, WHE-88, WHE-87, WHE-79, WHE-218, WHE-239, WHE-241, WHE-256)

27 Oct 2026. The question: should the app keep Open-Meteo's "best match" model on the offshore
grid cell, or use another model, a mix, or the beach cell?

## Forecast models outside Europe: the US, Brazil, Australia (WHE-256, 3 Dec): keep today's mix

**In plain words.** The worry was that outside Europe the app quietly falls back to two models
with an untested chance badge. I replayed 15 Aug → 30 Nov at 23 spots (11 US, 5 Brazil, 7
Australia, hand-placed for this study) against 29 official stations, with forecasts made 0–5 days
ahead, 11 models and 5 mixes.
- **Météo-France doesn't drop out abroad (measured).** It switches to its world model (ARPEGE
  World, 25 km). In the US the GFS part is NOAA's 3 km HRRR model for the first 2 days. So the
  app still blends three models everywhere.
- **No other mix wins (measured, 26 trusted pairs, days 1–3).** Dropping Météo-France, or adding
  the ECMWF AI model, ICON or the UK Met Office model, all score the same as today's mix within
  the noise: kite-day score (CSI) 0.65–0.66, ±0.01.
- **Region by region it pulls both ways.** Without Météo-France, Brazil and Australia get a bit
  better (+0.03 CSI each, intervals clear of zero), and the US gets a bit worse (−0.02). On its
  own the world model is the weakest one in Brazil (+2.6 kn too high) and Australia (−3.1 kn too
  low), but averaging with the other two hides most of that.
- **The chance badge holds abroad (measured).** At trusted stations a Go came true 87–88 % of the
  time in the US, 92–95 % in Brazil and 93–96 % in Australia on days 0–3, against 84–85 % in Europe.
  It errs on the safe side: in Australia it catches only about a third of kite days, because the
  mix reads 1.6 kn low there.
- **Bad stations were the first trap (measured).** The two Outer Banks airports read about half
  the wind. On 17 Oct they had 10–19 kn while Duck pier and the Hatteras Coast Guard station
  measured 25–36 kn and the forecast said 33. With them, the US Go looked like 78 %. Without
  them it's 87–88 %.

**Decided (Ben, 3 Dec): option 1, keep today's mix everywhere.** Recommendation was: change nothing for the US, Brazil or Australia launch. It keeps one model set
everywhere, as you asked, and nothing beats it beyond the noise.

### Options

1. **Keep today's mix and chance numbers everywhere (recommended).** Tie with every alternative.
   The Go promise holds in all three regions.
2. Drop Météo-France where it's only its 25 km world model, i.e. outside its Europe models. Brazil
   and Australia +0.03 CSI, US −0.02, pooled +0.01 (−0.00…+0.02): a tie. It would also need a
   model rule keyed on coverage in KiteCore.
3. Add the ECMWF AI model (AIFS) as a fourth model. Brazil +0.05, Australia +0.02, US 0.00:
   promising, but it isn't tested in Europe yet. Worth its own card after launch.

### Results, trusted stations, days 1–3 (same spot-days for every mix)

| Mix | Bias (kn) | Mean abs error | Go days caught | False gos | CSI | CSI vs today (95 %) |
|---|---|---|---|---|---|---|
| Today: MF + ECMWF + GFS | −0.3 | 2.9 | 78 % | 20 % | 0.65 | – |
| ECMWF + GFS | +0.2 | 2.9 | 81 % | 22 % | 0.66 | +0.01 (−0.00…+0.02) |
| ECMWF + GFS + AIFS | −0.6 | 2.7 | 77 % | 18 % | 0.66 | +0.01 (+0.00…+0.02) |
| ECMWF + GFS + ICON | −0.5 | 2.8 | 76 % | 18 % | 0.65 | +0.00 (−0.01…+0.01) |
| ECMWF + GFS + UKMO | −0.2 | 2.9 | 78 % | 20 % | 0.65 | −0.00 (−0.01…+0.01) |

Per region, without Météo-France: US −0.02 (−0.03…−0.00), Brazil +0.03 (+0.01…+0.06),
Australia +0.03 (+0.01…+0.05). Today and days 4–5 tell the same story. From day 4 the app
already drops Météo-France, so there today's mix *is* ECMWF + GFS.

**Chance badge, trusted stations, shipped numbers (Go came true, 95 %):** US 88 % (84–91) days
0–1, 87 % (83–90) days 2–3; Brazil 95 % / 92 %; Australia 96 % / 93 %. Kite days caught by a
Go: US 52–58 %, Brazil 72–74 %, Australia 34–36 %.

**Places worth knowing (measured, app mix, days 1–3):**
- Melbourne reads 4 kn low at both the St Kilda harbour station and Fawkner Beacon out in the bay.
- Adelaide (−2.9 kn) and Garden Island off Perth (−3.1) also read low.
- Perth City Beach (Swanbourne, 2 km) reads +1.9 kn high, and the forecast catches 98 % of kite days there.
- Cumbuco: 0.0 kn bias, CSI 0.98 (trade winds, easy).
- Maui and Oahu: CSI 0.74–0.85.

The full tables are in [whe256 results](tools/backtest/results/whe256.md).

### What could make this wrong

- **Brazil is judged on airports only**, 5–28 km from the beaches. Brazil's station service
  didn't answer, and its coastal station reports come only twice a day. Cumbuco's station is 28 km
  away. A satellite check like Morocco's (WHE-241) would firm this up.
- **US NBM looks best at sheltered airports because it's tuned on those very airports.** That's a
  circular check. At water-side stations it was worse (CSI 0.37 vs 0.64), so I left it out.
- **Three doubtful stations are left out of "trusted"** (two Outer Banks airports and Fort Point
  under the Golden Gate Bridge, where August afternoons average 11 kn). Including them lowers the
  US Go to 78–79 % but changes no ranking between mixes.
- **One season only:** northern autumn and southern spring. Brazil's windy season and Perth's
  sea-breeze season are in; Hawaii's summer trades and Crissy Field's summer are only partly in.
- **The spot positions are mine, not the catalogue's.** When these countries are added, the
  pipeline will place the spots from OpenStreetMap, which can shift the grid cells.
- Three spots had no usable data (Jericoacoara and Búzios airports, Redcliffe station) and were dropped.

### Reproduce

```sh
python3 tools/backtest/whe256.py --fetch          # ~1,100 Open-Meteo archive requests + stations
BACKTEST_OFFLINE=1 python3 tools/backtest/whe256.py > tools/backtest/results/whe256.md
```

## Go in Morocco, judged by satellite wind over the sea (WHE-241, 30 Nov): the airports were the problem, change nothing

**In plain words.** WHE-239 said a Go in Morocco came true only 65–74 % of the time, against
85 % in Spain and France. That figure leaned on two airports. I swapped them for wind that
satellites measure over the sea itself (Metop ASCAT, open Copernicus data, the same yardstick in
every country) and compared Morocco, the Canaries and Spain/France side by side.
- **The airports were wrong in opposite directions (measured).** At the same moment, Dakhla
  airport read 3.6 kn *more* than the sea and Essaouira airport 3.5 kn *less*. The app's forecast
  for the spot matched the sea at both (+0.1 and 0.0 kn). So the 65–74 % says more about the
  airports than the forecast.
- **At the spots, Morocco is as good as Europe, within the noise.** When the app's forecast for a
  Moroccan spot said 15 kn or more, the sea nearby had 12 kn or more 88 % of the time
  (Spain/France 94 %; difference −6 points, interval −15…+2: a tie). The forecast's level matches
  the sea (−0.1 kn).
- **Over open sea, the models do run a little hot off Morocco (measured, partly explained).**
  Read at the satellite's own point 20–25 km out, they are 1.5 kn above the measurement (Spain/France
  −0.1, Canaries +0.6), and a "15 kn" there comes true 87 % of the time against 95–97 %. Part of this
  is the satellite itself, I think: over Morocco's cold upwelling water it reads a few tenths of a
  m/s low.

**Your rule holds: one model set everywhere, and there's nothing Morocco-specific to fix.** A
universal "stricter Go where the forecast is coarse" would hurt the Canaries most. They are just as
far outside Météo-France's 1.3 km model, yet a Go there comes true 97–99 % of the time.

**Recommendation.**
1. **Change nothing (recommended).** Go stays as it is in Morocco. Don't use airport-only
   numbers for Go reliability again: in the report, Morocco's abroad line now points here.
2. Lower Go in Morocco only. That's a country switch you ruled out, and the at-spot numbers don't
   justify it.
3. A stricter Go everywhere outside AROME. It would cost the Canaries real Go days to buy about
   5 points in Morocco.

### Evidence

Period 8 Aug – 16 Nov 2026 (same as WHE-239), 27 spots: 10 in Morocco, 4 in the Canaries, 13 in
Spain/France. Truth: Copernicus Marine L3 scatterometer wind (stress-equivalent 10 m), nearest sea
cell that passed quality control. Forecast: the app's mix (Météo-France seamless beach cell to day
3, ECMWF 9 km and GFS sea cells), Open-Meteo Previous Runs, interpolated to the pass minute. Hit
rates: 90 % intervals, bootstrapped by date. Scripts `tools/backtest/ascat.py` and
`tools/backtest/whe241.py`, full output in `tools/backtest/results/whe241.md`.

Metop ASCAT, 12.5 km grid, passes about 10 UTC, days ahead 1–3:

| Region | passes (dates) | sea point, median km out | App forecast at spot − sea (kn) | Forecast ≥ 15 → sea ≥ 12 | Models at sea point − sea | Same, models at sea point |
|---|---|---|---|---|---|---|
| Morocco | 1,921 (101) | 25 | −0.1 (−0.4…+0.4) | 88 % (79…95) | +1.5 | 87 % (81…92) |
| Canaries | 747 (81) | 19 | −2.0 | 99 % (97…100) | +0.6 | 97 % (95…99) |
| Spain/France | 2,462 (100) | 22 | −2.9 | 94 % (90…97) | −0.1 | 95 % (92…97) |

HY-2C (25 km grid, any hour, so afternoons too, but 60–75 km out) tells the same story: models
at the sea point read +1.3 kn off Morocco, +0.2 Canaries, +0.3 Spain/France, and the forecast at
the spot is level with the sea in Morocco (+0.2).

Why the "forecast at spot − sea" column isn't a skill score: near the beach the wind really is
weaker than 20 km out, and the app reads beach cells. Europe's −2.9 kn is mostly that. Morocco's
trade wind loses less on the way in (or the models put less loss in). The models-at-sea-point
columns compare like with like.

Airports against the sea at the same Metop pass (day 1): Dakhla GMMH (70 passes) +3.6 kn,
Essaouira GMMI (47) −3.5 kn. Forecast minus sea at those spots: +0.1 and 0.0.

Per spot: Tangier Cap Spartel is the outlier (forecast at spot 3.7 kn under the sea, models at
the sea point −1.1 kn, only 45 passes). The Strait funnels the wind and the models underplay it,
as at Tarifa (−5.3 kn at the spot).

### Three passes, by hand

- **Sidi Kaouki, 25 Oct 10:54 UTC:** spot forecast 11.1 kn, sea 19.6, models at the sea point
  19.1. The models had the sea right, and the beach cell reads much lighter. A rider would have
  had more than the app showed.
- **Dakhla, 18 Sep 10:22 UTC:** all four Dakhla spots forecast 15–16 kn, sea 4.7–6.6, models at
  the sea point 13–15. A real miss by every model. It counts four times because the four spots
  share almost the same sea point.
- **Essaouira:** over the period the airport reads 3.5 kn below the sea, the main reason WHE-239
  found "forecast too high" there.

### What could make this wrong

- **Morning only, for the sharp data.** Metop passes at about 10–11 local time. Moroccan
  afternoons (thermal boost) are only covered by HY-2C, which is coarser and further out.
- **20–25 km out is not the beach.** The satellite can't see the last stretch, which is where
  Dakhla's lagoon and Essaouira's bay change the wind. The lagoon spots are measured on the ocean
  side of the peninsula.
- **The satellite's own bias.** Stress-equivalent wind runs low in stable air over cold water
  (Morocco, and less so the Canaries), which inflates "models too high" there by an amount I can't
  measure here.
- **A proxy, not the app's Go.** "Forecast ≥ 15 → sea ≥ 12 at one moment" stands in for the
  chance badge and the best 2 h window. It's fair across regions, but it isn't the WHE-239 metric.
- **Few independent cases.** The four Dakhla spots share sea points, and 100 days give one
  season (late summer to autumn), without spring.

## One model set for the wind shown and the wind check (WHE-239, 19 Nov): switch, it's a tie

**In plain words.** The wind on a spot card is the average of Météo-France, ECMWF and GFS
(WHE-87). The check that decides whether wind is "likely" (and so whether a Go is possible) still
compared four other readings: best match, Météo-France, ICON and ECMWF 25 km. I re-tuned the
check on the forecast's own three models and scored it on weeks the tuning never saw.
**Result: a tie with today's check.** A Go still comes true 84–85 % of the time from today to
+3 days, and it catches as many kite days, within the noise (−3 to +2 points). From +4 days
fewer real kite days end up capped at Long shot (40 % instead of 45 %). Outside Spain and France
the check stays as reliable in the Netherlands and Greece, but it catches about 10 points fewer
kite days on day 1. In Morocco both the old and the new check fail: a Go comes true only 65–74 %
of the time there.

Something I didn't expect: in France "best match" *is* Météo-France's AROME (identical numbers),
so the old check counted Météo-France twice and called it agreement. The new set has three
really independent models.

**Decision: Ben said go (19 Nov), option 1 built on atlas/t/whe-239.**

**Recommendation.**
1. **Switch the check to the forecast's three models, with the new cut-offs (recommended).** It's
   one story on screen (the model band Product is building can't contradict the badge). It ties
   at home and costs about 10 points of day-1 kite days abroad, while Go reliability holds.
2. Keep today's check. It catches a bit more abroad on day 1, but the badge and the chart then
   come from different models, and the band will show it.

What changes for riders with option 1: the same share of Gos come true. About 1 spot-day in 10 (242 of 2,474)
changes outlook at +1 day. More "Long shot" calls become "Worth a try" when GFS or ECMWF is
windier than the old models, and fewer Gos come from AROME counted twice.

### Day 4 and later: two models left

From +4 the forecast and the check use only ECMWF and GFS. Their spread still means something:
the error of their mean grows from 2.5 to 4.0 kn between the third of days where they agree
most and the third where they agree least (correlation +0.23, against +0.33 with three models
at +3). That's weaker but real. Using the spread as it is, ignoring it, or widening it (sample
spread) all leave the same 40 % of kite days under "unlikely" at +4 (43 % at +5), so the
**proposed rule is no special rule**: same formula, numbers fitted for +4 and +5. No cut-off
reaches 85 % at +4 with two models, which backs Ben's "no Go beyond +3" (`GoPolicy`). The
Go cut-off there (0.80) only decides when the "too far ahead to promise" note appears.

### Evidence

`tools/backtest/whe239.py`, results [`tools/backtest/results/whe239.md`](../tools/backtest/results/whe239.md).
8 Aug – 16 Nov 2026 (101 dates: summer sea breezes and autumn fronts). Truth: WHE-84's trusted
set (France and southern Spain shore masts brought to 10 m, POEM near-shore buoy; 25
station-spot pairs). Catalan Meteocat masts are left out (they read about half, WHE-84). Event = two hours in a row at 12–28 kn
from a usable direction, 07–17 UTC. Forecasts from Previous Runs (day N = the run N days before).
Each setup is re-tuned per day ahead with the WHE-84 method: bias and error fitted on the Brier score, Go cut-off =
lowest chance at which ≥ 85 % came true. Scores are on unseen weeks: odd ISO weeks use numbers
fitted on even weeks, and the other way round. Intervals: 95 %, bootstrap over whole dates.

| Day ahead | Setup | Go shown | Go came true | Kite days caught by Go | Kite days left in "unlikely" | Brier skill |
|---|---|---|---|---|---|---|
| 0 | today's check | 441 | 84 % (80–88) | 60 % | 19 % | +0.56 |
| 0 | new | 428 | 85 % (82–88) | 59 % | 22 % | +0.53 |
| 1 | today's check | 372 | 83 % (79–87) | 50 % | 23 % | +0.49 |
| 1 | new | 347 | 84 % (80–88) | 47 % | 24 % | +0.48 |
| 2 | today's check | 350 | 84 % (78–90) | 48 % | 30 % | +0.47 |
| 2 | new | 357 | 85 % (79–90) | 50 % | 28 % | +0.46 |
| 3 | today's check | 233 | 88 % (84–91) | 34 % | 31 % | +0.42 |
| 3 | new | 260 | 84 % (78–89) | 36 % | 34 % | +0.41 |
| 4 | today's check | (held back) | | | 45 % | +0.34 |
| 4 | new | (held back) | | | 40 % | +0.32 |
| 5 | today's check | (held back) | | | 47 % | +0.27 |
| 5 | new | (held back) | | | 43 % | +0.28 |

New minus today's check, 95 % interval: kite days caught by Go −1 (−4…+1), −3 (−6…0), +1 (−1…+4),
+2 (−2…+6) points at days 0–3, all inside the noise. Brier skill is −0.025 (−0.041…−0.008) at
day 0: a real but small loss in how well the percentages are calibrated. At days 1–3 the Brier
difference is inside the noise. At +4/+5, kite days left in "unlikely" go −6 (−9…−3) and −4 (−7…−2) points. Against the old models
re-tuned the same way (the fair method comparison), the new set catches +2/+5/+3 points more
kite days at days 0–2 and −6 (−9…−2) at day 3. Today's day-3 cut-off is shy (88 %).

Level of the models' mean on the best 2 h, days 0–3: new **+0.0 kn** bias, old −0.8 kn, mean abs
error 2.5 kn for both. GFS on its sea cell reads +0.8 kn and ICON's beach cell −1.8 kn.

**Abroad (not used for tuning).** Stations: KNMI coast and lake masts (8, 10 m, 0.6–5 km from
the spot) in the Netherlands, airport METARs at Paros, Karpathos, Rhodes and Naxos in Greece, and Dakhla and Essaouira in Morocco.

| Country | Forecast mix: bias, MAE (kn) | Mix CSI on go days (d1–3) | Best match sea CSI (before WHE-87) | Check, Go came true (old → new, d0–3) | Day-1 kite days caught (old → new) |
|---|---|---|---|---|---|
| Netherlands (2,400 spot-days) | −0.4, 2.7 | 0.68 | 0.68 | 85–90 % → 84–90 % | 80 → 68 % (−18…−7) |
| Greece (900) | −0.4, 2.2 | **0.76** | 0.63 | 93–95 % → 92–94 % | 58 → 49 % (−15…−5) |
| Morocco (543) | +1.9, 4.5 | 0.56 | 0.57 | 69–74 % → 65–70 % | 64 → 52 % (−19…−4) |

The forecast mix itself holds up abroad: a tie in the Netherlands, clearly better in Greece.
Morocco is poor for every model, but the truth there is weak: both airports are inland of the kite
beaches, and Dakhla's lagoon wind isn't the city's. WHE-241 checked it against satellite wind over the sea: the airports err by ±3.5 kn in opposite directions, and Morocco ties with Europe ([WHE-241](#go-in-morocco-judged-by-satellite-wind-over-the-sea-whe-241-30-nov-the-airports-were-the-problem-change-nothing)). On days 0, 2 and 3 the abroad differences are inside
the noise, except Morocco at +3 (−19…−5).

### Three days, by hand (day-ahead forecast)

- **Hyères, 1 Sep:** today's check said Go (87 %): best match and Météo-France both said 21.9 kn,
  one model counted twice. The new check said 68 % (Worth a try). Measured best 2 h: 12.0 kn, not
  a kite day. New right.
- **Almería, 27 Aug:** old 59 % (Worth a try), new 87 % (Go): ECMWF and GFS both 19–28 kn.
  Measured 14.6 kn, kite day. New right.
- **Rota, 10 Nov:** old Go (89 %), new 45 %: GFS's sea cell had the wind offshore at the beach
  (counts 0). Measured 16.5 kn, kite day. New wrong: the WHE-218 direction problem, now in the check too.
- Day 1 overall: 73 old Gos became Worth a try or Long shot (50 had wind), and 28 new Gos appeared (20 had wind).

### What could make this wrong

- **One autumn, two countries.** The tuning saw 101 dates in France and southern Spain only. The
  abroad check is small (14 stations, ~100 dates) and partly airports. Re-check in spring.
- **The day-1 loss abroad is real** (intervals exclude 0 in all three countries), but home data
  says day 1 is a tie. I didn't re-tune on abroad data: that would be fitting the test.
- **GFS's sea cell direction** sometimes reads offshore when the beach is onshore (Rota). Rare,
  but it removes a model from the check on that day. It's the same issue as WHE-218.
- **Day 4+:** the old check couldn't be replayed as shipped (no Météo-France archive past day 3),
  so "today's check" there is its three other models.
- **Cut-offs zigzag** by day (0.69, 0.77, 0.68, 0.80): that's noise in the fit (even/odd halves
  differ by up to 14 points). Pooling days 1–2 into one cut-off (0.74) changes nothing that matters.

## When the models blow opposite ways (WHE-218, 17 Nov): score the worse direction

**In plain words.** The app mixes three models (Météo-France, ECMWF, GFS) by averaging their
wind arrows. When one says onshore and another offshore, the average points somewhere neither
forecasts, and the offshore safety rule runs on that made-up direction (Berck, 22 Nov: 15 kn
ESE offshore + 21 kn WNW became "18 kn W onshore"). Measured against stations, those hours are
risky: the made-up "kiteable" hour was really offshore **1 time in 5** (19 %), five times the
usual rate (3.5 %), and really kiteable only 1 time in 4. It's rare (0.1–0.2 % of hours), so
fixing it costs riders almost nothing: go-day scores don't move (a tie at every day ahead).

**Recommendation (needs your OK, it's a safety rule):** when two models that each forecast
8 kn or more are over 90° apart, score the hour on each model's direction and keep the worse,
and say "models disagree on direction". Engine side is built (commit d844494); the scoring
change is a few lines in `Scoring.swift`, waiting for you.

**Method.** `tools/backtest/whe218.py`, results `tools/backtest/results/whe218.md`.
8 Aug – 15 Nov 2026 (100 dates, summer thermals and autumn fronts), 27 trusted sites (WHE-72
masts in France and southern Spain + the POEM buoy; Catalan Meteocat masts left out, WHE-84),
07–17 UTC, day ahead 0–5 from Previous Runs, the app's mix exactly (MF beach cell to day 3,
ECMWF 9 km and GFS sea cells). Kiteable hour = 12–28 kn, under 120° off the sea-facing side.
Go day = two kiteable hours in a row. Intervals: 95 %, bootstrap over whole dates.

| Day ahead | Hours flagged (> 90° apart) | Mix says kiteable, a model says offshore | Of those, measured offshore | Measured kiteable |
|---|---|---|---|---|
| 0 | 0.5 % | 27 h | 41 % | 7 % |
| 1 | 0.7 % | 31 h | 23 % | 19 % |
| 2 | 0.9 % | 32 h | 13 % | 34 % |
| 3 | 1.3 % | 62 h | 16 % | 39 % |
| 4 | 1.0 % | 30 h | 23 % | 17 % |
| 5 | 1.4 % | 49 h | 10 % | 18 % |
| all | | 231 h | **19 %** (44 h) | 25 % (57 h) |

Rules tried on flagged hours: **worse direction** (any strong model offshore → offshore),
**vector speed** (opposite winds cancel), **drop** (never kiteable). Over all 175k site-hours,
worse direction removes 174 false "kiteable" hours (44 of them measured offshore, −3.4 %) and
loses 57 good ones (−0.3 %). Go days, CSI change vs today:

| Day ahead | Today CSI | Worse direction | Vector speed | Drop |
|---|---|---|---|---|
| 0 | 65.8 | +0.2 [+0.0, +0.5] | +0.2 [+0.0, +0.4] | +0.3 [+0.1, +0.6] |
| 1 | 63.0 | +0.2 [−0.2, +0.6] | +0.1 [−0.2, +0.5] | +0.1 [−0.3, +0.6] |
| 2 | 58.3 | +0.0 [−0.4, +0.4] | +0.0 [−0.3, +0.4] | −0.1 [−0.5, +0.3] |
| 3 | 54.1 | −0.0 [−0.5, +0.4] | −0.1 [−0.7, +0.5] | −0.1 [−0.7, +0.6] |
| 4 | 50.0 | +0.2 [+0.0, +0.4] | +0.3 [+0.0, +0.6] | +0.2 [−0.1, +0.5] |
| 5 | 48.7 | −0.1 [−0.7, +0.3] | −0.0 [−0.8, +0.7] | −0.0 [−0.8, +0.7] |

All three are ties on go days. I pick "worse direction": it only touches hours where a model
really says offshore, keeps flagged hours where every model is onshore-ish, and matches the
app's rule that one model's storm counts as a storm.

**Concrete days.**
- Carnon, 4 Nov, today's forecast: MF 18 kn N, ECMWF 13 kn NNE (both offshore on a
  south-facing beach), GFS 31 kn SE. Mix = kiteable. Measured: 14 kn N, offshore. Worse
  direction scores it 0: right.
- Tarifa, 11 Nov, days 0–2: GFS 20–30 kn SSW, MF/ECMWF 8–14 kn E/ESE (levante, offshore at
  Balneario). Mix = kiteable. Measured: 10–14 kn E/ESE. Worse direction: right.
- The cost: Gouville, 10 and 16 Aug, day 3: two models said 11–14 kn NW (onshore), the third
  12–15 kn NE (offshore). Measured 11–16 kn NW: kiteable, and worse direction blanks it. That's
  the kind of hour in the 57 lost.
- Hyères L'Almanarre, 5 Sep, days 0–1: MF 12–14 kn E (offshore), ECMWF/GFS 11–20 kn W. Measured
  14–15 kn E: the lone model was right. Worse direction: right.

**What could make this wrong.**
- Small numbers: 231 risky hours, 44 measured offshore, clustered on few days (Carnon, Tarifa,
  Almería, Grau-du-Roi, the Channel on 21–23 Oct). It shows the direction of the effect, not a
  precise rate. Most flagged hours are light, changing winds (sea-breeze onset, fronts passing).
- Stations sit on land: a land mast can read "offshore" in a light land breeze while the water
  is calmer. That inflates the "measured offshore" share a bit; it doesn't create the tie.
- From day 4 only ECMWF and GFS remain, so a disagreement is a coin flip between two models.
  Worse direction is then the only safe reading.
- The Berck case itself (22 Nov) is in the future and not in the sample.
- GFS is the outlier in most examples. If GFS were dropped from the mix this would happen less,
  but that's a different question (WHE-87 found the three-model mix best).

**Proposed scoring change (not made: `Scoring.swift` is yours to approve).** In
`score(_ w: HourlyWind, side: SpotSide)`: if `w.modelsDisagreeOnDirection`, score a copy of the
hour with each of `w.modelDirectionsDeg` as its direction, plus the blended one, keep the lowest
score, and add the flag "models disagree on direction". The app would then show that reason on
the hour instead of a clean onshore wind.

## Easterlies on the Tarragona coast (WHE-79, 5 Nov): today's app already fixes most of it, ship nothing

Question: on 4 and 31 Oct the Torredembarra beach mast measured 13–14 kn of easterly while the beach
cells said 6–9, so every setup said no go (WHE-63). Is the easterly under-forecast there, or is the
beach cell too sheltered? Full output: [whe79 results](tools/backtest/results/whe79.md).
Script: `tools/backtest/whe79.py`.

### In plain words

- **The easterly itself is forecast right.** At the Tarragona buoy (open sea) every model reads
  the easterly within 4 % of what was measured (51 days, Jan–Oct). The shortfall only appears at the beach.
- **The culprit in WHE-63 was the ICON (= best match here) beach cell.** It sits 5–6 km inland at all
  three spots and reads 3.2 kn low on easterly days (95 % interval −3.8…−2.5), catching 6 of 28
  measured easterly go days. That was the setup under test on 4 and 31 Oct; the app no longer uses it.
- **Today's app (WHE-87 mix) is close on easterlies**: −0.5 kn on the same-day run (−0.9…0.0), 17 of
  28 easterly go days caught, no false go. Most misses are near the line: forecast 10.6–12.4 kn
  against 12.7–14.4 measured. Day ahead: 4 Oct now caught (14.6 kn, go), 31 Oct still missed (10.9 vs 13.6).
- **Reading more of the sea cell would catch more easterlies but costs elsewhere**: ECMWF and GFS sea
  cells catch 21–24 of 28 easterly go days, but read +2 kn too high on garbí days and give 40+ false go
  over the year. Over all 305 days the app's score (CSI 0.43) ties the best alternatives; nothing is
  clearly better.
- **The Torredembarra mast is unusually open to the east**: on the same easterly days Tarragona and
  Cunit masts read 0.62–0.73 of the forecast, Torredembarra 1.11. A fix tuned to this one mast would
  be tuned to its exposure, not to the water.

### Results (Torredembarra mast as truth, 2 Jan – 4 Nov 2026, best 2 h between 07 and 17 UTC)

55 easterly days (mast mean direction 45–135°, ≥ 6 kn), 28 measured go (2 h at 12–28 kn).

| Source (cell) | Where the cell is | Easterly error, same day [95 %] | Easterly go caught / false | All days CSI, same day [95 %] |
|---|---|---|---|---|
| ICON = best match, beach cell | 5.3 km from pin, inland | −3.1 [−3.7, −2.5] | 6/28, 0 | 0.18 [0.07, 0.32] |
| AROME HD, beach cell | 0.4 km | −0.3 [−0.9, +0.3] | 20/28, 3 | 0.42 [0.29, 0.55] |
| MF seamless, beach cell | 0.4 km | −1.3 [−1.7, −0.8] | 14/28, 1 | 0.37 [0.23, 0.52] |
| ECMWF 9 km, sea cell | 6 km out | +0.8 [+0.3, +1.3] | 24/28, 6 | 0.41 [0.30, 0.52] |
| GFS, sea cell | 9 km out | +0.5 [−0.2, +1.3] | 21/28, 5 | 0.36 [0.26, 0.47] |
| best match, sea cell | 4.5 km out | −1.5 [−2.1, −0.9] | 14/28, 0 | 0.43 [0.29, 0.59] |
| **Today's app** (MF beach + ECMWF sea + GFS sea) | mix | −0.5 [−0.9, 0.0] | 17/28, 0 | 0.43 [0.30, 0.56] |

Day ahead the picture is the same for ICON, ECMWF and GFS (full year). MF/AROME only have day-ahead
runs from 8 Aug (13 easterly days, 6 go): too few to judge the app's day-ahead score here.
Garbí (41 days, 7 go): ECMWF sea +2.0 kn day ahead, 14 false go; the app +0.3.

### Real days (sanity check)

- **4 Oct**, mast 14.4 kn at 90°: app day ahead 14.6 go (hit); ICON beach 8.1, AROME beach 10.2.
- **31 Oct**, mast 13.6 kn at 89°: app 10.9 day ahead, 11.7 same day (miss); ECMWF sea 12.8–13.1 go.
- **3–6 Mar**, levante storm 16–19 kn: every source said go, the sea cells 20–27 kn (too high).

### What could make this wrong

- **One mast.** No other official mast on this beach; its exposure (open to the east and, I think, sheltered from the
  south-west by the town) decides the direction pattern. Dropping it leaves no truth at these spots.
- **The water may be windier than the mast**: buoy 10.9 vs mast 9.0 kn mean on easterly days. If riders
  get more than the mast, the app is a little more too light than shown here.
- **The buoy is 40 km out** and measures at 3 m (brought to 10 m): it says the open sea is right, not the
  first kilometre.
- **Same-day runs** for the app's full-year numbers; riders plan a day ahead.
- One year, 28 easterly go days: a 1–2 kn shift is the smallest difference this can see.

### Recommendation (Ben, 6 Nov: ship nothing)

1. Ship nothing: today's mix already reads easterlies about right here, and every way to catch more
   of them adds false go on garbí days. (recommended)
2. Read the beach cell's AROME HD instead of MF seamless on day 0–1: +1 kn on easterlies, but 17 false
   go over the year against 5; a tie on CSI. Not worth a global change.
3. For WHE-71 (confidence badge): the chance badge still reads ICON on its beach cell, 5 km inland here
   and 3 kn low on easterlies; that makes the models "disagree" and the badge too cautious on good days.
   Note for Spot improvement: Creixell's note says "west of Torredembarra"; it is east.

## Built: no Go beyond +3 days, same rule everywhere (WHE-88, 2 Nov)

**In plain words.** Your pick on WHE-81, built on Product's WHE-82 grade levels. The agreement rule
(cut-offs tuned to 85 % in WHE-84) sets the grade at every day ahead. At **+4 and +5 days** a Go is
held back to **Worth a try at best**, with the reason "too far ahead to promise" (WHE-81: a Go that
far out came true only 62–67 % in the Mediterranean and on open coast). Long shot and No go are
untouched; the chance number is kept. **No regional rule:** you asked that all the app's logic be
global (2 Nov), so Catalonia gets the same rule as everywhere else.

### What could make this wrong
- Catalonia is still unverified (WHE-84: its masts read half the forecast; only Barcelona's open
  port masts, WHE-86, check it: Go 98 % over 17 dates). A Catalan Go is shown without proof.
- Day 2–3 in southern Spain came true only 60–71 % in WHE-84 (8–17 Go days, too few to call), and
  the Canaries failed WHE-72: both still show Go.
- The Ebro mestral Go may be wrong (WHE-63: Illa de Buda 6–10 kn vs models 15–21).

## Which forecast for each day ahead, today to +5 (WHE-87, 2 Nov): one 3-model mix beats today's at every lead

**In plain words.** I tested every source Open-Meteo keeps past forecasts for, each on the beach
point and the sea point, for each day ahead from today to +5, against 32 trusted sites over 84 days
(8 Aug – 30 Oct: 19 French masts, 5 southern Spanish masts, 2 Canary masts, 3 buoys, Barcelona
airport and Port Bocana Sud; 2,618 spot-days, 788 measured go days per lead). One rule wins,
the same everywhere: **the mean of Météo-France seamless (beach point), ECMWF 9 km (sea point) and
GFS (sea point)**. Météo-France has no forecast past day 3, so from day 4 the rule falls back to
ECMWF 9 km + GFS by itself.
For riders (measured): on today and tomorrow it catches about 1 more go day in 10 (66 → 75 %,
65 → 73 %) **and** sends fewer people to a dead beach (false gos 23 → 20 %, 26 → 22 %). On days
2–3 it's a tie on go days, with a smaller best-2 h error. On days 4–5 it's slightly better (borderline).
It reads strong days as strong more often than today's source (it doesn't soften storms).

**What the app reads today is not what you think.** "Best match" is not "AROME, then ARPEGE"
everywhere. In the past forecasts it copies ICON-EU on 76–81 % of hours in Spain and at the buoys;
in France it's mostly something unnamed (ICON-D2/AROME blend). Live this afternoon it was Météo-France at
Sant Pere, ICON at Sète and none of the named models at Castelldefels. So today the app reads an
unnamed, place-dependent mix. Naming the models fixes that.

### Winner per day ahead (all 32 sites; Δ = mix minus today, 95 % interval over dates)

| Day ahead | Recommended source (exact Open-Meteo names) | Go days caught | False gos | CSI* gain | Best-2 h error | Bias today → mix |
|---|---|---|---|---|---|---|
| 0 (today) | `meteofrance_seamless` land + `ecmwf_ifs` sea + `gfs_seamless` sea | 66 → 75 % | 23 → 20 % | **+8 (+5…+11)** | 2.7 → 2.1 kn | −0.8 → −0.3 |
| +1 | same | 65 → 73 % | 26 → 22 % | **+7 (+4…+10)** | 3.1 → 2.4 kn | −0.7 → −0.5 |
| +2 | same | 64 → 64 % | 24 → 21 % | +1 (−3…+4) tie | 3.1 → 2.7 kn | −1.0 → −0.9 |
| +3 | same | 62 → 60 % | 27 → 24 % | −0 (−4…+3) tie | 3.3 → 2.8 kn | −1.1 → −1.0 |
| +4 | `ecmwf_ifs` sea + `gfs_seamless` sea (Météo-France has no forecast this far) | 54 → 58 % | 32 → 30 % | +3 (+0…+6) | 3.7 → 3.2 kn | −1.4 → −0.8 |
| +5 (Pro) | same | 55 → 60 % | 35 → 33 % | +4 (+1…+7) | 4.0 → 3.3 kn | −1.2 → −0.7 |

\*CSI = go days caught ÷ (caught + missed + false gos): one score that punishes missed days and dead
beaches equally. The error gain (best 2 h) is real at every lead (interval excludes 0).

Runners-up, for the record: Météo-France seamless on the beach point alone ties the mix on day 0
(CSI +8) but adds false gos from day 1; AROME HD/2.5 only exist to day 1 and only in AROME's domain
(79 % of spot-days); WHE-61 Option 1 (AROME HD + ICON beach, ECMWF 25 km sea) misses go days at
every lead (−5 to −11 points caught); every model on the beach point reads 1–3 kn low except
Météo-France; ECMWF 9 km beats ECMWF 25 km on error at every lead. Full tables:
[results/whe87.md](../tools/backtest/results/whe87.md).

### Per group (CSI / bias kn, today → mix) and robustness

| Day ahead | Barcelona (2 masts) | Canaries | France | South Spain | POEM near-shore buoy | Begur/Tarragona buoys |
|---|---|---|---|---|---|---|
| 0 | 19 → 42 | 72 → 75 | 56 → 67 | 33 → 41 | **53 → 32** | 69 → 80 |
| +1 | 14 → 28 | 67 → 79 | 55 → 62 | 26 → 48 | **54 → 39** | 73 → 74 |
| +2 | 22 → 20 | 67 → 74 | 57 → 57 | 22 → 41 | **48 → 29** | 67 → 69 |
| +3 | 18 → 16 | 70 → 74 | 53 → 53 | 19 → 32 | **45 → 24** | 65 → 64 |
| +4 | 18 → 10 | 63 → 74 | 44 → 49 | 16 → 32 | 33 → 23 | 56 → 52 |
| +5 | 9 → 9 | 61 → 68 | 44 → 49 | 18 → 33 | 34 → 30 | 60 → 55 |

- Without the 19 French masts: the mix still wins day 1 (CSI +6, +2…+11), day 0 borderline (+4, −1…+9), ties after.
- Without the Canaries and southern Spain: same picture as the full set (day 0 +9, day 1 +5, ties 2–3).
- Strong wind (131 spot-days measured ≥ 22 kn, mean 26.5 kn): the mix reads them at 24 kn on day 0 vs 22.6
  today; it reads ≥ 18 kn on 92 % of them vs 79 % (day 0), 76 % vs 63 % at day 4. Safer, not milder.
- [Checks](../tools/backtest/results/whe87_checks.md),
  [without France](../tools/backtest/results/whe87_no_france.md),
  [without the south](../tools/backtest/results/whe87_no_south.md).

### Real days (forecast the day before, best 2 h kn)

| Day | Where | Measured | Today | Mix |
|---|---|---|---|---|
| 26 Aug | Begur buoy | 18, go | 9 | 18, go |
| 1 Oct | Barcelona airport (Castelldefels) | 4 | 9 | 0 |
| 19 Oct | Port Bocana Sud (Barceloneta) | 23, go | 10 | 19, go |
| 27 Aug | Tarragona buoy | 19, go | 21, go | 13, go |
| 27 Oct | Begur buoy | 13 | 7 | 14, false go |

### What could make this wrong

- **Near-shore water (POEM, Roussillon) goes the other way**: there today's source is AROME HD and the
  mix loses badly (CSI 53 → 32 on day 0, reads 3 kn low). One buoy, two spots, 146 spot-days: too few to
  overturn 30 other sites, but it's the one place measured *on the water near a beach*, which is where
  riders are. WHE-62 saw the same. If you know a spot where AROME nails the thermal, that's this effect.
- **Part of the gain is cancellation**: GFS reads high (+0.1…+0.5 kn), ECMWF low (−0.7…−1.2). If one
  model is upgraded the mix shifts; re-run `whe87.py` after any big model change.
- **Day 0 is optimistic**: Previous Runs' day 0 is the latest run (0–6 h ahead); the app's morning look is similar.
- **Masts sit on land**: 21 of 32 sites are shore masts. The result survives dropping France, but the
  mix being slightly low at masts could still mean slightly low on water (buoys: −0.3…+0.0 kn at day 0–1).
- **One autumn**: 84 days, August–October, both thermal and synoptic days, no winter storms. Re-check in spring.
- Barcelona days 2–5 show no gain (157 spot-days, 50 go days: noisy).

### Cost in Open-Meteo calls

Today: 1 request per batch of up to 100 spots (best match, sea point, 6 variables). The mix needs 2
requests per batch (one per point: Météo-France on the beach point; ECMWF 9 km + GFS on the sea point),
like WHE-61 Option 1. Open-Meteo bills per location per request; it doesn't document whether 2 models in
one request count once or twice, so **estimated 2× to 3× today's calls**. New Worker cache keys (one-time
refill). From day 4 the beach-point request can be skipped.

### Recommendation

1. **Ship the mix as one rule for every day ahead (recommended)**: `meteofrance_seamless` on the beach
   point + `ecmwf_ifs` + `gfs_seamless` on the sea point, mean of what answers. Real gain today and
   tomorrow, never worse elsewhere on average, safer on strong days, and the app finally names its models.
   Cost 2–3× calls.
2. Same as 1 but `meteofrance_seamless` beach point alone for today and tomorrow: same day-0 score, more false gos on day 1, two rules instead of one.
3. Keep best match: cheapest, but it reads an unnamed, place-dependent model and misses ~1 go day in 10 at days 0–1.

Before building 1, a one-week live check on POEM-like near-beach spots (WHE-62 buoy) would be wise.

    python3 tools/backtest/whe87.py --fetch      # ~4k weighted Open-Meteo calls, once
    BACKTEST_OFFLINE=1 python3 tools/backtest/whe87.py > tools/backtest/results/whe87.md
    BACKTEST_OFFLINE=1 python3 tools/backtest/whe87_checks.py > tools/backtest/results/whe87_checks.md

## One correction learned from measurements, the same at every spot (WHE-80, 2 Nov): don't ship it

**In plain words.** I learned a correction from 28 trusted stations (18 French masts, 5 southern
Spanish, 2 Canary, the POEM buoy, the Begur and Tarragona buoys) and tested it on weeks it never
saw, at stations it never saw. That second part matters: most spots have no station of their own.
Barcelona airport and Port Bocana Sud were a test only, never used to learn.

Three ways to correct, all the same at every spot (by model, day ahead and wind direction vs the beach):
- **speed bands**: the textbook method (MOS). Add the usual miss for that forecast speed.
- **one factor**: multiply by measured ÷ forecast.
- **quantile map**: stretch the forecast so its spread matches the measured spread.

**What came out (measured, 12 weeks, Aug–Oct 2026):**
- On average the forecast is **already level** at these stations: −0.3 kn, day ahead 0–3. Each
  station is off by its own amount, from −3.7 kn (Gran Canaria) to +4.1 kn (Le Touquet). A
  correction that's the same at every spot can't fix that, because it doesn't know which station
  it's at.
- **Speed bands** cut the average error by only **0.05–0.4 kn** (2–10 %, not the 10–40 % hoped
  for). It does it by pulling every forecast toward the middle: calm hours get +2 to +4 kn,
  25 kn+ forecasts lose 3–5 kn. **Storms vanish**: hours measured 25 kn+ shown under 20 kn go
  from **28 % to 50 %** a day ahead, and from 49 % to 78 % at day 5. Real go days with a Go
  drop (378 → 355 a day ahead).
- **One factor** and **quantile map** keep the storms but make the average error **worse** (+0.1 kn).
- **The fair test for riders**: give each method its own Go cut-off, tuned so a Go comes true
  85 % of the time on other weeks. **No correction catches the most real go days** at every day
  ahead from 0 to 4. A day ahead: 403 of 732 with no correction, against 387 / 397 / 389 with a
  correction.
- **Barcelona test** (airport for Castelldefels, Bocana Sud for Barceloneta): speed bands shrink
  the 2.5 kn shortfall to 1.3 kn and the error 3.3 → 2.8 kn. But the gain is in light hours. On
  sea-breeze afternoons the forecast still reads 10 kn against 17–20 measured. Go still fires on
  0–3 of 50 real go days.

**For riders**: nothing would get better. With speed bands, strong and stormy days would look
milder than they are. That's a safety problem, so it rules them out on its own.

**What would work, and where:** a correction per station, learned from **its own** past misses,
beats every pooled method on everything (error 2.7 vs 3.0 kn a day ahead, 10 kn+ hours 3.6 vs
4.1, storms read under 20 kn 13 % vs 28 %). But it only exists where a trusted station sits
next to the spot (about 30 spots). It also learns the mast's own sheltering. A Catalan mast
would teach the spot to read half the wind (WHE-84). So it's a separate decision, not this card's.

**Recommendation**
1. Don't ship a pooled correction. Keep today's wind as the models give it (recommended).
2. Per-spot correction where an open, trusted station sits within ~5 km, learned only from
   coastal/airport/buoy stations Ben accepts. A new card, report first, then a choice.
3. Speed bands for light winds only (never lower a forecast). It lifts calm hours, which nobody
   rides, and does nothing for Go. Not worth it.

**What could make this wrong**
- 12 weeks of late summer and autumn, mostly France (18 of 28 stations). Winter storms and
  spring thermals aren't in it. The per-station biases might also shift by season.
- The truth stations are land masts brought to 10 m, not the water. Where the sea is windier
  (WHE-62: POEM reads 1–3 kn above every model), the right correction is up, and no mast can teach it.
- The Go cut-offs (WHE-82) were tuned on these same stations without a correction. The
  equal-reliability test re-tunes them per method to keep it fair. Its cut-offs are pooled over
  all stations, the scored one included, the same way for every method.
- Only best match is scored for the wind shown. Gusts weren't tested (the cached Previous Runs
  hold speed and direction only).

**Sanity check, a day ahead, measured / today / speed bands / own station (kn):**
- Tarifa, 20 Sep, levante, 12 UTC: 31 / 25 / 23 / 26. Speed bands make a storm milder.
- Castelldefels (airport), 14 Sep, sea breeze, 15 UTC: 19 / 10 / 11 / 12. No correction rescues it.
- Hyères Almanarre, 17 Sep, 14 UTC: 19 / 28 / 24 / 25. Here speed bands help: the forecast was too strong.
- Carro, 8 Oct, mistral, 16 UTC: 29 / 20 / 19 / 20.

Full tables (by area, day ahead, station; Go before and after): `tools/backtest/results/whe80.md`.
Script: `BACKTEST_OFFLINE=1 python3 tools/backtest/mos80.py` (cache only, ~1.5 min).

## Barcelona's open masts: Catalan forecasts read low, not high (WHE-86, 2 Nov)

**In plain words.** Catalonia's open harbour data (Puertos del Estado) has sea level only, no wind.
But the Llobregat delta has five official masts within 8 km, from two networks: Barcelona
airport (AEMET) and four Meteocat masts, two of them in the Port of Barcelona. The airport and
the Port's harbour-mouth mast (Bocana Sud) read the same wind (0.97 to 1.01). The sheltered
Meteocat masts read 0.6 to 0.7 of it. So WHE-84 was right that most Catalan masts read low, and
the cause is where they stand, not the sensors.

Measured against these two open masts, the forecast is **too light, not too strong**: about
**2.5 kn under on the best 2 h** (the airport afternoon averaged 11.7 kn, the 4 models 8.8).
A Go held **98 %** of the time (91–100 %, 41 Go spot-days over 17 dates, days ahead 0–4). But Go
fired on only **13 %** of the days that really were go days (40 of 310). At Castelldefels, read the
way the app reads it, Go never fired, against 100 measured go spot-days at the airport. Météo-France
(AROME) came closest, ICON and ECMWF lowest (table below).

**For riders**: around Barcelona the app misses good sea-breeze afternoons. It doesn't send
people to dead beaches. For Empordà (Sant Pere, Roses) and the Ebro delta there is still no open
shore mast: every Meteocat mast there reads like the sheltered ones (0.5–0.6). This check can't
settle Sant Pere's sea-breeze afternoons. The Begur buoy (WHE-62, forecast about right at sea)
stays the only open measurement up there.

**Recommendation**
1. Add Barcelona airport and Port Bocana Sud to the trusted truth for the Go cut-offs and
   for WHE-80's correction. Keep every other Catalan Meteocat mast out (recommended).
2. Treat Barcelona's ~2.5 kn under-forecast as one input to WHE-80's correction, not as a
   Barcelona-only fix. Two masts on one stretch of coast is too little to tune a region on.
3. For Sant Pere, ask Ben how often a forecast 12–14 kn tramontana or sea-breeze afternoon is
   actually rideable. No open sensor can answer it.

### Masts against the airport, no forecast involved (8 Aug – 25 Oct, 07–17 UTC, airport ≥ 10 kn)

| Mast | Height | km | Ratio to airport | Sea breeze (S–SW) |
|---|---|---|---|---|
| AEMET airport SYNOP (same mast, other feed) | 10 m | 0 | 1.00 | 1.00 |
| Meteocat Port de Barcelona – Bocana Sud (harbour mouth) | 10 m | 7.6 | **0.97** | 1.01 |
| Meteocat Port de Barcelona – ZAL Prat (behind the docks) | 10 m | 5.5 | 0.62 | 0.61 |
| Meteocat El Prat (town edge) | 10 m | 4.8 | 0.69 | 0.78 |
| Meteocat Viladecans – les Filipines (behind the beach) | 2 m → 10 m | 3.0 | 0.70 | 0.81 |

### Forecast at each mast (any direction counts), WHE-84 85 % cut-offs, not refitted

| Mast | Measured ÷ forecast | Forecast − measured, best 2 h | Go came true (all days ahead) |
|---|---|---|---|
| Barcelona airport | 1.06 | −2.7 kn | 5 of 5 |
| Port Bocana Sud | 1.06 | −2.4 kn | 35 of 36 (98 %) |
| Port ZAL Prat | 0.64 | +1.5 kn | 9 of 25 |
| Illa de Buda (Ebro delta) | 0.51 | +3.4 kn | 4 of 80 |
| Sant Pere Pescador | 0.62 | +4.2 kn | 9 of 68 |
| Roses | 0.56 | +5.1 kn | 32 of 71 |

Full tables, per day ahead and with intervals: `tools/backtest/results/whe86.md`.

### Sanity check: the windiest airport afternoons (day-ahead forecasts, best 2 h, kn)

| Day | Airport | Port Bocana Sud | Best match | Météo-France | ICON | ECMWF |
|---|---|---|---|---|---|---|
| 14 Sep | 19.5 | 18.9 | 12.4 | 15.3 | 9.4 | 10.8 |
| 4 Sep | 18.5 | 16.4 | 12.4 | 16.6 | 9.2 | 9.4 |
| 14 Aug | 17.0 | 16.1 | 9.3 | 14.6 | 7.2 | 9.0 |
| 9 Oct | 15.5 | 13.2 | 6.9 | 11.5 | 5.7 | 6.1 |

The two masts agree to about 2 kn on each day. The models sit 3 to 10 kn under them.

### What could make this wrong
- **Land vs water**: both masts are on land, on a flat delta and a breakwater. Water is usually
  windier still, so the under-forecast is more likely an underestimate than an overstatement.
- **Distance**: Castelldefels and Barceloneta are 7–9 km from the masts, beyond the 5 km rule.
  The Llobregat delta may be windier than the beaches either side.
- **Sample**: 17 Go dates. 98 % has a 91 % floor, but the "only 13 % caught" figure carries more
  weight than the hit rate.
- **Units**: METAR speeds are whole knots and 10-min means. Meteocat values are 30-min means. That
  can't explain Bocana Sud matching the airport while ZAL Prat, 3 km away, reads 0.62.
- **Not tested**: whether Illa de Buda's low reading is siting (it looks exposed on the map) or the
  sensor. I can't check that without a site visit or Meteocat's metadata.

## Why a Go so rarely came true in Spain, and Go set at 80 % (WHE-84, 1 Nov)

**In plain words.** The 24 % wasn't "Spain". It came from the **Catalan Meteocat masts**. Whenever
the forecast says 10 kn or more, they measure about **half** of it, in every wind direction. French
masts measure about 0.85 of the forecast, the southern Spanish masts about 1.0, and the two open-sea
buoys off Catalonia (Begur, Tarragona) 0.94. So the models are about right at sea off Catalonia, and
the masts can't see a kiteable day: on 9 Sep the Begur buoy measured 35 kn of tramontana (forecast
36) while the Sant Pere mast showed 8. Leave the Catalan masts out as truth and the method works
everywhere I can check: **Go came true 82–97 %** in France, the south of Spain and at the buoys,
tomorrow and today. On the rest of mainland Spain the sample is too small to prove it beyond day 1.
A separate "Most likely" (≥ 70 %) band doesn't hold up: below the Go cut the hit rate drops straight
under 70 %, so the band is almost always empty.

**What changes for riders:** nothing yet (report only). If you pick the recommendation, a Go means
"8 times out of 10 you ride", and it flags about 6 days out of 10 of the real go days tomorrow (France).

### 1. Cause, checked one suspect at a time (day-ahead forecasts, 8 Aug – 30 Oct)

Scripts: `tools/backtest/diag84.py` (collect), `diag84_report.py` (tables). Full per-station tables:
[whe84_diag.md](../tools/backtest/results/whe84_diag.md).

| Suspect | What I found | Verdict |
|---|---|---|
| Mast height | Meteocat publishes which height each station reports: all Catalan pairs are 10 m except Cambrils (Vinyols, 2 m, corrected). Castelló d'Empúries (Empuriabrava) has no wind sensor at all | not the cause (measured) |
| Time base | Meteocat's dataset metadata: times in UTC, each value labelled by the start of its 30 min period. Measured and forecast afternoon peaks fall at the same hour (12–14 UTC) | not the cause (measured) |
| Averaging | Meteocat: 30 min scalar mean; Météo-France and AEMET: 10 min mean; model: hourly value. Explains a few %, not a factor of 2 | not the cause (estimated) |
| Go rule vs sea breeze | Catalan peaks 12–14 UTC sit well inside 07–17 UTC; on forecast-go days measured and forecast direction agree (off by > 45° in 10–24 % of hours, France 3–18 %, Hendaye 34 %) | not the cause (measured) |
| Offshore rule | At most 2 measured go days per Catalan station lost to it. **But Tarifa loses 46** (levante, which Balneario rides) and Lanzarote 52 (trades, really offshore) | not the Catalan cause; Tarifa needs a look (Spot improvement) |
| Shelter and siting | Measured ÷ forecast speed when the forecast says ≥ 10 kn: **Catalonia 0.56 onshore / 0.47 other**, France 0.88 / 0.82, south Spain 0.92 / 1.16, POEM near-shore buoy 0.95 / 1.12, Begur + Tarragona buoys 0.94. Meteocat sites: a farm (Sant Pere, 1.6 km inland), a fire station in town (Castell d'Aro), a school at 30 m (Cambrils), wetland (Torredembarra), delta farmland (Illa de Buda) | **the cause (measured)** |

Which stations drive it: of 99 day-ahead best-match Go days in Catalonia, **51 are Sant Pere**
(2 came true; measured median 8.7 kn), then Illa de Buda/Riumar 15 (0), Castell d'Aro 12 (0),
Malgrat 11 (0). Dropping Sant Pere doesn't rescue the rest: 2 of the other 48 came true.

The "Spain reads 4 kn high" from WHE-81 (A2 b = −4.5 / −2.0) is a mix, not one offset: on
average over all days the forecast at Catalan masts is only +1.7 kn high, but **+5 to +7 kn on
forecast-windy days**. Meanwhile it reads 2.2 kn *low* in the south of Spain and 4 kn low in
the Canaries. Pooled into one "Spain" number, it came out as −4.5 kn with a very wide spread.

Is the forecast high at Sant Pere too? Partly, I think. On SE sea-breeze days it says 22–25 kn
where Begur measured 13–18 kn (26 Aug: forecast 24, buoy 18, mast 10). The truth at the beach is
probably in between. Only your experience or a measurement on the water can settle it.

### 2. Go and Most likely, one method everywhere

Chance = WHE-81's A2 (4 models' mean best 2 h against 12 kn, widened by their spread). Per day
ahead, on even weeks: fit the formula, then pick the lowest Go cut-off whose Go days came true
≥ target, and a Most likely cut-off whose band came true ≥ 70 %. Score the odd weeks, then swap.
Nothing is tuned per country. Truth for tuning: France masts, southern Spain masts, POEM and the
two open-sea buoys (Catalan masts and Canaries left out; the Canaries were never in the tuning).
Script `tools/backtest/thresholds84.py`, run offline from the cache. Buoys have days 0–2 only.

**Tuned to 85 % on the tuning weeks (recommended, it lands ≥ 80 % on unseen weeks):**

| Day ahead | Group | Go came true (95 % range) · spot-days | Wrong gos | Real go days flagged Go |
|---|---|---|---|---|
| 0 | France | **83 %** (79–86) · 369 | 17 % | 68 % |
| 0 | Mainland Spain, south masts | **85 %** (67–100) · 20 | 15 % | 33 % |
| 0 | POEM near-shore buoy | **97 %** (89–100) · 29 | 3 % | 40 % |
| 0 | Open-sea buoys | **89 %** (80–95) · 71 | 11 % | 83 % |
| 1 | France | **82 %** (77–87) · 317 | 18 % | 58 % |
| 1 | Mainland Spain, south masts | **87 %** (67–100) · 15 | 13 % | 25 % |
| 1 | POEM near-shore buoy | **93 %** (79–100) · 29 | 7 % | 39 % |
| 1 | Open-sea buoys | **93 %** (86–98) · 60 | 7 % | 74 % |
| 2 | France | **84 %** (80–89) · 299 | 16 % | 56 % |
| 2 | Mainland Spain, south masts | 71 % (44–94) · 17 | 29 % | 23 % |
| 2 | POEM / open-sea buoys | **100 %** · 21 / **85 %** · 60 | 0 / 15 % | 30 / 67 % |
| 3 | France | **85 %** (81–90) · 219 | 15 % | 41 % |
| 3 | Mainland Spain, south masts | 60 % (30–90) · 10 | 40 % | 12 % |
| 4 | France | **85 %** (81–90) · 204 | 15 % | 38 % |
| 4 | Mainland Spain, south masts | 75 % (50–100) · 8 | 25 % | 12 % |
| any | Catalan masts (not trusted) | 4–15 % | 85–96 % | 4–32 % |

Go cut-offs found: about 0.61–0.73 of the A2 chance for days 0–2, 0.66–0.79 for days 3–4.
Tuned to exactly 80 % instead, the unseen weeks land at 76–80 % in France and 41–81 % in southern
Spain, with more days flagged (France 67–77 % of go days on days 0–2):
[whe84_thresholds_trusted80.md](../tools/backtest/results/whe84_thresholds_trusted80.md). With
the Catalan masts kept in the tuning (as WHE-81 did), the cut-offs rise and France flags only
53–58 % of its go days, for nothing gained in Catalonia (6–18 %):
[whe84_thresholds_all80.md](../tools/backtest/results/whe84_thresholds_all80.md). 85 % run:
[whe84_thresholds_trusted85.md](../tools/backtest/results/whe84_thresholds_trusted85.md).

**Most likely (≥ 70 %)**: the method finds a band in only 1 of 10 lead/week fits; the rest of the
time, no band just under the Go cut-off reaches 70 % with 30+ spot-days. With today's 4 models, "70–80 % sure"
is too thin a slice to show reliably.

### What could make this wrong

- The southern Spain sample is small (8–29 Go spot-days per lead): 80 % holds on days 0–1 and is
  unproven on days 2–4 (60–75 %, wide ranges).
- Truth for "the water" is two open-sea buoys 25–40 km out and one near-shore buoy in France. I
  have **no** wind measured on the water near a Catalan beach, so I can't say how far the beach
  sits between the mast (half) and the open sea (full). Catalonia stays unverified.
- 84 days, late summer to autumn only. Winter tramontana and mestral days are barely in it.
- Torredembarra's mast serves three spots: its days count three times in the Catalan totals.
- The forecast at Sant Pere may itself be high in SE sea breezes (see above). Dropping the masts
  doesn't make the app right there; it only stops them hiding the question.
- Open-Meteo's daily quota was spent during this run, so everything came from the WHE-81/WHE-62
  cache. The POEM spots were read with WHE-62's AROME 1.3 in place of Météo-France seamless (the
  same model at days 0–2).

### Recommendation

1. **Go = A2 chance above the per-day cut-off tuned to 85 % on France + southern Spain + buoys,
   Catalan masts out of the truth (recommended).** On unseen weeks: 82–85 % in France at every day ahead,
   85–100 % at the buoys, 85–87 % in southern Spain on days 0–1 (too few days after that).
2. Same, tuned to 80 %: catches more go days, but France lands at 76–80 % on unseen weeks.
3. Keep WHE-81's truth (Catalan masts in): stricter cut-offs, fewer go days caught, Catalonia
   still fails.

Drop "Most likely" as a 70 % band; if the app needs a second label, make it a plain "Maybe"
(chance 40 % up to the Go cut-off) with no promise attached. For Catalonia, the next step is
ground truth: your memory of a few dated days at Sant Pere and Riumar, or a water station.

## "Chance you'll kite": models agreeing or a 51-member ensemble? (WHE-81, 2 Nov)

**In plain words.** Each spot-day gets a label: **Go** (chance ≥ 70 %), **Probably** (40–70 %),
**Long shot** (15–40 %), **No** (< 15 %). Your pass bar: each label's real hit rate lands in its
own band, on days not used to tune it, for every day ahead the app shows (today, +1 … +5), checked
by kind of place and kind of day, with one method everywhere. A cell needs ≥ 30 spot-days over
≥ 15 dates; below that it's "too few to judge". Truth: 36 shore masts in Spain and France plus the
POEM buoy, 84 days (8 Aug – 30 Oct). A real go = two hours in a row at 12–28 kn, direction not
offshore.

- **(A) Agreement rule** (your idea): how far the 4 models' best 2 h sits above 12 kn, and how
  much they disagree, becomes a chance. Same 4 models at every lead (best match, Météo-France,
  ICON, ECMWF), and one formula fitted once for all leads and places: b = −1 kn, s = 3 kn. Both
  halves of the data gave the same numbers.
- **(B) Existing go rule run on each of ECMWF's 51 ensemble members**: chance = share that say go.

**Verdict (measured).**
- **A passes on all masts at every day ahead, today to +5.** "Go" came true 82 / 81 / 83 / 80 /
  77 / 71 % (today → +5). Wrong gos at "≥ 50 %": 24–27 % up to +3, 35–36 % at +4/+5. Today's
  yes/no forecast: 36–39 % up to +3, 43–46 % at +4/+5.
- **B fails on all masts at every lead** ("Go" came true 63–69 %). It's worse than A on skill at
  every lead from today to +3, beyond the 95 % interval; at +5 the two are tied. **Keep A.**
- **Where A passes:** Atlantic/Channel coasts (all leads), weather-system days (all leads), open
  coast (today → +3), Mediterranean (+1 → +3), everything without the Catalan masts (all leads).
- **Where A fails, reported, not tuned:**
  1. **Catalonia** (10 masts), every lead: "Go" came true 4–15 %. These masts measured a go on 3 %
     of days. Most likely sheltered masts (WHE-62 found the sea windier), but not proven.
  2. **Sea-breeze days**, most leads ("Go" 59–67 %). That's Catalonia again: without the Catalan
     masts, sea-breeze days pass ("Go" 71–79 % at today, +1, +3, +5).
  3. **+4 and +5 days in the Mediterranean and on open coast**: "Go" 62–67 %, "Probably" 32–35 %.
     The labels are too sure that far out. This is the Pro range: a real limit, not a truth problem.
  4. **Strait/funnel**: fails, but only because of the two Empordà spots on Catalan masts. Tarifa
     + Calais alone look right ("Go" 92–100 % today/+1) but have ~12 Go days: too few.
- **Too few days to judge:** island (Canaries, Corsica), lagoon (Mar Menor, Étang de Berre),
  strait without Empordà, the POEM buoy, and calm days ("Go" is almost never given there).
  Islands and lagoons look right where there are enough days ("Go" 90–100 %), but don't count them
  as proven.
- **At 15 kn+** the picture is the same, one day shorter: A passes all masts today → +3 and fails
  at +4/+5 ("Go" 65–68 %).

**What this means.** Labels from A can be trusted from today to +3 days on Atlantic and Channel
coasts and the non-Catalan Mediterranean. At +4/+5 they're too optimistic everywhere except the
Atlantic. Catalonia can't be shown to work, because the masts there disagree with every forecast
and every method. Testers start in Catalonia, so that's the gap to close.

**Recommendation.**
1. Adopt A. Show the labels today → +3 where they pass. At +4/+5 (Pro), show the labels one step
   softer, e.g. no "Go" beyond +3, and say why in the app. Before Catalan labels ship, check
   Catalonia against water or your own sessions, and against WHE-80's land-vs-water correction.
   (recommended)
2. Adopt A everywhere, all leads, and accept that +4/+5 and Catalonia are unproven.
3. Ensemble members (B): no. Fails the bar, worse than A, 7–8× the quota.

### Pass / fail, 12 kn+, A (agreement rule). "P*" = passes, some labels too few; "n" = too few

| Group | today | +1 | +2 | +3 | +4 | +5 (Pro) |
|---|---|---|---|---|---|---|
| All masts | P · Go 82 % | P · 81 % | P · 83 % | P · 80 % | P · 77 % | P · 71 % |
| Open coast (28 pairs) | P · 78 % | P · 77 % | P · 79 % | P · 77 % | F · 74 % | F · 67 % |
| Strait / funnel (Tarifa, Calais, Empordà) | F* · 71 % | F* · 62 % | P* · 67 % | F* · 56 % | F* · 59 % | F* · 53 % |
| Island (Canaries, Corsica) | P* · 100 % | P* · 100 % | P · 100 % | P* · 100 % | P* · 100 % | P* · 100 % |
| Lagoon (Mar Menor, Étang de Berre) | P* · 100 % | P* · 100 % | P* · 100 % | P* · 96 % | P* · 91 % | P* · 90 % |
| Mediterranean | F · 74 % | P · 72 % | P · 75 % | P · 71 % | F · 63 % | F · 62 % |
| Atlantic / Channel | P · 88 % | P · 88 % | P · 89 % | P · 87 % | P · 86 % | P · 77 % |
| Sea-breeze days | F · 64 % | F · 59 % | P · 73 % | F · 66 % | F · 62 % | F · 67 % |
| Weather-system days | P · 85 % | P · 84 % | P · 85 % | P · 83 % | P · 81 % | P · 76 % |
| Catalonia (masts) | F* · 15 % | F* · 8 % | F* · 9 % | F* · 9 % | F* · 4 % | F* · 5 % |
| All masts without Catalonia | P · 88 % | P · 87 % | P · 90 % | P · 86 % | P · 85 % | P · 77 % |

The percentage is how often "Go" came true. A failing cell can also come from another label: the
Mediterranean today fails on "Long shot" (13 %, just under its band). B's grid (fails on all masts
at every lead, passes Atlantic/Channel), A1's grid, every label's hit rate with its interval, and
the 15 kn tables are in `tools/backtest/results/whe81.md`.

### Skill and wrong gos per day ahead (all masts, 12 kn+, go = chance ≥ 50 %)

| Day ahead | Today's yes/no: skill · wrong gos | A: skill · wrong gos · go days caught | B: skill · wrong gos | A − B skill, 95 % |
|---|---|---|---|---|
| today | +0.12 · 36 % | +0.47 · 24 % · 66 % | +0.21 · 41 % | +0.18 … +0.34 |
| +1 | +0.05 · 38 % | +0.43 · 26 % · 61 % | +0.20 · 40 % | +0.16 … +0.28 |
| +2 | +0.09 · 36 % | +0.42 · 25 % · 56 % | +0.24 · 41 % | +0.14 … +0.27 |
| +3 | +0.03 · 39 % | +0.38 · 27 % · 53 % | +0.22 · 41 % | +0.11 … +0.22 |
| +4 | −0.10 · 43 % | +0.28 · 35 % · 47 % | not fetched | – |
| +5 (Pro) | −0.16 · 46 % | +0.24 · 36 % · 47 % | +0.20 · 44 % | −0.03 … +0.11 |

A gives fewer wrong gos than today's forecast at every lead, but it also says go less often: it
catches fewer real go days (47–66 % vs today's 55–68 %).

**How it was run.** Model forecasts from Open-Meteo Previous Runs: today = latest run, which is
fresher than what a rider sees in the morning, so A's "today" is a bit flattering. Ensemble
forecasts from ECMWF's open archive: 00 UTC run for today (out ~08 UTC), 12 UTC run of D−N
otherwise. For today, +2 and +5 the ensemble covers every other day (42 dates), because the
archive throttled downloads; +4 wasn't fetched for B. Day type comes from the same-day model
forecast at the spot, never the station. Calm: best 2 h < 8 kn. Sea breeze: calm morning, onshore
afternoon, ≥ 4 kn up. Weather system: everything else.

**Concrete days.** Sant Pere Pescador, 15 Aug (+1): today's forecast said go, A 21 %, ensemble 0 %;
measured dead. Cayeux-sur-Mer, 9 Oct (+1): today's said no, A and ensemble 100 %; measured go.
Segur de Calafell, 28 Aug (+1): ensemble 90 %, A 21 %; measured dead.

**What could make this wrong.**
- Truth is land masts. Catalonia's look sheltered, so its failure may be about the masts, not the
  forecast. Only water or rider data can settle it. The POEM buoy alone is too few.
- Summer–autumn only. The +4/+5 days and storms in winter aren't tested.
- One rider (75 kg, 9 + 12 m, intermediate: 12–28 kn). No gusts in the station data. B used the go
  rule (range + direction) on each member, not the full Swift scorer.
- The place groups are small: strait = 3 pairs, island = 3, lagoon = 2. A group "passing" there
  isn't strong evidence.
- Spot-days aren't independent: intervals resample whole dates.

## AROME 1.3 first, then best match, on the sea point (WHE-78, 1 Nov): don't ship it

**In plain words.** The idea (from WHE-62): read AROME 1.3 on the sea point while it has data,
best match after. Three things came out:

- **It changes less than expected.** AROME's runs stop after 2 days, so from day 2 on it *is*
  today's setup. And for the forecast made the day before, best match already equals AROME 1.3
  at Sant Pere Pescador, Torreilles / Saint-Cyprien (the spots next to the POEM buoy), Hyères
  and Brittany (measured: 100 % of hours identical). So the near-shore buoy result in WHE-62
  ("AROME closest on the water") was today's setup all along for day 1. The change only does
  something at the other 24 checked spots, on days 0 and 1.
- **Where it changes something, it reads about 2–3 kn higher than today.** Against shore
  stations: best 2 h +2.7 kn high (today +0.4), error 3.3 kn (today 2.6). It catches 89 % of
  go days (today 65 %), but half its "go" calls are false (today a third). Against the two
  open-sea buoys it is +0.7–1.2 kn high where today's setup is about right.
- **Worst in Catalonia**, where testers start: light days read +4 kn high, so thermal
  afternoons measured at 9–10 kn show as 17–18 kn (Segur de Calafell, 21 and 23 Oct; the wind direction kept those two out of the go count).

The one real upside: on strong days (18 kn+ measured) it is the only setup that doesn't read
low (+1.0 kn vs −2.3 today at shore stations; Carnon 30 Sep: 28 kn measured, 29 forecast, 16
today). That is a safety point worth keeping in mind, but it comes from reading everything
~2 kn higher, not from catching storms specifically.

**Recommendation.**

1. **Don't ship AROME-first on the sea point** (recommended). The choice stays between today's
   setup and option 1 (WHE-62 / WHE-72).
2. AROME first on the *beach* point, best match after. Against shore stations it's a small,
   real gain (best 2 h error −0.1 … −0.3 kn, go days caught +7 … +16 pts, false alarms about the
   same), but next to the POEM buoy it reads 2 kn low on day 1 and misses go days. Not enough
   water truth to ship it.
3. Ship AROME-first on the sea point anyway, for its strong-day level. Half the go calls false.

**Numbers.** Shore stations: 37 WHE-72 main pairs inside AROME's domain, 24 where the change
does anything; 8 Aug–30 Oct (AROME's day-ahead archive starts 8 Aug); daylight 07–17 UTC;
station wind brought to 10 m; nothing removed; 95 % intervals from a bootstrap over days.
Go day = best 2 h ≥ 12 kn, wind not offshore. Full tables, including days 0 and 2–3:
`tools/backtest/results/whe78.md`; script `tools/backtest/arome_first.py`.

Day 1 ahead, the 24 spots where it changes something (1,987 spot-days, 427 go days):

| Setup | Best 2 h bias | Best 2 h error | Go days caught | False alarms |
|---|---|---|---|---|
| Today: best match, sea point | +0.4 | 2.6 | 65 % | 34 % |
| AROME first, sea point | +2.7 | 3.3 | 89 % | 50 % |
| AROME first, beach point | +1.1 | 2.4 | 77 % | 38 % |
| Option 1 (reference) | +0.2 | 2.2 | 67 % | 26 % |

Difference AROME-first sea − today, 95 % interval: error +0.5 … +0.8 kn, caught +20 … +30 pts,
false alarms +12 … +20 pts. Dropping any one station moves the error by under 0.1 kn.

Buoys, day 1 (best 2 h bias / error, kn):

| Buoy | Today | AROME first, sea | Option 1 |
|---|---|---|---|
| Cabo Begur, 25 km out (84 days) | −0.2 / 2.3 | +1.1 / 2.5 | −0.1 / 1.9 |
| Tarragona, 40 km out (83 days) | −0.7 / 2.1 | +0.7 / 2.1 | −0.6 / 1.7 |
| POEM, 2.3 km off Canet, read at the 2 spots (146 days) | −0.4 / 3.5 | same as today | −3.8 / 4.1 |

On day 0 at POEM, AROME-first sea *is* better (bias −0.7 vs −2.3, error 2.7 vs 3.1): best match
on the same-day run is not AROME there. Day 0 matters less: riders plan 1–4 days ahead.

Best 2 h bias by how windy the day was measured (day 1, the 24 spots): under 12 kn: today
+1.0, AROME first +3.1; 12–18 kn: −0.6 vs +1.8; 18 kn+: −2.3 vs +1.0. Careful: sorting days by
the measured wind pushes every forecast low on windy days and high on calm ones (regression to
the mean), so read only the gap between setups, not the levels.

**Sanity check, three days (forecast made the day before, best 2 h, kn).**

| Day, spot (station) | Measured | Today | AROME first sea |
|---|---|---|---|
| 30 Sep, Carnon (Météo-France 34154001) | 28 | 16 | 29 |
| 4 Oct, Torredembarra (Meteocat DK) | 14 | 10 | 13 (go) |
| 23 Oct, Segur de Calafell (Meteocat WZ) | 10 | 15 | 17 |

**What could make this wrong.**

- Shore stations read low behind dunes and buildings (WHE-62). If riders get ~2 kn more on the
  water than the masts, part of AROME-first's "too high" is real. Against that: the open-sea
  buoys, which have no shelter, also say it reads ~1 kn high.
- Only one buoy near a beach (POEM), and there the change does nothing on day 1. Near-shore
  water truth is still the gap; none is open near Barcelona.
- Autumn only (Aug–Oct, 12 weeks): no winter tramontana season, few thermal days left after
  mid-September.
- Why best match equals AROME 1.3 at those 5 spots on day 1 but not on day 0 is
  observed, not explained (I think Open-Meteo picks its best match differently for the
  same-day run). If Open-Meteo changes that logic, today's setup changes with it.

## Wind measured on the water (WHE-62, 1 Nov): the sea is windier than the land stations

Until now every truth was a land station. This section uses buoys: open data from the
Copernicus Marine In Situ service (public mirror, no account). Script:
`tools/backtest/buoys.py`; full tables: [buoy tables](docs/MODEL_BACKTEST_BUOYS.md).
Jan–Oct 2026, daylight hours, forecasts made the day before (day 0 and 2 in the full tables).

| Buoy | Where | Anemometer | Used for |
|---|---|---|---|
| POEM (CNRS) | 2.3 km off Canet-en-Roussillon; Torreilles 7.2 km, Saint-Cyprien / Canet 7.8 km along the same sandy coast | 2 m, every 10 min | Level at the beach (question B) |
| Cabo Begur (Puertos del Estado) | 25 km off Begur, 38 km from Pals | 3 m, hourly | Level over open sea (A) |
| Tarragona (Puertos del Estado) | 40 km off Tarragona | 3 m, hourly | Level over open sea (A) |

Barcelona and Tarragona's coastal buoys measure waves only, no wind. There is no open
wind measurement on the water near Barcelona that I could find.

### In plain words

- **Over open sea the models are right.** At Begur and Tarragona every model reads within
  about 1 kn of the buoy, slightly high if anything (measured, 270 days, high confidence).
- **Near the beach, every setup reads low, the new 3-model beach mix the most.** Against the
  Canet buoy, on days the wind isn't offshore, forecast a day ahead (Jul–Oct): the old setup
  reads about 1–2 kn low on the best 2 h; the new 3-model beach mix about 4.5 kn low;
  AROME + ICON beach with ECMWF sea about 4 kn low; AROME 1.3 beach alone is closest (0–2 kn low).
- **So the land stations read low, not the forecasts high.** The 3-model mix "won" on land
  because its inland ECMWF cell shares the stations' shelter. On the water it misses half the
  go days the old setup catches (Canet, Jul–Oct: 33–34 % caught vs 54–64 %).
- **This changes my WHE-61 advice.** I recommended AROME + ICON beach, ECMWF sea (option 1).
  On the water it still reads 1–3 kn below today's setup and catches fewer go days. Today's
  setup (best match, sea cell) is the most honest level we have: above the land stations,
  slightly below the water.
- **Storms are under-forecast, by every setup.** Saint-Cyprien on 24 Aug: buoy 34 kn; the day
  before, the old setup said 29, the new mix 19–21. A blend that lowers the level makes this
  worse (safety: storm scoring stays with Product).

### Results at the beach, forecast a day ahead, wind not offshore

Measured wind brought to 10 m (×1.17 from 2 m, neutral log profile over sea). In brackets: the
bias with no height correction at all, the most favourable reading for the forecasts.

| Setup | Torreilles: hourly bias | best 2 h bias | go days 12+ caught | false | Saint-Cyprien: hourly bias | best 2 h bias | caught | false |
|---|---|---|---|---|---|---|---|---|
| Old: best match, sea cell (live today) | −1.5 (+0.2) | −2.1 | 54 % | 14 % | −1.2 (+0.5) | −1.1 | 64 % | 20 % |
| New: 3-model mean, beach cell (WHE-58) | −2.9 (−1.2) | −4.7 | 33 % | 0 % | −3.1 (−1.4) | −4.6 | 34 % | 12 % |
| AROME + ICON beach, ECMWF sea (WHE-61 option 1) | −2.5 (−0.8) | −4.0 | 41 % | 10 % | −2.7 (−0.9) | −3.9 | 45 % | 5 % |
| AROME 1.3 alone, beach cell (2 days' range) | −1.6 (+0.1) | −1.9 | 52 % | 12 % | −0.7 (+1.0) | +0.4 | 88 % | 19 % |

Jul–Oct, 76 days (AROME 1.3 day-ahead runs only exist from the summer). Over all of Jan–Oct
and all directions the ranking is the same, with bigger gaps (tramontane days). Change in best
2 h error against the old setup, 95 % interval over days, a day ahead, all Jan–Oct: new mix
+0.4 … +1.9 kn worse at both spots (beyond the noise); option 1 −1.2 … +0.2 kn (a tie or slightly better); go-day score a tie for both (these intervals use all directions).

Open sea, a day ahead, best 2 h bias: Begur −0.4 (ICON / best match) to +0.9 (AROME 1.3);
Tarragona +0.1 to +0.8.

### Real days at Saint-Cyprien / Canet (wind not offshore, best 2 h, kn, a day ahead)

| Day | Buoy | Old | New 3-model beach | Option 1 | AROME 1.3 beach |
|---|---|---|---|---|---|
| 14 Aug | 18 | 17 | 10 | 12 | 14 |
| 24 Aug (storm afternoon) | 34 | 29 | 19 | 22 | 25 |
| 27 Aug | 34 | 33 | 22 | 24 | 30 |
| 30 Aug | 20 | 23 | 16 | 17 | 21 |
| 28 Sep | 24 | 27 | 20 | 20 | 26 |

### What could make this wrong

- **One buoy near a beach, on one coast.** Roussillon gets tramontane and its coast may
  accelerate wind more than the Costa Brava or Barcelona. Begur and Tarragona agree on the
  "models are right at sea" half, but are 25–40 km out; they say nothing about the last km
  to a Catalan beach. Confidence: high for Canet, medium for Catalonia.
- **The buoy is 2.3 km out; riders are within a few hundred metres.** In onshore and
  sideshore wind the buoy is upwind of the riders, so it's a fair truth; that's why the table
  keeps only those hours. A rider may still meet slightly less than the buoy.
- **Height correction.** 2 m → 10 m with a neutral profile (×1.17). Air was warmer than the
  sea in about a third to half of the hours (measured on the buoys): those stable hours need
  a bigger correction, unstable ones a smaller one. With no correction at all (brackets),
  the ranking doesn't change; the old setup then reads about right.
- **Buoys tend to read low in rough seas** (waves shelter a low anemometer). That would make
  the true wind higher, not lower.
- **Spots 7–8 km from the buoy.** Same straight sandy coast and exposure, but not the same
  point; the spot positions themselves are fine.

### Options

1. **Keep today's setup live (best match, sea cell); don't ship the 3-model beach mix nor
   option 1 for now** (recommended). Next card: test "AROME 1.3 first 2 days, then best
   match" on the sea cell against both buoys and land stations.
2. Ship option 1 (AROME + ICON beach, ECMWF sea) anyway: lower error against land stations,
   but 1–3 kn low on the water and fewer go days caught.
3. Ship the 3-model beach mix as built: reads lowest on the water and misses the most go days.

## Spain and France, 5 setups (WHE-72, 1 Nov): Option 1 wins, except in the Canaries

> Read this with the buoy section above (WHE-62): on the water, Option 1 still reads 1–3 kn
> low and catches fewer go days than today's setup, so the land-station win here is partly shelter.

The question: which of five forecast setups best matches the wind measured near the water, on
the spots testers will use, and where should the forecast be read (beach, 500 m out, 1 km out,
the sea cell)? Forecasts made **the day before** (what riders plan on) and on the day itself,
8 Aug – 30 Oct 2026 (84 days: AROME's day-ahead archive starts on 8 Aug). Scripts:
`tools/backtest/stations.py`, `tools/backtest/esfr_backtest.py`; full tables in
[the combined results](../tools/backtest/results/whe72_all.md), [Spain](../tools/backtest/results/whe72_es.md),
[France](../tools/backtest/results/whe72_fr.md).

### In plain words

- **Option 1 (AROME + ICON on the beach cell, ECMWF on its sea cell) is the best everyday setup.**
  Measured against shore masts, a day ahead: best 2 h error 2.6 kn vs 3.0 today, false "go"
  days 25 % vs 35 %. Both gains are outside the noise and survive dropping any single station.
- **The price: it misses a few more go days and reads a bit low.** Caught 62 % of the go days
  vs 66 % today (95 % interval −7 … −1 points), and it reads 0.6 kn below the shore masts, which
  themselves probably read a little below the water (measured: land masts; on the water: not
  measured yet).
- **In France it's a clear win** (error −0.6 kn, false alarms −7 points, caught a tie).
  **In mainland Spain it wins too** (Catalonia, Valencia/Murcia, Andalusia: fewer false alarms
  and more days caught). **In the Canaries it's much worse:** shore masts at Gran Canaria and
  Lanzarote measured 30–32 kn on the windiest days; Option 1 said 13–15, today's setup 24. There
  is no AROME there and ICON and ECMWF are coarse; whatever "best match" picks is closer.
- **Not worth it:** AROME alone (no better than today, more false alarms); the skill-weighted
  mix (barely better on error, reads lowest, misses more days, and its weights jump between
  regions: it mostly learns to match land stations); all three on the sea cell (ties Option 1 in
  France but in Spain it catches 26 % of go days: ECMWF's sea cell is 13 km out at the median,
  so the 1.5 km cap sends it back to its nearest cell, often inland: the WHE-61 trap again).
- **Where to read AROME: the beach cell.** Reading 500 m out, 1 km out or the sea cell raises
  the forecast by 1.1–1.5 kn: more go days caught (+10 points) but more false alarms (+7 to +10)
  and a higher error against the shore masts. Whether the water is really that much windier
  can't be told without measurements on the water (WHE-62). ICON (cells 2–3 km apart) and
  ECMWF (25 km) are too coarse to tell beach from 500 m.
- **Storm days:** on 23 Oct at Gouville-sur-Mer (Normandy) the mast measured 47 kn for 2 h;
  today's setup forecast 37 the day before, Option 1 46. Under-reading storms is the safety risk,
  and Option 1 does better there.

### Results, forecast made the day before, shore masts

36 spots (17 Spain, 19 France) with an official mast within 1.5 km of the spot, or a shore mast
(about 1 km from the water, ≤ 40 m up) within 5 km. 2,965 spot-days. Best 2 h window of each day
(07–17 UTC), kn, nothing removed. Go day = 12 kn+ for 2 h, direction not offshore. 95 % interval
over days in brackets.

| Setup | Best 2 h bias | Best 2 h error | Go days caught | False alarms | Direction error |
|---|---|---|---|---|---|
| 1 Today: best match, sea cell | +0.1 | 3.0 (2.9–3.2) | 66 % (61–71) | 35 % (30–39) | 19° |
| 2 AROME only, beach cell | +0.1 | 3.0 (2.9–3.1) | 65 % (61–70) | 38 % (32–42) | 19° |
| **3 Option 1: AROME + ICON beach, ECMWF sea** | −0.6 | **2.6** (2.5–2.7) | 62 % (56–67) | **25 %** (21–29) | 17° |
| 4 All three on the sea cell, capped at 1.5 km | −0.5 | 2.7 (2.6–2.8) | 61 % (55–66) | 26 % (22–30) | 17° |
| 5 Skill-weighted (weights fitted on other weeks) | −0.9 | 2.6 (2.5–2.7) | 61 % (55–66) | 23 % (19–27) | 17° |

707 measured go days. Change against today, Option 1: error −0.5 … −0.3 kn, caught −7 … −1 points,
false alarms −13 … −8 points. Same order on the day itself (error 2.6 vs 2.8, caught 63 % vs 69 %,
false 26 % vs 32 %). Weak stations (86 spots, inland or 5–10 km away) give the same ranking.

### Per region (day before, shore masts: best 2 h bias / error · caught / false)

| Region | Spots | Go days | Today | **Option 1** | Verdict |
|---|---|---|---|---|---|
| Catalonia | 10 | 26 | +1.9 / 3.0 · 19 % / 96 % | +1.7 / 2.4 · 31 % / 86 % | Option 1 better; few go days, everyone over-reads |
| Valencia/Murcia | 1 | 29 | −2.4 / 2.5 · 17 % / 0 % | −1.7 / 1.9 · 41 % / 0 % | Option 1 better; one station only |
| Andalusia/Tarifa | 4 | 37 | −2.6 / 3.2 · 51 % / 32 % | −2.9 / 3.3 · 57 % / 28 % | Tie; everyone reads 2–3 kn low |
| Canaries | 2 | 90 | −4.7 / 4.8 · 71 % / 3 % | −6.5 / 6.7 · 40 % / 3 % | **Today's setup much better** |
| Galicia/Cantabrian | 0 | – | – | – | No shore mast; weak stations: Option 1 fewer false alarms, fewer caught |
| Balearics | 0 | – | – | – | No station within 10 km of the spots |
| Languedoc/Roussillon | 3 | 49 | +0.4 / 2.3 · 80 % / 28 % | +0.1 / 1.8 · 73 % / 27 % | Option 1 better on error, tie on days |
| Provence/Corsica | 5 | 180 | +0.2 / 2.9 · 75 % / 20 % | −0.7 / 2.4 · 67 % / 17 % | Option 1 better on error, misses a few days |
| French Atlantic | 4 | 87 | −1.1 / 2.5 · 45 % / 25 % | −1.0 / 2.2 · 47 % / 21 % | Option 1 slightly better (sea-capped best here) |
| Brittany | 2 | 62 | +1.2 / 3.6 · 76 % / 31 % | −0.9 / 3.2 · 68 % / 22 % | Option 1 better on error and false alarms |
| Channel | 5 | 147 | +1.0 / 3.2 · 78 % / 30 % | −0.3 / 2.1 · 82 % / 16 % | Option 1 clearly better |

Regions with 1–2 stations (Valencia/Murcia, Canaries, Brittany) are indications, not proof.

### Where to read AROME 1.3 km (day before, 2,403 spot-days inside AROME's area)

| Read point | Bias | Best 2 h error | Caught | False alarms |
|---|---|---|---|---|
| **Beach cell (today in Option 1)** | +1.2 | **2.7** | 75 % | **40 %** |
| Nearest cell at the pin | +1.5 | 2.7 | 79 % | 42 % |
| 500 m out | +2.3 | 3.2 | 85 % | 47 % |
| 1 km out | +2.7 | 3.6 | 88 % | 50 % |
| Sea cell | +2.7 | 3.5 | 88 % | 50 % |

AROME's cells: beach cell 0.4 km from the pin (median), sea cell 0.7 km. ICON's beach cell is
3.2 km away (median), its sea cell 1.9 km; ECMWF's nearest cell 9.9 km, its sea cell 13.4 km.

### Real days (forecast the day before, best 2 h, kn)

| Day, spot (station, distance) | Measured | Today | AROME only | Option 1 | Sea capped |
|---|---|---|---|---|---|
| 23 Oct, Gouville-sur-Mer (Météo-France Gouville, 1.5 km), storm | 47 | 37 | 47 | 46 | 41 |
| 8 Sep, Gouville-sur-Mer | 35 | 14 | 22 | 19 | 18 |
| 6 Sep, Gran Canaria – Vargas (airport mast, 3.6 km) | 32 | 24 | 14 | 13 | 11 |
| 27 Aug, L'Espiguette (Météo-France, 0.8 km) | 22 | 17 | 22 | 18 | 19 |
| 25 Aug, Torredembarra (Meteocat, 0.6 km) | 14 | 13 | 12 | 14 | 12 |

8 Sep at Gouville: every setup missed a 35 kn day by 13–21 kn; a reminder that a day-ahead
forecast can be badly wrong whatever the setup.

### What could make this wrong

- **Still no measurement on the water.** Shore masts are the best truth found, but they sit on
  land; EMODnet's buoy data server was down (catalogue only) and Copernicus needs an account
  (WHE-62). If the water reads 1–2 kn above the masts, Option 1's −0.6 kn becomes −2 kn and the
  offshore read points start to look right.
- **84 days, late summer to autumn.** No winter, little spring; thermal days only in August–
  September. Catalonia had only 26 go days at shore masts.
- **Station placement.** 9 of 36 main stations are within 1.5 km; the rest are shore masts
  1.5–5 km away. With only the ≤ 1.5 km stations, Option 1 still wins on error (2.7 vs 3.0) and
  false alarms (28 % vs 35 %), and catches about as many go days (51 % vs 48 %). AEMET SYNOP
  positions are rounded to 0.01° (up to ~500 m off). The shore check uses the distance to the
  nearest AROME sea cell (about 1 km precision) and by-hand values south of AROME's area.
- **Spots share stations and days share weather.** Intervals resample whole days, all spots
  together, which is conservative; hours are not counted as independent.
- **Mast heights:** Meteocat masts are corrected to 10 m; Météo-France, AEMET and airports are
  assumed 10 m. Semaphores and cliff stations above 40 m are kept out of the main truth.
- **Earlier Leucate gap explained:** WHE-58's "Leucate data to 23 June only" came from a
  Météo-France mirror on data.gouv that froze on 24 Jun 2026; the scripts now read the live copy.
- **Calais airport** had only one hour of METARs in the period; Calais spots use the
  Météo-France Calais-Marck mast instead.

### Recommendation (settles WHE-61)

1. **Ship Option 1 everywhere except the Canaries; keep today's setup (best match, sea cell)
   for the Canaries** (recommended). Best on error and false alarms in mainland Spain and France,
   better on storm days, and it avoids a 5–10 kn drop at Gran Canaria / Lanzarote. Needs one
   extra rule in KiteCore (by latitude or region), a small follow-up change after your yes.
2. Ship Option 1 everywhere as built. Same gains, but Canaries spots would read 2 kn lower than
   today on average and catch 40 % of go days instead of 71 %.
3. Keep today's setup. Catches 4 points more go days, but 10 points more false alarms and a
   higher error.

Keep AROME on the beach cell (no 500 m / 1 km offset) until water measurements say otherwise.

## Replay of 20 Sep – 31 Oct from Barcelona: did the top picks have wind? (WHE-63, 1 Nov)

For each of the 42 days: the afternoon slot, 150 min from Barcelona (37 spots in reach), rider
75 kg with 9 and 12 m kites. The app's own ranking code was fed the forecast as it stood **the
day before** (Open-Meteo Previous Runs), then fed what the nearest official station measured.
A "go" is what the rider sees: the app shows a riding window. Script: `tools/backtest/replay.py`
(it drives `kite --replay`).

### In plain words

- **Today's app (best match, offshore cell) says "go" far too often.** It showed a riding window
  on 37 of 42 afternoons; the stations measured a rideable afternoon somewhere in reach on 10
  to 24 of them (depending on how much stronger the wind is on the water than at the mast).
  Of its checked "go" picks, 9 % had wind at the stations' level, 32 % even with a generous
  +30 % allowance for the water. Its top pick was wrong on 12–15 of 16 checkable days.
- **Both beach-cell setups cut the false "go" a lot, at the cost of missing some real days.**
  WHE-58's mix said "go" on 20 days, the WHE-61 pick on 26. Share of good "go" picks:
  19–69 % (WHE-58) and 14–51 % (WHE-61 pick), against 9–32 % today. The gain over today is
  beyond the noise for WHE-58 at every level; for the WHE-61 pick it is small and, without the
  Bay of Roses stations, a tie at the middle level. Missed go days: today 0–1, WHE-61 pick 2–7,
  WHE-58 3–8.
- **I can't give you one honest hit rate.** The answer swings from "1 in 10" to "2 in 3"
  with the land-vs-water gap, which no land station measures. Torredembarra (beach mast) says
  the gap is small; the inland masts say it is large; the one buoy so far (WHE-62, Canet) says
  the models read *low* on the water. Until WHE-62 settles the level, trust the ranking of the
  setups, not the percentages.
- **Half the "go" picks can't be checked at all**: the Roussillon lagoons and beaches
  (Le Barcarès, Saint-Cyprien, Argelès), L'Estartit, Pals and the Ebro delta's Fangar have no
  official mast within 6 km. These are exactly the spots the app likes most on windy days.

### Results (top 5 picks, forecast 1 day ahead, 42 days)

Station level: "as measured" (brought to 10 m), then ×1.15 and ×1.3 as a guess at the water
(log-profile physics says a land mast reads about 10–30 % under open water; a guess, not a
measurement).

| Setup | Station level | "Go" picks checked | had wind | false "go" | share good | Top pick good / bad | Go days (app) | Go days (measured) | Missed go days |
|---|---|---|---|---|---|---|---|---|---|
| Today: best match, offshore cell | as measured | 66 | 6 | 60 | 9 % | 1 / 15 | 37 | 10 | 0 |
| | ×1.15 | 66 | 13 | 53 | 20 % | 4 / 12 | 37 | 17 | 1 |
| | ×1.3 | 66 | 21 | 45 | 32 % | 4 / 12 | 37 | 24 | 1 |
| WHE-58: AROME+ICON+ECMWF, beach cell | as measured | 26 | 5 | 21 | 19 % | 1 / 5 | 20 | 10 | 3 |
| | ×1.15 | 26 | 12 | 14 | 46 % | 5 / 1 | 20 | 17 | 5 |
| | ×1.3 | 26 | 18 | 8 | 69 % | 5 / 1 | 20 | 24 | 8 |
| WHE-61 pick: AROME+ICON beach, ECMWF offshore | as measured | 35 | 5 | 30 | 14 % | 0 / 9 | 26 | 10 | 2 |
| | ×1.15 | 35 | 12 | 23 | 34 % | 2 / 7 | 26 | 17 | 4 |
| | ×1.3 | 35 | 18 | 17 | 51 % | 4 / 5 | 26 | 24 | 7 |

Is the difference real? Share of good "go" picks minus today, 95 % interval over days
resampled: WHE-58 +3…+22 / +12…+46 / +24…+54 points (×1 / ×1.15 / ×1.3); WHE-61 pick
+0…+13 / +4…+27 / +7…+33. Without Sant Pere and Empuriabrava (the two spots where today's
setup is worst): WHE-58 still clearly ahead (+3…+27 / +9…+42 / +17…+47), WHE-61 pick
+0…+12 / −3…+21 / +1…+28 (a tie in the middle). Small samples: 20–66 checked picks.

Stations (≤ 6.2 km, ≤ 40 m up; hilltop and rooftop masts left out): 20 of the 37 spots, all
Meteocat except Météo-France Torreilles. Full output, per spot and day by day:
[replay output](tools/backtest/replay_2026-09-20_2026-10-31.md).

### Spots that are systematically wrong

| Spot | What happens | Whose job |
|---|---|---|
| Sant Pere Pescador, Empuriabrava (Bay of Roses) | Today's setup: "go" on 19 and 14 days, station measured go on 0–4 and 1. Best 2 h reads +4–5 kn over the mast. The beach cell fixes most of it (+1–2 kn). | Forecast (cell choice), already covered by WHE-61. Station 1.6 km inland: your experience on SE days there would help. |
| Riumar, El Trabucador (Ebro delta) | Every setup +2.5–3 kn and 5–9 false "go", mostly in mestral (NW): models 15–21 kn, Illa de Buda measured 6–10 kn (21–23 Oct). NW is cross-offshore at Riumar (beach faces NNE); the app counts it as usable. | **Ben**: is Riumar rideable in mestral, and does it blow that hard there? If not, it's a direction rule (Spot improvement: side/sector). |
| Torredembarra, Altafulla, Creixell | Real go days missed by every setup on easterlies (4 and 31 Oct: beach mast 13–14 kn, AROME and ICON beach cells 6–9 kn, only ECMWF offshore got it). | Forecast: new card, check easterly days on the Tarragona coast. |
| Torreilles | Today's setup "go" on 10 days, 6 false; beach-cell setups 1–3 false. | Covered by WHE-61. |

No spot position problems found (no pin on land or wrong beach) in this sample.

### Real days (sanity check)

- **28 Sep, Sant Pere, SE wind**: station 9–10 kn; today's app 21 kn ("go"), AROME beach
  16–19, ICON 11–13, ECMWF 13–14. False "go" at the mast's level, a hit with +30 %.
- **21 Oct, Riumar, mestral**: station 7–10 kn; every model 15–21 kn. False "go" for every
  setup, even at +30 %.
- **31 Oct, Torredembarra, easterly**: beach mast 12–14 kn from 13:00 to 15:00; all setups said
  no go (best match 10, AROME 6–9, ICON 7). Missed day.

### What could make this wrong

- **The land-vs-water gap**, as above: it decides the percentages. A factor that suits an inland
  mast over-corrects a beach mast like Torredembarra.
- **Not replayed**: the models-disagree penalty (it needs live runs; it would trim a few "go"
  scores on the mixed setups), real drive times (straight-line reach), tides, ECMWF gusts
  (missing from the archive, so the mixes read slightly calmer gusts than live).
- **Gusts left out of the measured side** (the measured wind uses gust = mean), so the station
  side can't be "too gusty": it only judges strength and direction.
- **6 weeks of autumn**, 42 days, one rider profile; Meteocat has no data 27–29 Oct.
- **Half the top picks unchecked** (no station), and those are the windiest spots.

### Recommendation

1. Don't keep today's setup for testers: whatever the water level, it sends people out on
   too many dead afternoons.
2. Between the two beach-cell setups, this replay leans to WHE-58 on false "go", the WHE-61
   pick on missed days; the difference between them sits inside the noise. Keep the WHE-61
   pick as the candidate and let WHE-62 (buoy level) and WHE-72 (wider test) settle it, rather
   than re-opening the choice on 6 weeks of land masts. (recommended)
3. Ben: answer the Riumar mestral question; a new card checks easterlies at Torredembarra.

## Built: option 1 (WHE-61, 31 Oct, waiting for Ben's yes)

> Since built, the buoys (WHE-62, top of this report) show option 1 reads 1–3 kn low on the
> water: the current recommendation is to keep best match on the sea cell until the next test.

The Lead picked option 1 below; it's now what the app reads on branch `atlas/forecast-accuracy`
(commit 6e9894c), not on `main` yet.

- **What riders see**: AROME 1.3 and ICON read on the beach cell, ECMWF on its nearest sea
  cell, then averaged. On light or onshore days the level is close to today's; where ECMWF's
  beach cell sat inland, the new setup no longer drags the wind down.
- **Live check, Salou, 1 Nov 14:00** (forecast, not yet measured): AROME 12.4, ICON 10.2,
  ECMWF sea cell 15.0 → app shows **12.5 kn** (matches the hand-computed mean). ECMWF's beach
  cell is ~19 km inland and reads 3.2 kn: the WHE-58 build would have shown 8.6 kn, "too light".
- **Cost**: two Open-Meteo requests per batch instead of one (one per cell), so about twice
  the calls per uncached spot. The Worker keys its cache on the full query: no server change,
  but its old cache entries won't be reused.
- **Still open**: the confidence badge compares its 4 models on the beach cell, ECMWF
  included, so an inland ECMWF can make it look less sure than it is (new card). Revisit the
  whole choice once wind on the water (WHE-62) and the Barcelona replay (WHE-63) are in.
- **Against it**: on 30 Oct (one light day) option 1 read 3–5 kn high (see
  [Recent days on the Costa Brava](docs/MODEL_BACKTEST.md#recent-days-on-the-costa-brava-whe-60-31-oct-two-light-days)).
  One day proves nothing either way, but if the replay shows false go days on light
  afternoons, that's the weak spot to look at.

## Second look (WHE-61, 27 Oct): the new setup reads too low

Forecast accuracy re-ran the comparison the way riders use the app: the level as shown (no
offset removed), windy hours and "go days" instead of average error only, forecasts made 1 and
2 days ahead, and 95 % intervals over days. Script: `tools/backtest/review.py`.

### In plain words

- **The beach cell is a real gain for AROME and ICON.** Their beach cell is 0.2–1.4 km from
  the spot. Measured: lower error at every lead time, both seasons, beyond the noise.
- **For ECMWF the "beach" cell is not the beach.** Its 25 km grid puts it 16.7 km inland at
  Pals and 11 km inland at Sant Pere (measured from Open-Meteo's answer). Inland air is
  calmer, and in a 3-model mean that cell is a third of the wind, half from day 2 on (AROME
  1.3 km stops after about 2 days, so the mix becomes ICON + ECMWF).
- **The new setup mostly wins by reading lower, and the stations read low.** All the stations
  are on land, 1–10 km from the water. The setup closest to them in level wins on error; ECMWF's
  inland cell alone does nearly as well, which is the trap: it shares the stations' shelter.
- **It misses windy days.** Forecast a day ahead, the new setup caught 70 % of the days with
  12 kn+ for 2 h (old: 85 %) in Jan–Jun, and 22 % vs 40 % in Jul–Oct. It does cry wolf less
  (39 % false alarms vs 52 %).
- **At Pals it reads below an inland station.** On good summer days the Palafrugell station,
  10 km inland and 35 m up, measured 14–19 kn; the new setup forecast 11–15 kn. Wind on the
  water at Pals is very likely stronger than at Palafrugell (I think, not measured).
- **Much of the gain comes from two stations.** Leaving out Sant Pere and Riumar (stations that
  read far below every model in tramontane), the error gain halves in summer and the go-day gain
  in winter becomes a tie.

### Results, forecast 1 day ahead (what riders plan on)

Best 2 h window of each day (07–17 UTC), at all spots. Bias and error in knots against the
stations, measured wind brought to 10 m. "Caught" = days with 12 kn+ for 2 h that were forecast;
"false" = forecast go days that didn't come.

| Setup | Jan–Jun bias | error | caught | false | Jul–Oct bias | error | caught | false |
|---|---|---|---|---|---|---|---|---|
| Old: best match, offshore cell | +2.3 | 3.7 | 85 % | 52 % | +2.0 | 3.0 | 40 % | 90 % |
| New: mean AROME 1.3 + ICON + ECMWF, beach cell | +0.2 | 2.7 | 70 % | 39 % | +0.6 | 2.0 | 22 % | 86 % |
| **Mean AROME 1.3 + ICON on the beach cell, ECMWF on its sea cell** | +2.0 | 3.3 | 81 % | 52 % | +1.5 | 2.4 | 49 % | 83 % |
| Best match, beach cell | +0.7 | 2.9 | 72 % | 45 % | +1.2 | 2.5 | 27 % | 90 % |
| ECMWF alone, beach cell (inland) | 0.0 | 2.7 | 69 % | 38 % | -0.1 | 2.1 | 13 % | 86 % |

Change against the old setup, 95 % interval over days (a day 1 ahead):

| Setup | Best 2 h error, Jan–Jun | Jul–Oct | Jul–Oct without Sant Pere and Riumar | Go-day score, Jan–Jun | without the two |
|---|---|---|---|---|---|
| New (3-model mean, beach) | −1.2 … −0.8 kn | −1.2 … −0.9 kn | −0.55 … −0.28 kn | +0.01 … +0.08 | −0.03 … +0.06 (tie) |
| AROME + ICON beach, ECMWF sea | −0.5 … −0.3 kn | −0.8 … −0.6 kn | −0.31 … −0.09 kn | −0.04 … +0.02 (tie) | −0.06 … +0.02 (tie) |

Same picture on the day itself and 2 days ahead (full tables: run the script). In Jul–Oct the
stations measured only 161 kiteable hours: summer hit rates rest on few days.

### Real days (forecast a day ahead, best 2 h, kn)

| Day | Measured | Old | New | AROME + ICON beach, ECMWF sea |
|---|---|---|---|---|
| Pals, 8 Sep (sea breeze), Palafrugell station | 19 | 21 | 15 | 17 |
| Pals, 27 Aug (sea breeze) | 16 | 19 | 14 | 16 |
| Pals, 31 Mar (strong east/north wind) | 24 | 32 | 25 | 30 |
| Sant Pere, 29 Mar (tramontane), station 1.2 km inland | 18 | 32 | 30 | 36 |

Sant Pere's station reads far below every model in tramontane: it says more about the
station's shelter than about the models.

### What could make this wrong

- **No measurement on the water.** Every truth here is a land station. If the sea really
  reads as low as the stations, the new setup is right and the old one over-reads. Only a buoy
  or a beach mast can settle the level (card: test against wind measured on the water).
- **Height correction** uses one roughness for all stations (open land, 3 cm). Sheltered
  stations need more; that would raise the measured wind and make the new setup look worse.
- **Lead time from Jan to Jun is partial:** Open-Meteo's archive has no AROME 1.3 km forecasts
  made a day or more ahead before the summer, so "day 1, Jan–Jun" is really ICON + ECMWF.
- **Pals has no close station.** Torroella de Montgrí (UE), planned for Pals and L'Estartit,
  measures no wind at all; Palafrugell is 10 km inland. Leucate (Météo-France) has data to
  23 June only.
- **Gusts and direction "usable" rules are simplified** (gusts not scored; "usable" = not
  offshore, as the app flags it). Averaging gusts with an inland cell also lowers the gusts
  shown, which matters for the "too strong for your level" limit (not measured yet).

### Options

1. **Keep the beach cell for AROME and ICON, but read ECMWF on its sea cell** (recommended).
   Keeps a real error gain over today at every lead time, catches windy days about as well as
   today, and removes the inland cell. The level stays close to today's until water
   measurements tell us more. Costs one extra request per batch.
2. Keep the new setup as built. Lowest error against land stations, but it reads 1.5–2 kn
   lower than today on average, much more at Pals, and catches 15–18 points fewer go days.
3. Best match on the beach cell only (one model, cheapest). Smaller gain, level in between.
4. Go back to today's setup until buoys are in. Safest for "don't miss a day", over-reads at
   sheltered spots.

## Recent days on the Costa Brava (WHE-60, 31 Oct): two light days

The plan was to check 28 Oct (the day Pals dropped from 14 to 7–8 kn) against the stations.
**That day can't be checked yet:** Meteocat's open feed has no data at any station from
26 Oct 18 UTC to 30 Oct (hourly and daily datasets both). The saved forecast
(`tools/backtest/snapshot_2026-10-28.json`) is kept in case Meteocat fills the gap.

Instead: the two days after the backtest window that do have data, 26 and 30 Oct, rebuilt from
Open-Meteo's archive of forecasts made the day before. Afternoon 11–17 UTC, best 2 h, kn,
measured wind at 10 m masts.

| Day, spot (station) | Wind measured | Gusts, max | Old | New (3 models, beach) | **Option 1** (ECMWF sea) | AROME + ICON beach |
|---|---|---|---|---|---|---|
| 26 Oct, Sant Pere (U2, 1.3 km) | 5, east, onshore | 8 | 7 | 4 | 5 | 5 |
| 26 Oct, Palamós (Palafrugell, 6 km inland) | 11, south-southwest | 16 | 8 | 8 | 10 | 9 |
| 26 Oct, Pals (Palafrugell, 10 km) | 11 | 16 | 8 | 6 | 7 | 7 |
| 30 Oct, Sant Pere (U2) | 5, east-southeast, onshore | 9 | **13** | 8 | 10 | 9 |
| 30 Oct, Palamós (Palafrugell) | 5, northeast | 10 | 11 | 7 | 9 | 8 |
| 30 Oct, Pals (Palafrugell) | 5 | 10 | 11 | 8 | 9 | 9 |

In plain words:

- **30 Oct was a dead day, and the old setup called it a go at Sant Pere** (13 kn a day ahead,
  13 kn two days ahead; measured 5 kn, gusts never above 9 kn). The wind was onshore, so the
  land mast is a fair witness here. No new setup crossed 12 kn. One false alarm avoided.
- **On 30 Oct the new setup was closest, and Option 1 (my pick on WHE-61) read 3–5 kn high.**
  That's a point against my own pick. One day, though: the backtest above says the opposite
  on go days, and this was not a go day.
- **26 Oct: everyone under-read the south-southwest wind at Palafrugell** (11 kn, gusts 16).
  Option 1 was closest at Palamós (10). The new setup read 6 at Pals, against 11 at a station
  10 km inland: the same "too low at Pals" pattern as the backtest.
- **Verdict: a tie.** Four independent station-days (two stations × two days), both light. This
  neither confirms nor overturns the backtest, and it says nothing about windy days.

What could make this wrong: Palafrugell is inland and 35 m up, so it judges Pals and Palamós
loosely; the archive's "day before" forecast is the run from about 24 h earlier, close to but
not exactly what the app showed. Full hour-by-hour tables, also 2 days ahead:
`python3 tools/backtest/check_recent.py 2026-10-26 2026-10-30`.

## First recommendation (WHE-58, 27 Oct: under review, see above)

1. **Use the nearest grid cell (the beach), not the offshore one** (recommended). Every model
   does better on it, in both seasons. It also explains the gap you saw next to Windguru, which
   reads the beach cell.
2. **Then use the mean of AROME, ICON and ECMWF** instead of "best match" (recommended). It
   was the best or joint best in both seasons, on speed, correlation and direction.
3. Together the two cut the app's typical speed error from 3.5 to 3.0 kn in winter and spring,
   and from 2.9 to 2.3 kn in summer. Forecasts also overshoot less: +1.7 kn instead of +2.2.

AROME 1.3 km on its own, the model we assumed was best at short range, came out worst or
nearly worst on the offshore cell. It over-forecasts the most (+3.8 kn).

## What was measured

- **Spots and stations**: Sant Pere Pescador, Torredembarra, Malgrat de Mar, Riumar, El
  Trabucador and Castelldefels, each against the nearest official Meteocat station (1–6 km
  away). Leucate is compared with Météo-France's Leucate station.
- **Periods**: Jan–Jun 2026 (6–7 spots, about 1,900 daylight hours each, tramontane season
  included) and Jul–25 Oct 2026 (6 spots, about 1,290 hours each). Castelldefels' station has
  no data before July. Météo-France's open files stop on 24 June, so Leucate is in the
  first period only.
- **Forecasts**: Open-Meteo's historical forecasts, i.e. the first hours of each model run,
  at the spot's position, offshore cell and beach cell. Daylight hours only (07–18 UTC).
- **Scores**:
  - Speed error: typical gap in knots.
  - Bias: forecast minus measured.
  - Error without bias: the gap left once that constant offset is removed. This is the fair
    comparison, because stations sit on land and some measure at 2 m, so they read lower than
    the water.
  - Correlation with the measured wind.
  - Direction error, counted only when the wind is above 8 kn.

## Results, mean over spots

Error without bias, the fair comparison, in knots (lower is better):

| Model | Jan–Jun, beach cell | Jan–Jun, offshore cell | Jul–Oct, beach cell | Jul–Oct, offshore cell |
|---|---|---|---|---|
| **Mean AROME + ICON + ECMWF** | **2.6** | 3.3 | **1.8** | 2.3 |
| Mean of all 5 | 2.7 | 3.2 | **1.8** | 2.1 |
| Best match (the app today) | 2.7 | 3.0 | 2.1 | 2.2 |
| ECMWF IFS | 2.7 | 4.0 | 2.0 | 3.0 |
| ICON | 2.8 | 3.3 | 2.0 | 2.3 |
| AROME 2.5 km | 3.2 | 3.2 | 2.3 | 2.3 |
| AROME 1.3 km | 3.2 | 3.6 | 2.3 | 2.8 |
| GFS | 3.3 | 4.0 | 2.2 | 2.6 |

App today vs recommended (best match on the offshore cell vs 3-model mean on the beach cell):

| | Speed error | Bias | Correlation | Direction error |
|---|---|---|---|---|
| Jan–Jun, today | 3.5 kn | +2.2 kn | 0.75 | 12° |
| Jan–Jun, recommended | 3.0 kn | +1.7 kn | 0.76 | 12° |
| Jul–Oct, today | 2.9 kn | +2.1 kn | 0.64 | 13° |
| Jul–Oct, recommended | 2.3 kn | +1.6 kn | 0.68 | 11° |

Per spot, the best single model on the offshore cell is usually AROME 2.5 km (Sant Pere,
Torredembarra, Riumar). At Leucate and El Trabucador, "best match" and ICON win. No single
model wins everywhere, which is the usual argument for a mix.

## Next to Windguru (visitor check, 27 Oct)

For Sant Pere on 27 and 28 Oct, Windguru's headline row (their own blend of models) was within
about 1 kn of the 3-model mean on the beach cell. Today's app setup (best match, offshore cell)
read 3–5 kn more. That's a benchmark, not a measurement: it shows the recommended setup
would read like Windguru's main row, not that either is right.

## Limits (read before deciding)

- **Stations are on land, riders are on the water.** Wind over the water is usually
  stronger, so part of the forecasts' positive bias may be real. The beach cell's win on error
  without bias (timing and ups and downs, not level) is the solid part. Its lower level could
  partly come from the stations being on land too.
- **Short range only.** The historical forecasts are each run's first hours. This doesn't
  measure how good tomorrow's or the day after's forecast is. Model rankings usually hold, but
  not always.
- **One region.** Six Catalan spots plus Leucate. Tarifa (levante/poniente) and the Atlantic
  aren't covered yet.
- **Quota.** A 3-model mean asks Open-Meteo for three models per spot. That is roughly twice
  the quota per search, which matters on the free tier.
- **Kiteable or not.** The script also scores whether windy hours (12 kn and up) were
  forecast. It stays noisy with stations on land, so it isn't used for the recommendation.

## Reproduce

```sh
python3 tools/backtest/model_backtest.py --start 2026-01-01 --end 2026-06-23
python3 tools/backtest/model_backtest.py --start 2026-07-01 --end 2026-10-25
python3 tools/backtest/review.py --start 2026-01-01 --end 2026-06-23     # rider scores, day 0–2
python3 tools/backtest/review.py --start 2026-07-01 --end 2026-10-25 --drop es-sant-pere-pescador
python3 tools/backtest/check_day.py tools/backtest/snapshot_2026-10-28.json   # one saved day
```

Station pairs are in `tools/backtest/pairs.json`. `tools/backtest/match_stations.py` finds the
nearest Meteocat station for each Catalan spot. Observations come from official open data
only (Meteocat XEMA, Météo-France), never from competitors.

## WHE-71: ECMWF's inland cell and the chance to kite (16 Nov 2026)

**Plain words.** The app's "chance you'll kite" (it decides whether a spot can show Go) compares
4 models. Its numbers were tuned with ECMWF read on its sea cell, but the app reads ECMWF on its
beach cell, which sits 15 km inland on average (up to 29 km) and reads 2.6 kn lighter. The card
assumed that made the models *disagree* more. It doesn't: the spread is the same (1.7–1.8 kn). It
makes the models' average about 0.7 kn **lower**, so the app shows Go on about a quarter fewer
spot-days than it was tuned to. Those Go days come true more often (89–90 % vs 83–86 %), but the
app misses 12–15 points more of the days with real wind (about 7 in 10 of the lost Go days had
wind). Moving ECMWF alone back to its sea cell gives back the tuned behaviour.

**Method.** `tools/backtest/whe71.py`, results `tools/backtest/results/whe71.md`. Truth: 23
trusted masts (France, southern Spain; Catalan masts and Canaries out, WHE-84) + POEM buoy, wind
brought to 10 m. Event: two hours in a row at 12–28 kn, usable direction, 07–17 UTC. Forecasts:
Open-Meteo Previous Runs, days ahead 0–5, 8 Aug – 15 Nov (100 days; 31 Oct – 15 Nov never seen
by the tuning). Each setup goes through the shipped formula and `chanceTuning`, unchanged.
Intervals: whole days resampled (1,000 draws).

| Day ahead | Setup | Go shown | Go came true | Kite days caught by Go |
|---|---|---|---|---|
| 0 | tuned (BM + ECMWF sea) | 432 | 84 % | 60 % |
| 0 | **app today (all beach)** | 314 | 89 % | 47 % |
| 0 | ECMWF sea only | 426 | 84 % | 60 % |
| 1 | tuned / app / ECMWF sea | 380 / 275 / 359 | 83 / 89 / 83 % | 53 / 41 / 50 % |
| 2 | tuned / app / ECMWF sea | 380 / 259 / 337 | 82 / 90 / 85 % | 52 / 39 / 48 % |
| 3 | tuned / app / ECMWF sea | 272 / 163 / 223 | 86 / 90 / 88 % | 39 / 25 / 33 % |

App minus tuned: Go came true +4…+8 pts (intervals clear of 0 except day 3), kite days caught
−12…−15 pts (intervals −9…−18). Masts only (POEM dropped): same picture.

**What could make this wrong.**
- November (16 days, unseen): the sea-cell setups' Go came true only 72–77 % (interval 64–87 %),
  the app's 88 %. One day (12 Nov) holds a third of the wrong Go. Too few days to conclude, but it
  is the one result against the change: re-check after a month of data.
- The tuning period result for "tuned" is close to in-sample (the cut-offs were set on it).
- Truth is masts on land; the change only moves ECMWF, which the forecast itself already reads on
  its sea cell (WHE-87).

**Recommendation.** 1) Read ECMWF on its sea cell in the chance (recommended): built on
`atlas/t/whe-71`; 2) keep today's beach cell (more reliable Go, ~25 % fewer Go days, by accident
of a bias rather than by design); 3) re-tune the cut-offs on the beach-cell setup (Scoring change).
Server: the chance now makes two Open-Meteo requests per search instead of one (new cache key for
the ECMWF sea-cell request; no Worker code change).

## WHE-326: gusts too low in strong wind (L'Escala, 9 Dec 2026)

**In plain words.** The app's gust is the *average* of three models' gusts. On Friday 11 Dec at
L'Escala, Météo-France's AROME reads 38 kn, ECMWF (sea cell) 23 kn and GFS (sea cell) 26 kn:
the average is 29, which is exactly what the app shows. ECMWF and GFS make smoother, lower gusts
than AROME, so averaging pulls the peak down. Measured gusts on past tramuntana days agree with
Météo-France on its own, not with the average.

**Friday 11 Dec, 14:00–16:00 (forecast fetched 9 Dec 23:30, kn, mean/gust):** MF seamless
26/38 · AROME 1.3 km 31/39 · ECMWF sea 16/23 · GFS sea 25/26 → app 22/29. Windguru's 38–39 is
AROME, same as ours before averaging (benchmark only, not evidence of accuracy).

**Measured (3 s gusts, the WMO gust models aim at; 1 Sep → 8 Dec 2026, day 0).** Stations:
Météo-France Leucate (42 m, cliff) and Torreilles (coast), Meteocat Roses (D4) and Sant Pere
Pescador (U2). 53 station-days with a gust of 30 kn+, on 35 dates. Full tables:
`tools/backtest/results/whe326.md`.

| Gust estimate | Strongest gust of the day, bias (95 % by date) | Days ≥ 5 kn low | 30 kn+ hours caught | Forecast 30+ but measured < 25 |
|---|---|---|---|---|
| App today: mean of 3 | −3.6 (−4.7 … −2.7) | 16/53 | 66 % | 13 % |
| **Météo-France alone** | −0.2 (−1.4 … +0.9) | 7/53 | 77 % | 15 % |
| Highest of the 3 | +1.0 (0.0 … +1.9) | 2/53 | 86 % | 39 % |
| AROME 1.3 km alone | +0.9 (−0.2 … +1.9) | 3/53 | 84 % | 21 % |
| ECMWF alone | −4.7 | 25/53 | 48 % | 11 % |

At the rider gust limits (daytime hours): beginner 25 kn, Météo-France gust catches 86 % of the
hours measured over the limit vs 74 % today, with the same precision (91 % of its warnings had a
measured gust within 5 kn of the limit). Intermediate 37 kn: 65 vs 63 %, only 54 hours, too few to
call. "Highest of the 3" catches most, but 30–47 % of its warnings are clear false alarms (mostly
GFS's sea-cell gusts): it would score 0 on days people can ride. Day 1 (previous day's run, MF and
GFS only: ECMWF gusts aren't archived past day 0) gives the same ranking: mean −2.7, MF −0.5.

**Three concrete days (strongest gust of the day, kn: measured / app / MF).** Leucate 22 Nov
storm 59 / 52 / 61. Leucate 12 Nov 43 / 33 / 36 (both low, MF less). Torreilles 19 Nov
42 / 41 / 53: here MF over-warned by 11 kn while the average was right. MF is not always better,
it is better on average and much less often far too low.

**Recommendation.**
1. Gust = Météo-France's gust while it is in the mix (days 0–3), mean of ECMWF/GFS after, as today
   **(recommended)**. Fixes the missing peaks without adding false alarms. Mean wind unchanged.
2. Gust = highest of the models. Safest on paper, but about one warning in three is wrong.
3. Keep the average.

**What changes for riders (option 1).** Gusts read about 3–4 kn higher on strong days, up to
9 kn on tramuntana days like Friday. At L'Escala on Friday an intermediate rider's hours go from
"rideable" (29 kn gusts) to "too strong for your level" (38 > 37). The gust tolerance in
`ScoringRules` was calibrated on the averaged gust; Météo-France's gust factor is a bit higher
(median 1.57× the mean vs 1.50× here), so a few more hours get the "gusty" penalty. Scoring
itself is not changed.

**What could make this wrong.**
- Truth leans on Leucate (34 of 53 strong station-days), a cliff-top mast in France. Without it
  the conclusion holds (Torreilles: mean −2.9, MF 0.0; Roses: −4.0 vs +0.1), but the stations
  near L'Escala are sheltered (Sant Pere reads 0.41× the forecast mean) and gave 1 strong day.
- Gusts on the water are usually smaller than over land; station gusts may overstate what a rider
  meets offshore. It would make MF's
  false alarms slightly worse than measured here.
- Meteocat's "ratxa màxima" averaging time isn't documented in the open data; Météo-France's FXI
  (instantaneous) is ~10 kn above its 3 s gust and must not be used.
- ECMWF checked at day 0 only; days 4+ untested (Go is held back there anyway).
- Side finding (9 Dec): "on Friday the seamless series is AROME 2.5 km, 1.3 km reads ~5 kn
  more". **Wrong, corrected by WHE-327:** seamless is AROME 1.3 km on Friday, and 2.5 km reads
  *more* wind than 1.3 at L'Escala that day, not less. See the WHE-327 section below.

**Reproduce:** `python3 tools/backtest/whe326.py --start 2026-09-01 --end 2026-12-08`
(~5 min uncached, ~150 Open-Meteo calls).

**Decision (Ben, 9 Dec):** first "keep the one with the best results" → option 1 was built
(e5ba321), then **withdrawn the same evening**: "don't change our logic off one example and only
for the gusts, we need to remain consistent". The app is back to the average of the three models
for mean wind *and* gust (cache key v6). Ben's point holds on the evidence: one region, 4 stations,
34 of 53 strong days from one cliff-top mast (Leucate, 42 m), one autumn, while the mean-wind
mix was chosen on 32 sites. A gust test on the same 32 sites (and winter storms) comes first.

### Are ECMWF and GFS poor models? How sure are we of the three-model average? (9 Dec)

- **ECMWF IFS is the best global model in the world on most scores; GFS is good but a notch
  behind.** Both are *global*: ECMWF 9 km, GFS 13–25 km. They can't draw a tramuntana squeezed
  between the Pyrenees and Cap de Creus, so in local strong winds they read low, and their gusts
  are smoother. AROME (1.3–2.5 km) is built for exactly that. Measured, not guessed:
  - Mean wind, 32 sites, 84 days (WHE-87): ECMWF −0.7…−1.2 kn, GFS +0.1…+0.5 kn on average.
    Neither is "way poorer"; the mix partly works because their errors cancel.
  - Gusts, 53 strong days in the Gulf of Roses (WHE-326): ECMWF −4.7 kn, GFS −2.1, Météo-France
    −0.2 on the day's peak. In strong local wind they *are* poorer.
- **Confidence in the average, for mean wind: fairly high on today and tomorrow, a tie beyond.**
  Measured on 32 sites: go days caught 66 → 75 %, false gos 23 → 20 % on day 0, intervals clear of
  zero; days 2–3 tie with the old source; it reads storms stronger, not softer. Météo-France alone
  tied on day 0 and gave more false gos from day 1. Limits: one autumn (Aug–Oct, no winter
  storms), mostly shore masts, and the one near-beach buoy (POEM, Roussillon) preferred AROME
  alone. I'd put it at about 75 % that the average is the right default for mean wind; I'm less
  sure it is the right rule for gusts.

## Which models the app uses, where and when (9 Dec 2026)

### How the gust is calculated (worked example, L'Escala, Friday 11 Dec, 15:00)

Each model gives its own gust per hour (Open-Meteo `wind_gusts_10m`: the strongest gust the
model expects in the past hour). We don't compute gusts ourselves; we only combine them.

| | Mean wind | Gust |
|---|---|---|
| Météo-France (AROME, beach cell) | 26 kn | 38 kn |
| ECMWF (sea cell) | 15 kn | 22 kn |
| GFS (sea cell) | 25 kn | 26 kn |
| **Before:** average of the three | (26+15+25)/3 = 22 | (38+22+26)/3 = **29** |
| What the app shows (average kept, 9 Dec) | 22 | **29** |
| Tested, withdrawn: gust from Météo-France | 22 | 38 |

AROME is in, but only as one third of the gust: its 38 is pulled down by ECMWF's 22
(a coarse model, smooth gusts) and GFS's 26 (GFS gusts are barely above its mean wind). From
day 4, when Météo-France leaves the mix, the gust is the average of ECMWF and GFS.


Source: Open-Meteo only (through our Worker). Three models are read for every spot and mixed;
the rider can also pick one model on the spot card.

| Model | Grid | Where | Days ahead | Grid point | Mean wind | Gusts | Direction |
|---|---|---|---|---|---|---|---|
| Météo-France AROME | 1.3 km (never 2.5 km, WHE-327) | France, Catalonia, Balearics edge, Belgium, Channel coast (`AromeCoverage`) | 0 to ~1.5 | beach | ⅓ of the mix | ⅓ | ⅓ |
| Météo-France ARPEGE | 11 km (Europe), 25 km (world) | everywhere, and after AROME runs out | to day 3 | beach | ⅓ | ⅓ | ⅓ |
| ECMWF IFS | 9 km | everywhere | 0 to 6 | nearest sea cell | ⅓ (½ from day 4) | ⅓ (½ from day 4) | ⅓ |
| GFS | 13–25 km | everywhere | 0 to 6 | nearest sea cell | ⅓ (½ from day 4) | ⅓ (½ from day 4) | ⅓ |

Storms: the worst weather code and highest CAPE of any model. The chance badge uses the same
three models (WHE-239).

**Why not more or "better" models.** AROME 1.3 km, the model Windguru shows, is already in.
Tested and dropped: ICON (D2 doesn't reach L'Escala, ICON-EU read low on our beaches), Open-Meteo
"best match" (an unnamed, place-dependent model), AROME alone (+2.7 kn high on most masts,
WHE-78), ECMWF ensemble (WHE-81). For mean wind the three-model mix beat every single model on
every day ahead (WHE-87). For gusts, Météo-France alone won in the Gulf of Roses (WHE-326), not yet tested elsewhere. ALADIN 2.3 km
(on Windguru, likely AEMET's or another national service's run) isn't offered by Open-Meteo, so
we can't test or use it; on Friday its gusts match AROME's, so it wouldn't change the answer.

**AROME label checked (WHE-327).** The card's "AROME 1.3 km" is right: the 9 Dec note that
Friday came from AROME 2.5 km was a mistake (section below).

## WHE-327: does AROME 2.5 km stand in for 1.3 km on day 2? (10 Dec 2026)

**Answer: no, never.** Open-Meteo's Météo-France "seamless" series, the one the app reads, takes
**AROME 1.3 km for every hour from 7 h to 48 h after each run starts**, then fades into ARPEGE
over 3 hours and is ARPEGE after that. AROME 2.5 km is never used for a future hour. The 9 Dec
side note (WHE-326) that Friday at L'Escala came from AROME 2.5 km was wrong, and its "1.3 km reads
~5 kn more" was backwards: on Friday 2.5 km reads 4–8 kn *more* than 1.3 km there. I think the two
series were swapped in that quick check (a guess; the query wasn't kept). The card label
"AROME 1.3 km" is correct and **nothing in the app changes.**

**What this means for riders.** Tomorrow's wind comes from AROME 1.3 km whenever the app fetches
(except between midnight and ~3 am). The day after tomorrow is AROME 1.3 km only for its first
hours: a run reaches ~42–45 h past the time you look, and the label switches to ARPEGE at 40 h, so
a few late AROME hours are labelled ARPEGE (harmless, on the safe side).

**How measured.** Open-Meteo's single-runs API keeps every past run. For each 3-hourly run from
1 to 9 Dec (72 runs) I fetched seamless, AROME 1.3 km, AROME 2.5 km and ARPEGE Europe at
L'Escala (beach cell, as the app) and labelled each seamless hour by the model it equals
(±0.05 kn). Checked again at Leucate and Ostend (12 runs each), and live this morning
(00 UTC run, L'Escala): same pattern everywhere.

| Hours after run start | Hours | AROME 1.3 | AROME 2.5 | ARPEGE | blend |
|---|---|---|---|---|---|
| 0–6 (already past when published) | 504 | 2 % | 4 % | 1 % | 94 % |
| 7–24 | 1296 | **100 %** | 0 % | 0 % | 0 % |
| 25–48 | 1728 | **100 %** | 0 % | 0 % | 0 % |
| 49–51 (fade) | 216 | 52 % | 0 % | 2 % | 46 % |
| 52–102 | 1836 | 0 % | 0 % | **100 %** | 0 % |

Both AROMEs run every 3 h to 51 h; the 03/09/15/21 UTC runs have no ARPEGE, so their seamless
simply stops at 51 h. Leucate and Ostend: 100 % AROME 1.3 for hours 7–48 too.

**Which AROME reads closer to stations, anyway?** A tie. WHE-87 scored both on 32 sites, 84 days
(Aug–Oct), beach cell, day 1: 1.3 km bias −0.3 kn, MAE 2.8, caught 69 %, false go 29 %, CSI 53.9;
2.5 km bias 0.0, MAE 2.9, caught 74 %, false go 32 %, CSI 54.8. The gaps are inside the ±3-point
day-bootstrap intervals. Day 0 is a tie too (CSI 59.2 vs 60.8). The level gap is spot-dependent:
over hours 7–48 of the 72 runs, 2.5 km minus 1.3 km is +1.7 kn at L'Escala, 0.0 at Leucate,
−0.3 at Ostend. So there is no case for asking for 2.5 km instead.

**What could make this wrong.**
- Single-runs rebuild each run cleanly; the live endpoint stitches the latest *available* run of
  each model. If AROME 1.3 were ingested late while 2.5 was on time, live could briefly differ.
  Not seen: today's live fetch matched 1.3 hour for hour through Friday, and both models were
  published within 10 minutes of each other (03:00 and 03:10 UTC).
- Nine days of runs, three places. The rule is per model, not per place, so I expect it to hold
  across AROME's area; Open-Meteo can change its seamless recipe without notice.
- The station tie is from autumn and the 1.3 vs 2.5 comparison was not a paired test; it's
  only background here since the app never reads 2.5 km.

**Sanity check, Friday 11 Dec at L'Escala** (runs of 9 Dec 12 and 18 UTC): seamless = 1.3 km
up to 12:00 UTC (23.3 kn) and 18:00 UTC (18.9 kn); 2.5 km read 27.1 and 26.6 kn. The 12 UTC run
reaches its fade at 13–15 UTC (seamless 24.3 → 21.9 kn, between 1.3 km and ARPEGE): the only
hours on Friday that weren't pure AROME 1.3 in that run.

**Reproduce:** `python3 tools/backtest/whe327.py --from 2026-12-01T00:00 --to 2026-12-09T21:00`
(~290 calls, cached; `--lat/--lon` for another spot). Output: `tools/backtest/results/whe327.md`.
