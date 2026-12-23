import Foundation

/// How the sea will look, in the words of the flat / wavy choice (WHE-142). Shown only, never
/// scored: the scoring reads the wave height itself (`ScoringRules.waterFactor`).
public enum SeaState: String, Sendable {
    case flat, chop, waves
}

/// The forecast waves over the hours a spot's score is made of.
public struct WaveSummary: Sendable, Equatable {
    /// Lowest and highest significant wave height (m).
    public var minM: Double
    public var maxM: Double
    /// Read off the highest.
    public var state: SeaState
    /// Mean sea surface temperature over the window (°C, WHE-563), from the same request.
    public var waterTempC: Double? = nil
}

extension ScoringRules {
    /// Flat up to `flatSeaUpToM`, wavy from `wavySeaFromM`, chop in between: the same lines
    /// the flat / wavy choice uses.
    public func seaState(waveHeightM h: Double) -> SeaState {
        if h <= flatSeaUpToM { return .flat }
        if h >= wavySeaFromM { return .waves }
        return .chop
    }
}

extension SpotRecommendation {
    /// Waves over the best window (or the scored hours of a marginal spot). nil when the
    /// forecast has no wave height: lakes and lagoons, and searches without a flat / wavy
    /// choice, which don't download it (WHE-286). Costs no forecast call.
    public func waveSummary(rules: ScoringRules = ScoringRules()) -> WaveSummary? {
        let range = window ?? scoredHours
        let slice = range.map { r in hours.filter { $0.wind.hour >= r.start && $0.wind.hour < r.end } } ?? hours
        let heights = slice.compactMap(\.wind.waveHeightM)
        guard let lo = heights.min(), let hi = heights.max() else { return nil }
        return WaveSummary(minM: lo, maxM: hi, state: rules.seaState(waveHeightM: hi),
                           waterTempC: mean(slice.compactMap(\.wind.waterTempC)))
    }
}
