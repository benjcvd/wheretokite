---
name: store-screenshots
description: Produce the App Store screenshots of WhereToKite from the real app in the iOS simulator (6.9" iPhone, free plan, reproducible data). Use for each release, or when the UI changes visibly.
---

# Store screenshots

Apple needs iPhone 6.9" screenshots (1320 × 2868 px portrait), 3 to 10 of them, and scales
them down for smaller iPhones. The app is iPhone-only: no iPad set.

## Principles

- The real app, the **free plan** (never `-unlockPro`: v1 ships without Pro, and App Review
  rejects screenshots of features that can't be used).
- A real windy day, not an archived one (Ben's call: the day chip must match the results).
  The free plan shows four days (today + 3), so check the Open-Meteo forecast for the coasts
  within 3 h of Barcelona (Leucate, Tarifa is too far) and run within the four days before, or on the day
  itself, or up to 3 days before; `TEST_RUNNER_SHOTS_DAY=N` (1–3) makes the test pick day N. Start point stays
  Barcelona (`-searchOrigin 41.3874,2.1686`). Sizes: 6.9" (1320 × 2868) and 6.3" (1206 × 2622),
  into `docs/store/6.9/` and `docs/store/6.3/`.
- Suggested set: also "add your own spot" (map pin, then beach direction). (see `docs/APP_STORE_CONNECT.md`, section 4): results list, spot detail with
  the wind chart, "How is this scored?", search, rider profile.

## Steps (since 1.4, WHE-561: captioned, one set per store language)

1. Find a clean Go day in the free plan's four days: run
   `swift run kite --day <yyyy-MM-dd> --slot afternoon --drive 180 --weight 75 --kites 9,12 --level intermediate`
   for today … +3 and pick a day whose top spot is Go with no "overpowered" warning.
2. Boot the 6.9" simulator (`xcrun simctl list devices available | grep "Pro Max"`) and give it a
   clean status bar:
   `xcrun simctl status_bar <id> override --time 9:41 --batteryState charged --batteryLevel 100 --cellularBars 4 --wifiBars 3`
3. Shoot each app language with `StoreScreenshotsTests/testStoreSet` (language-proof: identifiers
   only; Barcelona, 3 h, afternoon, distance off, four starred spots; no `-unlockPro`):
   ```sh
   TEST_RUNNER_STORE_SET=1 TEST_RUNNER_SHOTS_LANG=<en|es|fr|pt-BR> TEST_RUNNER_SHOTS_DAY=<1-3> \
     xcodebuild test -project App/WhereToKite.xcodeproj -scheme WhereToKite \
     -destination 'platform=iOS Simulator,id=<id>' \
     -only-testing:WhereToKiteUITests/StoreScreenshotsTests/testStoreSet -resultBundlePath /tmp/shots-<lang>.xcresult
   xcrun xcresulttool export attachments --path /tmp/shots-<lang>.xcresult --output-path /tmp/shots-<lang>
   ```
   Copy the named attachments (`01-results`, `02-spot`, …; see `manifest.json`) to `<raw>/<lang>/NN-name.png`.
   Run every language the same night: the forecast moves.
4. Look at every raw shot: right day, a Go on top, no truncated text, no Pro badge.
5. `python3 tools/store_captions.py --raw <raw> --out docs/store` writes the captioned set for the
   EN / ES / FR / PT stores into `docs/store/6.9/<lang>/` (1320 × 2868) and `docs/store/6.3/<lang>/`.
   Captions and order live in that script.
6. Card in `review`. `You:` tells Ben to look at `docs/store/6.9/` and drag each language's
   images into App Store Connect, in file order, under that language.

The older, English-only walk (`testStoreScreenshots`, which also shoots "add your own spot") is
still there if a release needs those screens.
