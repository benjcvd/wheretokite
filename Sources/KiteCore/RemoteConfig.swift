import Foundation

/// Settings the app reads from the server at launch (`GET /v1/config`, WHE-145), so a few
/// things change without an app release:
/// - `minVersion`: older copies show a full-screen "please update" (e.g. a release that
///   scored a dangerous day as good);
/// - `banner`: a one-line notice above the results ("Forecasts delayed today"), per language.
///
/// Fail-safe: anything missing, malformed or unreachable means "no block, no banner".
public struct RemoteConfig: Codable, Equatable, Sendable {
    /// Lowest app version still allowed, e.g. "1.4" or "1.3.2". nil = every version.
    public var minVersion: String?
    /// Where "Update" sends the rider (App Store or TestFlight link). nil = no button.
    public var updateURL: String?
    /// Banner text by language code ("en", "fr", "es", "pt"…); "en" is the fallback.
    public var banner: [String: String]?

    public init(minVersion: String? = nil, updateURL: String? = nil, banner: [String: String]? = nil) {
        self.minVersion = minVersion
        self.updateURL = updateURL
        self.banner = banner
    }

    public static let none = RemoteConfig()

    /// True when `appVersion` ("1.3.2") is below `minVersion`. Unparseable versions never block.
    public func requiresUpdate(appVersion: String) -> Bool {
        guard let min = minVersion.flatMap(Self.parts), let app = Self.parts(appVersion) else { return false }
        for i in 0..<max(min.count, app.count) {
            let a = i < app.count ? app[i] : 0, m = i < min.count ? min[i] : 0
            if a != m { return a < m }
        }
        return false
    }

    /// The banner for `language` ("fr", "pt-BR"…): exact code, then its base, then English.
    /// nil when there is none or it's blank.
    public func bannerText(language: String) -> String? {
        guard let banner else { return nil }
        let base = String(language.prefix { $0 != "-" && $0 != "_" })
        for key in [language, base, "en"] {
            if let text = banner[key]?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty {
                return String(text.prefix(200))
            }
        }
        return nil
    }

    /// "1.3.2" → [1, 3, 2]; nil for anything that isn't dot-separated numbers.
    static func parts(_ version: String) -> [Int]? {
        let fields = version.trimmingCharacters(in: .whitespaces).split(separator: ".", omittingEmptySubsequences: false)
        let numbers = fields.compactMap { Int($0) }
        guard !fields.isEmpty, numbers.count == fields.count, numbers.allSatisfy({ $0 >= 0 }) else { return nil }
        return numbers
    }
}
