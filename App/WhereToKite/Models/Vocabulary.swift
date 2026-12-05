import Foundation
import KiteCore

/// The rider's language for the words KiteCore produces. The engine stays in English (CLI,
/// tests, flags used as keys); the app translates at display time.
enum Vocab {
    /// "N", "NNE"… in the rider's language (Spanish: O for west).
    static func compass(_ deg: Double) -> String {
        let names = String(localized: "N NNE NE ENE E ESE SE SSE S SSW SW WSW W WNW NW NNW",
                           comment: "The 16 compass points from north clockwise, separated by single spaces")
            .split(separator: " ").map(String.init)
        guard names.count == 16 else { return Geo.compassName(deg) }
        let i = Int((deg.truncatingRemainder(dividingBy: 360) + 360 + 11.25) / 22.5) % 16
        return names[i]
    }

    /// Wind angle to the beach, as `Recommender.angleName`.
    static func angle(_ a: Double) -> String {
        switch Recommender.angleName(a) {
        case "onshore": String(localized: "onshore", comment: "Wind angle to the beach")
        case "side-onshore": String(localized: "side-onshore", comment: "Wind angle to the beach")
        case "cross-shore": String(localized: "cross-shore", comment: "Wind angle to the beach")
        case "side-offshore": String(localized: "side-offshore", comment: "Wind angle to the beach")
        default: String(localized: "offshore", comment: "Wind angle to the beach")
        }
    }

    /// An hour's flag or a spot's main problem, as KiteCore names them.
    static func term(_ flag: String) -> String {
        switch flag {
        case "too light": String(localized: "too light", comment: "Not enough wind")
        case "too strong for level": String(localized: "too strong for your level")
        case "too strong for quiver": String(localized: "too strong for your kites")
        case "gusty": String(localized: "gusty")
        case "overpowered in gusts": String(localized: "overpowered in gusts")
        case "offshore component", "offshore": String(localized: "offshore", comment: "Wind angle to the beach")
        case "side-offshore": String(localized: "side-offshore", comment: "Wind angle to the beach")
        case "models disagree on direction": String(localized: "models disagree on direction", comment: "Flag: the weather models forecast very different wind directions, so the worse one is scored")
        case "open sea downwind": String(localized: "open sea downwind", comment: "Flag: this wind would carry a rider out to sea at this spot, from the measured coastline")
        case "wind over land": String(localized: "wind over land, gusty", comment: "Flag: a cross-cove wind that comes over land: safe, it blows onto land, but gusty")
        case "beach orientation unknown": String(localized: "beach direction unknown")
        case "thunderstorm risk": String(localized: "thunderstorm risk")
        case "kiting banned": String(localized: "kiting banned")
        case "dark": String(localized: "dark", comment: "Before sunrise or after sunset")
        case "too late": String(localized: "too late", comment: "This hour is over, or over before you can get there")
        case "heavy rain": String(localized: "heavy rain")
        case "rain": String(localized: "rain")
        case "unstable air": String(localized: "unstable air", comment: "Risk of squalls")
        case "storm nearby": String(localized: "storm next hour", comment: "A thunderstorm is forecast the following hour")
        case "waves": String(localized: "waves", comment: "Flag: waves forecast when the rider wants flat water")
        case "no waves": String(localized: "no waves", comment: "Flag: flat water when the rider wants waves")
        case "grey weather": String(localized: "grey weather", comment: "Flag: overcast, fog or drizzle when the rider wants good weather")
        case "tide too low": String(localized: "tide too low")
        case "tide too high": String(localized: "tide too high")
        case "no forecast": String(localized: "no forecast")
        case "poor conditions": String(localized: "poor conditions")
        default: flag
        }
    }

    /// The one word on a not-kiteable row (WHE-219).
    static func noGo(_ reason: NoGoReason) -> String {
        switch reason {
        case .tooLate: String(localized: "Too late", comment: "Not-kiteable tag: the session is over, or over before you get there")
        case .storm: String(localized: "Storm", comment: "Not-kiteable tag: thunderstorm risk")
        case .banned: String(localized: "Banned", comment: "Not-kiteable tag: kiting is banned at this spot then")
        case .offshore: String(localized: "Offshore", comment: "Not-kiteable tag: the wind blows from the land")
        case .directionUnclear: String(localized: "Unsure direction", comment: "Not-kiteable tag: the weather models disagree on the wind direction, one of them offshore")
        case .dark: String(localized: "Dark", comment: "Not-kiteable tag: before sunrise or after sunset")
        case .tooLight: String(localized: "Too light", comment: "Chart legend: not enough wind")
        case .tooStrong: String(localized: "Too strong", comment: "Chart legend: too much wind")
        case .tide: String(localized: "Tide")
        case .noForecast: String(localized: "No data", comment: "Not-kiteable tag: no forecast for this spot")
        case .poor: String(localized: "Poor", comment: "Not-kiteable tag: conditions too poor, no single reason")
        }
    }

    /// "W", "W & E", "all around", as `Spot.facingSummary`.
    static func facing(_ spot: Spot) -> String? {
        let sides = spot.allSides
        if sides.contains(where: { ($0.waterSectorDeg ?? 180) >= 360 }) {
            return String(localized: "all around", comment: "A spot open to water on every side")
        }
        return sides.isEmpty ? nil : sides.map { compass($0.seaFacingDeg) }.joined(separator: " & ")
    }

    /// "High 14:20 · Low 08:05, 20:35" from `Recommender.tideSummary`.
    static func tide(_ summary: String) -> String {
        summary.components(separatedBy: " · ").map { part in
            if part.hasPrefix("High ") { return String(localized: "High \(String(part.dropFirst(5)))", comment: "High tide times") }
            if part.hasPrefix("Low ") { return String(localized: "Low \(String(part.dropFirst(4)))", comment: "Low tide times") }
            return part
        }.joined(separator: " · ")
    }

    /// The overall verdict next to a grade.
    static func verdict(_ v: KiteVerdict) -> String {
        switch v {
        case .go: String(localized: "Go", comment: "Verdict: grade 70 or more")
        case .worthATry: String(localized: "Worth a try", comment: "Verdict: grade 50 to 69")
        case .longShot: String(localized: "Long shot", comment: "Verdict: grade 20 to 49")
        case .noGo: String(localized: "No go", comment: "Verdict: grade under 20")
        }
    }

    /// The label on a spot: "Looks promising" for a Go held back because the day is too far
    /// ahead (WHE-89), else the plain verdict.
    static func verdict(_ rec: SpotRecommendation) -> String {
        rec.goHeldBack != nil
            ? String(localized: "Looks promising", comment: "Label: would be a Go, but the day is too far ahead to promise one")
            : verdict(rec.kiteVerdict)
    }

    /// Why a spot says "Looks promising" rather than Go.
    static func goHeldBack(_ why: GoHeldBack) -> String {
        switch why {
        case .tooFarAhead: String(localized: "The wind looks good, but it's too early to promise a Go: check again \(GoPolicy().lastGoLead) days before.")
        }
    }

    /// The spot page's one-line note when the models held the grade back (WHE-238).
    static func modelDoubt(_ doubt: ModelDoubt) -> String {
        switch doubt {
        case .fewSeeWind(0, let total):
            String(localized: "None of the \(total) models we check sees enough wind",
                   comment: "Spot page note: no weather model reaches the rider's minimum wind")
        case .fewSeeWind(1, let total):
            String(localized: "Only 1 of \(total) models sees enough wind",
                   comment: "Spot page note: one weather model alone reaches the rider's minimum wind")
        case .fewSeeWind(let seeing, let total):
            String(localized: "Only \(seeing) of \(total) models see enough wind",
                   comment: "Spot page note: a few weather models reach the rider's minimum wind")
        case .disagree(let low, let high):
            String(localized: "Models disagree: \(low)–\(high) kn",
                   comment: "Spot page note: the weather models' best wind ranges from low to high knots")
        case .justEnough(let low, let high) where low == high:
            String(localized: "Models agree on about \(low) kn, just over your minimum",
                   comment: "Spot page note: the models agree but only just reach the rider's minimum wind")
        case .justEnough(let low, let high):
            String(localized: "Models agree on \(low)–\(high) kn, just over your minimum",
                   comment: "Spot page note: the models agree on a range that only just reaches the rider's minimum wind")
        }
    }

    /// The note's second line: each checked model's best hours, and the rider's minimum.
    static func modelDoubtDetail(_ chance: KiteChance, sessionHours: Int = ScoringRules().sessionHours) -> String {
        let models = chance.modelBests.map { "\(ForecastSource.shortName($0.model)) \(Int($0.kn.rounded()))" }
            .joined(separator: " · ")
        let need = Int(chance.minWindKn.rounded())
        return String(localized: "Best \(sessionHours) h per model: \(models) kn. You need \(need) kn.",
                      comment: "Spot page note, detail: each weather model's best wind (e.g. ECMWF 18 · ICON 11), then the rider's minimum")
    }

    /// "70–100": the grades of a verdict.
    static func verdictBand(_ v: KiteVerdict) -> String {
        let b = ScoringRules().verdictFromGrade
        return switch v {
        case .go: "\(b.go)–100"
        case .worthATry: "\(b.worthATry)–\(b.go - 1)"
        case .longShot: "\(b.longShot)–\(b.worthATry - 1)"
        case .noGo: "0–\(b.longShot - 1)"
        }
    }

    /// What a verdict means, in one plain sentence (Ben, 2 Nov).
    static func verdictMeaning(_ v: KiteVerdict) -> String {
        switch v {
        case .go: String(localized: "Everything lines up: expect a good session.")
        case .worthATry: String(localized: "Could work, but the forecast can still shift. Good odds, no guarantee.")
        case .longShot: String(localized: "Probably not enough, but there's an outside chance. Only if you'd hate to miss it.")
        case .noGo: String(localized: "Not worth the trip today.")
        }
    }

    /// The sentence for a "No go" caused by a safety rule (`SpotRecommendation.safetyReason`).
    static func safetyReason(_ reason: String) -> String {
        switch reason {
        case "thunderstorm risk": String(localized: "Thunderstorm risk: stay off the water.")
        case "kiting banned": String(localized: "Kiting is banned here at these hours.")
        case "dark": String(localized: "It's dark at these hours.")
        case "too late": String(localized: "Too late: you can't get there before these hours are over.")
        case "offshore": String(localized: "Offshore wind: it would blow you out to sea.")
        case "models disagree on direction": String(localized: "The weather models disagree on the wind direction, and one says offshore.")
        default: verdictMeaning(.noGo)
        }
    }

    /// Search errors in the rider's language; KiteCore's own messages are English.
    static func error(_ error: Error) -> String {
        switch error {
        case ForecastError.badResponse: String(localized: "The forecast service didn't answer properly. Try again in a minute.")
        case ForecastError.invalidDay: String(localized: "That day can't be forecast.")
        default: error.localizedDescription
        }
    }
}
