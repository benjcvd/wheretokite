import XCTest
@testable import KiteCore

/// WHE-240: a Pro rider can build the grade on one model instead of the blend. Only the wind
/// changes; the models' spread, storm signals and direction doubt keep using every model.
final class WindModelChoiceTests: XCTestCase {
    /// Météo-France 8 kn N, ECMWF 20 kn S, GFS 14 kn SSW (seamless resolved per hour later).
    func blended() throws -> HourlyWind {
        try XCTUnwrap(Blend.hour([
            "wind_speed_10m_meteofrance_seamless": [8], "wind_speed_10m_ecmwf_ifs": [20], "wind_speed_10m_gfs_seamless": [14],
            "wind_gusts_10m_meteofrance_seamless": [11], "wind_gusts_10m_ecmwf_ifs": [26], "wind_gusts_10m_gfs_seamless": [18],
            "wind_direction_10m_meteofrance_seamless": [5], "wind_direction_10m_ecmwf_ifs": [180],
            "wind_direction_10m_gfs_seamless": [200],
            "weather_code_meteofrance_seamless": [95], "weather_code_ecmwf_ifs": [1], "weather_code_gfs_seamless": [2],
        ], index: 0, models: ["meteofrance_seamless", "ecmwf_ifs", "gfs_seamless"], localTime: "2026-11-25T14:00"))
    }

    func testPickedModelReplacesTheWindOnly() throws {
        let w = try blended()
        XCTAssertEqual(w.modelGustsKn, [11, 26, 18])
        XCTAssertEqual(w.modelAllDirectionsDeg, [5, 180, 200])

        let e = w.pinned(to: .ecmwf)
        XCTAssertEqual(e.speedKn, 20)
        XCTAssertEqual(e.gustKn, 26)
        XCTAssertEqual(e.directionDeg, 180)
        XCTAssertEqual(e.pinnedModel, "ecmwf_ifs")
        // Everything else still holds all the models.
        XCTAssertEqual(e.models, w.models)
        XCTAssertEqual(e.modelSpeedsKn, [8, 20, 14])
        XCTAssertEqual(e.modelDirectionsDeg, w.modelDirectionsDeg)
        XCTAssertEqual(e.modelSpeedRangeKn, 8...20)
        // A storm one model sees is still a storm.
        XCTAssertTrue(e.stormRisk)

        let mf = w.pinned(to: .meteoFrance)
        XCTAssertEqual(mf.speedKn, 8)
        XCTAssertEqual(mf.pinnedModel, "meteofrance_seamless")
        XCTAssertEqual(w.pinned(to: .gfs).speedKn, 14)
    }

    func testMixAndMissingModelKeepTheBlend() throws {
        let w = try blended()
        XCTAssertEqual(w.pinned(to: .mix), w)
        // Day 4+: Météo-France is out of the blend, so the blend stands in.
        let late = try XCTUnwrap(Blend.hour([
            "wind_speed_10m_meteofrance_seamless": [8], "wind_speed_10m_ecmwf_ifs": [20], "wind_speed_10m_gfs_seamless": [14],
            "wind_direction_10m_meteofrance_seamless": [5], "wind_direction_10m_ecmwf_ifs": [180],
            "wind_direction_10m_gfs_seamless": [200],
        ], index: 0, models: ["meteofrance_seamless", "ecmwf_ifs", "gfs_seamless"], localTime: "2026-11-30T14:00",
           skip: ["meteofrance_seamless"]))
        XCTAssertEqual(late.pinned(to: .meteoFrance), late)
        XCTAssertNil(late.pinned(to: .meteoFrance).pinnedModel)
        // Old caches without per-model gusts: unchanged.
        var old = w
        old.modelGustsKn = nil
        XCTAssertEqual(old.pinned(to: .ecmwf), old)
    }

    func testMeteoFranceMatchesWhicheverModelRuns() {
        for id in ["meteofrance_seamless", "meteofrance_arome_france_hd", "meteofrance_arpege_europe"] {
            XCTAssertTrue(WindModel.meteoFrance.matches(id))
            XCTAssertFalse(WindModel.ecmwf.matches(id))
        }
        XCTAssertTrue(WindModel.gfs.matches("gfs_seamless"))
        XCTAssertFalse(WindModel.mix.matches("gfs_seamless"))
    }

    /// Directions still disagree by more than 90° (MF N vs ECMWF S): picking ECMWF doesn't
    /// hide that, the worse direction still counts (WHE-231).
    func testDirectionDoubtStillCounts() throws {
        var w = try blended()
        w.modelDirectionsDeg = [5, 180, 200]   // pretend MF blew over 8 kn too
        let e = w.pinned(to: .ecmwf)
        XCTAssertTrue(e.modelsDisagreeOnDirection)
        let scorer = Scorer(profile: RiderProfile(weightKg: 75, kites: [9, 12], level: .intermediate), intensity: nil)
        let southFacing = SpotSide(name: nil, seaFacingDeg: 180, waterSectorDeg: nil)
        // A north wind is offshore on a south-facing beach: still ruled out.
        XCTAssertEqual(scorer.score(e, side: southFacing).score, 0)
    }

    /// The search grades on the rider's model and says which one on the result.
    func testSearchUsesTheChosenModel() async throws {
        struct Fixed: ForecastProvider {
            let hour: HourlyWind
            func forecasts(for spots: [Spot], day: String) async throws -> [String: DayForecast] {
                Dictionary(uniqueKeysWithValues: spots.map { spot in
                    (spot.id, DayForecast(day: day, hours: (12...16).map {
                        var h = hour
                        h.localTime = String(format: "\(day)T%02d:00", $0)
                        return h
                    }))
                })
            }
        }
        var h = HourlyWind(localTime: "", speedKn: 9, gustKn: 12, directionDeg: 180)
        h.models = ["ecmwf_ifs", "gfs_seamless"]
        h.modelSpeedsKn = [4, 20]
        h.modelGustsKn = [6, 25]
        h.modelAllDirectionsDeg = [180, 180]
        h.modelDirectionsDeg = [180]
        let spot = Spot(id: "s", name: "S", latitude: 45, longitude: 0.2, seaFacingDeg: 200)
        let r = Recommender(spots: [spot], forecast: Fixed(hour: h), driveTime: StraightLineDriveTime())
        let rider = RiderProfile(weightKg: 75, kites: [9, 12], level: .intermediate)
        var req = SearchRequest(origin: Coordinate(latitude: 45, longitude: 0), maxDriveMinutes: 60, day: "2026-11-26",
                                slot: .afternoon, intensity: nil, distanceMatters: false)
        let mix = try await r.search(req, profile: rider, today: "2026-11-25").recommendations.first
        XCTAssertNil(mix?.pinnedSource)
        req.windModel = .gfs
        let gfsResult = try await r.search(req, profile: rider, today: "2026-11-25")
        let gfs = try XCTUnwrap(gfsResult.recommendations.first)
        XCTAssertGreaterThan(gfs.finalScore, mix?.finalScore ?? 0)
        XCTAssertEqual(gfs.pinnedSource?.name, "GFS")
        XCTAssertEqual(gfs.pinnedSource?.allHours, true)
        XCTAssertEqual(gfs.hours.first?.wind.speedKn, 20)
    }
}
