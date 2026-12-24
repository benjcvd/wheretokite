import Foundation

/// One day of a spot's few-day strip (WHE-310): the same session slot on each day, graded as
/// that day's search would grade the spot.
public struct SpotDayOutlook: Sendable, Identifiable {
    public var id: String { day }
    /// "yyyy-MM-dd".
    public var day: String
    /// nil when the forecast for that day couldn't be read (offline, beyond the forecast).
    public var recommendation: SpotRecommendation?

    public init(day: String, recommendation: SpotRecommendation?) {
        self.day = day
        self.recommendation = recommendation
    }
}

extension Recommender {
    /// The spot's grade for each of `days`, in the searched session hours, at the drive the
    /// search found (WHE-310). Reads the forecast the search already cached (one key covers
    /// today to +6, WHE-285), so it costs no forecast call; the model check reads that
    /// forecast's own per-model winds, so a day the models can't promise isn't a Go here
    /// either. The searched day keeps the search's own answer, `searched`.
    public func outlook(for searched: SpotRecommendation, request: SearchRequest, days: [String],
                        profile: RiderProfile, today: String, now: Date = Date()) async -> [SpotDayOutlook] {
        let spot = searched.spot
        let others = days.filter { $0 != request.day }
        let forecasts = others.isEmpty ? [:]
            : (try? await forecast.forecasts(for: [spot], days: others, waves: request.water != .either)) ?? [:]
        let scorer = Scorer(profile: profile, intensity: request.intensity, rules: rules)
        var out: [SpotDayOutlook] = []
        for day in days {
            if day == request.day {
                out.append(SpotDayOutlook(day: day, recommendation: searched))
                continue
            }
            var r = request
            r.day = day
            r.now = day == today ? now : nil
            guard let f = forecasts[day]?[spot.id]?.pinned(to: r.windModel), !f.hours.isEmpty else {
                out.append(SpotDayOutlook(day: day, recommendation: nil))
                continue
            }
            var rec = score(spot, forecast: f, drive: searched.driveMinutes,
                            driveIsEstimate: searched.driveIsEstimate, request: r, scorer: scorer,
                            weights: profile.scoreWeights)
            if let confidence {
                rec = await checkChance([rec], confidence: confidence, scorer: scorer, request: r, today: today,
                                        forecasts: [spot.id: f]).first ?? rec
            }
            out.append(SpotDayOutlook(day: day, recommendation: rec))
        }
        return out
    }

    /// One spot's hours scored for `request.day` as the search scores them: safety, storm
    /// buffer, tide, preferences, then the best window and the drive penalty.
    func score(_ spot: Spot, forecast f: DayForecast, drive: Double, driveIsEstimate: Bool,
               request: SearchRequest, scorer: Scorer, weights: ScoreWeights) -> SpotRecommendation {
        var hours = f.hours.filter { request.hours.contains($0.hour) }.map { scorer.score($0, sides: spot.allSides) }
        hours = Self.applySafety(spot, to: hours, day: request.day)
        hours = Self.applyStormBuffer(hours, day: f.hours, rules: rules)
        hours = Self.applyTide(spot.tide, to: hours, day: f.hours, rules: rules)
        hours = Self.applyPreferences(spot, to: hours, request: request, rules: rules)
        var rec = recommend(spot, hours: hours, drive: drive, request: request, driveIsEstimate: driveIsEstimate,
                            weights: weights, utcOffset: f.utcOffsetSeconds)
        if spot.tide != nil {
            rec.tideSummary = Self.tideSummary(f.hours, rules: rules)
            if f.isMissingTide { rec.capForUncheckedTide(rules) }
        }
        rec.utcOffsetSeconds = f.utcOffsetSeconds
        rec.stormFrom = Self.stormStart(rec, day: f.hours, searched: request.hours, rules: rules)
        return rec
    }
}
