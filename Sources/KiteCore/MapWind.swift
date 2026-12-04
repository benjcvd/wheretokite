import Foundation

/// What the spot map draws: one wind arrow per hour against the beach line (WHE-156).
/// No animated flow: there is one forecast point per spot, so a plain arrow is what the
/// data supports.
public enum MapWind {
    /// The wind to draw for a group of hours: mean speed and gusts, vector-mean direction,
    /// and the angle to the beach of the side most of them were scored on.
    public struct Summary: Sendable, Equatable {
        public var speedKn: Double
        public var gustKn: Double
        /// Where the wind comes FROM, compass degrees.
        public var directionDeg: Double
        /// 0 onshore … 180 offshore; nil when the beach direction is unknown.
        public var relativeAngle: Double?
        /// The side of a multi-sided spot (nil = the only side).
        public var side: String?
        /// Lightest and strongest hour, rounded to whole knots: the spot page's map shows this
        /// range, the same numbers as the verdict under it (WHE-276).
        public var speedRangeKn: ClosedRange<Int> = 0...0
    }

    /// nil for no hours.
    public static func summary(_ hours: [HourScore]) -> Summary? {
        guard !hours.isEmpty else { return nil }
        let n = Double(hours.count)
        let angles = hours.compactMap(\.relativeAngle)
        let sides = Dictionary(grouping: hours.compactMap(\.side), by: { $0 })
        let speeds = hours.map { Int($0.wind.speedKn.rounded()) }
        return Summary(
            speedKn: hours.map(\.wind.speedKn).reduce(0, +) / n,
            gustKn: hours.map(\.wind.gustKn).reduce(0, +) / n,
            directionDeg: Geo.circularStats(hours.map(\.shownDirectionDeg)).mean,
            relativeAngle: angles.isEmpty ? nil : angles.reduce(0, +) / Double(angles.count),
            side: sides.max { $0.value.count < $1.value.count }?.key,
            speedRangeKn: speeds.min()!...speeds.max()!)
    }

    /// The hours the spot page's map shows: the best window, else the hours the score comes
    /// from, else the whole session.
    public static func highlightedHours(_ rec: SpotRecommendation) -> [HourScore] {
        guard let w = rec.window ?? rec.scoredHours else { return rec.hours }
        let slice = rec.hours.filter { $0.wind.hour >= w.start && $0.wind.hour < w.end }
        return slice.isEmpty ? rec.hours : slice
    }

    /// The side drawn on the map: the one the hours were scored on, else the spot's first.
    /// nil when the beach direction is unknown.
    public static func waterSide(_ spot: Spot, side: String?) -> SpotSide? {
        let sides = spot.allSides
        return sides.first { $0.name != nil && $0.name == side } ?? sides.first
    }

    /// Which way the beach faces for this side (compass bearing out to the water), nil when
    /// unknown or when the spot has water all around (a small lake: no single direction).
    public static func seaFacing(_ spot: Spot, side: String?) -> Double? {
        guard let chosen = waterSide(spot, side: side), (chosen.waterSectorDeg ?? 180) < 360 else { return nil }
        return chosen.seaFacingDeg
    }

    /// The wind arrow as one filled outline (WHE-294): tip on the spot, a rounded tail `lengthM`
    /// upwind, a shaft `shaftWidthM` wide and a swept-back head. Ring order: tip, right barb,
    /// right side of the shaft, round tail, left side, left barb. `tail` is the shaft's end.
    public static func arrowShape(at spot: Coordinate, fromDeg: Double, lengthM: Double, shaftWidthM: Double)
        -> (outline: [Coordinate], tail: Coordinate) {
        let w = shaftWidthM / 2
        let headLen = lengthM * 0.3, headHalf = headLen * 0.55
        let neck = headLen * 0.78                       // where the shaft meets the head: a slight notch
        let tailAt = max(neck, lengthM - w)             // centre of the tail's half circle
        /// A point `along` metres upwind of the spot and `side` metres to the right of the axis.
        func p(_ along: Double, _ side: Double) -> Coordinate {
            let c = along == 0 ? spot : Geo.destination(spot, bearingDeg: fromDeg, distanceM: along)
            return side == 0 ? c : Geo.destination(c, bearingDeg: fromDeg + (side > 0 ? 90 : -90), distanceM: abs(side))
        }
        var ring = [spot, p(headLen, headHalf), p(neck, w), p(tailAt, w)]
        // Half circle round the tail, right side to left side.
        for i in 1..<8 {
            let a = Double(i) / 8 * .pi
            ring.append(p(tailAt + w * sin(a), w * cos(a)))
        }
        ring += [p(tailAt, -w), p(neck, -w), p(headLen, -headHalf)]
        return (ring, p(lengthM, 0))
    }

    /// The models' direction range over these hours (every model, every hour), for a fan on
    /// the map (WHE-242). nil when they stay within `HourlyWind.directionRangeShownDeg`.
    public static func modelArc(_ hours: [HourScore]) -> (from: Double, to: Double)? {
        HourlyWind.directionArc(hours.flatMap { $0.wind.modelDirectionsDeg ?? [] })
    }

    /// One weather model's wind over a group of hours, for its own arrow on the map (WHE-243).
    public struct ModelArrow: Sendable, Equatable {
        public var model: String
        public var speedKn: Double
        /// Where it comes FROM, compass degrees (vector mean over the hours it has a direction).
        public var directionDeg: Double
        /// 0 onshore … 180 offshore on the side drawn; nil when the beach direction is unknown.
        public var relativeAngle: Double?
    }

    /// One arrow per model over these hours. `onlyWhenApart`: nil when the models are within
    /// 45° (`modelArc`); false: whenever two or more models give a direction, so the map always
    /// names them (WHE-243, Ben). A model too light to give a direction in every hour is left out.
    public static func modelArrows(_ hours: [HourScore], spot: Spot, side: String?,
                                   onlyWhenApart: Bool = true) -> [ModelArrow]? {
        if onlyWhenApart, modelArc(hours) == nil { return nil }
        let winds = hours.compactMap(\.wind.modelWinds)
        guard let ids = winds.first?.map(\.model) else { return nil }
        let chosen = waterSide(spot, side: side)
        let arrows: [ModelArrow] = ids.compactMap { id in
            let mine = winds.flatMap { $0.filter { $0.model == id } }
            let dirs = mine.compactMap(\.directionDeg)
            guard !dirs.isEmpty else { return nil }
            let dir = Geo.circularStats(dirs).mean
            return ModelArrow(model: id, speedKn: mine.map(\.speedKn).reduce(0, +) / Double(mine.count),
                              directionDeg: dir,
                              relativeAngle: chosen.map { Scorer.relativeAngle(directionDeg: dir, side: $0) })
        }
        // Asked always: even one model with a direction is named (the others too light).
        return arrows.count > (onlyWhenApart ? 1 : 0) ? arrows : nil
    }

    /// Arrows within `withinDeg` of each other share one arrow on the map (their tags would
    /// overlap): groups in clockwise order, each holding neighbours chained by ≤ `withinDeg`.
    public static func group(_ arrows: [ModelArrow], withinDeg: Double = 20) -> [[ModelArrow]] {
        guard arrows.count > 1 else { return arrows.map { [$0] } }
        let sorted = arrows.sorted { $0.directionDeg < $1.directionDeg }
        // Start after the widest gap, so a group never straddles the cut.
        let gaps = sorted.indices.map { i -> Double in
            let next = sorted[(i + 1) % sorted.count].directionDeg
            return (next - sorted[i].directionDeg + 360).truncatingRemainder(dividingBy: 360)
        }
        let start = (gaps.indices.max { gaps[$0] < gaps[$1] }! + 1) % sorted.count
        let ring = Array(sorted[start...] + sorted[..<start])
        var groups: [[ModelArrow]] = [[ring[0]]]
        for a in ring.dropFirst() {
            if Geo.angleDiff(a.directionDeg, groups[groups.count - 1].last!.directionDeg) <= withinDeg {
                groups[groups.count - 1].append(a)
            } else {
                groups.append([a])
            }
        }
        return groups
    }

    /// Radius of the open-water glow on the spot map (WHE-295): half the beach's length, so a
    /// half disc spans the beach and no more, kept between 200 m (still visible on the 4 km map)
    /// and `fallbackM`. `fallbackM` when the beach length is unknown or the spot is a small lake
    /// (a full disc, no beach to fit).
    public static func glowRadius(_ spot: Spot, sectorDeg: Double?, fallbackM: Double) -> Double {
        guard let length = spot.beachLengthM, length > 0, (sectorDeg ?? 180) < 360 else { return fallbackM }
        return min(fallbackM, max(200, length / 2))
    }

    /// The open water as a wedge on the map, like the My spots dial (WHE-267): a pie slice
    /// `sectorDeg` wide centred on the way the beach faces, `radiusM` long. Half a disc for a
    /// straight beach (nil = 180), narrower for a cove, wider for a point, a full disc for a
    /// small lake. Closed ring: the spot, the arc, back to the spot (no centre point for a disc).
    public static func waterWedge(at spot: Coordinate, seaFacingDeg: Double, sectorDeg: Double?,
                                  radiusM: Double) -> [Coordinate] {
        let sector = min(360, max(10, sectorDeg ?? 180))
        if sector >= 359.9 {
            return stride(from: 0.0, to: 360, by: 6).map { Geo.destination(spot, bearingDeg: $0, distanceM: radiusM) }
        }
        let steps = max(4, Int((sector / 6).rounded(.up)))
        let start = seaFacingDeg - sector / 2
        let arc = (0...steps).map { i in
            Geo.destination(spot, bearingDeg: start + sector * Double(i) / Double(steps), distanceM: radiusM)
        }
        return [spot] + arc
    }
}

extension Geo {
    /// The point `distanceM` from `from` along a compass bearing (great circle).
    public static func destination(_ from: Coordinate, bearingDeg: Double, distanceM: Double) -> Coordinate {
        let r = 6_371_000.0, d = distanceM / r
        let b = bearingDeg * .pi / 180
        let lat1 = from.latitude * .pi / 180, lon1 = from.longitude * .pi / 180
        let lat2 = asin(sin(lat1) * cos(d) + cos(lat1) * sin(d) * cos(b))
        let lon2 = lon1 + atan2(sin(b) * sin(d) * cos(lat1), cos(d) - sin(lat1) * sin(lat2))
        return Coordinate(latitude: lat2 * 180 / .pi, longitude: lon2 * 180 / .pi)
    }
}
