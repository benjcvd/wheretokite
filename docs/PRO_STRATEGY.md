# Pro strategy (draft, 9 Dec 2026)

A one-page plan for WHE-317. Nothing here is built. You pick, then it becomes cards.

## 1. The honest starting point

- Most riders already check Windy or Windguru for free. They won't pay for "more forecast".
- They pay to **save a wasted drive** and to **not miss a good day**. A 2 h drive for nothing costs
  €20–30 in fuel and a free afternoon. That's the pitch: *one avoided wasted trip pays for the year*.
- Usage is seasonal and bursty (windy weeks, trips). A monthly plan gets cancelled in the off-season,
  so the price must make sense **per year**.
- Typical freemium apps convert 2–5 % of active users. At 2,000 active riders that's 40–100 payers:
  enough to cover the server and Open-Meteo costs, not a salary. Growth (word of mouth on the beach)
  matters more than the price, so **free must stay genuinely good**.

## 2. Who pays, and for what

| Rider | What they'd pay for |
|---|---|
| Local regular (20+ sessions a year), like you | Alerts on favourite spots, 7 days ahead, no limits on own spots |
| Kite traveller (1–3 trips a year) | Search from anywhere in coverage, a week ahead, to plan a trip |
| Beginner / occasional | Nothing: they keep the free app and recommend it |

Alerts alone may not trigger the purchase, but they're the one feature that **brings riders back
without them opening the app**, which is what makes the other Pro features get seen. That's
the bet to test, not assume.

## 3. Free vs Pro (proposal)

- **Free, unchanged:** today to +3 days, the top 5 spots, drive up to 3 h, safety rules, every spot.
- **Pro:** "It's on" alerts for favourites, 7 days, all results, no drive limit, trip mode (start
  point anywhere), unlimited own spots, score weights, pick your model, next good window.

## 4. Price (lower than my first pick)

1. **€14.99 a year** (about €1.25 a month), **€2.49 a month** as the anchor that makes yearly
   look obvious. **(recommended)**
2. Plus a **€4.99 trip pass** (14 days of Pro, no subscription) for travellers.
3. Plus a **€39 lifetime**, early riders only (first 500 or first 3 months), to reward the first fans.

Windy Premium is roughly $25–35 a year (forum reports, not confirmed), so €14.99 sits clearly under it.

## 5. How riders end up paying

- **Reverse trial:** every new install gets Pro for 14 days, then drops to free. Riders feel the
  loss of alerts and day 5–7, which converts better than a trial they must start. **(recommended)**
- **Offer Pro at moments of intent only:** tapping day 5+, starring a 2nd favourite, a good day
  just found ("Get told next time"), a start point far from home (trip pass).
- Never block a safety element or a search behind Pro.

## 6. Check before building StoreKit (2–3 weeks, no code)

1. Ask 10 riders (your Barcelona crew, two kite schools): show the Pro list and the €14.99 price;
   ask "would you pay today?" and "what would you drop?".
2. Same questions in the TestFlight notes for testers.
3. Build only if at least 3 of 10 say yes without hesitation. Otherwise rethink the offer, not the price.

## 7. What to measure (no tracking)

App Store Connect gives trial starts, conversions, renewals and refunds without any analytics SDK,
so the privacy answers don't change.

## Decide

1. The reverse trial (14 days of Pro for everyone)? (recommended)
2. Price: €14.99/year + €2.49/month (recommended), with or without the trip pass and lifetime?
3. Run the 10-rider check before any code? (recommended)
