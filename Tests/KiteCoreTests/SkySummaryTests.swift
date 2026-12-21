import XCTest
@testable import KiteCore

/// The Weather tile on the spot page (WHE-554): read from the forecast the search already has.
final class SkySummaryTests: XCTestCase {
    func hour(_ h: Int, code: Int?, sky: Int? = nil, rain: Double? = nil) -> HourScore {
        var w = HourlyWind(localTime: String(format: "2026-12-20T%02d:00", h), speedKn: 18, gustKn: 22, directionDeg: 180)
        w.weatherCode = code
        w.skyCode = sky
        w.precipitationMm = rain
        return HourScore(wind: w, score: 0.8, kite: nil, relativeAngle: 0, flags: [])
    }

    func rec(_ hours: [HourScore], window: (Int, Int)?) -> SpotRecommendation {
        SpotRecommendation(spot: Spot(id: "s", name: "s", latitude: 41, longitude: 2, seaFacingDeg: 180),
                           driveMinutes: 30, driveIsEstimate: false, windScore: 80, finalScore: 80,
                           window: window.map { (start: $0.0, end: $0.1) }, hours: hours, reason: "")
    }

    func testCodesMapToWords() {
        XCTAssertEqual(Sky(wmo: 0), .sunny)
        XCTAssertEqual(Sky(wmo: 2), .someCloud)
        XCTAssertEqual(Sky(wmo: 3), .overcast)
        XCTAssertEqual(Sky(wmo: 45), .fog)
        XCTAssertEqual(Sky(wmo: 53), .drizzle)
        XCTAssertEqual(Sky(wmo: 63), .rain)
        XCTAssertEqual(Sky(wmo: 81), .showers)
        XCTAssertEqual(Sky(wmo: 95), .storm)
    }

    func testGloomiestHourOfTheWindowOnly() {
        let r = rec([hour(12, code: 0), hour(13, code: 3), hour(14, code: 0), hour(15, code: 63)], window: (12, 15))
        XCTAssertEqual(r.skySummary(), SkySummary(sky: .overcast, rainMm: 0))
    }

    func testMiddleModelSkyWinsOverTheGloomiest() {
        let r = rec([hour(12, code: 61, sky: 2, rain: 0.2), hour(13, code: 0, rain: 0.1)], window: (12, 14))
        let s = r.skySummary()
        XCTAssertEqual(s?.sky, .someCloud)
        XCTAssertEqual(s?.rainMm ?? 0, 0.3, accuracy: 1e-9)
    }

    func testAirTemperatureIsTheWindowMean() {
        var a = hour(12, code: 0), b = hour(13, code: 0), c = hour(16, code: 0)
        a.wind.airTempC = 16; b.wind.airTempC = 18; c.wind.airTempC = 30
        XCTAssertEqual(rec([a, b, c], window: (12, 14)).skySummary()?.airTempC, 17)
        XCTAssertNil(rec([hour(12, code: 0)], window: (12, 14)).skySummary()?.airTempC)
    }

    /// WHE-563: only the first model group asks for it, so it costs no extra Open-Meteo call,
    /// and the blend reads it whichever model carries it.
    func testAirTemperatureOnlyInTheFirstGroup() {
        let p = OpenMeteoProvider()
        let first = p.formBody([], from: "2026-12-21", to: "2026-12-21", models: "meteofrance_seamless", cell: "land", airTemp: true)
        let other = p.formBody([], from: "2026-12-21", to: "2026-12-21", models: "ecmwf_ifs,gfs_seamless", cell: "sea")
        XCTAssertTrue(first.contains("precipitation,temperature_2m"))
        XCTAssertFalse(other.contains("temperature"))
        let series: [String: [Double?]] = [
            "wind_speed_10m_meteofrance_seamless": [nil], "wind_direction_10m_meteofrance_seamless": [nil],
            "wind_speed_10m_ecmwf_ifs": [15], "wind_direction_10m_ecmwf_ifs": [200],
            "temperature_2m_meteofrance_seamless": [14.5],
        ]
        let w = Blend.hour(series, index: 0, models: ["meteofrance_seamless", "ecmwf_ifs"], localTime: "2026-12-21T14:00",
                           skip: ["meteofrance_seamless"])
        XCTAssertEqual(w?.airTempC, 14.5)
    }

    func testNoCodesHidesTheTile() {
        XCTAssertNil(rec([hour(12, code: nil), hour(13, code: nil)], window: (12, 14)).skySummary())
    }
}
