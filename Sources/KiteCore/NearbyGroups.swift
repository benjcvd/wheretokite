import Foundation

/// A ranked spot with the neighbouring launches folded under it on the results list (WHE-27).
public struct NearbyGroup: Sendable, Identifiable {
    public var id: String { lead.id }
    /// The best-ranked launch of the group: keeps its own row.
    public var lead: SpotRecommendation
    /// Other launches of the same beach, in rank order.
    public var nearby: [SpotRecommendation]
}

/// Folds launches of the same beach under the best one, so one area doesn't fill the list.
/// Display only: every spot keeps its own score, id and pin on the map.
public enum NearbyGroups {
    /// Same beach = same water, launches this close, beaches facing about the same way.
    public static let maxDistanceKm = 3.0
    public static let maxFacingDiffDeg = 30.0

    /// Groups `recs` (already ranked, best first). Each spot joins the first group whose
    /// *lead* is a neighbour, so a long coast doesn't chain into one huge group.
    public static func group(_ recs: [SpotRecommendation]) -> [NearbyGroup] {
        var groups: [NearbyGroup] = []
        for rec in recs {
            if let i = groups.firstIndex(where: { sameBeach($0.lead.spot, rec.spot) }) {
                groups[i].nearby.append(rec)
            } else {
                groups.append(NearbyGroup(lead: rec, nearby: []))
            }
        }
        return groups
    }

    public static func sameBeach(_ a: Spot, _ b: Spot) -> Bool {
        guard a.id != b.id, a.source != "user", b.source != "user",
              (a.waterType ?? "sea") == (b.waterType ?? "sea"),
              // Two-sided spots and all-round lakes ride differently from their neighbours.
              a.allSides.count == 1, b.allSides.count == 1,
              (a.waterSectorDeg ?? 180) < 360, (b.waterSectorDeg ?? 180) < 360,
              let fa = a.seaFacingDeg, let fb = b.seaFacingDeg,
              Geo.angleDiff(fa, fb) < maxFacingDiffDeg
        else { return false }
        return Geo.distanceKm(a.coordinate, b.coordinate) < maxDistanceKm
    }
}
