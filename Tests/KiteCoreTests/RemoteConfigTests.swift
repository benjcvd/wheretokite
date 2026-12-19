import Foundation
import Testing
@testable import KiteCore

@Suite struct RemoteConfigTests {
    @Test func versionsBelowTheMinimumMustUpdate() {
        let config = RemoteConfig(minVersion: "1.4")
        #expect(config.requiresUpdate(appVersion: "1.3.2"))
        #expect(config.requiresUpdate(appVersion: "1.3"))
        #expect(!config.requiresUpdate(appVersion: "1.4"))
        #expect(!config.requiresUpdate(appVersion: "1.4.0"))
        #expect(!config.requiresUpdate(appVersion: "1.10"))
        #expect(!config.requiresUpdate(appVersion: "2"))
    }

    @Test func missingOrOddVersionsNeverBlock() {
        #expect(!RemoteConfig.none.requiresUpdate(appVersion: "0.1"))
        #expect(!RemoteConfig(minVersion: "").requiresUpdate(appVersion: "1.0"))
        #expect(!RemoteConfig(minVersion: "soon").requiresUpdate(appVersion: "1.0"))
        #expect(!RemoteConfig(minVersion: "9.0").requiresUpdate(appVersion: "?"))
        #expect(!RemoteConfig(minVersion: "9..0").requiresUpdate(appVersion: "1.0"))
    }

    @Test func bannerPicksTheRidersLanguageThenEnglish() {
        let config = RemoteConfig(banner: ["en": "Forecasts delayed today", "fr": "Prévisions en retard", "es": "  "])
        #expect(config.bannerText(language: "fr") == "Prévisions en retard")
        #expect(config.bannerText(language: "fr-FR") == "Prévisions en retard")
        #expect(config.bannerText(language: "es") == "Forecasts delayed today")
        #expect(config.bannerText(language: "de") == "Forecasts delayed today")
        #expect(RemoteConfig(banner: ["fr": "x"]).bannerText(language: "de") == nil)
        #expect(RemoteConfig.none.bannerText(language: "en") == nil)
    }

    @Test func decodesTheServerAnswerAndIgnoresUnknownFields() throws {
        let json = #"{"minVersion":"1.4","updateURL":"https://example.com","banner":{"en":"Hi"},"later":true}"#
        let config = try JSONDecoder().decode(RemoteConfig.self, from: Data(json.utf8))
        #expect(config == RemoteConfig(minVersion: "1.4", updateURL: "https://example.com", banner: ["en": "Hi"]))
        let empty = try JSONDecoder().decode(RemoteConfig.self, from: Data("{}".utf8))
        #expect(empty == .none)
    }
}
