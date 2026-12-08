import Foundation

/// Decides whether a new spot catalogue may replace a known-good one. Used by the app (a
/// download against the bundled copy) and by CI (`kite --check-catalog`, a fresh build against
/// the committed `Data/spots.json`), so a broken build that drops a country or the bans never
/// reaches riders.
public enum CatalogGate {
    /// The new catalogue keeps at least this share of the reference's spots.
    public static let minSpotShare = 0.9
    /// Below this many spots a catalogue is never usable, whatever the reference.
    public static let minSpots = 50

    /// What's wrong with `candidate` compared with `reference`; empty = usable.
    public static func problems(_ candidate: SpotCatalog, reference: SpotCatalog?) -> [String] {
        var out: [String] = []
        let n = candidate.spots.count
        if n < minSpots { out.append("only \(n) spots (minimum \(minSpots))") }
        guard let reference else { return out }

        let ref = reference.spots.count
        if Double(n) < Double(ref) * minSpotShare {
            out.append("\(n) spots, under \(Int(minSpotShare * 100))% of the \(ref) in the reference")
        }
        let lost = lostBans(candidate, reference: reference)
        if !lost.isEmpty {
            let shown = lost.prefix(5).joined(separator: ", ") + (lost.count > 5 ? "…" : "")
            out.append("kiting ban lost on \(lost.count) spot(s) still in the list: \(shown)")
        }
        let missing = countries(reference).subtracting(countries(candidate)).sorted()
        if !missing.isEmpty {
            out.append("countries missing: \(missing.joined(separator: ", "))")
        }
        return out
    }

    public static func accepts(_ candidate: SpotCatalog, reference: SpotCatalog?) -> Bool {
        problems(candidate, reference: reference).isEmpty
    }

    /// Ids of spots that had a ban in `reference`, are still in `candidate`, and have none there.
    /// Only spots present in both count: archiving or removing a banned spot drops it from the
    /// list entirely (no rider is sent there), and a mass loss is caught by `minSpotShare`.
    /// Checked per spot, not per rule, so merging two periods into one rule isn't a lost ban.
    static func lostBans(_ candidate: SpotCatalog, reference: SpotCatalog) -> [String] {
        let banned = Set(candidate.spots.filter { !($0.bans ?? []).isEmpty }.map(\.id))
        let present = Set(candidate.spots.map(\.id))
        return reference.spots
            .filter { !($0.bans ?? []).isEmpty && present.contains($0.id) && !banned.contains($0.id) }
            .map(\.id).sorted()
    }

    static func countries(_ c: SpotCatalog) -> Set<String> {
        Set(c.spots.compactMap(\.country))
    }
}
