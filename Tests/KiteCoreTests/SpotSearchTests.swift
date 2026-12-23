import XCTest
@testable import KiteCore

final class SpotSearchTests: XCTestCase {
    private func spot(_ id: String, _ name: String, region: String? = nil, country: String? = nil) -> Spot {
        var s = Spot(id: id, name: name, latitude: 41, longitude: 2, seaFacingDeg: 165)
        s.region = region
        s.country = country
        return s
    }

    private lazy var spots = [
        spot("a", "Valdevaqueros (Tarifa)", region: "Andalucía", country: "ES"),
        spot("b", "Tarifa – Los Lances", region: "Andalucía", country: "ES"),
        spot("c", "Leucate – La Franqui", region: "Occitanie", country: "FR"),
        spot("d", "Castelldefels", region: "Catalunya", country: "ES"),
        spot("e", "Côte des Basques", region: "Nouvelle-Aquitaine", country: "FR"),
    ]

    private func ids(_ q: String) -> [String] {
        SpotSearch.matches(q, in: spots, countryName: { ["ES": "Spain", "FR": "France"][$0] }).map(\.id)
    }

    func testEmptyQueryFindsNothing() {
        XCTAssertEqual(ids(""), [])
        XCTAssertEqual(ids("  – "), [])
    }

    func testIgnoresCaseAccentsAndPunctuation() {
        XCTAssertEqual(ids("cote des"), ["e"])
        XCTAssertEqual(ids("LEUCATE la"), ["c"])
        XCTAssertEqual(ids("andalucia"), ["b", "a"])
    }

    func testNameStartFirstThenWordThenElsewhere() {
        // "Tarifa – Los Lances" starts with it; Valdevaqueros only has it as a later word.
        XCTAssertEqual(ids("tarifa"), ["b", "a"])
        XCTAssertEqual(ids("tarifa valdevaqueros"), ["a"])
    }

    func testRegionAndCountryNarrowTheList() {
        XCTAssertEqual(ids("spain"), ["d", "b", "a"])   // all rank 3, alphabetical
        XCTAssertEqual(ids("france leucate"), ["c"])
        XCTAssertEqual(ids("castelldefels france"), [])
    }

    func testLimit() {
        XCTAssertEqual(SpotSearch.matches("a", in: spots, limit: 2).count, 2)
    }

    func testBundledCatalogueFindsFamousSpots() throws {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .appendingPathComponent("../../Data/spots.json")
        let catalog = try JSONDecoder().decode(SpotCatalog.self, from: Data(contentsOf: url))
        let first = SpotSearch.matches("castelldefels", in: catalog.spots).first
        XCTAssertEqual(first?.id, "es-castelldefels")
    }
}
