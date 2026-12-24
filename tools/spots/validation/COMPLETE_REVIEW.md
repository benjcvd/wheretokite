# Complete spot review: France, Spain, Mauritius, Switzerland

Ben, 24 Dec 2026: review the spots, compare the catalogue with Windy, understand the gaps and
fill them if necessary, check that the spots we have make sense (orientation, blue area…), and
think of what he might have forgotten. It has to be complete. One ticket per zone, one report
per ticket: `docs/validation/complete-<zone>.md`.

[`README.md`](README.md) (method, Windy rules) and [`../README.md`](../README.md) (row format)
apply. This file adds what "complete" means. Earlier reports are leads, not proof: look again at
the pin, the blue area and the winds of **every** live spot. A source already quoted for a rule
or a level can be reused if you give its link and date.

## Every live spot, one row each in the report

1. **Pin**: on the beach where riders launch, seen on satellite. Not in the water, on a pier,
   inland or on the next beach.
2. **Orientation**: `seaFacingDeg` against the satellite picture and the Apple Maps check
   (`agrees` alone isn't proof: Apple checks the pin, even a misplaced one).
3. **Blue area** (the water zone the app draws): follows the real shore, on the right water, no
   spike from a jetty, no land inside, covers where people ride. Draw `shore` and
   `waterSectorDeg` from your own build over satellite imagery, as in WHE-496
   ([example](../../../docs/validation/es-pins-winds.md)).
4. **Winds**: go through 8 directions. Which ones does the app treat as rideable, side-shore or
   offshore (`sector`, `openSeaWindsDeg`, `overLandWindsDeg`)? Compare with a school or guide,
   above all for the spot's famous wind. An offshore wind accepted as good is the worst error.
5. **Sides**: a spot ridden from two shores (sandbar, lagoon and sea) has both.
6. **Water type and tide**: sea, lagoon, lake or bay; tide window where it matters. The tide
   delays of WHE-584 belong to Product: don't edit them.
7. **Rules**: bans, summer zones, permits, nature reserves, current for 2026. `banned` needs an
   official source; a reported closure gets a sourced "Before you go" line.
8. **Safety and level**: hazards, currents, reefs, no rescue: a sourced "Before you go" line.
9. **Name, region, free or Pro**: the name riders use, the famous spots free.
10. **Reachable**: road access right, `ferry` only for real islands, so the spot shows up in a
    search from the nearest towns.
11. **Still alive**: school or club still active, beach not closed or rebuilt.
12. **Duplicates**: no two rows for the same launch.

Verdict per spot: `ok`, `fixed` (what), `archived` (why), `question`.

## Gaps

- **Windy, both ways**, as a visitor in Chrome: every kite marker in the zone is matched, added
  or left out with a reason. Never scrape, never copy a position.
- **Beyond Windy**: schools and clubs in the zone (federation, IKO), town and prefecture kite
  zones. Windy misses spots too.
- **On the map**: a stretch of coast or a large lake with no spot, or a city whose riders have
  nothing within 90 minutes. Say why: no kiting, banned, or a real gap.
- **By wind**: for each wind the zone is known for, is there at least one spot that works?
- Look again at spots left out earlier (`TO_CONFIRM.md`, zone reports): is the reason still good?
- Fill real gaps under the README rules. Don't add spots to reach a number.

## Working rules

- Up to 40 web searches a ticket. No subagents. Commit every 5 or so spots, and keep a
  "Where I stopped" line at the top of the report so the next message can carry on.
- If you run out of steps, say which spots are left and leave the card in `doing`. Never mark
  a spot as checked if you didn't look at it.
- Edit only your zone's rows, report and `TO_CONFIRM.md` lines: other zones run in parallel.
- If Chrome or satellite isn't available, say so and put the card in `waiting`. Those checks
  can't be replaced by search summaries.
- Pipeline or app faults (a jetty spike, a wrong rule in code): list them with an example under
  "For the Lead"; don't edit code.
- Each new spot costs about 17 forecast calls a day: give the number added.
- Finish with `spot-check` (no PROBLEMS), card to `review`: counts before and after, Windy
  table, the fixes ranked by risk to riders, and the 3 to 5 spots Ben should look at.
