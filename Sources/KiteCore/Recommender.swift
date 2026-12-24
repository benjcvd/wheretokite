import Foundation

public struct SpotRecommendation: Sendable, Identifiable {
    public var id: String { spot.id }
    public var spot: Spot
    public var driveMinutes: Double
    /// True when `driveMinutes` is the straight-line estimate rather than a real route ETA
    /// (show it as "~").
    public var driveIsEstimate: Bool
    /// Wind quality of the best session window, 0...100.
    public var windScore: Int
    /// Wind score adjusted for distance (if the user cares), used for ranking.
    public var finalScore: Int
    /// Best window, local hours [start, end).
    public var window: (start: Int, end: Int)?
    public var hours: [HourScore]
    public var reason: String
    /// "High 14:20 · Low 08:05, 20:35" for spots with a tide rule (when the forecast has tides).
    public var tideSummary: String? = nil
    /// The spot's UTC offset: window and tide times are the spot's local time.
    public var utcOffsetSeconds: Int? = nil
    /// Share of the wind score kept after the drive penalty (1 = none), for the explanation.
    public var distanceFactor: Double = 1
    /// The `sessionHours` consecutive hours the wind score is the mean of, local hours
    /// [start, end). Set even when there is no `window` (marginal spots), so the explanation
    /// can show what the score is made of.
    public var scoredHours: (start: Int, end: Int)? = nil
    /// How much the weather models agree here, for the top-ranked spots (nil for the others,
    /// or when the check failed).
    public var confidence: ForecastConfidence? = nil
    /// How likely the rider gets enough wind here, from the weather models (top-ranked spots
    /// only, nil when the models couldn't be compared).
    public var chance: KiteChance? = nil
    /// The grade before uncertain / unlikely wind capped it (nil = not capped).
    public var scoreBeforeChance: Int? = nil
    /// The model check couldn't run here (offline, server down, quota hit): the grade is capped
    /// at Worth a try, since a Go can't be promised without comparing the models (WHE-271).
    public var chanceUnchecked = false
    /// The spot has a tide rule but its sea levels are missing (failed request, or none for that
    /// spot): the grade is capped at Worth a try, since the water may be gone (WHE-570).
    public var tideUnchecked = false
    /// The grade before the missing tide capped it (nil = not capped).
    public var scoreBeforeTide: Int? = nil
    /// Go / Worth a try / Long shot / No go, read off the final grade.
    public var kiteVerdict: KiteVerdict { KiteVerdict(grade: finalScore) }
    /// Set when this spot would be a Go but the day is too far ahead to promise one: the grade
    /// was a Go before the chance capped it. The app then says "Looks promising" (Ben, WHE-89).
    public var goHeldBack: GoHeldBack? {
        guard let why = chance?.goHeldBack, let before = scoreBeforeChance,
              KiteVerdict(grade: before) == .go, kiteVerdict == .worthATry else { return nil }
        return why
    }

    /// For a "No go": the safety rule behind it, when there is one ("thunderstorm risk",
    /// "kiting banned", "dark", "offshore", "models disagree on direction"), from the hours the score is made of.
    public var safetyReason: String? {
        guard kiteVerdict == .noGo else { return nil }
        let slice = scoredHours.map { s in hours.filter { $0.wind.hour >= s.start && $0.wind.hour < s.end } } ?? hours
        let problem = Recommender.mainProblem(slice.isEmpty ? hours : slice)
        return ["too late", "thunderstorm risk", "kiting banned", "dark", "offshore", Scorer.directionDisagreementFlag].contains(problem) ? problem : nil
    }
    /// For a not-kiteable row: the one-word reason, from the hours the score is made of
    /// (WHE-219). Same priority as `Recommender.mainProblem`: safety first.
    public var noGoReason: NoGoReason {
        guard !hours.isEmpty else { return .noForecast }
        let slice = scoredHours.map { s in hours.filter { $0.wind.hour >= s.start && $0.wind.hour < s.end } } ?? hours
        return NoGoReason(problem: Recommender.mainProblem(slice.isEmpty ? hours : slice))
    }
    /// True when an hour the score is made of (best window, else the scored hours) is
    /// side-offshore and still scores: the app shows "Side-offshore: stay upwind" (WHE-75, WHE-160).
    public var hasSideOffshore: Bool {
        let range = window ?? scoredHours
        let slice = range.map { r in hours.filter { $0.wind.hour >= r.start && $0.wind.hour < r.end } } ?? hours
        return slice.contains { $0.score > 0 && $0.flags.contains("side-offshore") }
    }
    /// Local hour (spot time) a thunderstorm is forecast to start, when it comes during the
    /// session or soon after it (`ScoringRules.stormAlertHoursAfter`): "Storm from 4 pm".
    public var stormFrom: Int? = nil

    public init(spot: Spot, driveMinutes: Double, driveIsEstimate: Bool, windScore: Int, finalScore: Int,
                window: (start: Int, end: Int)?, hours: [HourScore], reason: String) {
        self.spot = spot
        self.driveMinutes = driveMinutes
        self.driveIsEstimate = driveIsEstimate
        self.windScore = windScore
        self.finalScore = finalScore
        self.window = window
        self.hours = hours
        self.reason = reason
    }

    /// Kite suggested for the best window.
    public var suggestedKite: KiteRange? {
        guard let window else { return nil }
        return hours.first { $0.wind.hour >= window.start && $0.kite != nil }?.kite
    }

    /// Every kite of the quiver that works for the whole best window (the window's average wind
    /// stays inside its range every hour), best first: the suggested kite, then the others by
    /// how close the window's wind is to their sweet spot. Display only: scoring keeps using
    /// the best kite per hour.
    public func workingKites(in quiver: [KiteRange]) -> [KiteRange] {
        guard let window else { return [] }
        let winds = hours.filter { $0.wind.hour >= window.start && $0.wind.hour < window.end && $0.kite != nil }
            .map(\.wind.speedKn)
        guard !winds.isEmpty else { return [] }
        let mean = winds.reduce(0, +) / Double(winds.count)
        let suggested = suggestedKite
        let others = quiver
            .filter { k in k.size != suggested?.size && winds.allSatisfy { $0 >= k.minKn && $0 <= k.maxKn } }
            .sorted { abs(mean - $0.optimalKn) / ($0.maxKn - $0.minKn) < abs(mean - $1.optimalKn) / ($1.maxKn - $1.minKn) }
        return (suggested.map { [$0] } ?? []) + others
    }
}

/// What a search cost, for diagnostics and quota monitoring.
public struct SearchStats: Sendable {
    /// Spots within straight-line reach (estimate ≤ max drive × `reachSlack`).
    public var inReach = 0
    /// Spots whose forecast was requested (after the `maxForecastSpots` cap).
    public var forecastSpots = 0
    /// Spots sent to the drive-time provider for a real ETA.
    public var etaRequested = 0
    /// Real ETAs received.
    public var etaReceived = 0
    /// Spots whose forecast couldn't be fetched (service busy / over quota): they are missing
    /// from the ranking, which the app says.
    public var forecastMissing = 0
    /// Set when the fetch failed and old cached forecasts were used instead: when the oldest
    /// of them was fetched. The app says "Offline: forecast from 3 h ago" (WHE-147).
    public var staleSince: Date?
}

public struct SearchResult: Sendable {
    public var request: SearchRequest
    /// The top spot's forecast confidence.
    public var confidence: ForecastConfidence? { recommendations.first?.confidence }
    public var recommendations: [SpotRecommendation]
    /// Spots within straight-line reach that were dropped, with why.
    public var excluded: [(Spot, String)]
    public var stats = SearchStats()
    /// Straight-line distance from the start point to the nearest spot in the catalogue
    /// (user spots included), nil when there is no spot at all.
    public var nearestSpotKm: Double?
    /// No result because the start point is far from every spot, e.g. in the US where App
    /// Review tests: the app says to pick another start point (WHE-151), instead of
    /// "allow a longer drive". Set from `Recommender.coverageKm`.
    public var outsideCoverage = false
    /// Today, and no spot has an hour left that the rider can reach in time: the session is
    /// over (WHE-161). The app says so and points to tomorrow.
    public var sessionOver: Bool {
        !recommendations.isEmpty && recommendations.allSatisfy { rec in
            !rec.hours.isEmpty && rec.hours.allSatisfy { $0.flags.first == "too late" }
        }
    }
}

/// Ranks spots for a day.
///
/// Flow, designed for hundreds of spots and drives up to 10 h:
/// 1. Straight-line reach: keep spots whose estimated drive (`estimator`) is within
///    `reachSlack` × max drive — permissive, since the estimate may overshoot a real route.
/// 2. Cap: only the `maxForecastSpots` nearest are forecast (Open-Meteo quota).
/// 3. Forecast + score everything, with the estimate as provisional drive time.
/// 4. Verify: real ETAs (Apple Maps) only for the top `verifyTop` + `verifyMargin` scoring
///    spots; re-filter by max drive and re-rank. Repeat while unverified spots remain in the
///    top `verifyTop`, within `maxETARequests` per search (MapKit throttles ~50/min).
/// 5. Spots never verified keep the estimate (`driveIsEstimate`) and are dropped if it
///    exceeds the max drive.
/// 6. Chance to kite: the weather models are compared at the top `confidenceTop` spots (one
///    request): uncertain wind caps the grade at 69 (Maybe at best), unlikely wind at 39 (No),
///    and the list is re-ranked on the grade. Spots that move up into the top are checked in a
///    further round (`chanceRounds` at most).
public struct Recommender: Sendable {
    public var spots: [Spot]
    public var forecast: ForecastProvider
    public var driveTime: DriveTimeProvider
    public var confidence: ConfidenceProvider?
    public var rules = ScoringRules()
    /// Islands only reachable by boat (`SpotCatalog.islands`). Their spots are searched only
    /// from the same island, and mainland spots only from the mainland.
    public var islands: [Island] = []

    /// Provisional drive times, and the reach pre-filter.
    public var estimator = StraightLineDriveTime()
    /// Spots whose estimate is up to 20 % over the max are still fetched and may be verified:
    /// the estimator overshoots real long motorway trips by up to ~15 %.
    public var reachSlack = 1.2
    /// Max spots forecast per search, nearest first. Each costs one Open-Meteo call
    /// (free tier: 600/min, 5,000/h, 10,000/day per IP): 400 keeps one uncached search
    /// under the per-minute limit and allows ~12 uncached searches an hour; the 2 h disk
    /// cache makes repeats free.
    public var maxForecastSpots = 400
    /// How many top-ranked spots must carry a real ETA.
    public var verifyTop = 25
    /// Extra spots verified in the first round, so spots promoted when a top spot turns out
    /// to be too far usually already have their ETA.
    public var verifyMargin = 10
    /// Hard cap on real ETA requests per search (MapKit throttles at ~50/min per app).
    public var maxETARequests = 45
    /// Spots whose models are compared (step 6), best first. One request whatever the number,
    /// but each location counts against the Open-Meteo quota (with 4 models, more than once).
    public var confidenceTop = 10
    /// Requests at most for step 6 (spots promoted by a cap get checked in the next round).
    public var chanceRounds = 3
    /// How far ahead the chance may say Go (no Go beyond +3 days, same everywhere).
    public var goPolicy = GoPolicy()
    /// A start point with no spot within this distance is outside the coverage (WHE-151).
    /// 500 km: every big city of the EU, Norway and Morocco has a spot nearer (Warsaw 317,
    /// Belgrade 303, Ouarzazate 277); Kyiv (674), Moscow and Iceland don't. Works the same in
    /// any country the catalogue adds: the check is distance only, never a region list.
    public var coverageKm = 500.0

    public init(spots: [Spot], forecast: ForecastProvider, driveTime: DriveTimeProvider,
                confidence: ConfidenceProvider? = ConfidenceEstimator()) {
        self.spots = spots
        self.forecast = forecast
        self.driveTime = driveTime
        self.confidence = confidence
    }

    struct Candidate {
        var spot: Spot
        var km: Double
        var estimate: Double
        var hours: [HourScore] = []
        var rec: SpotRecommendation?
        var tideSummary: String?
        var tideUnchecked = false
        var utcOffset: Int?
    }

    /// Step 1–2: spots in straight-line reach, nearest first, capped. Returns the kept spots
    /// and the in-reach spots dropped by the cap.
    func reachable(from origin: Coordinate, maxDriveMinutes: Double, estimator: StraightLineDriveTime,
                   slack: Double, anyDistance: Bool = false) -> (kept: [Candidate], capped: [Candidate]) {
        var inReach: [Candidate] = []
        if anyDistance {
            // Favourites: every spot counts, nearest first (no continent, island or drive filter).
            let all = spots.map { Candidate(spot: $0, km: Geo.distanceKm(origin, $0.coordinate),
                                            estimate: estimator.minutes(from: origin, to: $0)) }
                .sorted { ($0.estimate, $0.spot.id) < ($1.estimate, $1.spot.id) }
            let n = max(0, maxForecastSpots)
            return (Array(all.prefix(n)), Array(all.dropFirst(n)))
        }
        let originIsland = islands.first { $0.contains(origin) }?.id
        let continent = Continent.of(origin)
        for spot in spots where Continent.of(spot.coordinate) == continent
            && Self.sameSideOfTheWater(spot, originIsland: originIsland, islands: islands) {
            let km = Geo.distanceKm(origin, spot.coordinate)
            let est = estimator.minutes(from: origin, to: spot)
            if est <= maxDriveMinutes * slack { inReach.append(Candidate(spot: spot, km: km, estimate: est)) }
        }
        inReach.sort { ($0.estimate, $0.spot.id) < ($1.estimate, $1.spot.id) }
        let n = max(0, maxForecastSpots)
        return (Array(inReach.prefix(n)), Array(inReach.dropFirst(n)))
    }

    /// Reachable without a boat: the spot is on the origin's island, or both are on the
    /// mainland. A ferry spot outside every known island outline is never reachable.
    static func sameSideOfTheWater(_ spot: Spot, originIsland: String?, islands: [Island]) -> Bool {
        let spotIsland = spot.island
            ?? islands.first { $0.contains(spot.coordinate) }?.id   // user spots
            ?? (spot.access == "ferry" ? "unknown island" : nil)
        return spotIsland == originIsland
    }

    static func ranks(_ a: SpotRecommendation, before b: SpotRecommendation) -> Bool {
        (a.finalScore, a.windScore, -a.driveMinutes) != (b.finalScore, b.windScore, -b.driveMinutes)
            ? (a.finalScore, a.windScore, -a.driveMinutes) > (b.finalScore, b.windScore, -b.driveMinutes)
            : a.spot.id < b.spot.id
    }

    /// Step 4: which spots to ask a real ETA for, given the current ranking (best first).
    /// Only when an unverified spot sits in the top `verifyTop` (scoring > 0); then all
    /// unverified spots of the top `verifyTop + margin`, at most `budget`.
    static func etaSelection(ranked: [SpotRecommendation], asked: Set<String>, verifyTop: Int,
                             margin: Int, budget: Int) -> [String] {
        let positive = ranked.filter { $0.finalScore > 0 }
        guard budget > 0, positive.prefix(verifyTop).contains(where: { !asked.contains($0.id) }) else { return [] }
        return Array(positive.prefix(verifyTop + margin).map(\.id).filter { !asked.contains($0) }.prefix(budget))
    }

    public func search(_ request: SearchRequest, profile: RiderProfile, today: String) async throws -> SearchResult {
        let maxDrive = request.anyDistance ? .infinity : request.maxDriveMinutes
        // A straight-line provider IS the estimate: use its calibration, no verify round.
        let estimatesOnly = driveTime.providesEstimates
        let estimator = (driveTime as? StraightLineDriveTime) ?? self.estimator
        var stats = SearchStats()
        var excluded: [(Spot, String)] = []

        let (reach, capped) = reachable(from: request.origin, maxDriveMinutes: maxDrive, estimator: estimator,
                                        slack: estimatesOnly ? 1 : reachSlack, anyDistance: request.anyDistance)
        stats.inReach = reach.count + capped.count
        stats.forecastSpots = reach.count
        excluded += capped.map { ($0.spot, "beyond the \(maxForecastSpots) nearest spots") }

        var estimates = Dictionary(reach.map { ($0.spot.id, $0.estimate) }, uniquingKeysWith: { a, _ in a })
        if estimatesOnly, !(driveTime is StraightLineDriveTime) {
            estimates.merge(await driveTime.driveMinutes(from: request.origin, to: reach.map(\.spot))) { _, b in b }
        }

        // Wave height only when the rider picked flat or wavy water (WHE-286).
        let forecasts = (try await forecast.forecasts(for: reach.map(\.spot), days: [request.day],
                                                      waves: request.water != .either)[request.day] ?? [:])
            .mapValues { $0.pinned(to: request.windModel) }
        stats.staleSince = forecasts.values.compactMap(\.staleSince).min()
        let scorer = Scorer(profile: profile, intensity: request.intensity, rules: rules)

        // Step 3: score everything with provisional drive times.
        var cands: [String: Candidate] = [:]
        for var c in reach {
            guard let day = forecasts[c.spot.id] else {
                excluded.append((c.spot, "no forecast"))
                stats.forecastMissing += 1
                continue
            }
            c.hours = day.hours
                .filter { request.hours.contains($0.hour) }
                .map { scorer.score($0, sides: c.spot.allSides) }
            c.hours = Self.applySafety(c.spot, to: c.hours, day: request.day)
            c.hours = Self.applyStormBuffer(c.hours, day: day.hours, rules: rules)
            c.hours = Self.applyTide(c.spot.tide, to: c.hours, day: day.hours, rules: rules)
            c.hours = Self.applyPreferences(c.spot, to: c.hours, request: request, rules: rules)
            c.estimate = estimates[c.spot.id] ?? c.estimate
            c.utcOffset = day.utcOffsetSeconds
            c.rec = recommend(c.spot, hours: c.hours, drive: c.estimate, request: request, driveIsEstimate: true,
                              weights: profile.scoreWeights, utcOffset: c.utcOffset)
            if c.spot.tide != nil { c.rec?.tideSummary = Self.tideSummary(day.hours, rules: rules) }
            c.tideSummary = c.rec?.tideSummary
            c.tideUnchecked = c.spot.tide != nil && day.isMissingTide
            if c.tideUnchecked { c.rec?.capForUncheckedTide(rules) }
            c.rec?.utcOffsetSeconds = c.utcOffset
            if let rec = c.rec { c.rec?.stormFrom = Self.stormStart(rec, day: day.hours, searched: request.hours, rules: rules) }
            cands[c.spot.id] = c
        }

        // Step 4: verify the top candidates with real ETAs.
        if !estimatesOnly {
            var asked = Set<String>()
            var round = 0
            while true {
                let ranked = cands.values.compactMap(\.rec).sorted(by: Self.ranks)
                let ids = Self.etaSelection(ranked: ranked, asked: asked, verifyTop: verifyTop,
                                            margin: round == 0 ? verifyMargin : 0,
                                            budget: maxETARequests - stats.etaRequested)
                if ids.isEmpty { break }
                round += 1
                asked.formUnion(ids)
                stats.etaRequested += ids.count
                let real = await driveTime.driveMinutes(from: request.origin, to: ids.compactMap { cands[$0]?.spot })
                stats.etaReceived += real.count
                for (id, minutes) in real {
                    guard let c = cands[id] else { continue }
                    if minutes > maxDrive {
                        excluded.append((c.spot, Self.driveText(minutes) + " drive"))
                        cands[id] = nil
                    } else {
                        cands[id]?.rec = recommend(c.spot, hours: c.hours, drive: minutes, request: request,
                                                   driveIsEstimate: false, weights: profile.scoreWeights,
                                                   utcOffset: c.utcOffset)
                        cands[id]?.rec?.tideSummary = c.tideSummary
                        if c.tideUnchecked { cands[id]?.rec?.capForUncheckedTide(rules) }
                        cands[id]?.rec?.utcOffsetSeconds = c.utcOffset
                        cands[id]?.rec?.stormFrom = c.rec?.stormFrom
                    }
                }
            }
        }

        // Step 5: unverified spots stand or fall on their estimate.
        var recs: [SpotRecommendation] = []
        for c in cands.values {
            guard let rec = c.rec else { continue }
            if rec.driveIsEstimate, rec.driveMinutes > maxDrive {
                excluded.append((c.spot, Self.driveText(rec.driveMinutes, estimate: true) + " drive (estimated)"))
            } else {
                recs.append(rec)
            }
        }
        recs.sort(by: Self.ranks)
        if let confidence {
            recs = await checkChance(recs, confidence: confidence, scorer: scorer, request: request, today: today,
                                     forecasts: forecasts)
        }

        var result = SearchResult(request: request, recommendations: recs, excluded: excluded, stats: stats)
        result.nearestSpotKm = spots.lazy.map { Geo.distanceKm(request.origin, $0.coordinate) }.min()
        result.outsideCoverage = recs.isEmpty && (result.nearestSpotKm ?? .infinity) > coverageKm
        return result
    }

    /// Step 6: compare the models at the top spots that score, turn their agreement into a
    /// chance to kite, cap the grade where wind is uncertain / unlikely and re-rank. Repeats for
    /// spots that move up into the top. A failed check caps those spots at Worth a try and flags
    /// them (`chanceUnchecked`): no Go without the models compared (WHE-271).
    func checkChance(_ ranked: [SpotRecommendation], confidence: ConfidenceProvider, scorer: Scorer,
                     request: SearchRequest, today: String,
                     forecasts: [String: DayForecast] = [:]) async -> [SpotRecommendation] {
        var out = ranked
        var checked = Set<String>()
        for _ in 0..<max(0, chanceRounds) {
            let todo = out.prefix(max(0, confidenceTop)).filter { $0.finalScore > 0 && !checked.contains($0.id) }
            guard !todo.isEmpty else { break }
            checked.formUnion(todo.map(\.id))
            // Each model's best 2 h is looked for over the searched hours, as in the tuning.
            // The models' winds come with the forecast already fetched: no second request (WHE-285).
            let queries = todo.map {
                ConfidenceQuery(coordinate: $0.spot.coordinate, hours: request.hours, forecast: forecasts[$0.id])
            }
            guard let confs = try? await confidence.estimates(for: queries, day: request.day, today: today),
                  confs.count == queries.count else {
                for rec in todo {
                    guard let i = out.firstIndex(where: { $0.id == rec.id }) else { continue }
                    out[i].chanceUnchecked = true
                    if out[i].finalScore > rules.uncertainWindMaxScore {
                        out[i].scoreBeforeChance = out[i].finalScore
                        out[i].finalScore = rules.uncertainWindMaxScore
                    }
                }
                out.sort(by: Self.ranks)
                break
            }
            for (rec, c) in zip(todo, confs) {
                guard let i = out.firstIndex(where: { $0.id == rec.id }) else { continue }
                out[i].confidence = c
                // Hours safety closed (storm, ban, dark) or out of reach can't make the chance.
                let open = Set(rec.hours.filter { h in
                    !["too late", "thunderstorm risk", "kiting banned", "dark"].contains(h.flags.first ?? "")
                }.map(\.wind.hour))
                let levels = Dictionary(rec.hours.compactMap { h in h.wind.seaLevelM.map { (h.wind.hour, $0) } },
                                        uniquingKeysWith: { a, _ in a })
                guard let chance = scorer.kiteChance(models: c.modelHours, sides: rec.spot.allSides,
                                                     hours: open, seaLevels: levels, leadDays: c.leadDays,
                                                     policy: goPolicy) else { continue }
                out[i].chance = chance
                let cap = switch chance.outlook {
                case .likely: Int.max
                case .uncertain: rules.uncertainWindMaxScore
                case .unlikely: rules.unlikelyWindMaxScore
                }
                if out[i].finalScore > cap {
                    out[i].scoreBeforeChance = out[i].finalScore
                    out[i].finalScore = cap
                }
            }
            out.sort(by: Self.ranks)
        }
        return out
    }

    /// When nothing works on the searched day: the first of `days` with a spot scoring at least
    /// `minimum` within the same drive and hours. A quick screen on the forecasts the search
    /// already cached (straight-line drives, no model check) skips the flat days; a day that
    /// passes is then confirmed with the full search (real drives, the models' chance cap), so
    /// the card promises exactly what that day's search shows (WHE-136).
    public func nextGoodWindow(for request: SearchRequest, days: [String], profile: RiderProfile,
                               minimum: Int, today: String) async -> (day: String, recommendation: SpotRecommendation)? {
        let (reach, _) = reachable(from: request.origin, maxDriveMinutes: request.maxDriveMinutes,
                                   estimator: estimator, slack: 1, anyDistance: request.anyDistance)
        guard !reach.isEmpty, !days.isEmpty,
              let forecasts = try? await forecast.forecasts(for: reach.map(\.spot), days: days,
                                                          waves: request.water != .either) else { return nil }
        let scorer = Scorer(profile: profile, intensity: request.intensity, rules: rules)
        for day in days.sorted() {
            var r = request
            r.day = day
            var best: SpotRecommendation?
            for c in reach {
                guard let f = forecasts[day]?[c.spot.id]?.pinned(to: r.windModel) else { continue }
                let rec = score(c.spot, forecast: f, drive: c.estimate, driveIsEstimate: true, request: r,
                                scorer: scorer, weights: profile.scoreWeights)
                if best.map({ Self.ranks(rec, before: $0) }) ?? true { best = rec }
            }
            guard let best, best.finalScore >= minimum else { continue }
            if Task.isCancelled { return nil }
            if let full = try? await search(r, profile: profile, today: today),
               let top = full.recommendations.first, top.finalScore >= minimum {
                return (day, top)
            }
        }
        return nil
    }

    func recommend(_ spot: Spot, hours: [HourScore], drive: Double, request: SearchRequest,
                   driveIsEstimate: Bool = false, weights: ScoreWeights = ScoreWeights(),
                   utcOffset: Int? = nil) -> SpotRecommendation {
        // Today: hours over, or over by the time the rider gets there, can't be the session.
        let hours = Self.applyArrival(hours, from: Self.firstReachableHour(
            now: request.now, utcOffset: utcOffset, day: request.day, driveMinutes: drive))
        // Best run of `sessionHours` consecutive hours.
        let n = min(rules.sessionHours, hours.count)
        var bestStart = 0, bestMean = 0.0
        if n > 0 {
            for i in 0...(hours.count - n) {
                let mean = hours[i..<i + n].map(\.score).reduce(0, +) / Double(n)
                if mean > bestMean { bestMean = mean; bestStart = i }
            }
        }
        let windScore = Int((bestMean * 100).rounded())

        // Extend the window to all adjacent hours that are still good.
        var window: (Int, Int)?
        if bestMean >= 0.4 {
            let threshold = max(0.4, bestMean * 0.7)
            var lo = bestStart, hi = bestStart + n - 1
            while lo > 0, hours[lo - 1].score >= threshold { lo -= 1 }
            while hi < hours.count - 1, hours[hi + 1].score >= threshold { hi += 1 }
            // The best run itself may hold a poor hour (one great hour + one too light still
            // averages 0.5): don't advertise it as part of the window.
            while lo < hi, hours[lo].score < threshold { lo += 1 }
            while hi > lo, hours[hi].score < threshold { hi -= 1 }
            window = (hours[lo].wind.hour, hours[hi].wind.hour + 1)
        }

        var final = bestMean
        var distanceFactor = 1.0
        if request.distanceMatters, request.maxDriveMinutes > 0 {
            let penalty = rules.maxDistancePenalty * weights.distance
            distanceFactor = max(0, 1 - penalty * min(1, drive / request.maxDriveMinutes))
            final *= distanceFactor
        }

        var rec = SpotRecommendation(
            spot: spot, driveMinutes: drive, driveIsEstimate: driveIsEstimate, windScore: windScore,
            finalScore: Int((final * 100).rounded()), window: window, hours: hours,
            reason: reason(hours: hours, bestStart: bestStart, n: n, window: window,
                           driveText: Self.driveText(drive, estimate: driveIsEstimate)))
        rec.distanceFactor = distanceFactor
        if n > 0 { rec.scoredHours = (hours[bestStart].wind.hour, hours[bestStart + n - 1].wind.hour + 1) }
        return rec
    }

    /// "45 min", "7h05", "~3h20" (estimate).
    public static func driveText(_ minutes: Double, estimate: Bool = false) -> String {
        let m = Int(minutes.rounded())
        let text = m < 60 ? "\(m) min" : String(format: "%dh%02d", m / 60, m % 60)
        return (estimate ? "~" : "") + text
    }

    func reason(hours: [HourScore], bestStart: Int, n: Int, window: (Int, Int)?, driveText: String) -> String {
        guard n > 0 else { return "no forecast · \(driveText)" }
        let slice = hours[bestStart..<bestStart + n]
        let speeds = slice.map(\.wind.speedKn), gusts = slice.map(\.wind.gustKn)
        let lo = Int(speeds.min()!.rounded()), hi = Int(speeds.max()!.rounded())
        let wind = (lo == hi ? "\(hi)" : "\(lo)–\(hi)") + String(format: " kn (gusts %.0f)", gusts.max()!)
        let dir = Geo.compassName(Geo.circularStats(slice.map(\.wind.directionDeg)).mean)

        guard let window else {
            return "\(Self.mainProblem(hours)) · \(wind) \(dir) · \(driveText)"
        }

        let angles = slice.compactMap(\.relativeAngle)
        let side = angles.isEmpty ? "" : " " + Self.angleName(angles.reduce(0, +) / Double(angles.count))
        let kite = slice.compactMap(\.kite).first.map { String(format: " · %g m", $0.size) } ?? ""
        let sideName = Self.mainSide(slice).map { " · \($0)" } ?? ""
        let extra = Set(slice.flatMap(\.flags)).sorted().map { " · ⚠︎ \($0)" }.joined()
        return String(format: "%02d:00–%02d:00 · ", window.0, window.1) + wind + " \(dir)\(side)\(sideName)\(kite) · \(driveText)\(extra)"
    }

    /// Why a spot with no good window isn't a go: "thunderstorm risk", "offshore", "too light"…
    /// Safety first: storms, bans and offshore beat "too light" when both apply.
    public static func mainProblem(_ hours: [HourScore]) -> String {
        // Hours out of reach today only explain a no-go when no hour is left.
        let reachable = hours.filter { $0.flags.first != "too late" }
        if reachable.isEmpty, !hours.isEmpty { return "too late" }
        let flags = Set(reachable.flatMap(\.flags))
        return flags.contains("thunderstorm risk") ? "thunderstorm risk"
            : flags.contains("kiting banned") ? "kiting banned"
            : flags.contains("offshore component") ? (onlyDisagreementOffshore(reachable) ? Scorer.directionDisagreementFlag : "offshore")
            : flags.contains("dark") && !flags.contains("too light") ? "dark"
            : flags.contains("too light") ? "too light"
            : flags.contains("too strong for level") ? "too strong for level"
            : flags.contains("too strong for quiver") ? "too strong for quiver"
            : flags.contains("tide too low") ? "tide too low"
            : flags.contains("tide too high") ? "tide too high"
            : reachable.flatMap(\.flags).first ?? "poor conditions"
    }

    /// Every offshore hour is offshore only on one model's direction (WHE-231): the row says
    /// the direction is unclear rather than "offshore" under a wind arrow that points onshore.
    static func onlyDisagreementOffshore(_ hours: [HourScore]) -> Bool {
        hours.filter { $0.flags.contains("offshore component") }
            .allSatisfy { $0.flags.contains(Scorer.directionDisagreementFlag) }
    }

    /// Today only: the first local hour (spot time) the rider can be on the water, now + drive
    /// rounded up to the next full hour, in the rider's favour since most drives are estimates.
    /// 24 or more = nothing left today; nil = no cut (no clock, or a later day). Without the
    /// spot's UTC offset, the device's is used.
    static func firstReachableHour(now: Date?, utcOffset: Int?, day: String, driveMinutes: Double) -> Int? {
        guard let now else { return nil }
        let offset = utcOffset ?? TimeZone.current.secondsFromGMT(for: now)
        let local = now.addingTimeInterval(TimeInterval(offset))
        let gmt = TimeZone(identifier: "GMT")!
        let localDay = DayString.from(local, timeZone: gmt)
        if localDay < day { return nil }
        if localDay > day { return 24 }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = gmt
        let c = calendar.dateComponents([.hour, .minute, .second], from: local)
        let arrival = Double((c.hour ?? 0) * 60 + (c.minute ?? 0)) + Double(c.second ?? 0) / 60 + max(0, driveMinutes)
        return Int((arrival / 60).rounded(.up))
    }

    /// Hours before `first` score 0, flagged "too late" (first flag: it trumps the rest).
    static func applyArrival(_ hours: [HourScore], from first: Int?) -> [HourScore] {
        guard let first else { return hours }
        return hours.map { h in
            guard h.wind.hour < first else { return h }
            var h = h
            h.score = 0
            h.flags.insert("too late", at: 0)
            return h
        }
    }

    /// Hard limits beyond the wind itself: thunderstorm risk, darkness and seasonal bans score
    /// 0 whatever the wind; rain only gets a flag.
    static func applySafety(_ spot: Spot, to hours: [HourScore], day: String) -> [HourScore] {
        hours.map { h in
            var h = h
            let reason: String? = h.wind.stormRisk ? "thunderstorm risk"
                : spot.isBanned(day: day, hour: h.wind.hour) ? "kiting banned"
                : h.wind.isDaylight == false ? "dark"
                : nil
            if let reason {
                h.score = 0
                h.flags.insert(reason, at: 0)
            } else {
                // Rain: visibility and comfort. -15 % from 2 mm/h, -40 % from 5 mm/h.
                let rain = h.wind.precipitationMm ?? 0
                if rain >= 5 {
                    h.score *= 0.6
                    h.flags.append("heavy rain")
                } else if rain >= 1 {
                    if rain >= 2 { h.score *= 0.85 }
                    h.flags.append("rain")
                }
                if h.wind.unstableAir { h.flags.append("unstable air") }
            }
            return h
        }
    }

    /// The rider's flat / wavy and weather choices (WHE-221): each hour keeps its factor's
    /// share of the score. Flags say why when it costs something: "waves", "no waves",
    /// "grey weather", "rain" (unless the rain is already flagged).
    static func applyPreferences(_ spot: Spot, to hours: [HourScore], request: SearchRequest,
                                 rules: ScoringRules) -> [HourScore] {
        guard request.water != .either || request.weather != .any else { return hours }
        return hours.map { h in
            var h = h
            if request.water != .either {
                let f = rules.waterFactor(request.water, waterType: spot.waterType, waveHeightM: h.wind.waveHeightM)
                h.waterFactor = f
                h.score *= f
                if f < 0.9 { h.flags.append(request.water == .flat ? "waves" : "no waves") }
            }
            if request.weather != .any {
                let f = rules.weatherFactor(request.weather, hour: h.wind)
                h.weatherFactor = f
                h.score *= f
                let wet = f <= 0.5
                if f < 1, !(wet && h.flags.contains { $0 == "rain" || $0 == "heavy rain" }) {
                    h.flags.append(wet ? "rain" : "grey weather")
                }
            }
            return h
        }
    }

    /// The hour just before a storm hour (from the whole day's forecast, so a storm right after
    /// the searched hours counts too) keeps `preStormFactor` of its score, flagged
    /// "storm nearby". Storm hours themselves are already 0 (`applySafety`).
    static func applyStormBuffer(_ hours: [HourScore], day: [HourlyWind], rules: ScoringRules) -> [HourScore] {
        let stormHours = Set(day.filter(\.stormRisk).map(\.localTime))
        guard !stormHours.isEmpty else { return hours }
        return hours.map { h in
            guard !h.wind.stormRisk, let next = Self.nextHour(h.wind.localTime), stormHours.contains(next) else { return h }
            var h = h
            h.score *= rules.preStormFactor
            h.flags.append("storm nearby")
            return h
        }
    }

    /// "2026-08-24T15:00" → "2026-08-24T16:00"; nil at the end of the day.
    static func nextHour(_ localTime: String) -> String? {
        let h = Int(localTime.dropFirst(11).prefix(2)) ?? 0
        guard h < 23 else { return nil }
        return String(localTime.prefix(11)) + String(format: "%02d", h + 1) + String(localTime.dropFirst(13))
    }

    /// First storm hour from the start of the rider's session (best window, else the scored
    /// hours) to the later of the searched hours' end and `stormAlertHoursAfter` past the session.
    static func stormStart(_ rec: SpotRecommendation, day: [HourlyWind], searched: ClosedRange<Int>,
                           rules: ScoringRules) -> Int? {
        guard let session = rec.window ?? rec.scoredHours else { return nil }
        let last = max(searched.upperBound, session.end - 1 + rules.stormAlertHoursAfter)
        return day.first { $0.stormRisk && $0.hour >= session.start && $0.hour <= last }?.hour
    }

    /// Tide state per hour from the day's sea levels: 0 = low water, 1 = high water. nil when
    /// the forecast has no tide or the tide is too small to matter.
    static func tideStates(_ day: [HourlyWind], rules: ScoringRules) -> [String: Double]? {
        let levels = day.compactMap(\.seaLevelM)
        guard let lo = levels.min(), let hi = levels.max(), hi - lo >= rules.minTidalRange else { return nil }
        var out: [String: Double] = [:]
        for h in day { if let m = h.seaLevelM { out[h.localTime] = (m - lo) / (hi - lo) } }
        return out
    }

    /// Scales each hour by the spot's tide window; hours outside it score 0 with a flag. Without
    /// sea levels the hours stay as they are and `capForUncheckedTide` holds the grade.
    static func applyTide(_ rule: String?, to hours: [HourScore], day: [HourlyWind], rules: ScoringRules) -> [HourScore] {
        guard let rule, let states = tideStates(day, rules: rules) else { return hours }
        return hours.map { h in
            guard let f = states[h.wind.localTime] else { return h }
            let k = rules.tideFactor(rule: rule, f: f)
            guard k < 1 else { var h = h; h.tideFactor = 1; return h }
            var h = h
            h.tideFactor = k
            if h.score > 0 { h.flags.append(f < 0.5 ? "tide too low" : "tide too high") }
            h.score *= k
            return h
        }
    }

    /// "High 14:20 · Low 08:05, 20:35": hourly extremes, refined with a parabola through the
    /// neighbouring hours.
    static func tideSummary(_ day: [HourlyWind], rules: ScoringRules) -> String? {
        let pts = day.compactMap { h in h.seaLevelM.map { (h.hour, $0) } }
        guard pts.count >= 3, let lo = pts.map(\.1).min(), let hi = pts.map(\.1).max(),
              hi - lo >= rules.minTidalRange else { return nil }
        var highs: [String] = [], lows: [String] = []
        for i in 1..<(pts.count - 1) {
            let (a, b, c) = (pts[i - 1].1, pts[i].1, pts[i + 1].1)
            let isHigh = b >= a && b > c, isLow = b <= a && b < c
            guard isHigh || isLow else { continue }
            let denom = a - 2 * b + c
            let shift = denom == 0 ? 0 : max(-0.5, min(0.5, 0.5 * (a - c) / denom))
            let minutes = Int(((Double(pts[i].0) + shift) * 60).rounded())
            let t = String(format: "%02d:%02d", (minutes / 60 + 24) % 24, (minutes % 60 + 60) % 60)
            if isHigh { highs.append(t) } else { lows.append(t) }
        }
        var parts: [String] = []
        if !highs.isEmpty { parts.append("High " + highs.joined(separator: ", ")) }
        if !lows.isEmpty { parts.append("Low " + lows.joined(separator: ", ")) }
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }

    /// Side of a multi-sided spot used most often in these hours.
    public static func mainSide(_ hours: some Sequence<HourScore>) -> String? {
        let counts = Dictionary(hours.compactMap(\.side).map { ($0, 1) }, uniquingKeysWith: +)
        return counts.max { ($0.value, $1.key) < ($1.value, $0.key) }?.key
    }

    public static func angleName(_ a: Double) -> String {
        switch a {
        case ..<25: "onshore"
        case ..<70: "side-onshore"
        case ..<100: "cross-shore"
        case ..<130: "side-offshore"
        default: "offshore"
        }
    }
}

extension SpotRecommendation {
    /// No Go at a tide spot whose tide is unknown: at best Worth a try, and flagged (WHE-570).
    mutating func capForUncheckedTide(_ rules: ScoringRules) {
        tideUnchecked = true
        guard finalScore > rules.uncheckedTideMaxScore else { return }
        scoreBeforeTide = finalScore
        finalScore = rules.uncheckedTideMaxScore
    }
}

/// The one word a not-kiteable row shows, so a rider can tell at a glance whether to wait
/// (wind, tide) or give up (storm, ban, offshore, dark, too late). WHE-219.
public enum NoGoReason: String, Sendable, CaseIterable {
    case tooLate, storm, banned, offshore, directionUnclear, dark, tooLight, tooStrong, tide, noForecast, poor

    /// From `Recommender.mainProblem`'s answer.
    public init(problem: String) {
        switch problem {
        case "too late": self = .tooLate
        case "thunderstorm risk", "storm nearby": self = .storm
        case "kiting banned": self = .banned
        case "offshore", "offshore component": self = .offshore
        case "models disagree on direction": self = .directionUnclear
        case "dark": self = .dark
        case "too light": self = .tooLight
        case "too strong for level", "too strong for quiver", "overpowered in gusts": self = .tooStrong
        case "tide too low", "tide too high": self = .tide
        case "no forecast": self = .noForecast
        default: self = .poor
        }
    }

    /// A safety rule, not the wind: the spot won't come back later in the day.
    public var isSafety: Bool { [.storm, .banned, .offshore, .directionUnclear, .dark].contains(self) }
}
