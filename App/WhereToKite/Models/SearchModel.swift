import CoreLocation
import Foundation
import KiteCore

/// The user's search choices. Remembered between launches, except the day.
struct SearchOptions: Codable, Equatable {
    var start = StartPoint.currentLocation
    var maxDriveMinutes = 60.0
    var day = DayOption.today.id
    var slot = SessionSlot.afternoon
    /// The rider's own hours for the "Custom" slot (start hour, end hour exclusive). Optional so
    /// options saved before still decode.
    var customStart: Int?
    var customEnd: Int?

    var customHours: ClosedRange<Int> {
        let s = min(23, max(0, customStart ?? 17)), e = min(24, max(s + 1, customEnd ?? 20))
        return s...(e - 1)
    }
    /// Editable range for "My hours": from 5:00, until 22:00 at the latest.
    static let customStartRange = 5...21
    static let customEndRange = 6...22

    /// Sets the start hour of "My hours" (pushing the end on if needed) and selects that session.
    mutating func setCustomStart(_ hour: Int) {
        let s = min(Self.customStartRange.upperBound, max(Self.customStartRange.lowerBound, hour))
        customStart = s
        if (customEnd ?? 20) <= s { customEnd = s + 1 }
        slot = .custom
    }

    /// Sets the end hour (exclusive) of "My hours" (pulling the start back if needed) and selects that session.
    mutating func setCustomEnd(_ hour: Int) {
        let e = min(Self.customEndRange.upperBound, max(Self.customEndRange.lowerBound, hour))
        customEnd = e
        if (customStart ?? 17) >= e { customStart = e - 1 }
        slot = .custom
    }
    /// Flat or wavy water, good weather only (WHE-221). Optional so options saved before still
    /// decode; nil = either / any. The old chill-to-intense `intensity` key is ignored.
    var water: WaterPreference?
    var weather: WeatherPreference?
    var distanceMatters = true

    private static let key = "searchOptions"

    static func load() -> SearchOptions {
        guard let data = UserDefaults.standard.data(forKey: key),
              var options = try? JSONDecoder().decode(SearchOptions.self, from: data) else { return SearchOptions() }
        options.day = DayOption.today.id
        options.migrateRetiredSlot()
        return options
    }

    /// The app dropped the Evening session (WHE-216): a saved one becomes My hours 17–20.
    mutating func migrateRetiredSlot() {
        guard !SessionSlot.appChoices.contains(slot) else { return }
        customStart = 17
        customEnd = 20
        slot = .custom
    }

    func save() {
        if let data = try? JSONEncoder().encode(self) { UserDefaults.standard.set(data, forKey: Self.key) }
    }
}

struct DayOption: Identifiable, Hashable {
    /// "yyyy-MM-dd"
    let id: String
    let date: Date

    /// Gregorian whatever the device calendar: the id goes to the forecast API.
    static let formatter = DayString.formatter()

    static var today: DayOption { next(1)[0] }

    /// Forecasts are reliable for about a week.
    static func next(_ count: Int = 7) -> [DayOption] {
        let start = Calendar.current.startOfDay(for: Date())
        return (0..<count).map {
            let d = Calendar.current.date(byAdding: .day, value: $0, to: start)!
            return DayOption(id: formatter.string(from: d), date: d)
        }
    }

    /// The day an id stands for, also outside the coming week (a search made before midnight,
    /// an archived day): labels must name the day that was searched, not today.
    static func with(id: String) -> DayOption {
        if let d = formatter.date(from: id) { return DayOption(id: id, date: d) }
        return .today
    }

    /// True when `id` is before today (e.g. the app stayed open past midnight).
    static func isPast(_ id: String) -> Bool { id < today.id }

    var shortLabel: String {
        if Calendar.current.isDateInToday(date) { return String(localized: "Today") }
        if Calendar.current.isDateInTomorrow(date) { return String(localized: "Tomorrow", comment: "Day strip") }
        return date.formatted(.dateTime.weekday(.abbreviated))
    }

    var longLabel: String {
        "\(shortLabel), \(date.formatted(.dateTime.day().month(.abbreviated)))"
    }
}

extension SessionSlot {
    /// The sessions offered in the app. Evening stays in the engine and the CLI only.
    static let appChoices: [SessionSlot] = [.morning, .afternoon, .fullDay, .custom]

    var label: String {
        switch self {
        case .morning: String(localized: "Morning", comment: "Session slot, 9–13 h. Must differ from Tomorrow (Spanish: Temprano, not Mañana)")
        case .afternoon: String(localized: "Afternoon", comment: "Session slot")
        case .evening: String(localized: "Evening", comment: "Session slot")
        case .fullDay: String(localized: "Full day", comment: "Session slot")
        case .custom: String(localized: "My hours", comment: "Session slot")
        }
    }

    var symbol: String {
        switch self {
        case .morning: "sunrise.fill"
        case .afternoon: "sun.max.fill"
        case .evening: "sunset.fill"
        case .fullDay: "sun.horizon.fill"
        case .custom: "clock.fill"
        }
    }

    var hoursLabel: String { Self.label(hours) }

    static func label(_ hours: ClosedRange<Int>) -> String { "\(hours.lowerBound):00–\(hours.upperBound + 1):00" }
}

extension SearchOptions {
    /// The slot's hours, or the rider's own ones.
    var hours: ClosedRange<Int> { slot == .custom ? customHours : slot.hours }
    var hoursLabel: String { SessionSlot.label(hours) }
}

/// Max-drive choices: fine steps for short trips, coarser ones for road trips (up to 10 h).
enum DriveSteps {
    static let minutes: [Double] = [15, 30, 45, 60, 75, 90, 105, 120, 150, 180, 210, 240, 300, 360, 420, 480, 540, 600]

    /// Index of the step closest to `minutes`.
    static func index(of value: Double) -> Int {
        minutes.indices.min { abs(minutes[$0] - value) < abs(minutes[$1] - value) } ?? 3
    }

    /// "45 min", "1 h", "1 h 15", "10 h".
    static func label(_ value: Double) -> String {
        let m = Int(value.rounded())
        if m < 60 { return "\(m) min" }
        return m % 60 == 0 ? "\(m / 60) h" : "\(m / 60) h \(String(format: "%02d", m % 60))"
    }
}

@MainActor @Observable
final class SearchModel {
    /// Last successful result; stays on screen while a newer search runs, and is dropped when
    /// that search fails, so it can't be read as the answer for the new day or drive (WHE-164).
    private(set) var result: SearchResult?
    /// The start point `result` was searched from: the results text names it, not a start point
    /// picked since while the new search runs (WHE-282).
    private(set) var resultStart: StartPoint?
    /// Non-nil while a search is running.
    private(set) var progress: String?
    private(set) var error: String?
    /// The error is about the location (shown with a location icon).
    private(set) var errorIsLocation = false
    /// Bumped on every finished search (drives haptics).
    private(set) var generation = 0
    /// When `result` arrived.
    private(set) var finishedAt: Date?
    /// Ticket of the latest `run`. Pull-to-refresh and Retry run outside the view's search task,
    /// so an older run can finish after a newer one: only the latest may touch the screen (WHE-275).
    private var latestRun = 0

    private let location = LocationService()
    private let catalog: [Spot]
    /// When the catalogue in use was built (shown in About).
    let catalogDate: String?
    private var recommender: Recommender

    init() {
        let loaded = CatalogStore.current()
        catalog = loaded?.spots ?? []
        catalogDate = loaded?.generatedAt
        recommender = Self.makeRecommender(catalog: catalog, islands: loaded?.islands ?? [])
    }

    /// The app's recommender: forecasts through the Worker with the phone cache, Apple Maps ETAs.
    /// Shared with the background Go check (WHE-557).
    static func makeRecommender(catalog: [Spot], islands: [Island]) -> Recommender {
        // MapKitDriveTime caches ETAs in memory, so changing day, session or style
        // doesn't ask Apple Maps for every route again.
        let failover = AppConfig.forecastFailover
        var r = Recommender(
            spots: catalog,
            forecast: CachedForecastProvider(upstream: OpenMeteoProvider(failover: failover),
                                             directory: Self.forecastCacheDirectory),
            driveTime: MapKitDriveTime(),
            confidence: ConfidenceEstimator(failover: failover))
        r.islands = islands
        return r
    }

    /// The engine request for the rider's options (shared with the background Go check).
    static func request(_ options: SearchOptions, origin: Coordinate, day: String, windModel: WindModel) -> SearchRequest {
        var req = SearchRequest(
            origin: origin, maxDriveMinutes: options.maxDriveMinutes, day: day,
            slot: options.slot, intensity: nil, distanceMatters: options.distanceMatters)
        req.water = options.water ?? .either
        req.weather = options.weather ?? .any
        req.customHours = options.customHours
        req.windModel = windModel
        return req
    }

    /// Where the last search from the rider's location started: the background Go check uses
    /// it (it can't ask for the location). Stays on the phone.
    static var lastOrigin: Coordinate? {
        get {
            let a = UserDefaults.standard.array(forKey: "lastSearchOrigin") as? [Double]
            guard let a, a.count == 2 else { return nil }
            return Coordinate(latitude: a[0], longitude: a[1])
        }
        set {
            UserDefaults.standard.set(newValue.map { [$0.latitude, $0.longitude] }, forKey: "lastSearchOrigin")
        }
    }

    /// Tests: a recommender with stub providers instead of the network.
    init(recommender: Recommender, catalog: [Spot]) {
        self.catalog = catalog
        catalogDate = nil
        self.recommender = recommender
    }

    /// A fresh cache when testing the fallback, so cached forecasts can't hide it.
    private static var forecastCacheDirectory: URL {
        AppConfig.unreachableServerForTests == nil ? CachedForecastProvider.defaultDirectory
            : FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    }

    /// UI tests: -searchOrigin "lat,lon" replaces the device location. Debug builds only:
    /// launch arguments land in UserDefaults, and a release build must not take them.
    private static var testOrigin: Coordinate? {
        #if DEBUG
        guard let v = UserDefaults.standard.string(forKey: "searchOrigin")?.split(separator: ","), v.count == 2,
              let lat = Double(v[0]), let lon = Double(v[1]),
              (-90...90).contains(lat), (-180...180).contains(lon) else { return nil }
        return Coordinate(latitude: lat, longitude: lon)
        #else
        return nil
        #endif
    }

    /// UI tests can pin a past day with a windy forecast: -searchDay yyyy-MM-dd. Debug builds only.
    private static var testDay: String? {
        #if DEBUG
        UserDefaults.standard.string(forKey: "searchDay")
        #else
        nil
        #endif
    }

    /// The scoring profile `result` was graded with: the spot page's day strip grades the same way.
    private var resultProfile: RiderProfile?

    /// The days of a spot page's strip (WHE-310): the plan's forecast days from today, or from
    /// the searched day when it isn't among them (a past day pinned for tests).
    static func stripDays(searched: String, count: Int, today: String = DayOption.today.id) -> [String] {
        let start = searched < today ? DayOption.with(id: searched).date : Calendar.current.startOfDay(for: Date())
        return (0..<max(1, count)).compactMap {
            Calendar.current.date(byAdding: .day, value: $0, to: start).map(DayOption.formatter.string(from:))
        }
    }

    /// `rec`'s grade on each strip day, from the forecast the search already cached (WHE-310).
    /// Empty when `rec` isn't from the current result (an older copy kept on screen).
    func outlook(for rec: SpotRecommendation, days count: Int) async -> [SpotDayOutlook] {
        guard let result, let profile = resultProfile,
              let current = result.recommendations.first(where: { $0.spot.id == rec.spot.id }) else { return [] }
        let req = result.request
        let days = Self.stripDays(searched: req.day, count: count)
        guard days.contains(req.day) else { return [] }
        return await recommender.outlook(for: current, request: req, days: days, profile: profile,
                                         today: DayOption.today.id)
    }

    /// When nothing is good on the searched day: the next day (within `lookaheadDays`) that is.
    private(set) var nextWindow: (day: String, recommendation: SpotRecommendation)?

    /// The favourites that still exist (catalogue or own spot), in the rider's order. Starred
    /// spots that were deleted or left the catalogue drop out.
    func favoriteSpots(_ ids: [String], userSpots: [Spot]) -> [Spot] {
        let pool = Dictionary(UserSpotStore.merged(catalog: catalog, user: userSpots).map { ($0.id, $0) },
                              uniquingKeysWith: { a, _ in a })
        return ids.compactMap { pool[$0] }
    }

    /// Spots whose name, region or country matches `query`, from the whole catalogue plus the
    /// rider's own spots, wherever they are (WHE-555).
    func findSpots(_ query: String, userSpots: [Spot], proSpots: Bool = true) -> [Spot] {
        let available = proSpots ? catalog : catalog.filter { $0.tier != "pro" }
        return SpotSearch.matches(query, in: UserSpotStore.merged(catalog: available, user: userSpots),
                                  countryName: { Locale.current.localizedString(forRegionCode: $0) })
    }

    /// `lookaheadDays` 0 = no next-window search (a Pro feature). `favorites` set: only those
    /// spots, scored wherever they are (no drive limit, no distance penalty, no look-ahead).
    func run(_ options: SearchOptions, profile: RiderProfile, windModel: WindModel = .mix, userSpots: [Spot],
             proSpots: Bool = true,
             lookaheadDays: Int = 7, favorites: [String]? = nil) async {
        latestRun += 1
        let ticket = latestRun
        /// False once a newer run has started: this one's answer, error and spinner are stale.
        var isLatest: Bool { ticket == latestRun }
        // `Entitlements.proSpots` off: famous spots only (tier "pro" = secondary ones). On for every plan today.
        let available = proSpots ? catalog : catalog.filter { $0.tier != "pro" }
        recommender.spots = favorites.map { favoriteSpots($0, userSpots: userSpots) }
            ?? UserSpotStore.merged(catalog: available, user: userSpots)
        let lookaheadDays = favorites == nil ? lookaheadDays : 0
        if nextWindow.map({ $0.day <= (Self.testDay ?? options.day) }) ?? false { nextWindow = nil }
        error = nil
        errorIsLocation = false
        let start = options.start
        do {
            let origin: Coordinate
            if let c = start.coordinate {
                origin = c
            } else if let pinned = Self.testOrigin {
                origin = pinned
            } else {
                progress = String(localized: "Finding your location…")
                origin = try await location.currentCoordinate()
            }
            guard isLatest else { return }
            progress = String(localized: "Checking the wind at nearby spots…")
            var req = Self.request(options, origin: origin, day: Self.testDay ?? options.day, windModel: windModel)
            if favorites != nil {
                req.anyDistance = true
                req.distanceMatters = false
            }
            // Today: only the hours still reachable count (WHE-161).
            if req.day == DayOption.today.id { req.now = Date() }
            let result = try await recommender.search(req, profile: profile, today: DayOption.today.id)
            try Task.checkCancellation()
            if result.stats.forecastMissing > 0 {
                appLog.error("forecast missing for \(result.stats.forecastMissing) spots")
            }
            // Nothing worth the drive: look ahead (forecasts for the week are already cached).
            var next: (day: String, recommendation: SpotRecommendation)?
            if lookaheadDays > 0, (result.recommendations.first?.finalScore ?? 0) < ResultsSection.verdictMinimum {
                let later = DayOption.next(lookaheadDays).map(\.id).filter { $0 > req.day }
                next = await recommender.nextGoodWindow(for: req, days: later, profile: profile,
                                                        minimum: ResultsSection.verdictMinimum,
                                                        today: DayOption.today.id)
            }
            try Task.checkCancellation()
            guard isLatest else { return }
            if GoAlerts.isAvailable, favorites == nil, start.coordinate == nil { Self.lastOrigin = origin }
            self.result = result
            self.resultProfile = profile
            self.resultStart = start
            self.nextWindow = next
            finishedAt = Date()
            progress = nil
            generation += 1
        } catch is CancellationError {
            // Superseded by a newer search, or the view went away.
        } catch {
            if Task.isCancelled || !isLatest { return }   // e.g. URLError.cancelled from a superseded search
            appLog.error("search failed: \(String(describing: error), privacy: .public)")
            self.error = Vocab.error(error)
            // The old answer was for other settings (day, drive, session): leaving it under the
            // new ones would show, say, Saturday's Go as Sunday's. The error card stands alone.
            self.result = nil
            self.resultStart = nil
            self.nextWindow = nil
            finishedAt = nil
            errorIsLocation = error is LocationError || error is CLError
            progress = nil
        }
    }
}
