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

## 8. Other ways to make money (20 Dec, after your answer)

You said alerts alone don't justify a subscription and the Pro list feels thin. I agree: today's
Pro is a bundle of small extras. Here are the other models, with honest numbers for 2,000 active riders.

| Model | Rough income at 2,000 active riders | Verdict |
|---|---|---|
| **Ads** (banner or full-screen ads) | €10–40 a month: a niche audience that opens the app 2–3 times a week earns almost nothing | **No.** It breaks "no tracking, no ads", the one promise competitors can't make. Under GDPR, ad networks also need a consent banner and a privacy answer change |
| **Limits on the free plan** (searches a day, favourites) | Pushes some people to pay, but the rest stop coming back | **No on searches.** A rider blocked on a windy morning leaves a 1-star rating. A limit on favourites (3 free) is acceptable but weak |
| **Pay what you want / supporter** (the ScreenZen model): everything free, a "Support Where To Kite" screen with €2.99 / €6.99 / €14.99 one-off, or €9.99/year, and a small badge or app icon as thanks | 1–3% of riders pay, so €100–300 a month. Enough to cover the server and the forecast plan | **Yes, first (recommended).** Fits the honest, rider-built story, needs no paywall design, and passes App Review easily (in-app purchases, nothing locked) |
| **Pro subscription** (the bundle above) | 2–5% at €14.99, so €600–1,500 a year | **Later**, once we know which features riders use, and when there's a real headline feature (see below) |
| **Partners on the spot page**: "Lessons and rentals here" from the local school, paid per listing or by referral | €20–50 a month per school, a few dozen schools possible on famous spots | **Yes, after launch.** Useful to travellers, never ranks the spots, and clearly marked as a partner |
| **Gear affiliate** (kite size advice → link to a shop) | Small, and makes the kite advice look sold | **No** |

**What Pro would need to be worth a subscription:** one feature riders can't get elsewhere. The best
candidates are **"next good day" planning a week ahead for your favourite spots** (the decision card
WHE-311 sits on the free side of this) and **trip mode** (rank a region from anywhere, 7 days out). With
alerts and a widget, that's a real bundle. Today it isn't.

**Recommended path:**
1. Now: keep everything free, and add a **supporter screen** (one-off tips plus an optional yearly
   supporter) with the next releases. It costs about a day of work and teaches us who pays.
2. Spring: sign 2–3 **partner schools** on spots you know (Barcelona, Leucate) as a test.
3. Summer: look at the numbers (WHE-551). If 3% support the app, build Pro around planning and
   trips, and keep the supporters' perks.

## 9. Where it stands (21 Dec)

Parked by you, and kept as an open discussion. Focus now: free app and traffic. The idea you liked for
a future Pro is **one-week trip planning**: rank a region a week out, with the odds that each spot
works on each day. No supporter screen, ads or limits for now.
