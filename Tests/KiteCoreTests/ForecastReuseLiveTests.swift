import XCTest
@testable import KiteCore

/// Live check, real size (WHE-285): 100 real spots, the model check read from the forecast vs the
/// check's own request (the old path), on several days ahead. Skipped unless WHE285_LIVE=1
/// (about 1,000 Open-Meteo calls).
final class ForecastReuseLiveTests: XCTestCase {
    func testCheckFromForecastMatchesItsOwnRequestLive() async throws {
        try XCTSkipUnless(ProcessInfo.processInfo.environment["WHE285_LIVE"] == "1", "live: set WHE285_LIVE=1")
        let url = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Data/spots.json")
        let origin = Coordinate(latitude: 41.39, longitude: 2.17)
        let spots = try SpotCatalog.load(from: url).spots
            .sorted { Geo.distanceKm(origin, $0.coordinate) < Geo.distanceKm(origin, $1.coordinate) }
            .prefix(100).map { $0 }
        let today = DayString.from(Date())
        let cache = CachedForecastProvider(upstream: OpenMeteoProvider(), directory: FileManager.default.temporaryDirectory)
        let days = cache.window(for: today, today: today)
        let forecasts = try await OpenMeteoProvider().forecasts(for: spots, days: days)
        let e = ConfidenceEstimator()
        var lines = ["lead | spots | same score | max |Δscore| | max |Δ speed| kn | same models | same chance"]
        for lead in [0, 1, 2, 3, 4, 5] {
            try await Task.sleep(nanoseconds: 65_000_000_000)   // Open-Meteo: 600 calls a minute
            let day = days[lead]
            let have = spots.filter { forecasts[day]?[$0.id] != nil }
            let local = try await e.estimates(for: have.map {
                ConfidenceQuery(coordinate: $0.coordinate, hours: 12...18, forecast: forecasts[day]![$0.id])
            }, day: day, today: today)
            let fetched = try await e.estimates(for: have.map {
                ConfidenceQuery(coordinate: $0.coordinate, hours: 12...18)
            }, day: day, today: today)
            let scorer = Scorer(profile: RiderProfile(weightKg: 75, kites: [9, 12], level: .intermediate),
                                intensity: nil, rules: ScoringRules())
            var sameScore = 0, sameModels = 0, sameChance = 0, maxDS = 0, maxKn = 0.0
            for (spot, (a, b)) in zip(have, zip(local, fetched)) {
                if a.score == b.score { sameScore += 1 }
                maxDS = max(maxDS, abs(a.score - b.score))
                if a.modelsCompared == b.modelsCompared { sameModels += 1 }
                for (m, ha) in a.modelHours {
                    let hb = Dictionary((b.modelHours[m] ?? []).map { ($0.hour, $0) }, uniquingKeysWith: { x, _ in x })
                    for w in ha { if let o = hb[w.hour] { maxKn = max(maxKn, abs(o.speedKn - w.speedKn)) } }
                }
                let ca = scorer.kiteChance(models: a.modelHours, sides: spot.allSides, hours: Set(12...18), leadDays: lead, policy: GoPolicy())
                let cb = scorer.kiteChance(models: b.modelHours, sides: spot.allSides, hours: Set(12...18), leadDays: lead, policy: GoPolicy())
                if ca?.outlook == cb?.outlook && ca?.percent == cb?.percent { sameChance += 1 }
            }
            lines.append("\(lead) | \(have.count) | \(sameScore) | \(maxDS) | \(String(format: "%.2f", maxKn)) | \(sameModels) | \(sameChance)")
        }
        print(lines.joined(separator: "\n"))
    }
}
