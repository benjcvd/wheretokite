import Foundation

/// Finding a spot by name (WHE-555): the pull-down search on the Kite and Favorites tabs.
/// Case, accents and punctuation don't matter ("leucate" finds "Leucate – La Franqui", "tarifa
/// valdevaqueros" finds "Valdevaqueros (Tarifa)"). Every word typed must appear in the spot's
/// name, region or country.
public enum SpotSearch {
    /// Spots matching `query`, best first: name starts with it, then a name word does, then the
    /// rest; alphabetical within each group. Empty query → nothing.
    public static func matches(_ query: String, in spots: [Spot], limit: Int = 50,
                               countryName: (String) -> String? = { _ in nil }) -> [Spot] {
        let words = fold(query).split(separator: " ").map(String.init)
        guard !words.isEmpty else { return [] }
        let phrase = words.joined(separator: " ")
        var ranked: [(rank: Int, name: String, spot: Spot)] = []
        for spot in spots {
            let name = fold(spot.name)
            let place = [spot.region, spot.country, spot.country.flatMap(countryName)]
                .compactMap { $0.map(fold) }.joined(separator: " ")
            let haystack = name + " " + place
            guard words.allSatisfy({ haystack.contains($0) }) else { continue }
            let rank: Int
            if name.hasPrefix(phrase) { rank = 0 }
            else if (" " + name).contains(" " + phrase) { rank = 1 }
            else if words.allSatisfy({ name.contains($0) }) { rank = 2 }
            else { rank = 3 }
            ranked.append((rank, name, spot))
        }
        return ranked
            .sorted { ($0.rank, $0.name, $0.spot.id) < ($1.rank, $1.name, $1.spot.id) }
            .prefix(limit)
            .map(\.spot)
    }

    /// Lowercased, accents stripped, anything but letters and digits turned into single spaces.
    static func fold(_ s: String) -> String {
        let plain = s.folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive],
                              locale: Locale(identifier: "en_US_POSIX"))
        return plain.unicodeScalars
            .map { CharacterSet.alphanumerics.contains($0) ? String($0) : " " }
            .joined()
            .split(separator: " ")
            .joined(separator: " ")
    }
}
