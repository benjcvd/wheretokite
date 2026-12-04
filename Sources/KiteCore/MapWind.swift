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

    /// The shore drawn for this side (WHE-305): the catalogue's `shore` when the side is the
    /// spot's main one (the build traces only that one) and it isn't a small lake's disc, else nil.
    public static func shore(_ spot: Spot, side: SpotSide) -> [Coordinate]? {
        guard let pairs = spot.shore, pairs.count >= 2, (side.waterSectorDeg ?? 180) < 360,
              let main = spot.allSides.first, main == side else { return nil }
        let pts = pairs.compactMap { $0.count == 2 ? Coordinate(latitude: $0[0], longitude: $0[1]) : nil }
        return pts.count >= 2 ? pts : nil
    }

    /// The open water within `radiusM` of the launch, bounded by the real shore (WHE-305): the
    /// shore line from where it leaves the circle on one side to where it leaves it on the other,
    /// closed by the arc that passes through `seaFacingDeg`. A bent shore (La Palme's dyke) keeps
    /// its bend instead of the wedge's straight edge. nil when less than two shore points fall
    /// inside the circle: draw `waterWedge` then.
    public static func waterShape(at spot: Coordinate, seaFacingDeg: Double, shore: [Coordinate],
                                  radiusM: Double) -> [Coordinate]? {
        guard shore.count >= 2, radiusM > 0 else { return nil }
        // Flat metres around the launch: fine over a kilometre.
        let ky = 111_320.0, kx = 111_320.0 * cos(spot.latitude * .pi / 180)
        typealias P = (x: Double, y: Double)
        let pts: [P] = shore.map { (($0.longitude - spot.longitude) * kx, ($0.latitude - spot.latitude) * ky) }
        func len(_ p: P) -> Double { (p.x * p.x + p.y * p.y).squareRoot() }
        func lerp(_ a: P, _ b: P, _ t: Double) -> P { (a.x + (b.x - a.x) * t, a.y + (b.y - a.y) * t) }
        // Nearest point of the shore to the launch.
        var best = (d: Double.infinity, seg: 0, t: 0.0)
        for i in 0..<(pts.count - 1) {
            let a = pts[i], b = pts[i + 1]
            let dx = b.x - a.x, dy = b.y - a.y, l2 = dx * dx + dy * dy
            let t = l2 == 0 ? 0 : max(0, min(1, -(a.x * dx + a.y * dy) / l2))
            let d = len(lerp(a, b, t))
            if d < best.d { best = (d, i, t) }
        }
        guard best.d < radiusM else { return nil }
        let start = lerp(pts[best.seg], pts[best.seg + 1], best.t)
        /// From the nearest point along the shore until it leaves the circle (cut at the rim).
        func walk(_ step: Int) -> [P] {
            var out: [P] = [], here = start
            var i = step > 0 ? best.seg + 1 : best.seg
            while i >= 0, i < pts.count {
                let next = pts[i]
                if len(next) > radiusM {
                    // Where here → next crosses the rim: solve |here + t (next - here)| = r.
                    let dx = next.x - here.x, dy = next.y - here.y
                    let a = dx * dx + dy * dy, b = 2 * (here.x * dx + here.y * dy)
                    let c = here.x * here.x + here.y * here.y - radiusM * radiusM
                    let t = a == 0 ? 0 : (-b + max(0, b * b - 4 * a * c).squareRoot()) / (2 * a)
                    out.append(lerp(here, next, max(0, min(1, t))))
                    return out
                }
                out.append(next)
                here = next
                i += step
            }
            return out
        }
        let line = walk(-1).reversed() + [start] + walk(1)
        guard line.count >= 2 else { return nil }
        // Arc from the line's end back to its start, the way that crosses the open water.
        func bearing(_ p: P) -> Double { (atan2(p.x, p.y) * 180 / .pi + 360).truncatingRemainder(dividingBy: 360) }
        let from = bearing(line[line.count - 1]), to = bearing(line[0])
        let cw = (to - from + 360).truncatingRemainder(dividingBy: 360)
        let facingCW = (seaFacingDeg - from + 720).truncatingRemainder(dividingBy: 360)
        let sweep = facingCW <= cw ? cw : cw - 360            // negative = anticlockwise
        let steps = max(2, Int((abs(sweep) / 6).rounded(.up)))
        let arc = (1..<steps).map { i in
            Geo.destination(spot, bearingDeg: from + sweep * Double(i) / Double(steps), distanceM: radiusM)
        }
        let edge = line.map { Coordinate(latitude: spot.latitude + $0.y / ky, longitude: spot.longitude + $0.x / kx) }
        return edge + arc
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
