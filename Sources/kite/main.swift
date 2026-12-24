import Foundation
import KiteCore

// v0 prototype: rank kite spots for a day from the command line.
//
//   swift run kite --weight 75 --kites 9,12 --level intermediate   (saves profile once)
//   swift run kite --day tomorrow --slot afternoon --drive 90 --style chill
//
// Options:
//   --from LAT,LON        search origin (default: Barcelona centre)
//   --drive MIN           max drive time in minutes, 1…600 (default 60)
//   --day D               today | tomorrow | +N | yyyy-MM-dd (default today)
//   --slot S              morning | afternoon | full (default full)
//   --style X             chill | intense | all | 0…1 (default all)
//   --water W             flat | wavy | either (default either)
//   --weather W           fair | any (default any)
//   --model M             mix | meteoFrance | ecmwf | gfs: the grade's wind (default mix, WHE-240)
//   --distance-matters    penalise far spots (default off)
//   --weight KG --kites 9,12 --level L   update the saved rider profile
//   --offshore side-shore|side-offshore  rider's offshore choice, capped by level (a new
//                         --level without it resets to the level's default)
//   --spots FILE          spot catalogue (default Data/spots.json)
//   --straight-line       skip Apple Maps, estimate all drive times (shown as ~)
//   --now HH:MM           clock time of the search on --day (default: the real clock, for
//                         today only): hours you can't reach by then + drive score 0
//   --hourly N            print the hourly breakdown for the top N spots
//   --all                 also list spots scoring 0, and every excluded spot
//   --check-catalog NEW --against OLD   CI gate: exit 1 if NEW drops over 10% of OLD's spots, a ban on a
//                         spot it keeps, or a country (the same rule as the app's download check)
//   --replay FILE         past forecasts instead of Open-Meteo: {"yyyy-MM-dd": {spot id: DayForecast}}
//                         (tools/backtest/replay.py writes it). Ranks every day in the file, or
//                         --day; no model-agreement check; prints one JSON line per day.
//
// Without --straight-line, only the top ~35 spots get a real Apple Maps ETA; the others
// keep a straight-line estimate, shown as "~".

func fail(_ msg: String) -> Never {
    FileHandle.standardError.write(Data("error: \(msg)\n".utf8))
    exit(1)
}
func fail<T>(_ msg: String) -> T { fail(msg) as Never }

var args: [String: String] = [:]
var flags = Set<String>()
var it = CommandLine.arguments.dropFirst().makeIterator()
while let a = it.next() {
    guard a.hasPrefix("--") else { fail("unexpected argument \(a)") }
    let key = String(a.dropFirst(2))
    if ["distance-matters", "straight-line", "all"].contains(key) { flags.insert(key); continue }
    guard let v = it.next() else { fail("missing value for \(a)") }
    args[key] = v
}

// MARK: Catalogue gate (CI, before committing a rebuilt Data/spots.json)

if let new = args["check-catalog"] {
    guard let old = args["against"] else { fail("--check-catalog needs --against OLD") }
    let candidate = (try? SpotCatalog.load(from: URL(fileURLWithPath: new))) ?? fail("can't read \(new)")
    let reference = (try? SpotCatalog.load(from: URL(fileURLWithPath: old))) ?? fail("can't read \(old)")
    let problems = CatalogGate.problems(candidate, reference: reference)
    print("catalogue: \(reference.spots.count) -> \(candidate.spots.count) spots")
    if problems.isEmpty { print("catalogue gate: OK"); exit(0) }
    problems.forEach { print("catalogue gate: \($0)") }
    exit(1)
}

// MARK: Profile (persisted like the app's saved user info)

let profileURL = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".wheretokite/profile.json")
var profile = (try? JSONDecoder().decode(RiderProfile.self, from: Data(contentsOf: profileURL)))
if args["weight"] != nil || args["kites"] != nil || args["level"] != nil || args["offshore"] != nil {
    var p = profile ?? RiderProfile(weightKg: 75, kites: [9, 12], level: .intermediate)
    if let w = args["weight"] { p.weightKg = Double(w) ?? fail("bad --weight") }
    if let k = args["kites"] { p.kites = k.split(separator: ",").map { Double($0) ?? fail("bad --kites") } }
    if let l = args["level"] {
        p.level = Level(rawValue: l) ?? fail("level: beginner|intermediate|advanced")
        p.offshoreChoice = nil
    }
    if let o = args["offshore"] {
        p.offshoreTolerance = o == "side-shore" ? .sideShoreOnly : o == "side-offshore" ? .sideOffshore
            : fail("offshore: side-shore|side-offshore")
    }
    try? FileManager.default.createDirectory(at: profileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
    try JSONEncoder().encode(p).write(to: profileURL)
    profile = p
}
guard let profile else { fail("no saved profile yet: pass --weight KG --kites 9,12 --level intermediate") }

// MARK: Request

let dayFormatter = DayString.formatter()
let today = dayFormatter.string(from: Date())
func resolveDay(_ s: String) -> String {
    let offset: Int? = switch s {
    case "today": 0
    case "tomorrow": 1
    default: s.hasPrefix("+") ? Int(s.dropFirst()) : nil
    }
    if let offset { return dayFormatter.string(from: Date().addingTimeInterval(Double(offset) * 86400)) }
    guard dayFormatter.date(from: s) != nil else { fail("bad --day \(s)") }
    return s
}

let origin: Coordinate = {
    guard let f = args["from"] else { return Coordinate(latitude: 41.3874, longitude: 2.1686) }
    let p = f.split(separator: ",").compactMap { Double($0) }
    guard p.count == 2 else { fail("--from LAT,LON") }
    return Coordinate(latitude: p[0], longitude: p[1])
}()

let slot: SessionSlot = switch args["slot"] ?? "full" {
case "morning": .morning
case "afternoon": .afternoon
case "evening": .evening
case "full", "fullday": .fullDay
case "custom": .custom
default: fail("slot: morning|afternoon|evening|full|custom (with --hours 17-20)")
}

let intensity: Double? = switch args["style"] ?? "all" {
case "all": nil
case "chill": 0
case "intense": 1
case let s: Double(s).map { min(1, max(0, $0)) } ?? fail("style: chill|intense|all|0…1")
}

var request = SearchRequest(
    origin: origin,
    maxDriveMinutes: Double(args["drive"] ?? "60").flatMap { (1...600).contains($0) ? $0 : nil }
        ?? fail("--drive: 1…600 minutes"),
    day: resolveDay(args["day"] ?? "today"),
    slot: slot,
    intensity: intensity,
    distanceMatters: flags.contains("distance-matters"))
request.water = WaterPreference(rawValue: args["water"] ?? "either") ?? fail("water: flat|wavy|either")
request.weather = WeatherPreference(rawValue: args["weather"] ?? "any") ?? fail("weather: fair|any")
request.windModel = WindModel(rawValue: args["model"] ?? "mix") ?? fail("model: mix|meteoFrance|ecmwf|gfs")
if let h = args["hours"] {
    let p = h.split(separator: "-").compactMap { Int($0) }
    guard p.count == 2, (0...23).contains(p[0]), p[0] < p[1], p[1] <= 24 else { fail("--hours: e.g. 17-20") }
    request.customHours = p[0]...(p[1] - 1)
}
// Today's search only scores the hours the rider can still reach (WHE-161).
if let t = args["now"] {
    let p = t.split(separator: ":").compactMap { Int($0) }
    guard p.count == 2, (0...23).contains(p[0]), (0...59).contains(p[1]),
          let midnight = dayFormatter.date(from: request.day) else { fail("--now: e.g. 17:52") }
    request.now = midnight.addingTimeInterval(Double(p[0] * 3600 + p[1] * 60))
} else if request.day == today {
    request.now = Date()
}

let spotsURL = URL(fileURLWithPath: args["spots"] ?? "Data/spots.json")
let catalog: SpotCatalog
do { catalog = try SpotCatalog.load(from: spotsURL) } catch { fail("can't load spots from \(spotsURL.path): \(error)") }

// --server https://…workers.dev: through the WhereToKite server (shared cache), as the app does.
let server = args["server"].flatMap(URL.init(string:)).map(ForecastServer.wheretokite) ?? .openMeteo
let driveTime: DriveTimeProvider = flags.contains("straight-line") ? StraightLineDriveTime() : MapKitDriveTime()

/// Past forecasts from a file, for replaying days (WHE-63).
struct ReplayForecast: ForecastProvider {
    let byDay: [String: [String: DayForecast]]
    func forecasts(for spots: [Spot], day: String) async throws -> [String: DayForecast] {
        let wanted = Set(spots.map(\.id))
        return (byDay[day] ?? [:]).filter { wanted.contains($0.key) }
    }
}

if let path = args["replay"] {
    let byDay: [String: [String: DayForecast]]
    do { byDay = try JSONDecoder().decode([String: [String: DayForecast]].self, from: Data(contentsOf: URL(fileURLWithPath: path))) }
    catch { fail("can't read --replay \(path): \(error)") }
    var replay = Recommender(spots: catalog.spots, forecast: ReplayForecast(byDay: byDay), driveTime: driveTime,
                             confidence: nil)
    replay.islands = catalog.islands ?? []
    let days = args["day"].map { [resolveDay($0)] } ?? byDay.keys.sorted()
    for day in days {
        var r = request
        r.day = day
        r.now = nil   // past days: no clock
        let res = try await replay.search(r, profile: profile, today: day)
        let ranked: [[String: Any]] = res.recommendations.map { rec in
            var o: [String: Any] = ["id": rec.spot.id, "score": rec.finalScore, "wind": rec.windScore,
                                    "drive": Int(rec.driveMinutes.rounded())]
            if let w = rec.window { o["window"] = [w.start, w.end] }
            return o
        }
        let line = try JSONSerialization.data(withJSONObject: ["day": day, "ranked": ranked], options: [.sortedKeys])
        print(String(decoding: line, as: UTF8.self))
    }
    exit(0)
}

var recommender = Recommender(
    spots: catalog.spots,
    forecast: CachedForecastProvider(upstream: OpenMeteoProvider(server: server)),
    driveTime: driveTime,
    confidence: ConfidenceEstimator(server: server))
recommender.islands = catalog.islands ?? []

// MARK: Run

let started = Date()
let result = try await recommender.search(request, profile: profile, today: today)
let elapsed = Date().timeIntervalSince(started)

let styleText = (intensity.map { $0 == 0 ? "chill" : $0 == 1 ? "intense" : String(format: "%.1f", $0) } ?? "all types")
    + " · water \(request.water.rawValue) · weather \(request.weather.rawValue)"
    + (request.windModel == .mix ? "" : " · wind from \(request.windModel.rawValue)")
let kitesText = profile.kites.map { String(format: "%g", $0) }.joined(separator: "/")
print("""

WhereToKite · \(request.day) \(slot.rawValue) · ≤\(Int(request.maxDriveMinutes)) min drive\(request.distanceMatters ? " (distance matters)" : "")
Rider: \(Int(profile.weightKg)) kg · kites \(kitesText) m · \(profile.level.rawValue) (\(profile.offshoreTolerance == .sideOffshore ? "side-offshore to \(Int(ScoringRules().sideOffshoreLimitDeg(profile.level) ?? 0))°" : "side-shore only")) · \(styleText)
Kite ranges: \(Scorer(profile: profile, intensity: intensity).kiteRanges.map { String(format: "%g m %.0f–%.0f kn", $0.size, $0.minKn, $0.maxKn) }.joined(separator: " · "))
""")
if let c = result.confidence { print("Forecast at \(result.recommendations[0].spot.name): \(c.summary)") }
let s = result.stats
print(String(format: "(%d spots ranked in %.1fs · %d in reach · %d forecast · %d/%d real ETAs)\n",
             result.recommendations.count, elapsed, s.inReach, s.forecastSpots, s.etaReceived, s.etaRequested))

let shown = result.recommendations.filter { flags.contains("all") || $0.finalScore > 0 }
if result.sessionOver { print("This session is over: no spot can be reached before it ends. Try tomorrow.") }
else if shown.isEmpty { print("No kiteable spot found. Use --all to see why each spot fails.") }
for (i, r) in shown.enumerated() {
    let name = r.spot.name.count > 32 ? String(r.spot.name.prefix(31)) + "…" : r.spot.name
    let models = r.chance.map { c in
        " · \(c.summary)" + (r.scoreBeforeChance.map { " (grade \($0) → \(r.finalScore))" } ?? "")
    } ?? ""
    let tide = !r.tideUnchecked ? "" : " · tide not checked"
        + (r.scoreBeforeTide.map { " (grade \($0) → \(ScoringRules().uncheckedTideMaxScore))" } ?? "")
    print(String(format: "%2d. %3d %@ %@  %@", i + 1, r.finalScore,
                 r.kiteVerdict.rawValue.padding(toLength: 11, withPad: " ", startingAt: 0),
                 name.padding(toLength: 32, withPad: " ", startingAt: 0),
                 r.reason + tide + (r.stormFrom.map { String(format: " · ⚡ storm from %02d:00", $0) } ?? "") + models))
}

let hourlyCount = Int(args["hourly"] ?? "0") ?? 0
for r in shown.prefix(hourlyCount) {
    let facing = r.spot.allSides.isEmpty ? "orientation unknown" : r.spot.allSides.map {
        String(format: "%@faces %.0f° %@", $0.name.map { "\($0) " } ?? "beach ", $0.seaFacingDeg, Geo.compassName($0.seaFacingDeg))
    }.joined(separator: ", ")
    print("\n\(r.spot.name) — \(facing)")
    if let source = r.forecastSource { print("Forecast models: \(source)") }
    for h in r.hours {
        let angle = h.relativeAngle.map { String(format: "%3.0f°", $0) } ?? "  ?"
        let kite = h.kite.map { String(format: "%4g m", $0.size) } ?? "    -"
        print(String(format: "  %02d:00  %4.1f kn  g%4.1f  from %3.0f° %-3@  rel %@  %@  %3.0f  %@",
                     h.wind.hour, h.wind.speedKn, h.wind.gustKn, h.wind.directionDeg,
                     Geo.compassName(h.wind.directionDeg), angle, kite, h.score * 100,
                     ((h.side.map { [$0] } ?? []) + h.flags).joined(separator: ", "))
              + (h.wind.waveHeightM.map { String(format: "  waves %.1f m", $0) } ?? "")
              + (h.wind.weatherCode.map { "  wmo \($0)" } ?? "")
              + (h.wind.modelDirectionArcDeg.map {
                  String(format: "  models %@–%@", Geo.compassName($0.from), Geo.compassName($0.to))
              } ?? ""))
    }
}

if !result.excluded.isEmpty {
    let limit = flags.contains("all") ? result.excluded.count : 20
    let more = result.excluded.count > limit ? ", … \(result.excluded.count - limit) more (--all)" : ""
    print("\nExcluded: " + result.excluded.prefix(limit).map { "\($0.0.name) (\($0.1))" }.joined(separator: ", ") + more)
}
print("\nSpot data \(catalog.attribution ?? "") · Weather data by Open-Meteo.com")
