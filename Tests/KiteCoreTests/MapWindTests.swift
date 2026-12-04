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

    // MARK: - Real shore (WHE-305)

    /// Étang de La Palme from the catalogue build: the dyke runs NW → SE to the launch, then
    /// turns SW. The pin sits at the bend, the water (296°) is to the west.
    private let laPalmePin = Coordinate(latitude: 42.9709, longitude: 3.01811)
    private let laPalmeShore: [[Double]] = [[42.97704, 3.01398], [42.97165, 3.01858], [42.96879, 3.01656],
                                            [42.96479, 3.01298]]

    private func metres(_ p: Coordinate, from o: Coordinate) -> (x: Double, y: Double) {
        ((p.longitude - o.longitude) * 111_320 * cos(o.latitude * .pi / 180), (p.latitude - o.latitude) * 111_320)
    }

    func testShoreDecodesWhenPresentAndIsOptional() throws {
        let with = #"{"id":"a","name":"A","latitude":41,"longitude":2,"shore":[[41.001,2.0],[41.0,2.001]]}"#
        let without = #"{"id":"b","name":"B","latitude":41,"longitude":2}"#
        XCTAssertEqual(try JSONDecoder().decode(Spot.self, from: Data(with.utf8)).shore, [[41.001, 2.0], [41.0, 2.001]])
        XCTAssertNil(try JSONDecoder().decode(Spot.self, from: Data(without.utf8)).shore)
    }

    func testWaterFollowsTheBentDykeAtLaPalme() throws {
        var spot = Spot(id: "fr-etang-de-la-palme", name: "Étang de La Palme",
                        latitude: laPalmePin.latitude, longitude: laPalmePin.longitude, seaFacingDeg: 296)
        spot.shore = laPalmeShore
        let side = try XCTUnwrap(MapWind.waterSide(spot, side: nil))
        let shore = try XCTUnwrap(MapWind.shore(spot, side: side))
        let ring = try XCTUnwrap(MapWind.waterShape(at: laPalmePin, seaFacingDeg: 296, shore: shore, radiusM: 770))
        // The bend of the dyke is a corner of the water, not cut off by a straight edge.
        XCTAssertTrue(ring.contains(Coordinate(latitude: 42.97165, longitude: 3.01858)))
        // Nothing reaches past the radius (a few metres for the flat projection).
        for p in ring { XCTAssertLessThan(Geo.distanceKm(laPalmePin, p) * 1000, 775) }
        // The arc closes the shape on the water side: its middle lies west, towards 296°.
        let rim = ring.filter { abs(Geo.distanceKm(laPalmePin, $0) * 1000 - 770) < 5 }
        let mid = metres(rim[rim.count / 2], from: laPalmePin)
        XCTAssertLessThan(mid.x, -300)
        // The straight wedge would have cut through the dyke: its edge runs 26°/206°, while the
        // shore leaves the pin towards the NW and the SW.
        let shoreEnds = [ring.first!, ring[ring.count - 1 - rim.count + 1]].map { metres($0, from: laPalmePin) }
        XCTAssertTrue(shoreEnds.allSatisfy { $0.x < 0 })
    }

    func testStraightBeachGivesAHalfDiscWithTheShoreAsItsEdge() throws {
        // A beach running N–S through the launch, water to the east.
        let pin = Coordinate(latitude: 41, longitude: 2)
        let shore = [Geo.destination(pin, bearingDeg: 0, distanceM: 900), Geo.destination(pin, bearingDeg: 180, distanceM: 900)]
        let ring = try XCTUnwrap(MapWind.waterShape(at: pin, seaFacingDeg: 90, shore: shore, radiusM: 500))
        for p in ring {
            let m = metres(p, from: pin)
            XCTAssertGreaterThan(m.x, -1)                    // nothing on land
            XCTAssertLessThan((m.x * m.x + m.y * m.y).squareRoot(), 502)
        }
        XCTAssertTrue(ring.contains { metres($0, from: pin).x > 495 })   // the arc reaches the open water
        // The same beach facing west: the arc goes round the other way.
        let west = try XCTUnwrap(MapWind.waterShape(at: pin, seaFacingDeg: 270, shore: shore, radiusM: 500))
        XCTAssertTrue(west.allSatisfy { metres($0, from: pin).x < 1 })
    }

    func testLakeShoreAndFallbacks() throws {
        // A lake edge curving round the launch (a bay of the lake): the shape follows it.
        let pin = Coordinate(latitude: 44.9, longitude: 5.67)
        let bay = stride(from: -60.0, through: 60.0, by: 15).map { Geo.destination(pin, bearingDeg: 90 + $0 * 2, distanceM: 120) }
        let ring = try XCTUnwrap(MapWind.waterShape(at: pin, seaFacingDeg: 90, shore: bay, radiusM: 400))
        XCTAssertTrue(bay.allSatisfy(ring.contains))          // the whole bay edge is inside 400 m
        // No shore within the radius: nil, the map draws the wedge.
        let far = [Geo.destination(pin, bearingDeg: 0, distanceM: 2000), Geo.destination(pin, bearingDeg: 10, distanceM: 2000)]
        XCTAssertNil(MapWind.waterShape(at: pin, seaFacingDeg: 90, shore: far, radiusM: 400))
        // Small lake (disc), or a second side the build didn't trace: no shore drawn.
        var spot = Spot(id: "l", name: "L", latitude: 44.9, longitude: 5.67, seaFacingDeg: 90)
        spot.shore = [[44.9, 5.671], [44.901, 5.671]]
        XCTAssertNotNil(MapWind.shore(spot, side: MapWind.waterSide(spot, side: nil)!))
        spot.waterSectorDeg = 360
        XCTAssertNil(MapWind.shore(spot, side: MapWind.waterSide(spot, side: nil)!))
        spot.waterSectorDeg = nil
        spot.sides = [SpotSide(name: "sea", seaFacingDeg: 90), SpotSide(name: "lagoon", seaFacingDeg: 270)]
        XCTAssertNotNil(MapWind.shore(spot, side: MapWind.waterSide(spot, side: "sea")!))
        XCTAssertNil(MapWind.shore(spot, side: MapWind.waterSide(spot, side: "lagoon")!))
        spot.sides = nil
        spot.shore = nil
        XCTAssertNil(MapWind.shore(spot, side: MapWind.waterSide(spot, side: nil)!))
    }
}
