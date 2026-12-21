import Foundation

/// The sky in a word, for the Weather tile on the spot page (WHE-554). Shown only, never
/// scored: "good weather only" reads the codes itself (`ScoringRules.weatherFactor`).
public enum Sky: Int, Sendable, Comparable {
    // Ordered from fairest to gloomiest.
    case sunny, someCloud, overcast, fog, drizzle, rain, showers, snow, storm

    /// From a WMO weather code (Open-Meteo `weather_code`).
    public init(wmo code: Int) {
        self = switch code {
        case 0, 1: .sunny
        case 2: .someCloud
        case 3: .overcast
        case 45, 48: .fog
        case 51...57: .drizzle
        case 61...67: .rain
        case 71...77, 85, 86: .snow
        case 80...82: .showers
        case 95...99: .storm
        default: .someCloud
        }
    }

    public static func < (a: Sky, b: Sky) -> Bool { a.rawValue < b.rawValue }
}

public struct SkySummary: Sendable, Equatable {
    /// The gloomiest hour of the window: a rider wants to know about the shower.
    public var sky: Sky
    /// Rain over the window (mm, summed over its hours); 0 when dry or unknown.
    public var rainMm: Double
    /// Mean air temperature over the window (°C, WHE-563); nil past Météo-France's ~4 days.
    public var airTempC: Double? = nil
}

/// Mean of the values, nil when there are none.
func mean(_ values: [Double]) -> Double? {
    values.isEmpty ? nil : values.reduce(0, +) / Double(values.count)
}

extension SpotRecommendation {
    /// Weather over the best window (or the scored hours of a marginal spot), from the codes
    /// and rain every search already downloads: no extra forecast call. nil when the forecast
    /// carries no weather code (old caches).
    public func skySummary() -> SkySummary? {
        let range = window ?? scoredHours
        let slice = range.map { r in hours.filter { $0.wind.hour >= r.start && $0.wind.hour < r.end } } ?? hours
        // The middle model's sky when blended (as "good weather only" reads it); storms come
        // from the gloomiest model, as storm safety does.
        let skies = slice.compactMap { h -> Sky? in
            if h.wind.stormRisk { return .storm }
            return (h.wind.skyCode ?? h.wind.weatherCode).map(Sky.init(wmo:))
        }
        guard let sky = skies.max() else { return nil }
        let rain = slice.compactMap(\.wind.precipitationMm).reduce(0, +)
        return SkySummary(sky: sky, rainMm: rain, airTempC: mean(slice.compactMap(\.wind.airTempC)))
    }
}
