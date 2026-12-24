import Foundation

// All tunable numbers live here so they can be calibrated against real sessions.
public struct ScoringRules: Sendable {
    /// Kite size rule of thumb: optimal wind (kn) ≈ factor × weight (kg) / size (m²).
    public var optimalWindFactor = 2.2
    /// Usable range of a kite as a fraction of its optimal wind.
    public var rangeLow = 0.8
    public var rangeHigh = 1.45
    /// Length of the session the spot score is based on (best consecutive hours).
    public var sessionHours = 2
    /// When distance matters, a spot at the max drive time loses this fraction of its score.
    public var maxDistancePenalty = 0.3
    /// A storm starting up to this many hours after the best window ends (or later in the
    /// searched hours) is announced on the spot: "Storm from 4 pm".
    public var stormAlertHoursAfter = 2
    /// The hour just before a storm hour keeps this share of its score: outflow gusts and
    /// cells arriving early. Light on purpose (Ben, 31 Oct): the alert does the warning.
    public var preStormFactor = 0.8

    public init() {}

    // MARK: Chance to kite (WHE-81 method, WHE-239 tuning: docs/MODEL_BACKTEST.md)

    /// chance = Φ((models' mean best 2 h − rider's min wind + bias) / √(spread² + error²)), on the
    /// forecast's own models (`ConfidenceEstimator.models`: MF + ECMWF + GFS to day 3, ECMWF + GFS after).
    /// Fitted per day ahead on France, southern Spain and the POEM buoy (Catalan masts left out),
    /// 8 Aug – 16 Nov 2026, all weeks together; Go cut-off = lowest chance at which a Go came true
    /// ≥ 85 %. Scored on unseen weeks (even/odd halves) a Go came true 84–85 % at days 0–3.
    /// Days 4–5: no cut-off reaches 85 % (two models) and Go is held back anyway (`GoPolicy`);
    /// 0.80 only decides when the "too far ahead" note shows. Day 5's numbers serve every later day.
    public func chanceTuning(leadDays: Int) -> ChanceTuning {
        switch max(0, leadDays) {
        case 0: ChanceTuning(biasKn: -1.25, errorKn: 2.25, goFrom: 0.69)
        case 1: ChanceTuning(biasKn: -1.5, errorKn: 2.75, goFrom: 0.77)
        case 2: ChanceTuning(biasKn: -1.0, errorKn: 2.75, goFrom: 0.68)
        case 3: ChanceTuning(biasKn: -1.25, errorKn: 3.25, goFrom: 0.80)
        case 4: ChanceTuning(biasKn: -2.25, errorKn: 5.0, goFrom: 0.80)
        default: ChanceTuning(biasKn: -2.75, errorKn: 5.75, goFrom: 0.80)
        }
    }

    /// Below the Go cut-off, wind is "uncertain" from this chance, "unlikely" under it
    /// (WHE-84: no promise attached to the middle band; a 70 % band didn't hold up).
    public var uncertainWindFrom = 0.40

    /// Highest grade a spot keeps when the wind is uncertain / unlikely: so uncertain wind is at
    /// best "Worth a try" and unlikely wind at best a "Long shot".
    public var uncertainWindMaxScore = 69
    public var unlikelyWindMaxScore = 39

    /// Highest grade of a tide spot when the tide is unknown: at best "Worth a try" (WHE-570).
    public var uncheckedTideMaxScore = 69

    /// Lowest final grade of each verdict (Ben, 2 Nov); "No go" below `longShot`.
    public var verdictFromGrade = (go: 70, worthATry: 50, longShot: 20)

    /// Tides smaller than this (m, low to high water over the day) are ignored.
    public var minTidalRange = 0.5

    /// Score factor for a spot's tide rule at a tide state `f` (0 = the day's low water,
    /// 1 = high water). Edges ramp over 0.15 so a window doesn't flip on one hour.
    public func tideFactor(rule: String, f: Double) -> Double {
        func atLeast(_ x: Double) -> Double { min(1, max(0, (f - (x - 0.15)) / 0.15)) }
        func atMost(_ x: Double) -> Double { min(1, max(0, ((x + 0.15) - f) / 0.15)) }
        switch rule {
        case "high": return atLeast(0.6)
        case "low": return atMost(0.4)
        case "not-low": return atLeast(0.3)
        case "not-high": return atMost(0.7)
        case "mid": return min(atLeast(0.25), atMost(0.75))
        default: return 1
        }
    }

    // MARK: Flat or wavy, good weather only (WHE-221, proposal for Ben)

    /// Waves (m, significant height) up to which the sea still counts as flat.
    public var flatSeaUpToM = 0.5
    /// From this height on the sea counts as wavy.
    public var wavySeaFromM = 1.0

    /// Score factor for the rider's water choice at one hour. Lagoons and lakes are flat; at sea
    /// the forecast wave height decides, with a mild cut when it's unknown. Never above 1, so it
    /// only reorders spots that already work: safety zeros stay 0.
    public func waterFactor(_ choice: WaterPreference, waterType: String?, waveHeightM: Double?) -> Double {
        let sheltered = waterType == "lake" || waterType == "lagoon"
        switch choice {
        case .either:
            return 1
        case .flat:
            if sheltered { return 1 }
            guard let h = waveHeightM else { return 0.9 }
            // 1 up to 0.5 m, down to 0.6 at 1.5 m and beyond.
            return interpolate([(flatSeaUpToM, 1), (flatSeaUpToM + 1, 0.6)], h)
        case .wavy:
            if sheltered { return 0.6 }
            guard let h = waveHeightM else { return 0.85 }
            // 0.65 for a flat sea (up to 0.3 m), full marks from 1 m.
            return interpolate([(0.3, 0.65), (wavySeaFromM, 1)], h)
        }
    }

    /// Score factor for "good weather only" at one hour, from the middle blended model's sky
    /// (`skyCode`, Ben 18 Nov) and rain. Sun and some cloud: 1; overcast 0.85; fog or
    /// drizzle 0.7; rain, showers or snow 0.5. Storms are already 0 (safety). Any weather: 1.
    public func weatherFactor(_ choice: WeatherPreference, hour w: HourlyWind) -> Double {
        guard choice == .fair else { return 1 }
        var f = 1.0
        switch w.skyCode ?? w.weatherCode ?? 0 {
        case 3: f = 0.85
        case 45, 48, 51...57: f = 0.7
        case 61...67, 71...77, 80...86: f = 0.5
        default: break
        }
        if (w.precipitationMm ?? 0) >= 1 { f = min(f, 0.5) }
        return f
    }

    /// Hard safety limits: (max mean wind, max gust) in knots. The mean-wind limit is fixed
    /// per level. The gust limit is fixed for beginners and rises with session intensity for
    /// intermediate and advanced riders (Ben, 31 Oct 2026): forecast gusts run at 1.6–1.9×
    /// the mean, so a fixed 34 kn shut intermediates out from about 19 kn of mean wind.
    /// `intensity`: 0 chill … 1 intense, nil = all types (counts as 0.5).
    public func limits(_ level: Level, intensity: Double? = nil) -> (wind: Double, gust: Double) {
        let i = min(1, max(0, intensity ?? 0.5))
        return switch level {
        case .beginner: (20, 25)
        case .intermediate: (28, 34 + 6 * i)
        case .advanced: (40, 48 + 6 * i)
        }
    }

    /// Gust excess ((gust − mean) / mean) tolerated before the steady-wind factor drops.
    /// Calibrated on the forecast, not on station gusts: across the WHE-64 Barcelona days the
    /// blend gives gusts at 1.75× the mean on a typical hour (1.5–2.1×), so "gusty" means
    /// gustier than that. Beginners are strictest, advanced riders and intense sessions most
    /// lenient. Excess 0.8 = gusts at 1.8× the mean.
    public func gustTolerance(_ level: Level, intensity: Double?) -> Double {
        let i = min(1, max(0, intensity ?? 0.5))
        return switch level {
        case .beginner: 0.55 + 0.15 * i
        case .intermediate: 0.7 + 0.2 * i
        case .advanced: 0.8 + 0.3 * i
        }
    }

    /// Steady-wind factor lost per unit of gust excess beyond the tolerance (floor 0.3).
    public func gustPenaltySlope(_ level: Level) -> Double {
        switch level {
        case .beginner: 2
        case .intermediate: 1.5
        case .advanced: 1
        }
    }

    /// The "gusty" label shows when the steady-wind factor falls below this.
    public var gustyFlagBelow = 0.9

    /// How far (kn) gusts may exceed the kite's top wind before the hour is "overpowered in
    /// gusts". Fixed for beginners, wider for advanced riders and intense sessions.
    public func gustOverpowerMarginKn(_ level: Level, intensity: Double?) -> Double {
        let i = min(1, max(0, intensity ?? 0.5))
        return switch level {
        case .beginner: 5
        case .intermediate: 5 + 4 * i
        case .advanced: 8 + 4 * i
        }
    }

    /// Wind angle to the beach (0° onshore, 90° side-shore, 180° offshore) up to which a wind
    /// still counts as side-shore: a 10° margin for the beach orientation and forecast direction.
    public var sideShoreMaxDeg = 100.0
    /// From here on the wind is offshore and scores 0 for everyone (side-offshore = between
    /// `sideShoreMaxDeg` and this, advanced riders only). 30° past side-shore: "slightly
    /// offshore, limited angle" (Ben, 2 Nov; was 130°). Lagoons and points reach it later
    /// through their catalogue water sector.
    public var offshoreFromDeg = 120.0
    /// A cross-cove wind that blows onto land (`Spot.overLandWindsDeg`) scores as side-shore,
    /// less this share: it comes over land, so it is gusty (WHE-266: Ben's "start at −30 %").
    public var overLandPenalty = 0.3
    /// Beyond this angle to the beach a wind is straight offshore: never called over land.
    public var overLandMaxDeg = 150.0

    /// Where an intermediate who opts in to side-offshore drops to 0 (WHE-160 proposal).
    public var intermediateSideOffshoreToDeg = 110.0

    /// Angle at which side-offshore stops scoring for a rider who accepts it; nil = not allowed
    /// at this level. Never beyond `offshoreFromDeg`.
    public func sideOffshoreLimitDeg(_ level: Level) -> Double? {
        switch level {
        case .beginner: nil
        case .intermediate: min(intermediateSideOffshoreToDeg, offshoreFromDeg)
        case .advanced: offshoreFromDeg
        }
    }

    /// Score for the angle between wind and beach. 0° = straight onshore,
    /// 90° = cross-shore, 180° = straight offshore (dangerous: blows you out to sea).
    /// Side-shore only drops to 0 at `sideShoreMaxDeg`; side-offshore at the level's
    /// `sideOffshoreLimitDeg` (intermediate 110°, advanced 120°).
    public func directionScore(relativeAngle a: Double, level: Level,
                               offshore: OffshoreTolerance = .sideShoreOnly) -> Double {
        let upToSideShore: [(Double, Double)] = switch level {
        case .beginner: [(0, 0.55), (30, 0.9), (45, 1), (65, 1), (90, 0.6)]
        case .intermediate: [(0, 0.55), (30, 0.9), (45, 1), (65, 1), (90, 0.85)]
        case .advanced: [(0, 0.6), (30, 0.9), (45, 1), (70, 1), (90, 0.9)]
        }
        let tail: [(Double, Double)] = if offshore == .sideOffshore, let limit = sideOffshoreLimitDeg(level) {
            [(limit - 10, 0.4), (limit, 0), (180, 0)]
        } else {
            [(sideShoreMaxDeg, 0), (180, 0)]
        }
        return interpolate(upToSideShore + tail, a)
    }
}

public struct KiteRange: Sendable, Equatable {
    public var size: Double
    public var minKn: Double
    public var optimalKn: Double
    public var maxKn: Double

    public static func make(size: Double, weightKg: Double, rules: ScoringRules = .init()) -> KiteRange {
        let opt = rules.optimalWindFactor * weightKg / size
        return KiteRange(size: size, minKn: opt * rules.rangeLow, optimalKn: opt, maxKn: opt * rules.rangeHigh)
    }
}

public struct HourScore: Sendable {
    public var wind: HourlyWind
    public var score: Double           // 0...1
    public var kite: KiteRange?
    public var relativeAngle: Double?  // 0 onshore … 180 offshore
    public var flags: [String]
    /// Side of a multi-sided spot this hour was scored on (nil for single-sided spots).
    public var side: String?
    /// The factors behind `score` (0…1, before the rider's weights), for the explanation.
    /// nil when a hard limit decided (too light / too strong).
    public var strengthFactor: Double?
    public var steadinessFactor: Double?
    public var directionFactor: Double?
    /// Tide window factor (nil = no tide rule / no tide data).
    public var tideFactor: Double?
    /// Flat / wavy and good-weather factors (nil = the rider didn't ask; WHE-221).
    public var waterFactor: Double?
    public var weatherFactor: Double?
    /// "too strong for level" came from the gusts alone (mean wind within the limit), so the
    /// app can point at the gust number rather than the wind.
    public var gustOverLimit = false
    /// The direction the score was worked out on, when it isn't the blended one: the worse
    /// model's on an hour where they disagree (WHE-231). nil = `wind.directionDeg`.
    public var scoredDirectionDeg: Double? = nil

    /// The direction to draw for this hour: the one its score and angle to the beach come
    /// from, so the arrow, the words and the colour always agree (WHE-243).
    public var shownDirectionDeg: Double { scoredDirectionDeg ?? wind.directionDeg }
}

public struct Scorer: Sendable {
    public var rules: ScoringRules
    public var profile: RiderProfile
    /// 0 chill … 1 intense, nil = all types.
    public var intensity: Double?

    public init(profile: RiderProfile, intensity: Double?, rules: ScoringRules = .init()) {
        self.profile = profile
        self.intensity = intensity
        self.rules = rules
    }

    public var kiteRanges: [KiteRange] {
        profile.kites.map { KiteRange.make(size: $0, weightKg: profile.weightKg, rules: rules) }
    }

    /// Scores the hour on each side and keeps the best one. Ties (e.g. too light everywhere)
    /// go to the side where the wind is most onshore, the safest one. A side that dries out
    /// (`minSeaLevelM`) scores 0 below its level and is left out when the level is unknown.
    public func score(_ w: HourlyWind, sides: [SpotSide]) -> HourScore {
        guard sides.count > 1 || sides.first?.minSeaLevelM != nil else {
            return sides.first.map { score(w, side: $0) } ?? score(w, relativeAngle: nil)
        }
        let known = sides.filter { $0.minSeaLevelM == nil || w.seaLevelM != nil }
        return Self.best((known.isEmpty ? sides : known).map { side -> HourScore in
            var h = score(w, side: side)
            h.side = side.name
            if let min = side.minSeaLevelM, (w.seaLevelM ?? -.infinity) < min {
                if h.score > 0 { h.flags.append("tide too low") }
                h.score = 0
            }
            return h
        })
    }

    /// One shore with its water sector (see `Spot.waterSectorDeg`):
    /// - 180: the angle between the wind and the beach normal.
    /// - < 180 (cove): open water only within ±sector/2, so the sector's edges count as
    ///   cross-shore and winds beyond them as increasingly offshore.
    /// - > 180 (point, headland, small lake): the shore curves, so its normals span
    ///   2 × (sector − 180) (360° at 360); the best-placed part of the shore is used.
    ///
    /// When the models blow more than 90° apart (`HourlyWind.modelsDisagreeOnDirection`), the
    /// blended direction is one none of them forecasts: the hour is scored with each model's
    /// direction and the blend, and the worst one is kept, flagged "models disagree on
    /// direction" (WHE-218 / WHE-231, Ben's option 1). `wind` stays the blended hour.
    public func score(_ w: HourlyWind, side: SpotSide) -> HourScore {
        guard w.modelsDisagreeOnDirection, let dirs = w.modelDirectionsDeg else {
            return scoreOneDirection(w, side: side)
        }
        let worst = ([w.directionDeg] + dirs).map { d -> HourScore in
            var copy = w
            copy.directionDeg = d
            return scoreOneDirection(copy, side: side)
        }.min { a, b in
            // Ties (e.g. too light whichever way) go to the most offshore angle.
            a.score != b.score ? a.score < b.score : (a.relativeAngle ?? 0) > (b.relativeAngle ?? 0)
        }!
        var h = worst
        if worst.wind.directionDeg != w.directionDeg { h.scoredDirectionDeg = worst.wind.directionDeg }
        h.wind = w
        h.flags.append(Self.directionDisagreementFlag)
        return h
    }

    /// Whether a wind from `directionDeg` counts as offshore on this side, by the same angle
    /// and rule `scoreOneDirection` flags "offshore component" with (display only, WHE-242:
    /// the spot page reddens each model arrow that is offshore). A shore that curves (sector
    /// over 180°) uses its best-placed part, as the scorer does.
    public func isOffshore(directionDeg: Double, side: SpotSide) -> Bool {
        let h = scoreOneDirection(directionProbe(directionDeg), side: side)
        return h.flags.contains("offshore component")
    }

    /// A wind from `directionDeg` the rider's first kite handles, steady: scoring it tells
    /// only whether the direction works (the map's wedges, the chance, `isOffshore`).
    public func directionProbe(_ directionDeg: Double) -> HourlyWind {
        let kn = kiteRanges.first?.optimalKn ?? 15
        var w = HourlyWind(localTime: "", speedKn: kn, gustKn: kn, directionDeg: directionDeg)
        w.seaLevelM = .infinity   // direction only: a side that dries out counts as full
        return w
    }

    /// Flags for the spot's measured shape (WHE-266).
    public static let openSeaFlag = "open sea downwind"
    public static let overLandFlag = "wind over land"


    /// The angle to the beach (0 onshore … 180 offshore) a wind from `directionDeg` is judged
    /// on for this side, as `isOffshore` uses it (WHE-243: each model's words on the spot page).
    public func relativeAngle(directionDeg: Double, side: SpotSide) -> Double {
        Self.relativeAngle(directionDeg: directionDeg, side: side)
    }

    /// Same as the instance method: the angle doesn't depend on the rider (WHE-243: the map).
    public static func relativeAngle(directionDeg: Double, side: SpotSide) -> Double {
        let sector = min(360, max(0, side.waterSectorDeg ?? 180))
        let off = Geo.angleDiff(directionDeg, side.seaFacingDeg)
        if sector <= 180 {
            return min(180, max(0, off - sector / 2 + 90))
        }
        let span = min(360, 2 * (sector - 180))
        let steps = max(1, Int((span / 5).rounded(.up)))
        return (0...steps).map { Geo.angleDiff(directionDeg, side.seaFacingDeg - span / 2 + span * Double($0) / Double(steps)) }.min()!
    }

    /// Flag on an hour scored on the worse of the models' directions.
    public static let directionDisagreementFlag = "models disagree on direction"

    func scoreOneDirection(_ w: HourlyWind, side: SpotSide) -> HourScore {
        let h = scoreByAngle(w, side: side)
        // The spot's measured shape (WHE-266) overrides the beach direction alone.
        let step = SpotSide.shapeStep(w.directionDeg)
        if side.openSeaWindsDeg?.contains(step) == true, h.score > 0 || (h.directionFactor ?? 0) > 0 {
            var z = h
            z.score = 0
            z.directionFactor = 0
            // Offshore for every safety rule (no-go reason, the red model arrows), and why.
            z.flags.removeAll { $0 == "side-offshore" }
            z.flags.append("offshore component")
            z.flags.append(Self.openSeaFlag)
            return z
        }
        if side.overLandWindsDeg?.contains(step) == true, h.directionFactor == 0,
           let angle = h.relativeAngle, angle >= rules.sideShoreMaxDeg, angle <= rules.overLandMaxDeg {
            // Scored as a cross-shore wind (it blows across the cove), less the gust penalty. The
            // hour keeps that angle, so every label says "cross-shore", not "offshore" under a
            // score above 0; the flag says why (wind over land).
            var g = score(w, relativeAngle: rules.sideShoreMaxDeg - 10)
            g.score *= 1 - rules.overLandPenalty
            g.steadinessFactor = g.steadinessFactor.map { $0 * (1 - rules.overLandPenalty) }
            g.flags.removeAll { $0 == "offshore component" || $0 == "side-offshore" }
            g.flags.append(Self.overLandFlag)
            return g
        }
        return h
    }

    /// The beach direction and water sector alone.
    func scoreByAngle(_ w: HourlyWind, side: SpotSide) -> HourScore {
        let sector = min(360, max(0, side.waterSectorDeg ?? 180))
        let off = Geo.angleDiff(w.directionDeg, side.seaFacingDeg)
        if sector <= 180 {
            return score(w, relativeAngle: min(180, max(0, off - sector / 2 + 90)))
        }
        let span = min(360, 2 * (sector - 180))
        let steps = max(1, Int((span / 5).rounded(.up)))
        let normals = (0...steps).map { side.seaFacingDeg - span / 2 + span * Double($0) / Double(steps) }
        return Self.best(normals.map { score(w, relativeAngle: Geo.angleDiff(w.directionDeg, $0)) })
    }

    /// Highest score; ties (e.g. too light everywhere) go to the most onshore, safest angle.
    static func best(_ hours: [HourScore]) -> HourScore {
        hours.min { a, b in
            a.score != b.score ? a.score > b.score : (a.relativeAngle ?? 180) < (b.relativeAngle ?? 180)
        }!
    }

    public func score(_ w: HourlyWind, seaFacingDeg: Double?) -> HourScore {
        score(w, relativeAngle: seaFacingDeg.map { Geo.angleDiff(w.directionDeg, $0) })
    }

    /// `angle`: 0 onshore … 180 offshore; nil = beach orientation unknown.
    public func score(_ w: HourlyWind, relativeAngle angle: Double?) -> HourScore {
        var flags: [String] = []
        let limits = rules.limits(profile.level, intensity: intensity)
        if w.speedKn > limits.wind || w.gustKn > limits.gust {
            var h = HourScore(wind: w, score: 0, kite: nil, relativeAngle: angle, flags: ["too strong for level"])
            h.gustOverLimit = w.speedKn <= limits.wind
            return h
        }

        // 1. Strength: pick the kite in the quiver that fits this wind best.
        var best: (KiteRange, Double)?
        for k in kiteRanges where w.speedKn >= k.minKn && w.speedKn <= k.maxKn {
            let s = strengthScore(w.speedKn, kite: k)
            if best == nil || s > best!.1 { best = (k, s) }
        }
        guard let (kite, strength) = best else {
            let tooLight = w.speedKn < (kiteRanges.map(\.minKn).min() ?? 0)
            return HourScore(wind: w, score: 0, kite: nil, relativeAngle: angle,
                             flags: [tooLight ? "too light" : "too strong for quiver"])
        }

        // 2. Gustiness: beginners and chill sessions want steady wind; advanced riders and
        // intense sessions tolerate more (tolerances in ScoringRules).
        let gustFactor = (w.gustKn - w.speedKn) / max(w.speedKn, 1)
        let tolerance = rules.gustTolerance(profile.level, intensity: intensity)
        var gust = gustFactor <= tolerance ? 1
            : max(0.3, 1 - (gustFactor - tolerance) * rules.gustPenaltySlope(profile.level))
        // Flag only when it costs something visible, so "gusty" tells a gusty day from a normal one.
        if gust < rules.gustyFlagBelow { flags.append("gusty") }
        if w.gustKn > kite.maxKn + rules.gustOverpowerMarginKn(profile.level, intensity: intensity) {
            gust *= profile.level == .beginner ? 0.4 : 0.75
            flags.append("overpowered in gusts")
        }

        // 3. Direction relative to the beach.
        var direction = 0.6   // unknown orientation: neutral-ish, flagged
        if let angle {
            direction = rules.directionScore(relativeAngle: angle, level: profile.level,
                                             offshore: profile.offshoreTolerance)
            if direction == 0 && angle >= 90 { flags.append("offshore component") }
            else if angle >= rules.sideShoreMaxDeg { flags.append("side-offshore") }
        } else {
            flags.append("beach orientation unknown")
        }

        // Rider's weights as exponents: 0 ignores a factor, 2 makes it count double. Offshore
        // (direction 0) stays 0 whatever the weight: that's safety, not taste.
        let wt = profile.scoreWeights
        let total = direction == 0 ? 0
            : pow(strength, wt.strength) * pow(gust, wt.steadiness) * pow(direction, wt.direction)
        var h = HourScore(wind: w, score: total, kite: kite, relativeAngle: angle, flags: flags)
        h.strengthFactor = strength
        h.steadinessFactor = gust
        h.directionFactor = direction
        return h
    }

    /// Where in the kite's range the rider wants to be: chill = lower-middle, intense = top.
    func strengthScore(_ kn: Double, kite: KiteRange) -> Double {
        let p = (kn - kite.minKn) / (kite.maxKn - kite.minKn)   // 0 = barely powered, 1 = max
        guard let intensity else {
            // All types: anything comfortably inside the range is fine.
            return p < 0.15 ? 0.6 + p / 0.15 * 0.4 : p > 0.9 ? 0.8 : 1
        }
        let ideal = 0.3 + 0.45 * intensity
        let d = abs(p - ideal) / 0.75
        return max(0.35, 1 - 0.65 * d * d)
    }
}

func interpolate(_ points: [(Double, Double)], _ x: Double) -> Double {
    guard let first = points.first, x > first.0 else { return points.first?.1 ?? 0 }
    for (a, b) in zip(points, points.dropFirst()) where x <= b.0 {
        return a.1 + (b.1 - a.1) * (x - a.0) / (b.0 - a.0)
    }
    return points.last!.1
}
