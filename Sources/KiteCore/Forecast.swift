import Foundation

public protocol ForecastProvider: Sendable {
    /// Hourly wind for each spot on a local day. Spots the provider can't serve are omitted.
    func forecasts(for spots: [Spot], day: String) async throws -> [String: DayForecast]

    /// Several consecutive days at once: day -> spot id -> forecast. Providers that can fetch a
    /// date range in one request (Open-Meteo counts a location once whatever the number of
    /// days) override this; the default asks day by day.
    func forecasts(for spots: [Spot], days: [String]) async throws -> [String: [String: DayForecast]]

    /// Same, saying whether wave height is wanted. It only matters for the flat / wavy choice
    /// and costs a marine request per batch (about a quarter of Open-Meteo calls, WHE-286), so
    /// the recommender asks for it only then. Providers without waves ignore the flag.
    func forecasts(for spots: [Spot], days: [String], waves: Bool) async throws -> [String: [String: DayForecast]]
}

extension ForecastProvider {
    public func forecasts(for spots: [Spot], days: [String], waves: Bool) async throws -> [String: [String: DayForecast]] {
        try await forecasts(for: spots, days: days)
    }

    public func forecasts(for spots: [Spot], days: [String]) async throws -> [String: [String: DayForecast]] {
        var out: [String: [String: DayForecast]] = [:]
        for day in days { out[day] = try await forecasts(for: spots, day: day) }
        return out
    }
}

public enum ForecastError: LocalizedError, CustomStringConvertible {
    case badResponse(String)
    /// The day is not "yyyy-MM-dd".
    case invalidDay(String)

    public var description: String {
        switch self {
        case .badResponse(let msg): "Forecast error: \(msg)"
        case .invalidDay(let day): "Forecast error: invalid day \(day.debugDescription)"
        }
    }

    /// What the app shows (the raw server reply stays in `description`, for logs).
    public var errorDescription: String? {
        switch self {
        case .badResponse: "The forecast service didn't answer properly. Try again in a minute."
        case .invalidDay: "That day can't be forecast."
        }
    }
}

// MARK: - Endpoints

/// Where forecasts come from: Open-Meteo directly, or the WhereToKite server (server/), which
/// answers the same API with a shared cache in front of Open-Meteo (and holds the commercial
/// key). Same request and response format either way.
public struct ForecastServer: Sendable, Equatable {
    public var forecast: URL
    public var archive: URL
    public var marine: URL

    public static let openMeteo = ForecastServer(
        forecast: URL(string: "https://api.open-meteo.com/v1/forecast")!,
        archive: URL(string: "https://historical-forecast-api.open-meteo.com/v1/forecast")!,
        marine: URL(string: "https://marine-api.open-meteo.com/v1/marine")!)

    /// The WhereToKite server at `base` (e.g. https://wheretokite-api.example.workers.dev).
    public static func wheretokite(_ base: URL) -> ForecastServer {
        ForecastServer(forecast: base.appendingPathComponent("v1/forecast"),
                       archive: base.appendingPathComponent("v1/archive"),
                       marine: base.appendingPathComponent("v1/marine"))
    }

    /// Past days come from the archive of what the model forecast back then, which lets us
    /// check the scoring against sessions the user remembers.
    public func endpoint(for day: String) -> URL {
        day < DayString.from(Date()) ? archive : forecast
    }
}

/// The WhereToKite server first, Open-Meteo straight from the phone when it fails or is slow
/// (seen in Spain on weekend afternoons, when some providers block Cloudflare addresses).
/// After `hedgeAfter` without an answer, Open-Meteo is asked too and the first answer wins,
/// so a dead server costs a few seconds and a slow one still counts. When Open-Meteo had to
/// answer, the server is skipped for `cooldown`. One instance is shared by the forecasts and
/// the confidence check.
public actor ServerFailover {
    public let primary: ForecastServer
    public let fallback: ForecastServer
    public let hedgeAfter: Duration
    public let cooldown: TimeInterval
    private var skipPrimaryUntil: Date?
    /// Called when a request falls back (for logs).
    private let onFallback: @Sendable (Error) -> Void

    public init(primary: ForecastServer, fallback: ForecastServer = .openMeteo,
                hedgeAfter: Duration = .seconds(3), cooldown: TimeInterval = 10 * 60,
                onFallback: @escaping @Sendable (Error) -> Void = { _ in }) {
        self.primary = primary
        self.fallback = fallback
        self.hedgeAfter = hedgeAfter
        self.cooldown = cooldown
        self.onFallback = onFallback
    }

    struct TooSlow: Error, LocalizedError {
        var errorDescription: String? { "no answer in time" }
    }

    /// True while the server is being skipped.
    public var usingFallback: Bool { skipPrimaryUntil.map { Date() < $0 } ?? false }

    private enum Outcome<T: Sendable>: Sendable {
        case primary(T), fallback(T), primaryFailed(Error), fallbackFailed(Error)
    }

    private enum Race<T: Sendable>: Sendable {
        case won(T, viaFallback: Bool)
        /// The server failed before Open-Meteo was asked.
        case serverFailed(Error)
        case bothFailed(Error)
    }

    public func run<T: Sendable>(_ request: @escaping @Sendable (ForecastServer) async throws -> T) async throws -> T {
        if usingFallback { return try await request(fallback) }
        let primary = primary, fallback = fallback, hedgeAfter = hedgeAfter
        let race: Race<T> = await withTaskGroup(of: Outcome<T>.self) { group in
            defer { group.cancelAll() }
            group.addTask {
                do { return .primary(try await request(primary)) } catch { return .primaryFailed(error) }
            }
            group.addTask {
                do {
                    try await Task.sleep(for: hedgeAfter)
                    return .fallback(try await request(fallback))
                } catch { return .fallbackFailed(error) }
            }
            var fallbackError: Error?
            while let outcome = await group.next() {
                switch outcome {
                case .primary(let v): return .won(v, viaFallback: false)
                case .fallback(let v): return .won(v, viaFallback: true)
                case .fallbackFailed(let e): fallbackError = e   // keep waiting for the server
                case .primaryFailed(let e):
                    // Both failed: Open-Meteo's error is the one to show. Server failed
                    // first: ask Open-Meteo now rather than after the hedge delay.
                    return fallbackError.map { .bothFailed($0) } ?? .serverFailed(e)
                }
            }
            return .bothFailed(CancellationError())
        }
        if Task.isCancelled { throw CancellationError() }
        switch race {
        case .won(let value, let viaFallback):
            if viaFallback { fellBack(TooSlow()) }
            return value
        case .bothFailed(let error):
            fellBack(error)
            throw error
        case .serverFailed(let error):
            fellBack(error)
            return try await request(fallback)
        }
    }

    private func fellBack(_ error: Error) {
        skipPrimaryUntil = Date().addingTimeInterval(cooldown)
        onFallback(error)
    }
}

// MARK: - Open-Meteo

/// Open-Meteo forecast client.
///
/// Many locations go in one request (comma-separated coordinates), sent as a form-encoded
/// POST (supported by both the forecast and historical-forecast endpoints) so request size
/// is never an issue. Batches run a few at a time. A request covers a range of days: a
/// location costs one call whatever the number of days (up to two weeks), so a search
/// fetches the whole coming week and switching days afterwards is free.
///
/// Quota (free tier, per client IP): 600 calls/min, 5,000/hour, 10,000/day, 300,000/month,
/// and EACH location in a request counts as one call. See `Recommender.maxForecastSpots`,
/// `CachedForecastProvider`, and the server (server/) that shares one fetch per spot among
/// all users.
public struct OpenMeteoProvider: ForecastProvider {
    /// One model, or several separated by commas: then each hour is their blend (`Blend`).
    public var model: String
    public var server: ForecastServer
    /// "land" reads the grid cell the spot is in (the beach), "sea" the nearest water cell.
    /// Météo-France reads closest on the beach cell; ECMWF and GFS read 1–3 kn low there
    /// (their beach cell falls inland), so they read their sea cell (`cellByModel`, WHE-87).
    public var cellSelection = "land"
    /// Models read on another cell than `cellSelection`. Each cell is its own request
    /// (Open-Meteo takes one `cell_selection` per request), merged before blending.
    public var cellByModel: [String: String] = ["ecmwf_ifs": "sea", "ecmwf_ifs025": "sea", "gfs_seamless": "sea"]
    /// Last day ahead (0 = today, spot's local date) a model joins the blend. Météo-France
    /// seamless ends in ARPEGE, which the WHE-87 backtest only had to day 3: from day 4 the
    /// blend is ECMWF + GFS, as tested.
    public var lastDayByModel: [String: Int] = ["meteofrance_seamless": 3]
    /// Today's date for `lastDayByModel` (tests set it).
    public var now: @Sendable () -> Date = { Date() }
    /// Locations per request. Measured: 100 → ~0.4 s, 200 → ~0.5 s per request.
    public var batchSize = 100
    /// Requests in flight at once (400 spots = 4 requests = one round trip).
    public var maxConcurrent = 4
    public var session: URLSession = .shared
    /// Seconds without data before a request gives up (URLSession's default is 60). The hedge
    /// covers a slow server; this covers a hung Open-Meteo on the fallback route (WHE-290).
    public var requestTimeout: TimeInterval = OpenMeteoProvider.defaultRequestTimeout
    public static let defaultRequestTimeout: TimeInterval = 20
    /// When set, `server` is ignored: the failover picks the server for each request.
    public var failover: ServerFailover?
    /// Ask the marine API for wave height (sea spots only). Off saves a request per batch.
    public var fetchWaves = true

    /// Mean of Météo-France seamless (AROME 1.3 → AROME 2.5 → ARPEGE) on the beach cell and
    /// ECMWF 9 km + GFS on their sea cell. Against 32 trusted masts and buoys over 84 days it
    /// caught the most kiteable days with fewer false gos, today to +5, and read strong days
    /// stronger than best match (docs/MODEL_BACKTEST.md, WHE-87).
    public static let defaultModel = "meteofrance_seamless,ecmwf_ifs,gfs_seamless"

    public init(model: String = OpenMeteoProvider.defaultModel, server: ForecastServer = .openMeteo) {
        self.model = model
        self.server = server
    }

    public init(model: String = OpenMeteoProvider.defaultModel, failover: ServerFailover) {
        self.model = model
        self.server = failover.primary
        self.failover = failover
    }

    static let hourlyVariables = "wind_speed_10m,wind_gusts_10m,wind_direction_10m,weather_code,cape,precipitation"
    /// Asked of the first model group only (Météo-France on land in the default blend), where
    /// it stays under Open-Meteo's 10 variables per call and so costs nothing (WHE-563). The
    /// ECMWF + GFS group would weigh 1.4 calls instead of 1.2.
    static let airTempVariable = "temperature_2m"

    struct Response: Decodable {
        /// "time", and one series per variable ("wind_speed_10m") or, with several models,
        /// per variable and model ("wind_speed_10m_icon_seamless").
        struct Hourly: Decodable {
            var time: [String]
            var series: [String: [Double?]]

            init(from decoder: Decoder) throws {
                let c = try decoder.container(keyedBy: BlendKey.self)
                time = try c.decode([String].self, forKey: BlendKey("time"))
                var out: [String: [Double?]] = [:]
                for key in c.allKeys where key.stringValue != "time" {
                    out[key.stringValue] = try? c.decode([Double?].self, forKey: key)
                }
                series = out
            }
        }
        struct Daily: Decodable {
            var time: [String]
            var sunrise: [String?]?
            var sunset: [String?]?
        }
        var hourly: Hourly
        var daily: Daily?
        var utc_offset_seconds: Int?
    }

    public func forecasts(for spots: [Spot], day: String) async throws -> [String: DayForecast] {
        try await forecasts(for: spots, days: [day])[day] ?? [:]
    }

    /// Batches that fail (e.g. HTTP 429 when over quota) are skipped — their spots are just
    /// missing from the result — as long as one batch succeeds; if all fail, the first error
    /// is thrown. `days` must be consecutive (one date range per request).
    public func forecasts(for spots: [Spot], days: [String], waves: Bool) async throws -> [String: [String: DayForecast]] {
        var p = self
        p.fetchWaves = waves
        return try await p.forecasts(for: spots, days: days)
    }

    public func forecasts(for spots: [Spot], days: [String]) async throws -> [String: [String: DayForecast]] {
        if let failover {
            return try await failover.run { server in
                var p = self
                p.failover = nil
                p.server = server
                return try await p.forecasts(for: spots, days: days)
            }
        }
        let days = days.sorted()
        guard let first = days.first, let last = days.last else { return [:] }
        for day in days { guard DayForecast.isValidDay(day) else { throw ForecastError.invalidDay(day) } }
        let size = max(1, batchSize)
        let batches = stride(from: 0, to: spots.count, by: size).map {
            Array(spots[$0..<min($0 + size, spots.count)])
        }
        var result: [String: [String: DayForecast]] = [:]
        var firstError: Error?
        var succeeded = 0
        await withTaskGroup(of: Result<[(String, [DayForecast])], Error>.self) { group in
            var next = 0
            while next < min(max(1, maxConcurrent), batches.count) {
                let batch = batches[next]; next += 1
                group.addTask { await capture { try await fetchBatch(batch, from: first, to: last) } }
            }
            while let r = await group.next() {
                switch r {
                case .success(let pairs):
                    succeeded += 1
                    for (id, perDay) in pairs {
                        for f in perDay where days.contains(f.day) { result[f.day, default: [:]][id] = f }
                    }
                case .failure(let e):
                    if firstError == nil { firstError = e }
                }
                if next < batches.count {
                    let batch = batches[next]; next += 1
                    group.addTask { await capture { try await fetchBatch(batch, from: first, to: last) } }
                }
            }
        }
        if succeeded == 0, let firstError { throw firstError }
        return result
    }

    private func fetchBatch(_ batch: [Spot], from: String, to: String) async throws -> [(String, [DayForecast])] {
        let responses = try await fetch(batch, from: from, to: to)
        // Tides only where a spot depends on them; a failed tide request leaves them out, and the
        // grade is capped (`DayForecast.isMissingTide`).
        let tideSpots = batch.filter(\.needsSeaLevel)
        async let tideFetch: [String: [String: Double]] = tideSpots.isEmpty ? [:]
            : await fetchTides(tideSpots, from: from, to: to)
        // Waves for the flat / wavy choice (WHE-221): a request of their own, so a server that
        // doesn't know `wave_height` yet can't cost the tides.
        let waveSpots = fetchWaves ? batch.filter(Self.wantsWaves) : []
        async let waveFetch = waveSpots.isEmpty ? [:]
            : ((try? await fetchWaves(waveSpots, from: from, to: to)) ?? [:])
        let (tides, waves) = await (tideFetch, waveFetch)
        return zip(batch, responses).map { spot, response in
            let h = response.hourly
            let levels = tides[spot.id] ?? [:]
            let waveHeights = waves[spot.id]?[Self.waveVariable] ?? [:]
            let waterTemps = waves[spot.id]?[Self.waterTempVariable] ?? [:]
            let offset = response.utc_offset_seconds.flatMap { abs($0) <= 14 * 3600 ? $0 : nil }
            // Sunrise / sunset per day ("yyyy-MM-ddTHH:mm" local) -> minutes of the day.
            var light: [String: (Int, Int)] = [:]
            if let d = response.daily, let rise = d.sunrise, let set = d.sunset {
                for i in d.time.indices {
                    if let r = rise[safe: i] ?? nil, let s = set[safe: i] ?? nil,
                       let rm = Self.minuteOfDay(r), let sm = Self.minuteOfDay(s) {
                        light[d.time[i]] = (rm, sm)
                    }
                }
            }
            var byDay: [String: [HourlyWind]] = [:]
            let models = model.split(separator: ",").map(String.init)
            let today = Self.localDate(now(), offsetSeconds: offset ?? 0)
            for i in h.time.indices {
                let time = h.time[i]
                let ahead = Self.daysBetween(today, String(time.prefix(10))) ?? 0
                let skip = Set(lastDayByModel.filter { models.count > 1 && ahead > $0.value }.keys)
                guard var w = Blend.hour(h.series, index: i, models: models, localTime: time, skip: skip) else { continue }
                w.models = w.models.map {
                    ForecastSource.resolve($0, spotId: spot.id, at: spot.coordinate, localTime: time, utcOffsetSeconds: offset ?? 0, now: now())
                }
                w.seaLevelM = levels[time]
                w.waveHeightM = waveHeights[time]
                w.waterTempC = waterTemps[time]
                let date = String(time.prefix(10))
                if let (rise, set) = light[date] {
                    // Rideable light: the middle of the hour between sunrise and sunset.
                    let mid = w.hour * 60 + 30
                    w.isDaylight = mid >= rise && mid <= set
                }
                byDay[date, default: []].append(w)
            }
            let cells = models.count > 1
                ? Dictionary(models.map { ($0, cellByModel[$0] ?? cellSelection) }, uniquingKeysWith: { a, _ in a }) : nil
            return (spot.id, byDay.map {
                var f = DayForecast(day: $0.key, hours: $0.value, utcOffsetSeconds: offset)
                f.modelCells = cells
                return f
            })
        }
    }

    /// "yyyy-MM-dd" of `date` at a UTC offset.
    static func localDate(_ date: Date, offsetSeconds: Int) -> String {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(secondsFromGMT: offsetSeconds) ?? TimeZone(identifier: "UTC")!
        let c = cal.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    /// Whole days from `a` to `b` ("yyyy-MM-dd").
    static func daysBetween(_ a: String, _ b: String) -> Int? {
        func day(_ s: String) -> Int? {
            let p = s.split(separator: "-").compactMap { Int($0) }
            guard p.count == 3 else { return nil }
            var cal = Calendar(identifier: .gregorian)
            cal.timeZone = TimeZone(identifier: "UTC")!
            guard let d = cal.date(from: DateComponents(year: p[0], month: p[1], day: p[2])) else { return nil }
            return Int(d.timeIntervalSince1970 / 86400)
        }
        guard let x = day(a), let y = day(b) else { return nil }
        return y - x
    }

    static func minuteOfDay(_ localTime: String) -> Int? {
        let t = localTime.dropFirst(11)
        guard t.count >= 5, let h = Int(t.prefix(2)), let m = Int(t.dropFirst(3).prefix(2)) else { return nil }
        return h * 60 + m
    }

    private struct MarineResponse: Decodable {
        struct Hourly: Decodable {
            var time: [String]
            var series: [String: [Double?]]

            init(from decoder: Decoder) throws {
                let c = try decoder.container(keyedBy: BlendKey.self)
                time = try c.decode([String].self, forKey: BlendKey("time"))
                var out: [String: [Double?]] = [:]
                for key in c.allKeys where key.stringValue != "time" {
                    out[key.stringValue] = try? c.decode([Double?].self, forKey: key)
                }
                series = out
            }
        }
        var hourly: Hourly
    }

    /// Open-Meteo's sea levels run this many minutes early, on every coast and in every season
    /// (a clock error in the source, WHE-583): each level is moved this much later. Measured
    /// against tide gauges in `docs/review/whe-583/tide-clock.md`, which has the script to redo it.
    static let seaLevelEarlyMinutes = 30

    /// Sea levels of every spot, on the right clock, at the spot or at its `tidePoint`. Two requests, so the usual one
    /// stays exactly what the server's scan has stored, and one failing doesn't cost the other.
    func fetchTides(_ spots: [Spot], from: String, to: String) async -> [String: [String: Double]] {
        let own = spots.filter { $0.tidePoint == nil }
        let remote = spots.filter { $0.tidePoint != nil }
        async let ownFetch = own.isEmpty ? [:] : ((try? await fetchSeaLevels(own, from: from, to: to)) ?? [:])
        async let remoteFetch = remote.isEmpty ? [:] : ((try? await fetchDelayedSeaLevels(remote, from: from, to: to)) ?? [:])
        let (a, b) = await (ownFetch, remoteFetch)
        return a.mapValues { Self.delayed($0, minutes: Self.seaLevelEarlyMinutes, fillsStart: true) }
            .merging(b) { x, _ in x }
    }

    /// Sea levels at each spot's `tidePoint`, moved later by its delay. Starts a day early: the
    /// first hours of `from` come from the evening before.
    private func fetchDelayedSeaLevels(_ spots: [Spot], from: String, to: String) async throws -> [String: [String: Double]] {
        let moved = spots.map { spot in
            var s = spot
            s.latitude = spot.tidePoint?.latitude ?? spot.latitude
            s.longitude = spot.tidePoint?.longitude ?? spot.longitude
            return s
        }
        let levels = try await fetchSeaLevels(moved, from: Self.dayBefore(from) ?? from, to: to)
        let delays = Dictionary(spots.map { ($0.id, $0.tidePoint?.delayMinutes ?? 0) }, uniquingKeysWith: { a, _ in a })
        return Dictionary(uniqueKeysWithValues: levels.map { ($0.key, Self.delayed($0.value, minutes: Self.seaLevelEarlyMinutes + (delays[$0.key] ?? 0))) })
    }

    /// Hourly levels (local time -> metres) as they are `minutes` later. Between hours: a cubic
    /// through the four nearest, so high and low water keep their height; linear beside a gap.
    /// An hour whose source hours are missing is left out, except with `fillsStart`: the hour
    /// just before the first level then continues the line of the first two (it's midnight, and
    /// asking for the day before would miss what the server's scan has stored).
    static func delayed(_ levels: [String: Double], minutes: Int, fillsStart: Bool = false) -> [String: Double] {
        guard minutes != 0 else { return levels }
        var byMinute: [Int: Double] = [:]
        for (time, v) in levels { if let m = absoluteMinute(time) { byMinute[m] = v } }
        if fillsStart, let first = byMinute.keys.min(), let a = byMinute[first], let b = byMinute[first + 60] {
            byMinute[first - 60] = 2 * a - b
        }
        var out: [String: Double] = [:]
        for time in levels.keys {
            guard let m = absoluteMinute(time) else { continue }
            let source = m - minutes
            let part = ((source % 60) + 60) % 60
            let hour = source - part
            guard let a = byMinute[hour] else { continue }
            if part == 0 { out[time] = a; continue }
            guard let b = byMinute[hour + 60] else { continue }
            let u = Double(part) / 60
            guard let before = byMinute[hour - 60], let after = byMinute[hour + 120] else {
                out[time] = a + (b - a) * u
                continue
            }
            let c1 = b - before
            let c2 = 2 * before - 5 * a + 4 * b - after
            let c3 = 3 * (a - b) + after - before
            out[time] = a + 0.5 * u * (c1 + u * (c2 + u * c3))
        }
        return out
    }

    /// Minutes since 1970 of a local time, as if it were UTC: only for differences.
    private static func absoluteMinute(_ localTime: String) -> Int? {
        guard let day = daysBetween("1970-01-01", String(localTime.prefix(10))),
              let minute = minuteOfDay(localTime) else { return nil }
        return day * 1440 + minute
    }

    static func dayBefore(_ day: String) -> String? {
        daysBetween("1970-01-01", day).map {
            localDate(Date(timeIntervalSince1970: Double($0 - 1) * 86400), offsetSeconds: 0)
        }
    }

    /// Hourly sea level incl. tide (Open-Meteo Marine, ~8 km grid: good for the timing of high
    /// and low water, approximate for heights) -> spot id -> local time -> metres.
    func fetchSeaLevels(_ spots: [Spot], from: String, to: String) async throws -> [String: [String: Double]] {
        try await fetchMarine(spots, variables: [("sea_level_height_msl", -30...30)], from: from, to: to)
            .mapValues { $0["sea_level_height_msl"] ?? [:] }
    }

    static let waveVariable = "wave_height"
    static let waterTempVariable = "sea_surface_temperature"

    /// Hourly significant wave height (m) and sea surface temperature (°C, WHE-563), same
    /// grid, one request (two variables cost no more than one) -> spot id -> variable -> local
    /// time -> value. Coarse near the coast: tells a wavy day from a flat one, not the shorebreak.
    func fetchWaves(_ spots: [Spot], from: String, to: String) async throws -> [String: [String: [String: Double]]] {
        try await fetchMarine(spots, variables: [(Self.waveVariable, 0...30), (Self.waterTempVariable, -5...40)],
                              from: from, to: to)
    }

    /// Spots whose wave height is worth asking for: the sea (and user spots of unknown water).
    static func wantsWaves(_ spot: Spot) -> Bool {
        spot.waterType != "lake" && spot.waterType != "lagoon"
    }

    private func fetchMarine(_ spots: [Spot], variables: [(String, ClosedRange<Double>)],
                             from: String, to: String) async throws -> [String: [String: [String: Double]]] {
        var c = URLComponents(url: server.marine, resolvingAgainstBaseURL: false)!
        c.queryItems = [
            .init(name: "latitude", value: spots.map { String(format: "%.4f", $0.latitude) }.joined(separator: ",")),
            .init(name: "longitude", value: spots.map { String(format: "%.4f", $0.longitude) }.joined(separator: ",")),
            .init(name: "hourly", value: variables.map(\.0).joined(separator: ",")),
            .init(name: "timezone", value: "auto"),
            .init(name: "start_date", value: from),
            .init(name: "end_date", value: to),
        ]
        var request = URLRequest(url: c.url!)
        request.timeoutInterval = requestTimeout
        let (data, response) = try await session.data(for: request)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else {
            throw ForecastError.badResponse(String(data: data, encoding: .utf8) ?? "HTTP error")
        }
        let decoded = spots.count == 1
            ? [try JSONDecoder().decode(MarineResponse.self, from: data)]
            : try JSONDecoder().decode([MarineResponse].self, from: data)
        var out: [String: [String: [String: Double]]] = [:]
        for (spot, r) in zip(spots, decoded) {
            var perVariable: [String: [String: Double]] = [:]
            for (variable, range) in variables {
                var values: [String: Double] = [:]
                for (t, v) in zip(r.hourly.time, r.hourly.series[variable] ?? []) {
                    if let v, range.contains(v) { values[t] = v }
                }
                perVariable[variable] = values
            }
            out[spot.id] = perVariable
        }
        return out
    }

    /// Form-encoded request body (same parameters as the GET query string).
    /// `airTemp`: also ask for the air temperature (the first group only, WHE-563).
    func formBody(_ spots: [Spot], from: String, to: String, models: String, cell: String, airTemp: Bool = false) -> String {
        var c = URLComponents()
        c.queryItems = [
            .init(name: "latitude", value: spots.map { String(format: "%.4f", $0.latitude) }.joined(separator: ",")),
            .init(name: "longitude", value: spots.map { String(format: "%.4f", $0.longitude) }.joined(separator: ",")),
            .init(name: "hourly", value: Self.hourlyVariables + (airTemp ? "," + Self.airTempVariable : "")),
            .init(name: "daily", value: "sunrise,sunset"),
            .init(name: "wind_speed_unit", value: "kn"),
            .init(name: "timezone", value: "auto"),
            .init(name: "start_date", value: from),
            .init(name: "end_date", value: to),
            .init(name: "models", value: models),
            .init(name: "cell_selection", value: cell),
        ]
        return c.percentEncodedQuery ?? ""
    }

    /// The models grouped by the cell they're read on, in the order of `model`: one request
    /// per group.
    func requestGroups() -> [(cell: String, models: [String])] {
        var groups: [(cell: String, models: [String])] = []
        for m in model.split(separator: ",").map(String.init) {
            let cell = cellByModel[m] ?? cellSelection
            if let i = groups.firstIndex(where: { $0.cell == cell }) { groups[i].models.append(m) }
            else { groups.append((cell, [m])) }
        }
        return groups
    }

    /// One response per spot, the groups' series merged. Every group must answer: a blend
    /// missing a member would silently change the level the app reads.
    private func fetch(_ spots: [Spot], from: String, to: String) async throws -> [Response] {
        let groups = requestGroups()
        guard groups.count > 1 else {
            return try await fetch(spots, from: from, to: to, models: model, cell: groups.first?.cell ?? cellSelection, airTemp: true)
        }
        let parts = try await withThrowingTaskGroup(of: (Int, [Response]).self) { group in
            for (i, g) in groups.enumerated() {
                group.addTask {
                    (i, try await fetch(spots, from: from, to: to, models: g.models.joined(separator: ","), cell: g.cell, airTemp: i == 0))
                }
            }
            var out = [[Response]](repeating: [], count: groups.count)
            for try await (i, r) in group { out[i] = r }
            return out
        }
        return Self.merge(parts, groups: groups.map(\.models))
    }

    /// Merges per-group responses into one per spot: series keep (or get) the model suffix,
    /// as Open-Meteo would name them in a single multi-model request. Times, sunrise / sunset
    /// and UTC offset come from the first group.
    static func merge(_ parts: [[Response]], groups: [[String]]) -> [Response] {
        guard var merged = parts.first else { return [] }
        let total = groups.map(\.count).reduce(0, +)
        func suffixed(_ series: [String: [Double?]], _ models: [String]) -> [String: [Double?]] {
            guard models.count == 1, total > 1 else { return series }
            return Dictionary(uniqueKeysWithValues: series.map { ($0.key + "_" + models[0], $0.value) })
        }
        for s in merged.indices {
            var series = suffixed(merged[s].hourly.series, groups[0])
            for (part, models) in zip(parts.dropFirst(), groups.dropFirst()) {
                guard let r = part[safe: s] else { continue }
                // Align on local time: both requests use the same timezone and date range.
                let index = Dictionary(r.hourly.time.enumerated().map { ($1, $0) }, uniquingKeysWith: { a, _ in a })
                for (key, values) in suffixed(r.hourly.series, models) {
                    series[key] = merged[s].hourly.time.map { t in index[t].flatMap { values[safe: $0] ?? nil } }
                }
            }
            merged[s].hourly.series = series
        }
        return merged
    }

    private func fetch(_ spots: [Spot], from: String, to: String, models: String, cell: String, airTemp: Bool) async throws -> [Response] {
        var request = URLRequest(url: server.endpoint(for: from))
        request.httpMethod = "POST"
        request.timeoutInterval = requestTimeout
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        request.httpBody = Data(formBody(spots, from: from, to: to, models: models, cell: cell, airTemp: airTemp).utf8)
        let (data, response) = try await session.data(for: request)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else {
            throw ForecastError.badResponse(String(data: data, encoding: .utf8) ?? "HTTP error")
        }
        // A single location returns an object, several return an array.
        if spots.count == 1 {
            return [try JSONDecoder().decode(Response.self, from: data)]
        }
        let decoded = try JSONDecoder().decode([Response].self, from: data)
        guard decoded.count == spots.count else {
            throw ForecastError.badResponse("expected \(spots.count) locations, got \(decoded.count)")
        }
        return decoded
    }
}

/// Several models' hours combined into one. Wind: mean speed and gusts, direction from the
/// mean wind vector. Safety errs on the cautious side: the worst weather code and the highest
/// CAPE of any model (a storm one model sees is a storm), mean rain.
enum Blend {
    /// `skip`: models left out of this hour (past their `lastDayByModel`), unless that would
    /// leave none.
    static func hour(_ series: [String: [Double?]], index i: Int, models: [String], localTime: String,
                     skip: Set<String> = []) -> HourlyWind? {
        // One model: Open-Meteo doesn't suffix the variables.
        let kept = models.filter { !skip.contains($0) }
        let suffixes = models.count > 1 ? (kept.isEmpty ? models : kept).map { "_" + $0 } : [""]
        func values(_ variable: String) -> [Double] {
            suffixes.compactMap { series[variable + $0]?[safe: i] ?? nil }
        }
        var winds: [(speed: Double, gust: Double, dir: Double)] = []
        var used: [String] = []
        for (suffix, id) in zip(suffixes, models.count > 1 ? (kept.isEmpty ? models : kept) : models) {
            guard let s = series["wind_speed_10m" + suffix]?[safe: i] ?? nil,
                  let d = series["wind_direction_10m" + suffix]?[safe: i] ?? nil else { continue }
            // A model without gusts (some regional runs) counts its mean wind as the gust.
            let g = max(s, (series["wind_gusts_10m" + suffix]?[safe: i] ?? nil) ?? s)
            guard HourlyWind.isPlausible(speedKn: s, gustKn: g, directionDeg: d) else { continue }
            winds.append((s, g, d))
            used.append(id)
        }
        guard !winds.isEmpty else { return nil }
        let n = Double(winds.count)
        let speed = winds.map(\.speed).reduce(0, +) / n
        let gust = winds.map(\.gust).reduce(0, +) / n
        let u = winds.map { $0.speed * sin($0.dir * .pi / 180) }.reduce(0, +)
        let v = winds.map { $0.speed * cos($0.dir * .pi / 180) }.reduce(0, +)
        let dir = (u == 0 && v == 0) ? winds[0].dir
            : (atan2(u, v) * 180 / .pi + 360).truncatingRemainder(dividingBy: 360)
        var w = HourlyWind(localTime: localTime, speedKn: speed, gustKn: max(gust, speed), directionDeg: dir)
        w.models = used
        if winds.count > 1 {
            w.modelSpeedsKn = winds.map(\.speed)
            w.modelDirectionsDeg = winds.filter { $0.speed >= HourlyWind.directionMinKn }.map(\.dir)
            w.modelGustsKn = winds.map(\.gust)
            w.modelAllDirectionsDeg = winds.map(\.dir)
        }
        if models.count > 1 {
            // Every model, skipped ones too: the model check applies its own day rule.
            var readings: [String: ModelReading] = [:]
            for m in models {
                guard let s = series["wind_speed_10m_" + m]?[safe: i] ?? nil,
                      let d = series["wind_direction_10m_" + m]?[safe: i] ?? nil,
                      HourlyWind.isPlausible(speedKn: s, gustKn: s, directionDeg: d) else { continue }
                readings[m] = ModelReading(speedKn: s, directionDeg: d)
            }
            w.modelReadings = readings
        }
        let codes = values("weather_code").filter { (0...99).contains($0) }.sorted()
        w.weatherCode = codes.last.map { Int($0) }
        if codes.count > 1 { w.skyCode = Int(codes[codes.count / 2]) }   // middle of 3; gloomier of 2
        w.capeJkg = values("cape").filter { (0...10000).contains($0) }.max()
        let rain = values("precipitation").filter { (0...500).contains($0) }
        w.precipitationMm = rain.isEmpty ? nil : rain.reduce(0, +) / Double(rain.count)
        // Only one group carries it (WHE-563); read it whatever the day's skipped models.
        let airKeys = models.count > 1 ? models.map { "temperature_2m_" + $0 } : ["temperature_2m"]
        w.airTempC = airKeys.lazy.compactMap { series[$0]?[safe: i] ?? nil }.first { (-60...60).contains($0) }
        return w
    }
}

private struct BlendKey: CodingKey {
    var stringValue: String
    var intValue: Int? { nil }
    init(_ s: String) { stringValue = s }
    init?(stringValue: String) { self.stringValue = stringValue }
    init?(intValue: Int) { nil }
}

private func capture<T>(_ body: () async throws -> T) async -> Result<T, Error> {
    do { return .success(try await body()) } catch { return .failure(error) }
}

// MARK: - Cache

/// Per-spot, per-day disk cache in front of any provider. Entries expire after `ttl` (models
/// only update every few hours, so 2 h loses nothing). A miss for today or a later day fetches
/// the whole coming week (`prefetchDays`) in the same request, so changing day afterwards
/// costs nothing.
public struct CachedForecastProvider: ForecastProvider {
    public var upstream: ForecastProvider
    public var directory: URL
    public var ttl: TimeInterval
    /// Days fetched together on a miss for today or a later day (the day itself included).
    public var prefetchDays = 7
    /// When the fetch fails (no network, server down), entries up to this old stand in for the
    /// missing spots, marked `staleSince` so the app can say "forecast from 3 h ago" (WHE-147).
    /// 3 h: older than that the forecast isn't reliable and the search fails instead (Ben).
    public var offlineMaxAge: TimeInterval = 3 * 3600
    /// A tide spot whose tide failed to load is asked again after this, not after `ttl` (WHE-570).
    public var missingTideTTL: TimeInterval = 10 * 60

    public init(upstream: ForecastProvider, directory: URL = CachedForecastProvider.defaultDirectory,
                ttl: TimeInterval = 2 * 3600) {
        self.upstream = upstream
        self.directory = directory
        self.ttl = ttl
    }

    public static var defaultDirectory: URL {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("WhereToKite/forecasts", isDirectory: true)
    }

    private struct Entry: Codable {
        var fetchedAt: Date
        var forecast: DayForecast
    }

    private func file(for spot: Spot, day: String, waves: Bool) -> URL {
        // Tides are only fetched for spots that need them: keep those entries apart, or a
        // spot that just got a rule (user spot edited) would reuse a tideless entry. "v3":
        // AROME + ICON on the beach cell, ECMWF on its sea cell (v3 had ECMWF on land).
        // "v6": each model's own wind kept per hour, for the model check (WHE-285).
        // "v7": sea levels on the right clock (WHE-583).
        let key = String(format: "v7_%.4f_%.4f_%@", spot.latitude, spot.longitude, day)
            + (spot.needsSeaLevel ? "_tide" : "")
            + (spot.tidePoint.map { String(format: "_%.4f_%.4f_%d", $0.latitude, $0.longitude, $0.delayMinutes) } ?? "")
            + (waves && OpenMeteoProvider.wantsWaves(spot) ? "_waves" : "")
        return directory.appendingPathComponent(key + ".json")
    }

    /// An entry fetched with waves also serves a search without them, not the other way round.
    private func cached(_ spot: Spot, day: String, waves: Bool) -> DayForecast? {
        func fresh(_ file: URL) -> DayForecast? {
            guard let f = cached(file) else { return nil }
            return spot.tide != nil && f.isMissingTide ? cached(file, freshFor: missingTideTTL) : f
        }
        if !waves, let f = fresh(file(for: spot, day: day, waves: false)) { return f }
        return fresh(file(for: spot, day: day, waves: true))
    }

    private func cached(_ file: URL, maxAge: TimeInterval? = nil, freshFor: TimeInterval? = nil) -> DayForecast? {
        guard let data = try? Data(contentsOf: file),
              let entry = try? JSONDecoder().decode(Entry.self, from: data),
              (0..<(maxAge ?? min(ttl, freshFor ?? ttl))).contains(Date().timeIntervalSince(entry.fetchedAt)),   // no future-dated entries
              entry.forecast.hours.allSatisfy(\.isPlausible) else { return nil }
        var forecast = entry.forecast
        forecast.staleSince = maxAge == nil ? nil : entry.fetchedAt
        return forecast
    }

    /// The newest copy up to `offlineMaxAge` old, marked with when it was fetched.
    private func stale(_ spot: Spot, day: String, waves: Bool) -> DayForecast? {
        let files = waves ? [file(for: spot, day: day, waves: true)]
            : [file(for: spot, day: day, waves: false), file(for: spot, day: day, waves: true)]
        return files.compactMap { cached($0, maxAge: offlineMaxAge) }
            .max { ($0.staleSince ?? .distantPast) < ($1.staleSince ?? .distantPast) }
    }

    /// Failures an old copy can stand in for: no network, a timeout, the server or Open-Meteo
    /// down. Not a cancelled search, nor a bad day.
    static func canServeStale(_ error: Error) -> Bool {
        if error is CancellationError { return false }
        if let e = error as? URLError { return e.code != .cancelled }
        if case ForecastError.badResponse = error { return true }
        return false
    }

    /// The days to fetch together with `day`: today and the `prefetchDays - 1` after it for any
    /// day from today on, whatever day is searched, so every search asks the server for the same
    /// date range (one cache key per spot, WHE-285); the day alone for the past (the archive is
    /// only used to look back at one day). A day beyond the week extends the range to it.
    func window(for day: String, today: String = DayString.from(Date())) -> [String] {
        guard day >= today, let start = DayString.date(today) else { return [day] }
        let calendar = Calendar(identifier: .gregorian)
        let week = (0..<max(1, prefetchDays)).compactMap {
            calendar.date(byAdding: .day, value: $0, to: start).map { DayString.from($0) }
        }
        return week.contains(day) ? week : week + [day]
    }

    public func forecasts(for spots: [Spot], day: String) async throws -> [String: DayForecast] {
        try await forecasts(for: spots, days: [day])[day] ?? [:]
    }

    public func forecasts(for spots: [Spot], days: [String]) async throws -> [String: [String: DayForecast]] {
        try await forecasts(for: spots, days: days, waves: true)
    }

    public func forecasts(for spots: [Spot], days: [String], waves: Bool) async throws -> [String: [String: DayForecast]] {
        // The day is part of the cache file name: never let "../" or the like through.
        for day in days { guard DayForecast.isValidDay(day) else { throw ForecastError.invalidDay(day) } }
        guard let firstDay = days.min() else { return [:] }
        var result: [String: [String: DayForecast]] = [:]
        var missing: [Spot] = []
        for spot in spots {
            var complete = true
            for day in days {
                if let f = cached(spot, day: day, waves: waves) { result[day, default: [:]][spot.id] = f } else { complete = false }
            }
            if !complete { missing.append(spot) }
        }
        guard !missing.isEmpty else { return result }

        let fetchDays = Array(Set(window(for: firstDay)).union(days)).sorted()
        let fresh: [String: [String: DayForecast]]
        do {
            fresh = try await upstream.forecasts(for: missing, days: fetchDays, waves: waves)
        } catch where Self.canServeStale(error) {
            // Offline: old copies for the spots that have one; the rest stay missing. Nothing
            // at all to show, and the failure stands.
            guard fillStale(&result, spots: missing, days: days, waves: waves) else { throw error }
            return result
        }
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let encoder = JSONEncoder()
        let now = Date()
        for (day, perSpot) in fresh {
            for spot in missing {
                guard let forecast = perSpot[spot.id] else { continue }
                if days.contains(day) { result[day, default: [:]][spot.id] = forecast }
                if let data = try? encoder.encode(Entry(fetchedAt: now, forecast: forecast)) {
                    try? data.write(to: file(for: spot, day: day, waves: waves))
                }
            }
        }
        // Some batches failed (service busy): their spots fall back to old copies too.
        fillStale(&result, spots: missing, days: days, waves: waves)
        return result
    }

    /// Puts an old copy wherever `result` has no forecast for a spot and day. True if any.
    @discardableResult
    private func fillStale(_ result: inout [String: [String: DayForecast]], spots: [Spot], days: [String],
                           waves: Bool) -> Bool {
        var served = false
        for spot in spots {
            for day in days where result[day]?[spot.id] == nil {
                if let f = stale(spot, day: day, waves: waves) {
                    result[day, default: [:]][spot.id] = f
                    served = true
                }
            }
        }
        return served
    }
}
