import XCTest
import KiteCore
@testable import WhereToKite

/// WHE-306: starred spots are kept on the device and the favorites search scores only them,
/// however far they are.
@MainActor
final class FavoritesTests: XCTestCase {
    func testStoreTogglesAndPersists() {
        let defaults = UserDefaults(suiteName: "FavoritesTests-\(UUID().uuidString)")!
        let store = FavoriteStore(defaults: defaults)
        XCTAssertEqual(store.ids, [])
        store.toggle("a")
        store.toggle("b")
        XCTAssertTrue(store.contains("a"))
        store.toggle("a")
        XCTAssertFalse(store.contains("a"))
        store.remove("missing")
        XCTAssertEqual(FavoriteStore(defaults: defaults).ids, ["b"])
    }

    func testFavoritesSearchIgnoresTheDriveLimit() async {
        let near = Spot.userSpot(id: "near", name: "Near", latitude: 45, longitude: 0.2, seaFacingDeg: 165)
        let far = Spot.userSpot(id: "far", name: "Far", latitude: 36, longitude: -5.6, seaFacingDeg: 165)
        let other = Spot.userSpot(id: "other", name: "Other", latitude: 45, longitude: 0.3, seaFacingDeg: 165)
        let day = DayOption.next(2)[1].id
        let recommender = Recommender(spots: [], forecast: SearchModelTests.FlakyForecast(goodDay: day),
                                      driveTime: StraightLineDriveTime(), confidence: nil)
        let model = SearchModel(recommender: recommender, catalog: [near, far, other])
        let rider = RiderProfile(weightKg: 75, kites: [9, 12], level: .intermediate)
        var options = SearchOptions()
        options.start = StartPoint(name: "Here", coordinate: Coordinate(latitude: 45, longitude: 0))
        options.slot = .fullDay
        options.day = day
        options.maxDriveMinutes = 30

        // "gone" was starred, then left the catalogue: it drops out.
        XCTAssertEqual(model.favoriteSpots(["far", "gone", "near"], userSpots: []).map(\.id), ["far", "near"])
        await model.run(options, profile: rider, userSpots: [], favorites: ["far", "gone", "near"])
        XCTAssertEqual(Set(model.result?.recommendations.map(\.id) ?? []), ["near", "far"])
        XCTAssertNil(model.nextWindow)
    }
}
