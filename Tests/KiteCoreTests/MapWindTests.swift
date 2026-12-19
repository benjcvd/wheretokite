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

    private func inside(_ ring: [Coordinate], _ lat: Double, _ lon: Double) -> Bool {
        Geo.polygonContains(ring.map { ($0.latitude, $0.longitude) }, Coordinate(latitude: lat, longitude: lon))
    }

    func testWaterFollowsTheBentDykeAtLaPalme() throws {
        var spot = Spot(id: "fr-etang-de-la-palme", name: "Étang de La Palme",
                        latitude: laPalmePin.latitude, longitude: laPalmePin.longitude, seaFacingDeg: 296)
        spot.shore = laPalmeShore
        let side = try XCTUnwrap(MapWind.waterSide(spot, side: nil))
        let shore = try XCTUnwrap(MapWind.shore(spot, side: side))
        let ring = try XCTUnwrap(MapWind.waterShape(at: laPalmePin, seaFacingDeg: 296, shore: shore, radiusM: 770))
        for p in ring { XCTAssertLessThan(Geo.distanceKm(laPalmePin, p) * 1000, 790) }
        XCTAssertTrue(inside(ring, 42.9730, 3.0130))     // lagoon NW of the bend
        XCTAssertTrue(inside(ring, 42.9680, 3.0130))     // lagoon SW of the bend
        XCTAssertFalse(inside(ring, 42.9720, 3.0215))    // behind the dyke (salt pans)
        XCTAssertFalse(inside(ring, 42.9680, 3.0185))    // the dyke's land south of the pin
    }

    /// Le Barcarès – Parc des Dosses: the shore wraps round the park, water to the WNW and in a
    /// bay to the south. The land between must stay clear (Ben, WHE-305).
    func testLandInsideAHookOfShoreStaysClear() throws {
        let pin = Coordinate(latitude: 42.83859, longitude: 3.02006)
        let shore = [[42.84352, 3.0263], [42.84149, 3.02411], [42.8408, 3.02294], [42.84042, 3.02111],
                     [42.83708, 3.01855], [42.83697, 3.01812], [42.83721, 3.01746], [42.83612, 3.01948],
                     [42.83692, 3.02074], [42.83699, 3.02245]].map { Coordinate(latitude: $0[0], longitude: $0[1]) }
        let ring = try XCTUnwrap(MapWind.waterShape(at: pin, seaFacingDeg: 298, shore: shore, radiusM: 770))
        XCTAssertTrue(inside(ring, 42.8397, 3.0168))     // open lagoon WNW
        XCTAssertFalse(inside(ring, 42.8378, 3.0205))    // the park, south of the pin
        XCTAssertFalse(inside(ring, 42.8390, 3.0240))    // inland, east
        XCTAssertFalse(inside(ring, 42.8345, 3.0200))    // the bay behind the sand spit to the south
    }

    func testStraightBeachGivesAHalfDiscWithTheShoreAsItsEdge() throws {
        // A beach running N–S through the launch, water to the east.
        let pin = Coordinate(latitude: 41, longitude: 2)
        let shore = [Geo.destination(pin, bearingDeg: 0, distanceM: 900), Geo.destination(pin, bearingDeg: 180, distanceM: 900)]
        let ring = try XCTUnwrap(MapWind.waterShape(at: pin, seaFacingDeg: 90, shore: shore, radiusM: 500))
        for p in ring {
            let m = metres(p, from: pin)
            XCTAssertGreaterThan(m.x, -16)                   // nothing on land (rays start 15 m inland)
            XCTAssertLessThan((m.x * m.x + m.y * m.y).squareRoot(), 502)
        }
        XCTAssertTrue(ring.contains { metres($0, from: pin).x > 480 })   // the arc reaches the open water
        // The same beach facing west: the arc goes round the other way.
        let west = try XCTUnwrap(MapWind.waterShape(at: pin, seaFacingDeg: 270, shore: shore, radiusM: 500))
        XCTAssertTrue(west.allSatisfy { metres($0, from: pin).x < 16 })
    }

    /// WHE-320: pins up to 100 m out in the sea (15 spots near Barcelona) used to fall back to
    /// the straight wedge, because every seaward ray started in the water and never crossed the
    /// shore. The rays now start 15 m inland of the nearest shore point.
    func testPinOutInTheSeaStillFollowsTheShore() throws {
        let beach = Coordinate(latitude: 41, longitude: 2)
        let shore = [Geo.destination(beach, bearingDeg: 0, distanceM: 900), Geo.destination(beach, bearingDeg: 180, distanceM: 900)]
        let pin = Geo.destination(beach, bearingDeg: 90, distanceM: 60)          // 60 m out, water east
        let ring = try XCTUnwrap(MapWind.waterShape(at: pin, seaFacingDeg: 90, shore: shore, radiusM: 500))
        for p in ring { XCTAssertGreaterThan(metres(p, from: beach).x, -16) }   // nothing on land
        XCTAssertTrue(ring.contains { metres($0, from: beach).x > 400 })       // reaches open water
        // The trace's direction doesn't matter: the facing picks the land side.
        XCTAssertNotNil(MapWind.waterShape(at: pin, seaFacingDeg: 90, shore: shore.reversed(), radiusM: 500))
    }

    /// Salou – Platja de Llevant: the pin is ~40 m out in the sea, south of the traced shore.
    func testSalouPinInTheSeaGetsTheShoreShape() throws {
        let pin = Coordinate(latitude: 41.07246, longitude: 1.13871)
        let shore = [[41.07311, 1.12982], [41.07293, 1.13212], [41.07339, 1.13274], [41.07343, 1.13542],
                     [41.07253, 1.14161], [41.07218, 1.14291], [41.07137, 1.14451], [41.07067, 1.14484],
                     [41.07046, 1.14475], [41.07053, 1.14426], [41.07032, 1.14421], [41.06968, 1.14507]]
            .map { Coordinate(latitude: $0[0], longitude: $0[1]) }
        let ring = try XCTUnwrap(MapWind.waterShape(at: pin, seaFacingDeg: 191.8, shore: shore, radiusM: 750))
        XCTAssertTrue(inside(ring, 41.0690, 1.1385))      // the bay, 400 m south
        XCTAssertFalse(inside(ring, 41.0745, 1.1385))     // the town behind the beach
        XCTAssertFalse(inside(ring, 41.0735, 1.1330))     // land west, north of the shore
    }

    func testLakeShoreAndFallbacks() throws {
        // A lake edge curving round the launch (a bay of the lake): the shape follows it.
        let pin = Coordinate(latitude: 44.9, longitude: 5.67)
        let bay = stride(from: -60.0, through: 60.0, by: 15).map { Geo.destination(pin, bearingDeg: 90 + $0 * 2, distanceM: 120) }
        let ring = try XCTUnwrap(MapWind.waterShape(at: pin, seaFacingDeg: 90, shore: bay, radiusM: 400))
        XCTAssertTrue(inside(ring, 44.9, 5.6725))             // in the bay, 200 m east
        XCTAssertFalse(inside(ring, 44.9, 5.6705))            // the land inside the curve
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
        // WHE-544: a second side traced by the build draws its own shore, from its own point.
        spot.sides![1].shore = [[44.9, 5.668], [44.901, 5.668]]
        spot.sides![1].launch = [44.9005, 5.6685]
        let lagoon = MapWind.waterSide(spot, side: "lagoon")!
        XCTAssertEqual(MapWind.shore(spot, side: lagoon)?.first?.longitude, 5.668)
        XCTAssertEqual(MapWind.shore(spot, side: MapWind.waterSide(spot, side: "sea")!)?.first?.longitude, 5.671)
        XCTAssertEqual(MapWind.launch(spot, side: lagoon).longitude, 5.6685)
        XCTAssertEqual(MapWind.launch(spot, side: MapWind.waterSide(spot, side: "sea")!).longitude, 5.67)
        spot.sides = nil
        spot.shore = nil
        XCTAssertNil(MapWind.shore(spot, side: MapWind.waterSide(spot, side: nil)!))
    }

    /// El Trabucador (WHE-544): a 250 m sandbar, bay to the NW, open sea to the SE. Each side
    /// draws its water against its own shore, the sea side from its own point on the east beach.
    func testEachSideOfElTrabucadorHasItsOwnShore() throws {
        var spot = Spot(id: "es-el-trabucador-ebro-delta", name: "El Trabucador",
                        latitude: 40.60919, longitude: 0.7233, seaFacingDeg: 305.5)
        spot.shore = [[40.61254, 0.72591], [40.6119, 0.72511], [40.61143, 0.72507], [40.6112, 0.72472], [40.61108, 0.72445], [40.61134, 0.72366], [40.61118, 0.7233], [40.61049, 0.72294], [40.61034, 0.72309], [40.61049, 0.72364], [40.6103, 0.72312], [40.60913, 0.7218], [40.60909, 0.72238], [40.60857, 0.72206], [40.60825, 0.72224], [40.60812, 0.72166], [40.60776, 0.72173], [40.60761, 0.72139], [40.60793, 0.721], [40.60793, 0.72064], [40.60754, 0.72008], [40.60728, 0.72026], [40.60687, 0.71979], [40.60659, 0.71902], [40.60633, 0.71992], [40.60575, 0.72002], [40.60581, 0.71947], [40.60562, 0.7194]]
        var sea = SpotSide(name: "sea side", seaFacingDeg: 125.6)
        sea.shore = [[40.60274, 0.71908], [40.60748, 0.72309], [40.61451, 0.72988]]
        sea.launch = [40.60888, 0.72396]
        spot.sides = [SpotSide(name: "bay side", seaFacingDeg: 305.5), sea]
        func ring(_ name: String) throws -> [Coordinate] {
            let side = try XCTUnwrap(MapWind.waterSide(spot, side: name))
            let shore = try XCTUnwrap(MapWind.shore(spot, side: side))
            return try XCTUnwrap(MapWind.waterShape(at: MapWind.launch(spot, side: side),
                                                    seaFacingDeg: side.seaFacingDeg, shore: shore, radiusM: 700))
        }
        let pin = Coordinate(latitude: spot.latitude, longitude: spot.longitude)
        let bay = try ring("bay side"), open = try ring("sea side")
        let offBay = Geo.destination(pin, bearingDeg: 305, distanceM: 400)
        let offSea = Geo.destination(pin, bearingDeg: 125, distanceM: 500)
        XCTAssertTrue(inside(bay, offBay.latitude, offBay.longitude))
        XCTAssertFalse(inside(bay, offSea.latitude, offSea.longitude))
        XCTAssertTrue(inside(open, offSea.latitude, offSea.longitude))
        XCTAssertFalse(inside(open, offBay.latitude, offBay.longitude))
        XCTAssertFalse(inside(open, pin.latitude, pin.longitude))      // the bar stays clear
    }
}
