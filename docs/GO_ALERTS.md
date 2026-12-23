# Go alerts: what a rider can ask for (WHE-557)

Your cases (21 Dec) all fit one shape: an alert is **where × when × how good**.
The rider can save a few of them. Each one is checked on the phone, like the version built on 20 Dec.

## 1. The alert, in four choices

| Choice | Options | Default |
|---|---|---|
| **Where** | a) Any spot within X min drive of a start point (my location or a saved place) · b) One spot (from Favorites or a spot page: a bell next to the star) | a), last search |
| **Which way** (only with a) | Any direction · only spots in a chosen direction, for example "north only" or "the coast, not inland" | Any |
| **When** | Any day ahead · chosen weekdays (for example weekends only) · plus a session: morning, afternoon, full day, my hours | Any day, last session |
| **How good** | Go only · Go or Worth a try · plus: flat water only / waves only, good weather only (same filters as the search) | Go only |

Your examples in this shape:
- "Castelldefels, any time" = one spot · any day · full day · Go.
- "Castelldefels, Saturday morning" = one spot · Saturdays · morning · Go.
- "Anything within 2 h going north, weekends" = within 120 min · north · Sat and Sun · Go.
- "Flat water and at least Worth a try" = any alert + flat water + Go or Worth a try.

## 2. Rules that stay the same for every alert

- **How far ahead:** 3 days at most. Beyond +3 the app never says Go (your WHE-81 rule), so an alert would announce a "Go" the results don't show.
- **No repeats:** one notification per alert per day. A second one only when another day turns Go.
- **"It's off" message:** when an announced Go drops to No go (for example a storm shows up), send one follow-up. Recommended: safety goes first.
- **Not reliable timing:** iOS decides when the check runs. "Any time" in practice means about every 2 to 6 hours, never at an exact hour.

## 3. Decide

1. **Scope for v1.** a) Where + When + "Go only / Go or Worth a try", with at most 3 alerts and the water and weather filters (recommended: covers all your examples and reuses the search screen). b) Only the alert built on 20 Dec (last search, today and tomorrow). c) Everything, including the direction filter.
2. **The direction filter.** It's the only new piece of engine work (a compass sector from the start point). Recommended: later. "One spot" and drive time cover most of it.
3. **How riders create an alert.** a) A "Get alerts for this search" button under the results, plus a bell on each spot page (recommended: an alert is created from what the rider is looking at). b) A separate form in Me.
