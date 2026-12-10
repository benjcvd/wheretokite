import Foundation

/// Where WhereToKite has spots, read from the catalogue so the out-of-coverage message grows
/// with each new country without an app release (WHE-255): "Europe and Morocco" today,
/// "Europe, Morocco and the United States" once US spots ship. Outside Europe a country is
/// rarely covered end to end, so its regions are named when there are only a few (WHE-315):
/// "United States (Outer Banks NC)", not a bare "United States" that a Californian 4,000 km
/// from the nearest spot reads as "you're covered".
public enum CoverageArea: Hashable, Sendable {
    /// Every European country is one area: listing 30 of them helps nobody.
    case europe
    /// A country outside Europe, by ISO 3166-1 alpha-2 code ("MA", "US"), with the regions
    /// its spots are in when they are few enough to name (empty: say the country alone).
    case country(String, regions: [String] = [])

    /// Above this many regions the country is covered widely enough to name it alone.
    static let maxNamedRegions = 3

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
        var byCountry: [String: [Spot]] = [:]
        var europe = false
        for spot in spots {
            guard let code = spot.country?.uppercased(), !code.isEmpty else { continue }
            if europeanCountries.contains(code) { europe = true } else { byCountry[code, default: []].append(spot) }
        }
        let others = byCountry.sorted { ($1.value.count, $0.key) < ($0.value.count, $1.key) }
            .map { CoverageArea.country($0.key, regions: namedRegions($0.value)) }
        return (europe ? [.europe] : []) + others
    }

    /// The regions of one country's spots, most spots first (ties by name). Empty when there
    /// are too many to list, or when a spot has no region (a partial list would mislead).
    static func namedRegions(_ spots: [Spot]) -> [String] {
        var counts: [String: Int] = [:]
        for spot in spots {
            guard let region = spot.region?.trimmingCharacters(in: .whitespaces), !region.isEmpty else { return [] }
            counts[region, default: 0] += 1
        }
        guard counts.count <= maxNamedRegions else { return [] }
        return counts.sorted { ($1.value, $0.key) < ($0.value, $1.key) }.map(\.key)
    }
}
