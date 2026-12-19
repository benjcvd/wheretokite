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

    /// The shore drawn for this side: its own `shore` (WHE-544: the other sides of a two-sided
    /// spot), else the spot's `shore` when the side is the main one (WHE-305); nil for a small
    /// lake's disc or a side the build didn't trace.
    public static func shore(_ spot: Spot, side: SpotSide) -> [Coordinate]? {
        guard (side.waterSectorDeg ?? 180) < 360 else { return nil }
        let pairs: [[Double]]
        if let own = side.shore {
            pairs = own
        } else if let main = spot.allSides.first, main == side, let s = spot.shore {
            pairs = s
        } else {
            return nil
        }
        let pts = pairs.compactMap { $0.count == 2 ? Coordinate(latitude: $0[0], longitude: $0[1]) : nil }
        return pts.count >= 2 ? pts : nil
    }

    /// Where this side's water is seen from (WHE-544): the side's own point when the build
    /// published one (a sandbar's far side), else the pin.
    public static func launch(_ spot: Spot, side: SpotSide) -> Coordinate {
        if let p = side.launch, p.count == 2 { return Coordinate(latitude: p[0], longitude: p[1]) }
        return Coordinate(latitude: spot.latitude, longitude: spot.longitude)
    }

    /// The open water within `radiusM` of the launch, bounded by the real shore (WHE-305), as
    /// seen from the launch: rays every 2° from the pin, each lit from where it crosses the shore
    /// into the water to where it meets the shore again (a hook of land, a jetty) or the rim.
    /// Rays that never reach the water draw nothing, so land behind a bend stays clear (Ben,
    /// Parc des Dosses); a bent shore keeps its bend (La Palme's dyke). The lit run of rays that
    /// holds `seaFacingDeg` is drawn. nil when no ray reaches the water: draw `waterWedge` then.
    public static func waterShape(at spot: Coordinate, seaFacingDeg: Double, shore: [Coordinate],
                                  radiusM: Double) -> [Coordinate]? {
        guard shore.count >= 2, radiusM > 0 else { return nil }
        // A pin out in the sea (WHE-320: 135 spots, 15 near Barcelona, fell back to the wedge):
        // cast from 15 m inland of the nearest shore point instead, as long as the water found
        // still lies towards the sea (a jagged harbour trace can turn it inland: Calonge) and
        // reaches open water (not a sliver between two bits of trace: Nags Head).
        if let start = rayStart(pin: spot, seaFacingDeg: seaFacingDeg, shore: shore),
           let ring = waterShape(from: start, seaFacingDeg: seaFacingDeg, shore: shore, radiusM: radiusM),
           faces(ring, from: start, seaFacingDeg: seaFacingDeg),
           ring.contains(where: { Geo.distanceKm(start, $0) * 1000 >= radiusM / 2 }) {
            return ring
        }
        // Rays start 15 m inland of the pin, so a pin right on the shore line (or a few metres
        // off it) still looks across the shore at the water.
        return waterShape(from: Geo.destination(spot, bearingDeg: seaFacingDeg + 180, distanceM: 15),
                          seaFacingDeg: seaFacingDeg, shore: shore, radiusM: radiusM)
    }

    /// The water bulks towards the sea: its centre lies within 75° of `seaFacingDeg` from `start`.
    static func faces(_ ring: [Coordinate], from start: Coordinate, seaFacingDeg: Double) -> Bool {
        let kx = cos(start.latitude * .pi / 180)
        let x = ring.map { ($0.longitude - start.longitude) * kx }.reduce(0, +)
        let y = ring.map { $0.latitude - start.latitude }.reduce(0, +)
        guard x * x + y * y > 0 else { return false }
        let bearing = atan2(x, y) * 180 / .pi
        return Geo.angleDiff(bearing, seaFacingDeg) <= 75
    }

    /// `waterShape` with the rays cast from `spot`.
    static func waterShape(from spot: Coordinate, seaFacingDeg: Double, shore: [Coordinate],
                           radiusM: Double) -> [Coordinate]? {
        // Flat metres around the launch: fine over a kilometre.
        let ky = 111_320.0, kx = 111_320.0 * cos(spot.latitude * .pi / 180)
        let pts = shore.map { (x: ($0.longitude - spot.longitude) * kx, y: ($0.latitude - spot.latitude) * ky) }
        /// Distances along the ray at `deg` where it crosses the shore, nearest first.
        func crossings(_ deg: Double) -> [Double] {
            let dx = sin(deg * .pi / 180), dy = cos(deg * .pi / 180)
            var out: [Double] = []
            for i in 0..<(pts.count - 1) {
                let a = pts[i], b = pts[i + 1]
                let ex = b.x - a.x, ey = b.y - a.y
                let den = dx * ey - dy * ex
                guard abs(den) > 1e-12 else { continue }
                let t = (a.x * ey - a.y * ex) / den          // along the ray
                let u = (a.x * dy - a.y * dx) / den          // along the segment
                if t > 0, u >= 0, u <= 1 { out.append(t) }
            }
            return out.sorted()
        }
        let step = 2.0, n = Int(360 / step)
        let lit: [(near: Double, far: Double)?] = (0..<n).map { i in
            let c = crossings(Double(i) * step).filter { $0 < radiusM }
            guard let enter = c.first else { return nil }
            return (enter, c.count > 1 ? c[1] : radiusM)
        }
        // The run of lit rays around the facing (circular).
        let f = Int(((seaFacingDeg.truncatingRemainder(dividingBy: 360) + 360) / step).rounded()) % n
        guard let seed = (0..<n).map({ (f + ($0 % 2 == 0 ? $0 / 2 : n - ($0 + 1) / 2)) % n })
            .prefix(Int(60 / step)).first(where: { lit[$0] != nil }) else { return nil }
        /// The next ray carries on the same water: lit, its stretch of water overlaps its
        /// neighbour's, and it doesn't reach the water much further out. Otherwise it is another
        /// stretch of water behind a spit of land missing from the shore line (Parc des Dosses).
        func continues(_ from: Int, _ to: Int) -> Bool {
            guard let a = lit[from], let b = lit[to] else { return false }
            return b.near <= a.far + 15 && b.near <= a.near * 1.6 + 40
        }
        var lo = seed, hi = seed, count = 1
        while count < n, continues(lo, (lo - 1 + n) % n) { lo = (lo - 1 + n) % n; count += 1 }
        while count < n, continues(hi, (hi + 1) % n) { hi = (hi + 1) % n; count += 1 }
        let run = (0..<count).map { (lo + $0) % n }
        func at(_ i: Int, _ d: Double) -> Coordinate { Geo.destination(spot, bearingDeg: Double(i) * step, distanceM: d) }
        return run.map { at($0, lit[$0]!.far) } + run.reversed().map { at($0, lit[$0]!.near) }
    }

    /// Where `waterShape` casts its rays from (WHE-320): 15 m landward of the nearest point of
    /// the shore, across the nearest shore segment. Landward is the side of that segment facing
    /// away from `seaFacingDeg` (the trace's direction isn't fixed by the build). Only for a pin
    /// on the water side of that segment: a pin on land, a segment running along the facing (no
    /// clear land side) or a shore more than `maxSnapM` away give nil (cast from behind the pin).
    static func rayStart(pin: Coordinate, seaFacingDeg: Double, shore: [Coordinate],
                         insetM: Double = 15, maxSnapM: Double = 400) -> Coordinate? {
        let ky = 111_320.0, kx = 111_320.0 * cos(pin.latitude * .pi / 180)
        let pts = shore.map { (x: ($0.longitude - pin.longitude) * kx, y: ($0.latitude - pin.latitude) * ky) }
        /// Unit direction of segment `i`, nil when it has no length.
        func dir(_ i: Int) -> (x: Double, y: Double)? {
            guard i >= 0, i < pts.count - 1 else { return nil }
            let ex = pts[i + 1].x - pts[i].x, ey = pts[i + 1].y - pts[i].y, len = (ex * ex + ey * ey).squareRoot()
            return len > 1e-4 ? (ex / len, ey / len) : nil
        }
        var best: (d: Double, x: Double, y: Double, i: Int, u: Double)?
        for i in 0..<(pts.count - 1) {
            let a = pts[i], b = pts[i + 1]
            let ex = b.x - a.x, ey = b.y - a.y, len2 = ex * ex + ey * ey
            guard len2 > 1e-9 else { continue }
            let u = min(1, max(0, -(a.x * ex + a.y * ey) / len2))
            let x = a.x + u * ex, y = a.y + u * ey, d = (x * x + y * y).squareRoot()
            if best == nil || d < best!.d { best = (d, x, y, i, u) }
        }
        guard let n = best, n.d <= maxSnapM, var t = dir(n.i) else { return nil }
        // Nearest at a corner (the tip of a ragged marsh point, El Trabucador, WHE-544): the shore
        // runs along both segments there, so side with their mean, not whichever came first.
        if let other = n.u >= 1 ? dir(n.i + 1) : n.u <= 0 ? dir(n.i - 1) : nil {
            let mx = t.x + other.x, my = t.y + other.y, ml = (mx * mx + my * my).squareRoot()
            if ml > 1e-6 { t = (mx / ml, my / ml) }
        }
        var nx = -t.y, ny = t.x                                       // left of the shore
        let fx = sin(seaFacingDeg * .pi / 180), fy = cos(seaFacingDeg * .pi / 180)
        let dot = nx * fx + ny * fy
        guard abs(dot) > 0.26 else { return nil }               // within ~15° of along-shore
        if dot > 0 { nx = -nx; ny = -ny }                             // turn it to the land
        // A pin on the land side already looks across the shore: keep the old start (WHE-305).
        if -n.x * nx - n.y * ny >= 0 { return nil }
        let x = n.x + nx * insetM, y = n.y + ny * insetM
        return Coordinate(latitude: pin.latitude + y / ky, longitude: pin.longitude + x / kx)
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

// MARK: - Wind sectors (WHE-301)

extension MapWind {
    /// How a wind direction sits for this rider at this spot, by the scorer's own rule.
    public enum SectorKind: Sendable, Equatable {
        /// Onshore to side-shore on at least one side: the direction can score.
        case good
        /// Scores only because the rider accepts side-offshore (orange on the map).
        case sideOffshore
        /// Offshore by the beach direction, but it blows across a cove onto land: safe, gusty
        /// (WHE-266). Orange on the map.
        case overLand
    }

    /// A run of wind directions (where the wind comes FROM, clockwise `fromDeg` → `toDeg`).
    public struct WindSector: Sendable, Equatable {
        public var fromDeg: Double
        public var toDeg: Double
        public var kind: SectorKind
        public var widthDeg: Double { ((toDeg - fromDeg).truncatingRemainder(dividingBy: 360) + 360).truncatingRemainder(dividingBy: 360) }
    }

    /// Step of the sampling behind `windSectors`, degrees.
    static let sectorStepDeg = 0.5

    /// The kind of a wind from `directionDeg`, nil when it scores 0 on every side (offshore, or
    /// open sea downwind). Asks the scorer itself, with a wind the rider's kite handles, so the
    /// map follows the spot's measured shape (WHE-266) exactly as the score does.
    public static func sectorKind(directionDeg: Double, sides: [SpotSide], scorer: Scorer) -> SectorKind? {
        let h = scorer.score(scorer.directionProbe(directionDeg), sides: sides)
        guard (h.directionFactor ?? 0) > 0, h.score > 0 else { return nil }
        if h.flags.contains(Scorer.overLandFlag) { return .overLand }   // before the angle: it reads cross-shore
        return (h.relativeAngle ?? 0) < scorer.rules.sideShoreMaxDeg ? .good : .sideOffshore
    }

    /// The wind directions this spot works in for this rider, as wedges for the map (WHE-301):
    /// green where the scorer accepts the wind, orange where only side-offshore makes it work,
    /// nothing where it is offshore. Sampled every half degree; a wedge only spans gaps between
    /// two samples that both score, so it never claims a direction the score refuses. Empty
    /// when the beach direction is unknown or every direction works (a small lake).
    public static func windSectors(_ spot: Spot, scorer: Scorer) -> [WindSector] {
        let sides = spot.allSides
        guard !sides.isEmpty else { return [] }
        let n = Int(360 / sectorStepDeg)
        let kinds = (0..<n).map { sectorKind(directionDeg: Double($0) * sectorStepDeg, sides: sides, scorer: scorer) }
        if kinds.allSatisfy({ $0 == .good }) || kinds.allSatisfy({ $0 == nil }) { return [] }
        // Start where the kind changes, so no run straddles north.
        let start = (0..<n).first { kinds[$0] != kinds[($0 - 1 + n) % n] }!
        var out: [WindSector] = []
        var i = 0
        while i < n {
            let k = kinds[(start + i) % n]
            var j = i
            while j + 1 < n, kinds[(start + j + 1) % n] == k { j += 1 }
            if let k {
                let from = Double((start + i) % n) * sectorStepDeg
                let to = Double((start + j) % n) * sectorStepDeg
                out.append(WindSector(fromDeg: from, toDeg: to, kind: k))
            }
            i = j + 1
        }
        // Neighbouring green and orange runs share a sample edge: close the half-degree gap
        // between them by extending the orange run back to the green's last sample (both score).
        return out.map { s in
            guard s.kind != .good else { return s }
            var s = s
            let before = (s.fromDeg - sectorStepDeg + 360).truncatingRemainder(dividingBy: 360)
            if out.contains(where: { $0.kind == .good && abs($0.toDeg - before) < 1e-9 }) { s.fromDeg = before }
            let after = (s.toDeg + sectorStepDeg).truncatingRemainder(dividingBy: 360)
            if out.contains(where: { $0.kind == .good && abs($0.fromDeg - after) < 1e-9 }) { s.toDeg = after }
            return s
        }
    }

    /// A wedge as a band on the map: the ring between `innerM` and `outerM` around the launch,
    /// over the directions the wind comes from (so a wind that works has its arrow's tail in it).
    public static func sectorBand(at spot: Coordinate, _ s: WindSector, innerM: Double, outerM: Double) -> [Coordinate] {
        let width = max(sectorStepDeg, s.widthDeg)
        let steps = max(2, Int((width / 4).rounded(.up)))
        let bearings = (0...steps).map { s.fromDeg + width * Double($0) / Double(steps) }
        return bearings.map { Geo.destination(spot, bearingDeg: $0, distanceM: outerM) }
            + bearings.reversed().map { Geo.destination(spot, bearingDeg: $0, distanceM: innerM) }
    }
}
