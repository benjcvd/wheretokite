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
                                 SpotSide(name: "west side", seaFacingDeg: 260, waterSectorDeg: 150)])]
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
                    if sectors.contains(where: { $0.kind == .good && inside(d, $0) }) {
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
}
