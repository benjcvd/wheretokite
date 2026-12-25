import Foundation

public struct Coordinate: Codable, Hashable, Sendable {
    public var latitude: Double
    public var longitude: Double

    public init(latitude: Double, longitude: Double) {
        self.latitude = latitude
        self.longitude = longitude
    }
}

// MARK: - Spots

public struct Spot: Codable, Hashable, Sendable, Identifiable {
    public var id: String
    public var name: String
    public var latitude: Double
    public var longitude: Double
    /// Compass bearing pointing from the beach out to open water, of the main side.
    /// nil = unknown.
    public var seaFacingDeg: Double?
    /// Width in degrees of open water seen from the launch, centred on `seaFacingDeg`.
    /// nil = 180 (straight beach). < 180: cove; > 180: point / headland; 360: small lake.
    public var waterSectorDeg: Double?
    /// Every side the spot can be kited from, when there is more than one (isthmus, sandbar,
    /// sea + lagoon). nil = a single side, `seaFacingDeg`.
    public var sides: [SpotSide]?
    /// Sides with water only above a sea level (`SpotSide.minSeaLevelM`), e.g. Sotavento's
    /// lagoon. Kept out of `sides` so app versions that don't know the rule never score them
    /// (WHE-579).
    public var tidalSides: [SpotSide]?
    public var orientationSource: String?
    public var distanceToShoreM: Double?
    public var source: String?
    public var notes: String?
    /// ISO 3166-1 alpha-2 country code, e.g. "FR".
    public var country: String?
    /// Human-readable area, e.g. "Côte d'Opale".
    public var region: String?
    /// "sea" | "lagoon" | "lake".
    public var waterType: String?
    /// "pro" for spots shown only to Pro users; nil = basic (everyone).
    public var tier: String?
    /// When kiting is not allowed (bathing season, bird protection…).
    public var bans: [SpotBan]?

    /// Kiting is banned at this spot on `day` ("yyyy-MM-dd") during local hour `hour`.
    public func isBanned(day: String, hour: Int) -> Bool {
        let md = String(day.dropFirst(5))   // "MM-dd"
        let wd = SpotBan.isoWeekday(day)
        return (bans ?? []).contains { $0.covers(monthDay: md, hour: hour, weekday: wd) }
    }
    /// When the spot works with the tide: "high" | "low" | "mid" | "not-low" | "not-high".
    /// nil = any tide (or no tide).
    public var tide: String?
    /// Where to read the tide, and how late it is, when the marine model has no water at the spot
    /// (an estuary, WHE-582) or runs ahead of it (lagoons, the Wadden Sea, WHE-584).
    /// nil = at the spot itself, no delay.
    public var tidePoint: TidePoint?
    /// "ferry" when a boat is needed to get there by car from the mainland; nil = by road.
    public var access: String?
    /// For ferry spots on an island: `SpotCatalog.islands` id. Shown only to someone there.
    public var island: String?
    /// Beach direction cross-checked against Apple Maps: "agrees" | "uncertain" |
    /// "disagrees" | "unchecked". nil for user spots.
    public var directionCheck: String?
    /// Length of the beach along the shore, from its OpenStreetMap outline (WHE-295). Sizes the
    /// open-water glow on the spot map so it spans the beach, not more. nil = unknown.
    public var beachLengthM: Double?
    /// The shore next to the launch as [latitude, longitude] pairs, from OpenStreetMap (WHE-305):
    /// about 900 m each way along the coastline or lake edge, simplified to ~20 points. The spot
    /// map draws the water against it instead of a straight edge. nil = not in this catalogue.
    public var shore: [[Double]]?
    /// "Before you go" lines for riders (WHE-302): level, hazards, winds to avoid. Up to
    /// `beforeYouGoMax` short sentences, each sourced like a ban. nil = nothing known.
    public var beforeYouGo: [String]?

    public static let beforeYouGoMax = 3

    /// The lines to show on the spot page: trimmed, blanks dropped, at most `beforeYouGoMax`
    /// (the catalogue is downloaded, so the app doesn't trust it to respect the limit).
    public var beforeYouGoLines: [String] {
        let lines = (beforeYouGo ?? [])
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        return Array(lines.prefix(Self.beforeYouGoMax))
    }

    /// Winds (where they come FROM, 5° steps) that point the beach direction alone calls fine but
    /// that have open sea downwind: you would drift out. Measured from the real coastline
    /// (WHE-266, `tools/measure_exposure.py`); single-sided sea spots only. They score 0.
    public var openSeaWindsDeg: [Int]?
    /// Winds the beach direction alone calls offshore but that blow across a cove onto land
    /// within 1 km: safe, gusty (WHE-266, Ben's rule 3 Dec). They score as side-shore, less
    /// `ScoringRules.overLandPenalty`. Never beyond 150° off the beach.
    public var overLandWindsDeg: [Int]?

    public var coordinate: Coordinate { Coordinate(latitude: latitude, longitude: longitude) }

    /// "W", "W & E" (one compass point per side), "all around" for a 360° sector, nil if unknown.
    public var facingSummary: String? {
        let sides = allSides
        if sides.contains(where: { ($0.waterSectorDeg ?? 180) >= 360 }) { return "all around" }
        return sides.isEmpty ? nil : sides.map { Geo.compassName($0.seaFacingDeg) }.joined(separator: " & ")
    }

    /// The sides to score: `sides` if set, else the single `seaFacingDeg` (if known).
    public var allSides: [SpotSide] { mainSides + (tidalSides ?? []) }

    /// The forecast must carry sea levels: a tide rule, or a side that dries out.
    public var needsSeaLevel: Bool { tide != nil || !(tidalSides ?? []).isEmpty }

    private var mainSides: [SpotSide] {
        if let sides, !sides.isEmpty { return sides }
        return seaFacingDeg.map {
            var side = SpotSide(name: nil, seaFacingDeg: $0, waterSectorDeg: waterSectorDeg)
            side.openSeaWindsDeg = openSeaWindsDeg
            side.overLandWindsDeg = overLandWindsDeg
            return [side]
        } ?? []
    }
}

/// A place at sea whose modelled tide stands in for a spot's own, and how much later the same
/// water reaches the spot. Can be the spot itself when only the timing is off. Measured against
/// official tide tables and gauges, see `docs/review/whe-584/lagoon-delays.md`. Must be in the
/// spot's time zone.
public struct TidePoint: Codable, Hashable, Sendable {
    public var latitude: Double
    public var longitude: Double
    /// Minutes the spot runs behind the tide at this point (the source's own clock error, which
    /// `OpenMeteoProvider.seaLevelEarlyMinutes` corrects, not included).
    public var delayMinutes: Int

    public init(latitude: Double, longitude: Double, delayMinutes: Int) {
        self.latitude = latitude
        self.longitude = longitude
        self.delayMinutes = delayMinutes
    }
}

/// One shore of a spot. Each hour is scored on the side where the wind works best.
public struct SpotSide: Codable, Hashable, Sendable {
    /// Short label, e.g. "west side", "lagoon". nil for a spot's only side.
    public var name: String?
    /// Compass bearing from this shore out to the water.
    public var seaFacingDeg: Double
    /// Width of open water, see `Spot.waterSectorDeg`. nil = 180.
    public var waterSectorDeg: Double?
    /// The spot's measured shape, for a single-sided spot (see `Spot.openSeaWindsDeg`).
    public var openSeaWindsDeg: [Int]?
    public var overLandWindsDeg: [Int]?
    /// The side has water only when the sea level (`HourlyWind.seaLevelM`) is at least this, m:
    /// a lagoon that fills on spring tides. An absolute level, unlike `Spot.tide`, which
    /// compares with the day's own high and low water (WHE-579). nil = always water.
    public var minSeaLevelM: Double?

    /// The 5° step a wind direction falls in, as the shape lists store it.
    public static func shapeStep(_ directionDeg: Double) -> Int {
        (Int((directionDeg / 5).rounded()) * 5 % 360 + 360) % 360
    }

    public init(name: String?, seaFacingDeg: Double, waterSectorDeg: Double? = nil, minSeaLevelM: Double? = nil) {
        self.name = name
        self.seaFacingDeg = seaFacingDeg
        self.waterSectorDeg = waterSectorDeg
        self.minSeaLevelM = minSeaLevelM
    }
}

public struct SpotCatalog: Codable, Sendable {
    public var generatedAt: String?
    public var region: String?
    public var attribution: String?
    public var spots: [Spot]
    /// Islands only reachable by boat that have catalogue spots.
    public var islands: [Island]?

    public init(generatedAt: String?, region: String?, attribution: String?, spots: [Spot], islands: [Island]?) {
        self.generatedAt = generatedAt
        self.region = region
        self.attribution = attribution
        self.spots = spots
        self.islands = islands
    }

    public static func load(from url: URL) throws -> SpotCatalog {
        try JSONDecoder().decode(SpotCatalog.self, from: Data(contentsOf: url))
    }
}

/// An island only reachable by boat, with a coarse (~500 m) outline.
public struct Island: Codable, Hashable, Sendable {
    public var id: String
    public var name: String
    /// [latitude, longitude] pairs of the outer ring.
    public var outline: [[Double]]

    public init(id: String, name: String, outline: [[Double]]) {
        self.id = id
        self.name = name
        self.outline = outline
    }

    /// Inside the outline, or within `toleranceM` of it: the outline is simplified (~500 m)
    /// and would otherwise cut off beaches and harbours.
    public func contains(_ p: Coordinate, toleranceM: Double = 1500) -> Bool {
        let ring = outline.map { ($0[0], $0[1]) }
        if Geo.polygonContains(ring, p) { return true }
        // Distance to each edge in a local flat projection (metres).
        let ky = 111_320.0, kx = 111_320.0 * cos(p.latitude * .pi / 180)
        let pts = ring.map { (x: ($0.1 - p.longitude) * kx, y: ($0.0 - p.latitude) * ky) }
        for (a, b) in zip(pts, pts.dropFirst() + pts.prefix(1)) {
            let dx = b.x - a.x, dy = b.y - a.y, l2 = dx * dx + dy * dy
            let t = l2 == 0 ? 0 : max(0, min(1, -(a.x * dx + a.y * dy) / l2))
            if hypot(a.x + t * dx, a.y + t * dy) <= toleranceM { return true }
        }
        return false
    }
}

/// A period when kiting is not allowed: inclusive month-days (may wrap over the new year),
/// optionally only between two local hours (end exclusive), optionally only on some days of
/// the week (WHE-77: Castelldefels' summer zone is closed at weekends).
public struct SpotBan: Codable, Hashable, Sendable {
    /// "MM-dd"
    public var from: String
    public var to: String
    public var startHour: Int?
    public var endHour: Int?
    /// ISO days of the week the ban applies on, 1 = Monday … 7 = Sunday. nil = every day.
    public var weekdays: [Int]?

    public init(from: String, to: String, startHour: Int? = nil, endHour: Int? = nil, weekdays: [Int]? = nil) {
        self.from = from
        self.to = to
        self.startHour = startHour
        self.endHour = endHour
        self.weekdays = weekdays
    }

    /// `weekday` is ISO (1 = Monday). When the day is unknown, a weekday-only ban still
    /// applies: safety first.
    public func covers(monthDay md: String, hour: Int, weekday: Int? = nil) -> Bool {
        let inDates = from <= to ? (from...to).contains(md) : (md >= from || md <= to)
        guard inDates else { return false }
        if let days = weekdays, !days.isEmpty, let wd = weekday, !days.contains(wd) { return false }
        guard let s = startHour, let e = endHour else { return true }
        return hour >= s && hour < e
    }

    /// ISO day of the week (1 = Monday … 7 = Sunday) of a "yyyy-MM-dd" date, nil if malformed.
    /// Pure calendar arithmetic, no time zone involved.
    public static func isoWeekday(_ day: String) -> Int? {
        let p = day.prefix(10).split(separator: "-").compactMap { Int($0) }
        guard p.count == 3, (1...12).contains(p[1]), (1...31).contains(p[2]) else { return nil }
        // Days from 1970-01-01 (a Thursday), Howard Hinnant's days_from_civil.
        let y = p[1] <= 2 ? p[0] - 1 : p[0]
        let era = (y >= 0 ? y : y - 399) / 400
        let yoe = y - era * 400
        let mp = (p[1] + 9) % 12
        let doy = (153 * mp + 2) / 5 + p[2] - 1
        let doe = yoe * 365 + yoe / 4 - yoe / 100 + doy
        let days = era * 146097 + doe - 719468
        let r = ((days % 7) + 7) % 7            // 0 = Thursday
        return (r + 3) % 7 + 1
    }
}

// MARK: - Rider

public enum Level: String, Codable, CaseIterable, Sendable {
    case beginner, intermediate, advanced
}

/// How offshore a wind the rider accepts (WHE-160): the rider chooses, the level caps the choice.
/// Beginners side-shore only; intermediates and advanced riders may accept a little side-offshore
/// (up to `ScoringRules.sideOffshoreLimitDeg`), always flagged.
/// Side-offshore wind comes over land (gustier) and drifts you out if you can't get back upwind.
/// Pure offshore scores 0 for everyone (`ScoringRules.directionScore`).
public enum OffshoreTolerance: String, Codable, CaseIterable, Sendable {
    /// Side-shore at most (default for beginners and intermediates).
    case sideShoreOnly
    /// A little side-offshore (default for advanced riders, opt-in for intermediates).
    case sideOffshore

    public static func `default`(for level: Level) -> OffshoreTolerance {
        level == .advanced ? .sideOffshore : .sideShoreOnly
    }

    /// What the level lets the rider choose from: less than the level allows, never more.
    public static func choices(for level: Level) -> [OffshoreTolerance] {
        level == .beginner ? [.sideShoreOnly] : [.sideShoreOnly, .sideOffshore]
    }
}

/// Persisted once, reused for every search.
/// How much each part of the score matters to the rider: 0 = ignore, 1 = default, 2 = a lot.
/// Applied as exponents on the 0…1 factors (and as a multiplier on the drive penalty), so 1
/// everywhere is the standard score. Safety limits are not weighted.
public struct ScoreWeights: Codable, Equatable, Sendable {
    public var strength: Double = 1
    public var steadiness: Double = 1
    public var direction: Double = 1
    public var distance: Double = 1

    public init(strength: Double = 1, steadiness: Double = 1, direction: Double = 1, distance: Double = 1) {
        self.strength = strength
        self.steadiness = steadiness
        self.direction = direction
        self.distance = distance
    }

    public static let range: ClosedRange<Double> = 0...2
    public var isDefault: Bool { self == ScoreWeights() }
}

public struct RiderProfile: Codable, Equatable, Sendable {
    public var weightKg: Double
    /// Kite sizes in m².
    public var kites: [Double]
    public var level: Level
    /// nil = defaults (optional so profiles saved before weights existed still load).
    public var weights: ScoreWeights?
    /// The rider's own offshore choice; nil = the level's default. Stored under a new key so an
    /// `offshore` value saved by the 31 Oct build is ignored on load (nobody gets opted in silently).
    public var offshoreChoice: OffshoreTolerance?

    /// What the scoring uses: the rider's choice, capped by the level (a beginner is always
    /// side-shore only). Setting the level's default stores nil.
    public var offshoreTolerance: OffshoreTolerance {
        get {
            let choice = offshoreChoice ?? .default(for: level)
            return OffshoreTolerance.choices(for: level).contains(choice) ? choice : .sideShoreOnly
        }
        set { offshoreChoice = newValue == .default(for: level) ? nil : newValue }
    }

    public var scoreWeights: ScoreWeights {
        get { weights ?? ScoreWeights() }
        set { weights = newValue.isDefault ? nil : newValue }
    }

    public init(weightKg: Double, kites: [Double], level: Level) {
        self.weightKg = weightKg
        self.kites = kites
        self.level = level
    }
}

// MARK: - Search

/// The water a rider is after (WHE-221). Lagoons and lakes count as flat; at sea, the
/// forecast wave height decides.
public enum WaterPreference: String, Codable, CaseIterable, Sendable {
    case flat, wavy, either
}

/// Whether the rider only wants good weather (WHE-221). Storms score 0 whatever this says.
public enum WeatherPreference: String, Codable, CaseIterable, Sendable {
    case fair, any
}

public enum SessionSlot: String, Codable, CaseIterable, Sendable {
    case morning, afternoon, evening, fullDay, custom

    /// Local start hours included in the slot (an hour h covers h:00–h+1:00). `custom`
    /// uses `SearchRequest.customHours`; this is its default.
    public var hours: ClosedRange<Int> {
        switch self {
        case .morning: 9...12      // 9–13
        case .afternoon: 13...17   // 13–18
        case .evening: 17...20     // 17–21 (after work; dark hours drop out with daylight)
        case .fullDay: 9...17      // 9–18
        case .custom: 9...17
        }
    }
}

public struct SearchRequest: Sendable {
    public var origin: Coordinate
    public var maxDriveMinutes: Double
    /// Local calendar day, "yyyy-MM-dd".
    public var day: String
    public var slot: SessionSlot
    /// The rider's own hours when `slot` is `.custom` (start hours, h covers h:00–h+1:00).
    public var customHours: ClosedRange<Int>?
    /// 0 = chill, 1 = intense, nil = "all types". The app no longer offers it (WHE-221): CLI only.
    public var intensity: Double?
    /// Flat or wavy water (WHE-221). `.either` changes nothing.
    public var water: WaterPreference = .either
    /// Good weather only, or any weather (WHE-221). `.any` changes nothing.
    public var weather: WeatherPreference = .any
    /// The forecast the grade's wind comes from (WHE-240, Pro). `.mix` = the tested blend.
    public var windModel: WindModel = .mix
    public var distanceMatters: Bool
    /// The moment of the search. When the searched day is today at a spot, only the hours the
    /// rider can reach (now + drive, rounded up to the hour) are scored; earlier ones score 0,
    /// flagged "too late" (WHE-161). nil = no clock (past days in the CLI, tests).
    public var now: Date?
    /// Score every spot given, whatever the drive, the continent or the island (WHE-306: the
    /// rider's favourites). `maxDriveMinutes` then drops nothing; set `distanceMatters` false.
    public var anyDistance = false

    public init(origin: Coordinate, maxDriveMinutes: Double, day: String, slot: SessionSlot,
                intensity: Double?, distanceMatters: Bool) {
        self.origin = origin
        self.maxDriveMinutes = maxDriveMinutes
        self.day = day
        self.slot = slot
        self.intensity = intensity
        self.distanceMatters = distanceMatters
    }

    /// Hours searched: the slot's, or the custom ones.
    public var hours: ClosedRange<Int> {
        slot == .custom ? (customHours ?? slot.hours) : slot.hours
    }
}

// MARK: - Forecast

public struct HourlyWind: Codable, Hashable, Sendable {
    /// Local time as returned by the provider, "yyyy-MM-ddTHH:mm".
    public var localTime: String
    public var speedKn: Double
    public var gustKn: Double
    /// Direction the wind is coming FROM, compass degrees.
    public var directionDeg: Double
    /// Sea level incl. tide (m, relative to mean sea level). Only fetched for spots that
    /// need it (`Spot.needsSeaLevel`).
    public var seaLevelM: Double?
    /// Significant wave height (m, Open-Meteo Marine). Only fetched for sea spots; nil when
    /// unknown (lakes, lagoons, old caches, failed request).
    public var waveHeightM: Double?
    /// WMO weather code (95, 96, 99 = thunderstorm). nil in old caches.
    public var weatherCode: Int?
    /// The middle model's WMO code (WHE-221, Ben 18 Nov: "middle, not gloomiest"), for the
    /// "good weather only" choice only. Storm safety keeps reading `weatherCode` (gloomiest).
    /// nil for a single model and in old caches: falls back to `weatherCode`.
    public var skyCode: Int?
    /// Convective available potential energy, J/kg: high values mean storm risk.
    public var capeJkg: Double?
    public var precipitationMm: Double?
    /// Air temperature at 2 m, °C, from Météo-France only (WHE-563): it rides along in that
    /// request for free, so it stops after Météo-France's ~4 days. Shown, never scored.
    public var airTempC: Double?
    /// Sea surface temperature, °C (Open-Meteo Marine), fetched with the wave height (WHE-563).
    /// Shown, never scored.
    public var waterTempC: Double?
    /// The middle of the hour is between sunrise and sunset. nil = unknown (treated as light).
    public var isDaylight: Bool?
    /// Open-Meteo models this hour's wind comes from, in blend order, Météo-France seamless
    /// resolved to the model behind it (`ForecastSource`). nil in old caches.
    public var models: [String]?
    /// Directions (FROM, compass degrees) of each blended model that forecasts at least
    /// `HourlyWind.directionMinKn` this hour, in blend order (WHE-218). The blended
    /// `directionDeg` is the mean wind vector: when models blow opposite ways it is a direction
    /// none of them forecasts. nil for a single model and in old caches.
    public var modelDirectionsDeg: [Double]?
    /// Each blended model's mean wind this hour, kn, in the same order as `models` (WHE-238:
    /// the spot page's low–high band). nil for a single model and in old caches.
    public var modelSpeedsKn: [Double]?
    /// Every requested model's own wind this hour, by Open-Meteo model id ("ecmwf_ifs"), models
    /// past their `lastDayByModel` included; implausible values left out. The model check
    /// (`ConfidenceEstimator`) reads it instead of fetching the same wind again (WHE-285).
    /// nil for a single model and in old caches.
    public var modelReadings: [String: ModelReading]?
    /// Each blended model's gusts and direction this hour, in the same order as `models`
    /// (direction kept even under `directionMinKn`), so a rider's own model choice can replace
    /// the blend (WHE-240). nil for a single model and in old caches.
    public var modelGustsKn: [Double]?
    public var modelAllDirectionsDeg: [Double]?
    /// Set when speed, gusts and direction are this one model's (the rider picked it, WHE-240)
    /// instead of the blend. Every other field still holds all the models.
    public var pinnedModel: String?

    /// Each blended model's wind this hour, in blend order: its id, speed and direction
    /// (nil when it blows under `directionMinKn`, too light to tell). nil for a single model,
    /// old caches, or arrays that don't line up (WHE-243: the hour list's per-model detail).
    public var modelWinds: [(model: String, speedKn: Double, directionDeg: Double?)]? {
        guard let ids = models, let speeds = modelSpeedsKn, ids.count == speeds.count, ids.count > 1 else { return nil }
        var dirs = (modelDirectionsDeg ?? [])[...]
        var out: [(model: String, speedKn: Double, directionDeg: Double?)] = []
        for (id, kn) in zip(ids, speeds) {
            if kn >= Self.directionMinKn {
                guard let d = dirs.popFirst() else { return nil }
                out.append((id, kn, d))
            } else {
                out.append((id, kn, nil))
            }
        }
        return dirs.isEmpty ? out : nil
    }

    /// Lowest to highest blended model wind this hour, kn. nil without at least two models.
    public var modelSpeedRangeKn: ClosedRange<Double>? {
        // Cache files are read back: implausible values are dropped, not drawn.
        guard let s = modelSpeedsKn?.filter({ (0...250).contains($0) }), s.count > 1,
              let lo = s.min(), let hi = s.max() else { return nil }
        return lo...hi
    }

    /// Below this a model's direction is noise and doesn't count as disagreement.
    public static let directionMinKn = 8.0
    /// Models further apart than this disagree on direction.
    public static let directionDisagreementDeg = 90.0

    /// Largest angle between two models' directions (`modelDirectionsDeg`), 0…180.
    public var directionSpreadDeg: Double {
        guard let d = modelDirectionsDeg, d.count > 1 else { return 0 }
        var best = 0.0
        for i in d.indices { for j in d.indices where j > i { best = max(best, Geo.angleDiff(d[i], d[j])) } }
        return best
    }

    /// The models blow more than 90° apart: the blended direction can't be trusted.
    public var modelsDisagreeOnDirection: Bool { directionSpreadDeg > Self.directionDisagreementDeg }

    /// From this spread the spot page shows the models' direction range ("NE–E", WHE-242):
    /// two compass points, so a few degrees either side of a point boundary stay quiet.
    public static let directionRangeShownDeg = 45.0

    /// The smallest clockwise arc holding every model's direction (`from` → `to`, compass
    /// degrees, across north when needed), or nil when the models are within
    /// `directionRangeShownDeg` of each other (display only, WHE-242).
    public var modelDirectionArcDeg: (from: Double, to: Double)? {
        Self.directionArc(modelDirectionsDeg ?? [])
    }

    /// The smallest clockwise arc holding these directions, nil under `directionRangeShownDeg`.
    public static func directionArc(_ raw: [Double]) -> (from: Double, to: Double)? {
        guard raw.count > 1 else { return nil }
        let d = raw.map { ($0.truncatingRemainder(dividingBy: 360) + 360).truncatingRemainder(dividingBy: 360) }.sorted()
        // The arc is everything but the largest gap between neighbours (the wrap gap included).
        var gapAfter = d.count - 1, widest = d[0] + 360 - d[d.count - 1]
        for i in 0..<(d.count - 1) where d[i + 1] - d[i] > widest { widest = d[i + 1] - d[i]; gapAfter = i }
        guard 360 - widest >= directionRangeShownDeg else { return nil }
        return (d[(gapAfter + 1) % d.count], d[gapAfter])
    }

    /// Thunderstorm forecast, or unstable air (high CAPE) with showers / rain in the same hour:
    /// never a kite hour. High CAPE alone is common on calm summer afternoons and doesn't
    /// count (see `unstableAir`).
    public var stormRisk: Bool {
        if let c = weatherCode, [95, 96, 99].contains(c) { return true }
        let showers = (weatherCode ?? 0) >= 80 || (precipitationMm ?? 0) >= 0.5
        return (capeJkg ?? 0) >= 1500 && showers
    }

    /// Air unstable enough for storms to build, without a storm forecast: a warning only.
    public var unstableAir: Bool { !stormRisk && (capeJkg ?? 0) >= 1500 }

    public var hour: Int { Int(localTime.dropFirst(11).prefix(2)) ?? 0 }

    /// This hour with speed, gusts and direction from the rider's model (WHE-240). The models'
    /// spread (`modelSpeedsKn`, `modelDirectionsDeg`), storm signals and the 'chance you'll
    /// kite' check keep using every model, so disagreement still holds the grade back.
    /// Unchanged for `.mix`, or when that model isn't in this hour (Météo-France past day 3,
    /// old caches): the blend stands in.
    public func pinned(to choice: WindModel) -> HourlyWind {
        guard choice != .mix, let ids = models, let speeds = modelSpeedsKn, let gusts = modelGustsKn,
              let dirs = modelAllDirectionsDeg, ids.count == speeds.count, ids.count == gusts.count,
              ids.count == dirs.count, let i = ids.firstIndex(where: choice.matches) else { return self }
        guard Self.isPlausible(speedKn: speeds[i], gustKn: gusts[i], directionDeg: dirs[i]) else { return self }
        var w = self
        w.speedKn = speeds[i]
        w.gustKn = max(gusts[i], speeds[i])
        w.directionDeg = dirs[i]
        w.pinnedModel = ids[i]
        return w
    }

    /// False for values no real forecast produces (non-finite, negative, absurdly strong,
    /// direction outside 0…360). Network responses and cache files are checked with this, so
    /// a corrupt or hostile payload can't reach the scoring or the UI's Int conversions.
    public static func isPlausible(speedKn: Double, gustKn: Double, directionDeg: Double) -> Bool {
        (0...250).contains(speedKn) && (0...300).contains(gustKn) && (0...360).contains(directionDeg)
    }

    public var isPlausible: Bool {
        Self.isPlausible(speedKn: speedKn, gustKn: gustKn, directionDeg: directionDeg)
            && (seaLevelM.map { (-30...30).contains($0) } ?? true)
            && (waveHeightM.map { (0...30).contains($0) } ?? true)
            && (airTempC.map { (-60...60).contains($0) } ?? true)
            && (waterTempC.map { (-5...40).contains($0) } ?? true)
    }

    public init(localTime: String, speedKn: Double, gustKn: Double, directionDeg: Double) {
        self.localTime = localTime
        self.speedKn = speedKn
        self.gustKn = gustKn
        self.directionDeg = directionDeg
    }
}

/// One model's wind for one hour (`HourlyWind.modelReadings`).
public struct ModelReading: Codable, Hashable, Sendable {
    public var speedKn: Double
    public var directionDeg: Double

    public init(speedKn: Double, directionDeg: Double) {
        self.speedKn = speedKn
        self.directionDeg = directionDeg
    }
}

public struct DayForecast: Codable, Equatable, Sendable {
    public var day: String
    public var hours: [HourlyWind]
    /// The spot's UTC offset that day (hours are the spot's local time). nil in old caches.
    public var utcOffsetSeconds: Int?
    /// The Open-Meteo models requested for these hours (`modelReadings`' keys can only be these),
    /// with the cell each was read on ("ecmwf_ifs" -> "sea"). nil for a single model and in old caches.
    public var modelCells: [String: String]?
    /// When this copy was fetched. Set only when an old cached copy stands in for a fetch that
    /// failed (offline on the beach, server down): the app says how old it is (WHE-147).
    public var staleSince: Date?

    public init(day: String, hours: [HourlyWind], utcOffsetSeconds: Int? = nil) {
        self.day = day
        self.hours = hours
        self.utcOffsetSeconds = utcOffsetSeconds
    }

    /// True when any hour has no sea level: a tide rule can't be trusted that day, as the day's
    /// high and low water may be in the gap (WHE-570). Always true for spots without a tide
    /// rule (never asked), so only read it for the others.
    var isMissingTide: Bool { hours.contains { $0.seaLevelM == nil } }

    /// Every hour's wind from the rider's model where it has one (`HourlyWind.pinned`).
    public func pinned(to choice: WindModel) -> DayForecast {
        guard choice != .mix else { return self }
        var f = self
        f.hours = hours.map { $0.pinned(to: choice) }
        return f
    }

    /// True for a local calendar day "yyyy-MM-dd" (digits and dashes only). The day goes
    /// into request URLs and cache file names, so anything else is rejected.
    public static func isValidDay(_ day: String) -> Bool {
        let u = Array(day.utf8)
        guard u.count == 10 else { return false }
        for (i, c) in u.enumerated() {
            if i == 4 || i == 7 { if c != UInt8(ascii: "-") { return false } }
            else if !(UInt8(ascii: "0")...UInt8(ascii: "9")).contains(c) { return false }
        }
        return true
    }
}

// MARK: - Days

/// "yyyy-MM-dd" day strings as the forecast API wants them: always Gregorian digits, whatever
/// the device's calendar (a Buddhist or Japanese calendar would otherwise give "2569-…" or
/// "0008-…").
public enum DayString {
    public static func formatter(timeZone: TimeZone = .current) -> DateFormatter {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = timeZone
        f.dateFormat = "yyyy-MM-dd"
        return f
    }

    /// The local calendar day of `date`.
    public static func from(_ date: Date, timeZone: TimeZone = .current) -> String {
        formatter(timeZone: timeZone).string(from: date)
    }

    /// Local midnight of a "yyyy-MM-dd" day, nil if malformed.
    public static func date(_ day: String, timeZone: TimeZone = .current) -> Date? {
        formatter(timeZone: timeZone).date(from: day)
    }
}
