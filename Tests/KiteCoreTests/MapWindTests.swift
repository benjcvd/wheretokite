import XCTest
@testable import KiteCore

/// WHE-156: the wind arrow and open water on the spot map.
final class MapWindTests: XCTestCase {
    private func hour(_ h: Int, kn: Double, from: Double, angle: Double?, side: String? = nil) -> HourScore {
        HourScore(wind: HourlyWind(localTime: String(format: "2026-07-01T%02d:00", h), speedKn: kn,
                                   gustKn: kn + 6, directionDeg: from),
                  score: 0.8, kite: nil, relativeAngle: angle, flags: [], side: side)
    }

    func testDestinationGoesTheRightWay() {
        let bcn = Coordinate(latitude: 41.38, longitude: 2.17)
        let north = Geo.destination(bcn, bearingDeg: 0, distanceM: 1000)
        XCTAssertEqual(north.latitude - bcn.latitude, 1000 / 111_195, accuracy: 1e-5)
        XCTAssertEqual(north.longitude, bcn.longitude, accuracy: 1e-9)
        let east = Geo.destination(bcn, bearingDeg: 90, distanceM: 1000)
        XCTAssertGreaterThan(east.longitude, bcn.longitude)
        XCTAssertEqual(Geo.distanceKm(bcn, east), 1, accuracy: 0.001)
    }

    func testArrowTailIsUpwindAndTipOnTheSpot() {
        let spot = Coordinate(latitude: 41, longitude: 2)
        // Wind from the south: the tail sits south of the spot, the tip on it.
        let a = MapWind.arrowShape(at: spot, fromDeg: 180, lengthM: 1000, shaftWidthM: 60)
        XCTAssertEqual(a.outline[0], spot)
        XCTAssertEqual(Geo.distanceKm(spot, a.tail), 1, accuracy: 0.001)
        XCTAssertLessThan(a.tail.latitude, spot.latitude)
        // Every other point is upwind of the tip and within the head's width of the axis.
        for p in a.outline.dropFirst() {
            XCTAssertLessThan(p.latitude, spot.latitude)
            XCTAssertLessThan(abs(p.longitude - spot.longitude) * 111_195 * cos(41 * .pi / 180), 170)
        }
        // Nothing reaches past the tail.
        XCTAssertGreaterThanOrEqual(a.outline.map(\.latitude).min()!, a.tail.latitude - 1e-7)
    }

    func testWaterWedgeFollowsTheBeachShape() {
        let spot = Coordinate(latitude: 41, longitude: 2)
        func bearings(_ ring: [Coordinate]) -> [Double] {
            ring.filter { $0 != spot }.map { p in
                let dy = p.latitude - spot.latitude, dx = (p.longitude - spot.longitude) * cos(41 * .pi / 180)
                return (atan2(dx, dy) * 180 / .pi + 360).truncatingRemainder(dividingBy: 360)
            }
        }
        // Straight south-facing beach: half a disc from east round to west, starting on the spot.
        let beach = MapWind.waterWedge(at: spot, seaFacingDeg: 180, sectorDeg: nil, radiusM: 800)
        XCTAssertEqual(beach.first, spot)
        XCTAssertEqual(bearings(beach).first!, 90, accuracy: 0.5)
        XCTAssertEqual(bearings(beach).last!, 270, accuracy: 0.5)
        XCTAssertEqual(Geo.distanceKm(spot, beach[1]), 0.8, accuracy: 0.001)
        // A cove is narrower, a point wider.
        let cove = bearings(MapWind.waterWedge(at: spot, seaFacingDeg: 180, sectorDeg: 90, radiusM: 800))
        XCTAssertEqual(cove.first!, 135, accuracy: 0.5)
        XCTAssertEqual(cove.last!, 225, accuracy: 0.5)
        let point = bearings(MapWind.waterWedge(at: spot, seaFacingDeg: 0, sectorDeg: 270, radiusM: 800))
        XCTAssertEqual(point.first!, 225, accuracy: 0.5)
        XCTAssertEqual(point.last!, 135, accuracy: 0.5)
        // A small lake: a full disc around the spot, no centre point.
        let lake = MapWind.waterWedge(at: spot, seaFacingDeg: 0, sectorDeg: 360, radiusM: 800)
        XCTAssertFalse(lake.contains(spot))
        XCTAssertEqual(lake.count, 60)
    }

    func testSummaryAveragesDirectionAcrossNorth() {
        let s = MapWind.summary([hour(14, kn: 16, from: 350, angle: 10), hour(15, kn: 20, from: 10, angle: 30)])!
        XCTAssertEqual(s.speedKn, 18)
        XCTAssertEqual(s.gustKn, 24)
        XCTAssertEqual(Geo.angleDiff(s.directionDeg, 0), 0, accuracy: 0.01)   // not 180
        XCTAssertEqual(s.relativeAngle, 20)
        XCTAssertEqual(s.speedRangeKn, 16...20)   // WHE-276: the map shows the verdict's range
        XCTAssertEqual(MapWind.summary([hour(14, kn: 12.6, from: 0, angle: nil)])!.speedRangeKn, 13...13)
        XCTAssertNil(MapWind.summary([]))
    }

    func testHighlightedHoursAreTheBestWindow() {
        let spot = Spot(id: "x", name: "X", latitude: 41, longitude: 2, seaFacingDeg: 165)
        let hours = (12..<18).map { hour($0, kn: Double($0), from: 200, angle: 35) }
        var rec = SpotRecommendation(spot: spot, driveMinutes: 30, driveIsEstimate: false, windScore: 60,
                                     finalScore: 60, window: (14, 16), hours: hours, reason: "")
        XCTAssertEqual(MapWind.highlightedHours(rec).map(\.wind.hour), [14, 15])
        rec.window = nil
        rec.scoredHours = (16, 18)
        XCTAssertEqual(MapWind.highlightedHours(rec).map(\.wind.hour), [16, 17])
        rec.scoredHours = nil
        XCTAssertEqual(MapWind.highlightedHours(rec).count, 6)
    }

    func testSeaFacingPicksTheScoredSideAndSkipsLakes() {
        var spot = Spot(id: "x", name: "X", latitude: 41, longitude: 2, seaFacingDeg: 165)
        XCTAssertEqual(MapWind.seaFacing(spot, side: nil), 165)
        spot.sides = [SpotSide(name: "sea", seaFacingDeg: 150), SpotSide(name: "lagoon", seaFacingDeg: 320)]
        XCTAssertEqual(MapWind.seaFacing(spot, side: "lagoon"), 320)
        XCTAssertEqual(MapWind.seaFacing(spot, side: nil), 150)
        XCTAssertEqual(MapWind.waterSide(spot, side: "lagoon")?.seaFacingDeg, 320)
        spot.sides = nil
        spot.waterSectorDeg = 360
        XCTAssertNil(MapWind.seaFacing(spot, side: nil))
        XCTAssertEqual(MapWind.waterSide(spot, side: nil)?.waterSectorDeg, 360)   // still drawn, as a disc
    }

    func testGlowFitsTheBeach() {
        var spot = Spot(id: "x", name: "X", latitude: 41, longitude: 2, seaFacingDeg: 165)
        XCTAssertEqual(MapWind.glowRadius(spot, sectorDeg: nil, fallbackM: 770), 770)   // length unknown
        spot.beachLengthM = 600
        XCTAssertEqual(MapWind.glowRadius(spot, sectorDeg: nil, fallbackM: 770), 300)   // half disc spans the beach
        spot.beachLengthM = 150
        XCTAssertEqual(MapWind.glowRadius(spot, sectorDeg: nil, fallbackM: 770), 200)   // still visible
        spot.beachLengthM = 5000
        XCTAssertEqual(MapWind.glowRadius(spot, sectorDeg: nil, fallbackM: 770), 770)   // capped
        spot.beachLengthM = 600
        XCTAssertEqual(MapWind.glowRadius(spot, sectorDeg: 360, fallbackM: 770), 770)   // lake disc: no beach to fit
    }

    func testBeachLengthDecodesWhenPresentAndIsOptional() throws {
        let with = #"{"id":"a","name":"A","latitude":41,"longitude":2,"beachLengthM":850}"#
        let without = #"{"id":"b","name":"B","latitude":41,"longitude":2}"#
        XCTAssertEqual(try JSONDecoder().decode(Spot.self, from: Data(with.utf8)).beachLengthM, 850)
        XCTAssertNil(try JSONDecoder().decode(Spot.self, from: Data(without.utf8)).beachLengthM)
    }
}
