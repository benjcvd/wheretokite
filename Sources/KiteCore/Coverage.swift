import Foundation

/// Where WhereToKite has spots, read from the catalogue so the out-of-coverage message grows
/// with each new country without an app release (WHE-255): "Europe and Morocco" today,
/// "Europe, Morocco and the United States" once US spots ship.
public enum CoverageArea: Hashable, Sendable {
    /// Every European country is one area: listing 30 of them helps nobody.
    case europe
    /// A country outside Europe, by ISO 3166-1 alpha-2 code ("MA", "US").
    case country(String)

    /// European countries, Turkey and Cyprus included (their spots sit with the European ones).
    static let europeanCountries: Set<String> = [
        "AD", "AL", "AT", "BA", "BE", "BG", "BY", "CH", "CY", "CZ", "DE", "DK", "EE", "ES", "FI",
        "FO", "FR", "GB", "GG", "GI", "GR", "HR", "HU", "IE", "IM", "IS", "IT", "JE", "LI", "LT",
        "LU", "LV", "MC", "MD", "ME", "MK", "MT", "NL", "NO", "PL", "PT", "RO", "RS", "SE", "SI",
        "SK", "SM", "TR", "UA", "VA", "XK",
    ]

    /// The areas these spots cover: Europe first when it has spots, then the other countries
    /// by number of spots (most first, ties by code), so the list leads with the big ones.
    public static func areas(of spots: [Spot]) -> [CoverageArea] {
        var counts: [String: Int] = [:]
        var europe = false
        for code in spots.compactMap({ $0.country?.uppercased() }) where !code.isEmpty {
            if europeanCountries.contains(code) { europe = true } else { counts[code, default: 0] += 1 }
        }
        let others = counts.sorted { ($1.value, $0.key) < ($0.value, $1.key) }.map { CoverageArea.country($0.key) }
        return (europe ? [.europe] : []) + others
    }
}
