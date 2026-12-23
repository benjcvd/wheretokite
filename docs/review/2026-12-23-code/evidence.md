# Evidence for the 23 Dec code review (WHE-566)

Code: `main` at `52c4e36`. Live server read as a normal client, 23 Dec about 20:58 UTC.

## Engine probe (throwaway test, real `Recommender` and `GoAlert`, made-up forecast)

Forecast: 18 kn, gusts 22, cross-onshore, all day. Afternoon session, rider 75 kg, intermediate,
9 and 12 m. Model check off (it reads wind only, so it changes neither case).

```
Spot with the rule "around high tide", low water at 15:00
TIDE  | tide data present   | grade 0 No go | window nil     | flags ["tide too low"]
TIDE  | tide request failed | grade 100 Go  | window 13 – 18 | flags []

No tide rule, thunderstorm at 17:00
STORM | grade 100 Go | window 13 – 17 | stormFrom 17
STORM | alert: windowStart 13, windowEnd 17, minKn 18, maxKn 18, kiteSize 9, driveMinutes 6   (no storm, no gusts)
```

## Live server: who gets the stored scan (`X-Scan-Hits`)

```
1.3.2's Météo-France request, 1 French or Spanish spot        0/1    (no temperature_2m in it)
1.4's Météo-France request, 1 Dutch spot                      0/1    (country not scanned)
1.4's request, today's spot list:    3 densest tiles 50/74, then 10/12, 9/12, 11/12
1.4's request, previous spot list:   3 densest tiles 73/73, then 12/12, 12/12, 12/12
```

The last two lines show the scan is healthy: today's misses are spots whose pin moved in the list
pushed at 20:30 UTC, after the 19:00 UTC scan. The next scan should pick them up.

## Forecast calls for one uncached alert check outside the scanned countries (estimate)

Spots in reach × 2.6 calls (Météo-France 1.0, ECMWF + GFS 1.6), plus 1 per tide spot. Reach uses the
app's straight-line estimate with its 20 % slack.

| From | Drive | Spots | Calls |
|---|---|---|---|
| Amsterdam | 60 min | 30 | 78 |
| Amsterdam | 120 min | 67 | 180 |
| Hamburg | 120 min | 45 | 130 |
| Copenhagen | 120 min | 26 | 68 |
| Barcelona | 120 min | 33 | 0 (all scanned) |

## Suspected, checked and dropped

- The app rebuilding the spot list on every tab switch: a small SwiftUI probe on the Mac built each
  model once (not checked on iPhone).
- The scoring steps written twice (`Recommender.swift:318-321`, `SpotOutlook.swift:61-64`): identical
  today, and `SpotOutlookTests.testEachDayMatchesThatDaysSearch` compares the results.
