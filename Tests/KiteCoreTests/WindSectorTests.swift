import XCTest
@testable import KiteCore

/// WHE-301: the wedges on the spot map never say a wind works when the score says it doesn't.
final class WindSectorTests: XCTestCase {
    func spot(facing: Double, sector: Double? = nil, sides: [SpotSide]? = nil) -> Spot {
        var s = Spot(id: "t", name: "T", latitude: 42.9, longitude: 3.0, seaFacingDeg: facing)
        s.waterSectorDeg = sector
        s.sides = sides
        return s
    }

    var spots: [Spot] {
        [spot(facing: 180), spot(facing: 95, sector: 120), spot(facing: 10, sector: 250),
         spot(facing: 0, sides: [SpotSide(name: "east side", seaFacingDeg: 100),
                                 SpotSide(name: "west side", seaFacingDeg: 260, waterSectorDeg: 150)]),
         cove, spit]
    }

    /// A south-facing cove: winds from 285–315° cross it onto land (WHE-266).
    var cove: Spot {
        var s = spot(facing: 180)
        s.overLandWindsDeg = Array(stride(from: 285, through: 315, by: 5))
        return s
    }

    /// A south-facing spit: winds from 100–125° have open sea downwind.
    var spit: Spot {
        var s = spot(facing: 180)
        s.openSeaWindsDeg = Array(stride(from: 100, through: 125, by: 5))
        return s
    }

    var scorers: [Scorer] {
        Level.allCases.flatMap { level in
            OffshoreTolerance.allCases.map { tol -> Scorer in
                var p = RiderProfile(weightKg: 75, kites: [9, 12], level: level)
                p.offshoreTolerance = tol
                return Scorer(profile: p, intensity: nil)
            }
        }
    }

    func inside(_ d: Double, _ s: MapWind.WindSector) -> Bool {
        let off = ((d - s.fromDeg).truncatingRemainder(dividingBy: 360) + 360).truncatingRemainder(dividingBy: 360)
        return off <= s.widthDeg + 1e-9
    }

    /// Every direction drawn in a wedge (every tenth of a degree) scores on some side, for
    /// every level and offshore choice; every direction drawn green scores without side-offshore.
    func testWedgeNeverClaimsARefusedWind() {
        let wind = { (d: Double) in HourlyWind(localTime: "2026-07-02T15:00", speedKn: 16, gustKn: 18, directionDeg: d) }
        for spot in spots {
            for scorer in scorers {
                let sectors = MapWind.windSectors(spot, scorer: scorer)
                for tenth in 0..<3600 {
                    let d = Double(tenth) / 10
                    guard let s = sectors.first(where: { inside(d, $0) }) else { continue }
                    let h = scorer.score(wind(d), sides: spot.allSides)
                    XCTAssertGreaterThan(h.directionFactor ?? 0, 0, "\(spot.allSides) \(scorer.profile.level) \(d)° drawn \(s.kind)")
                    if sectors.contains(where: { $0.kind == .good && inside(d, $0) }), !h.flags.contains(Scorer.overLandFlag) {
                        XCTAssertLessThan(h.relativeAngle ?? 180, scorer.rules.sideShoreMaxDeg + 1e-9, "\(d)° drawn green")
                    }
                }
            }
        }
    }

    /// And the other way round: a wind that scores lies in a wedge (within the half-degree sampling).
    func testEveryAcceptedWindIsDrawn() {
        let scorer = Scorer(profile: RiderProfile(weightKg: 75, kites: [9, 12], level: .advanced), intensity: nil)
        for spot in spots {
            let sectors = MapWind.windSectors(spot, scorer: scorer)
            for d in stride(from: 0.0, to: 360, by: 1) where MapWind.sectorKind(directionDeg: d, sides: spot.allSides, scorer: scorer) != nil {
                XCTAssertTrue(sectors.contains { inside(d, $0) }, "\(d)° scores but isn't drawn")
            }
        }
    }

    /// A straight south-facing beach: green from 80° to 280° through south (angle < 100°),
    /// orange only for a rider who accepts side-offshore, nothing from the north.
    func testStraightBeach() {
        let beginner = Scorer(profile: RiderProfile(weightKg: 75, kites: [9, 12], level: .beginner), intensity: nil)
        let s = MapWind.windSectors(spot(facing: 180), scorer: beginner)
        XCTAssertEqual(s.count, 1)
        XCTAssertEqual(s[0].kind, .good)
        XCTAssertEqual(s[0].fromDeg, 80.5, accuracy: 0.01)
        XCTAssertEqual(s[0].toDeg, 279.5, accuracy: 0.01)

        let advanced = Scorer(profile: RiderProfile(weightKg: 75, kites: [9, 12], level: .advanced), intensity: nil)
        let a = MapWind.windSectors(spot(facing: 180), scorer: advanced)
        XCTAssertEqual(a.filter { $0.kind == .sideOffshore }.count, 2)
        XCTAssertFalse(a.contains { inside(0, $0) })
    }

    /// Two sides: both drawn. Unknown beach or water all around: nothing to draw.
    func testTwoSidesAndNothingToDraw() {
        let scorer = Scorer(profile: RiderProfile(weightKg: 75, kites: [9, 12], level: .beginner), intensity: nil)
        let two = spot(facing: 0, sides: [SpotSide(name: "north", seaFacingDeg: 0, waterSectorDeg: 90),
                                         SpotSide(name: "south", seaFacingDeg: 180, waterSectorDeg: 90)])
        XCTAssertEqual(MapWind.windSectors(two, scorer: scorer).count, 2)
        var unknown = spot(facing: 0); unknown.seaFacingDeg = nil
        XCTAssertTrue(MapWind.windSectors(unknown, scorer: scorer).isEmpty)
        XCTAssertTrue(MapWind.windSectors(spot(facing: 0, sector: 360), scorer: scorer).isEmpty)
    }

    // MARK: The spot's shape (Ben, 5 Dec: "adapt the rideable angle to the spot shape")

    let rider = Scorer(profile: RiderProfile(weightKg: 75, kites: [9, 12], level: .intermediate), intensity: nil)
    func wind(_ d: Double) -> HourlyWind { HourlyWind(localTime: "2026-07-02T15:00", speedKn: 16, gustKn: 18, directionDeg: d) }

    /// Same wind from 300° (110° off a south-facing beach): 0 on a straight beach, rideable but
    /// gusty in the cove; on the map, nothing on the straight beach, orange in the cove.
    func testCoveMakesACrossWindRideable() {
        let flat = rider.score(wind(300), sides: spot(facing: 180).allSides)
        let inCove = rider.score(wind(300), sides: cove.allSides)
        XCTAssertEqual(flat.score, 0)
        XCTAssertGreaterThan(inCove.score, 0)
        XCTAssertTrue(inCove.flags.contains(Scorer.overLandFlag))
        XCTAssertFalse(inCove.flags.contains("offshore component"))
        let sideShore = rider.score(wind(270), sides: cove.allSides)   // 90° off: plain side-shore
        XCTAssertLessThan(inCove.score, sideShore.score, "over land is gusty: less than a clean side-shore")
        XCTAssertNil(MapWind.sectorKind(directionDeg: 300, sides: spot(facing: 180).allSides, scorer: rider))
        XCTAssertEqual(MapWind.sectorKind(directionDeg: 300, sides: cove.allSides, scorer: rider), .overLand)
    }

    /// Straight offshore stays 0 even if the list says over land (beyond 150°).
    func testStraightOffshoreNeverOverLand() {
        var s = cove
        s.overLandWindsDeg = [0, 5, 355]
        XCTAssertEqual(rider.score(wind(0), sides: s.allSides).score, 0)
    }

    /// Same wind from 110° (70° off the beach): fine on a straight beach, 0 on the spit.
    func testSpitMakesAWindDangerous() {
        XCTAssertGreaterThan(rider.score(wind(110), sides: spot(facing: 180).allSides).score, 0)
        let h = rider.score(wind(110), sides: spit.allSides)
        XCTAssertEqual(h.score, 0)
        XCTAssertTrue(h.flags.contains(Scorer.openSeaFlag))
        XCTAssertTrue(rider.isOffshore(directionDeg: 110, side: spit.allSides[0]))
        XCTAssertNil(MapWind.sectorKind(directionDeg: 110, sides: spit.allSides, scorer: rider))
        XCTAssertEqual(MapWind.sectorKind(directionDeg: 110, sides: spot(facing: 180).allSides, scorer: rider), .good)
    }

    /// The shape comes from the catalogue: decoded, and passed to the single side.
    func testShapeDecodes() throws {
        let json = #"{"id":"x","name":"X","latitude":42,"longitude":3,"seaFacingDeg":180,"openSeaWindsDeg":[100],"overLandWindsDeg":[300]}"#
        let s = try JSONDecoder().decode(Spot.self, from: Data(json.utf8))
        XCTAssertEqual(s.allSides.first?.openSeaWindsDeg, [100])
        XCTAssertEqual(s.allSides.first?.overLandWindsDeg, [300])
    }
}
