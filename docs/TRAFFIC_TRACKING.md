# Measuring downloads, active riders and searches (WHE-551)

Proposal only: nothing is built or deployed yet. Goal: every Monday, one page telling you how
many people saw the app, installed it, came back and searched, so you can judge each marketing
push. Rules kept: no third-party SDK, no account, no identifier of a rider or a phone.

## 0. Your pick: Apple's analytics + campaign links (how to use it)

You chose option 1 on 21 Dec. Nothing to build; this is where to look.

**Where**: [appstoreconnect.apple.com](https://appstoreconnect.apple.com) → Apps → WhereToKite →
**Analytics** tab (also in the App Store Connect iPhone app, under Trends). Set the date range at
the top right to "Last 7 days" and compare with the previous period.

**Monday routine (5 minutes)**, write down 5 numbers each week:

| What | Where in Analytics | Tells you |
|---|---|---|
| Impressions (unique) | Overview | How many saw the icon in the store |
| Product page views (unique) | Overview | How many opened the page |
| Conversion rate | Overview | Is the page convincing (screenshots, texts) |
| First-time downloads, by source and by campaign | Acquisition (Sources, Campaigns) | Which channel brings riders |
| Active devices, sessions, retention day 7 | Usage / Retention | Do they come back (sample only) |

**Campaign links**: in Analytics → Acquisition → Campaigns, use **Generate campaign link**, type a
name per channel (e.g. `ig-dec`, `forum-kiteforum`, `flyer-castelldefels`) and use that link
instead of the plain App Store link. It looks like
`https://apps.apple.com/app/apple-store/id<app id>?pt=<your provider token>&ct=ig-dec&mt=8`.
Downloads from it appear under that campaign name the next day or two. For a flyer, make a QR
code from the link.

**Limits**: figures arrive 1 to 2 days late, counts under 5 are hidden, and usage/retention
only cover riders who share analytics with developers. If you later want real weekly riders
and searches, option 2 below is still open.

## 1. What you get today for free, with no work

**App Store Connect → Analytics** (Apple's data, already collected, nothing to declare):

| Question | Metric | Covers |
|---|---|---|
| Do people find the app? | Impressions, product page views | Everyone |
| Do they install it? | First-time downloads, redownloads, conversion rate | Everyone |
| Where do they come from? | Sources: App Store search, browse, web referrer, app referrer | Everyone |
| Which marketing works? | **Campaign links** (`?ct=instagram-dec` added to the App Store link) | Everyone who taps the link |
| Do they keep it? | Sessions, active devices, deletions, retention day 1 / 7 / 28 | Only riders who share analytics with developers (an iOS setting, often a minority) |

Limits: 1 to 2 days of delay, small numbers hidden below Apple's privacy threshold, and usage
figures are a sample. Good for acquisition, weak for "how many riders actually use it".

**Free win now**: give every channel its own campaign link (a post, a forum, a shop flyer QR
code). Apple then counts downloads per channel. No code, no privacy change.

**Cloudflare dashboard** (Workers & Pages → wheretokite-api): total requests, errors and CPU per
day, plus Workers Logs searchable for 3 days. It counts forecast requests, not riders or
searches (one search sends several requests, and repeat searches are often served from the
phone's own cache, so they never reach the server). Fine as a health check, misleading as usage.

## 2. Anonymous counters (needs code, a deploy and a small privacy update)

### Server side: count what already arrives

The Worker writes one line per forecast request to **Workers Analytics Engine** (Cloudflare's
built-in counter store, free up to 100,000 lines a day, kept 3 months): route, country from
Cloudflare (e.g. `ES`), app build (already in the request's standard iOS header), number of spots,
cache hits. No IP, no ID. Gives: requests per day, by country and by app version (useful to
know when old versions are gone).

### App side: one flag that counts riders without identifying them

The phone remembers, **on the phone only**, the last day it sent a search. On a search it adds
one header to the first forecast request:

- `X-Search: 1` on every search (searches per day, exact even when the cache answers);
- `first-today` on the first search of the day, `first-week` on the first of the ISO week.

The server just adds them up: number of `first-today` = **daily active riders**, `first-week` =
**weekly active riders**, with no ID leaving the phone (same trick as privacy-first analytics
tools). Slight over-count if a rider reinstalls, which is fine at this scale.

Optional, same mechanism: slot picked (morning / afternoon…), drive time bucket, whether a spot
scored Go. Worth it later for product calls; I'd leave it out of v1 of the counters.

### What changes on the privacy side

- **App Privacy (App Store Connect)**: Usage Data → Product Interaction → Analytics is already
  declared (for "How was it?"); searches fit under it. Coarse Location gains the **Analytics**
  purpose (country per search). Both stay "not linked, not tracking". Nothing new to declare.
- **Manifest**: add the Analytics purpose to Coarse Location.
- **/privacy page**: one row: "A count of searches, with your country and app version, no
  identifier: measuring how much the app is used."
- The three places move together, per [App Privacy](APP_STORE_CONNECT.md#5-app-privacy).

## 3. The weekly one-pager

Every Monday morning, one page with last week vs the week before:

```
Week 51 (14–20 Dec)          this wk   last wk
Store impressions              1,240       980
Product page views               310       250
First-time downloads              62        41   (instagram-dec: 18, forum: 9)
Weekly active riders              85        70
Searches                         412       350   (ES 48 %, FR 22 %, PT 9 %…)
Crashes                            1         3
Top app version              1.4 (2)
```

Where it lives matters, because the GitHub repo is public:

1. **Private page on the Worker** (`/stats`, opened with a secret link you bookmark): the
   Worker builds it every Monday from its own counters; you paste nothing. **(recommended)**
2. Same page plus App Store figures pulled automatically: needs an App Store Connect API key
   (you create it, 5 minutes) and more code (Apple's report API is slow and batch-based).
   Worth it after launch if you read the page weekly.
3. A GitHub issue each week: easiest, but the numbers are public.

## 4. Options to pick from

1. **Apple + campaign links only**: no code, no privacy change. Knows downloads per channel,
   not real usage.
2. **1 + server counters + app flag + private weekly page**: about 1 session of work, one app
   release and one Worker deploy, three-line privacy update. Knows downloads, weekly riders and
   searches. **(recommended)**
3. **2 + App Store figures on the same page**: one more session, plus an API key from you.

Cost: well under the free Cloudflare limits (one line per forecast request; a few hundred a day
today). No SDK, no cookie, no account, so the "no account, no tracking" promise holds as worded.

Sources: [Analytics Engine pricing](https://developers.cloudflare.com/analytics/analytics-engine/pricing),
[App Store Connect metrics](https://developer.apple.com/help/app-store-connect/reference/app-metrics),
[Measuring app performance](https://developer.apple.com/app-store/measuring-app-performance).
