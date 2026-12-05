import XCTest
@testable import KiteCore

/// WHE-302: the "Before you go" lines read from the catalogue.
final class BeforeYouGoTests: XCTestCase {
    private func spot(_ json: String) throws -> Spot {
        try JSONDecoder().decode(Spot.self, from: Data(json.utf8))
    }

    func testDecodesLines() throws {
        let s = try spot(#"{"id":"es-x","name":"X","latitude":41,"longitude":2,"beforeYouGo":["Jetty 300 m downwind.","Intermediate and up."]}"#)
        XCTAssertEqual(s.beforeYouGoLines, ["Jetty 300 m downwind.", "Intermediate and up."])
    }

    func testMissingFieldMeansNoLines() throws {
        let s = try spot(#"{"id":"es-x","name":"X","latitude":41,"longitude":2}"#)
        XCTAssertNil(s.beforeYouGo)
        XCTAssertEqual(s.beforeYouGoLines, [])
    }

    func testTrimsDropsBlanksAndCapsAtThree() throws {
        let s = try spot(#"{"id":"es-x","name":"X","latitude":41,"longitude":2,"beforeYouGo":["  a ","", "b","c","d"]}"#)
        XCTAssertEqual(s.beforeYouGoLines, ["a", "b", "c"])
    }

    func testBundledCatalogueRespectsTheLimit() throws {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .appendingPathComponent("../../Data/spots.json")
        let catalog = try JSONDecoder().decode(SpotCatalog.self, from: Data(contentsOf: url))
        for s in catalog.spots {
            let lines = s.beforeYouGo ?? []
            XCTAssertLessThanOrEqual(lines.count, Spot.beforeYouGoMax, s.id)
            for l in lines { XCTAssertLessThanOrEqual(l.count, 120, "\(s.id): \(l)") }
        }
    }
}
