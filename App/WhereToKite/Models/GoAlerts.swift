import BackgroundTasks
import Foundation
import KiteCore
import UserNotifications

/// "A spot within your drive turns Go" alerts (WHE-557), free for everyone.
///
/// iOS wakes the app in the background now and then (app refresh); the app runs the rider's
/// last search for today (before the session) and tomorrow, and posts a local notification for
/// the best Go, once per day. No account, no push key, nothing about the rider leaves the phone:
/// the requests are the same forecast requests a search makes, served from the Worker's scan
/// cache. The rules live in KiteCore (`GoAlert`).
///
/// iOS decides when the check runs (typically a few times a day for an app in use, never after
/// the rider force-quits it), so an alert can come late or not at all: the app never promises
/// one.
///
/// Withdrawn from the app for now (Ben, 23 Dec 2026): nothing shows, runs or is stored while
/// `isAvailable` is false. To bring it back: set it to true, drop `retire()`, restore the
/// `.backgroundTask` and `scenePhase` hooks in WhereToKiteApp, and the UIBackgroundModes and
/// BGTaskSchedulerPermittedIdentifiers keys in project.yml and Info.plist.
@MainActor
enum GoAlerts {
    nonisolated static let isAvailable = false

    /// Cleans up phones that ran a test build with alerts on.
    static func retire() {
        guard !isAvailable else { return }
        BGTaskScheduler.shared.cancel(taskRequestWithIdentifier: taskId)
        for key in [enabledKey, ledgerKey, "lastSearchOrigin"] { UserDefaults.standard.removeObject(forKey: key) }
    }

    /// Also listed under BGTaskSchedulerPermittedIdentifiers in Info.plist.
    static let taskId = "com.benjcvd.wheretokite.go-check"
    private static let enabledKey = "goAlertsEnabled"
    private static let ledgerKey = "goAlertLedger"
    /// Earliest gap between two background checks (iOS usually waits longer).
    static let checkEvery: TimeInterval = 2 * 3600

    static var isEnabled: Bool {
        get { isAvailable && UserDefaults.standard.bool(forKey: enabledKey) }
        set {
            UserDefaults.standard.set(newValue, forKey: enabledKey)
            schedule()
        }
    }

    /// Asks iOS for the next background check (or cancels it when alerts are off).
    static func schedule() {
        guard isEnabled else {
            BGTaskScheduler.shared.cancel(taskRequestWithIdentifier: taskId)
            return
        }
        let request = BGAppRefreshTaskRequest(identifier: taskId)
        request.earliestBeginDate = Date(timeIntervalSinceNow: checkEvery)
        do { try BGTaskScheduler.shared.submit(request) } catch {
            // Simulator, or Background App Refresh off in Settings.
            appLog.error("go check not scheduled: \(error.localizedDescription, privacy: .public)")
        }
    }

    /// Asks for notification permission; false when the rider said no (now or before).
    static func requestPermission() async -> Bool {
        let center = UNUserNotificationCenter.current()
        switch await center.notificationSettings().authorizationStatus {
        case .authorized, .provisional, .ephemeral: return true
        case .denied: return false
        default: return (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
        }
    }

    static var notificationsDenied: Bool {
        get async { await UNUserNotificationCenter.current().notificationSettings().authorizationStatus == .denied }
    }

    /// One check: searches the days `GoAlert.days` picks and notifies the best Go of each day
    /// not announced yet. Returns what it announced. `force` skips the switch and the ledger
    /// (the debug button).
    @discardableResult
    static func check(now: Date = Date(), force: Bool = false) async -> [GoAlert.Summary] {
        guard isEnabled || force else { return [] }
        guard let data = UserDefaults.standard.data(forKey: "riderProfile"),
              let profile = try? JSONDecoder().decode(RiderProfile.self, from: data) else { return [] }
        let plan = PlanStore()
        let options = plan.clamp(SearchOptions.load())
        // A saved start point, else where the rider last searched from (no location in the background).
        guard let origin = options.start.coordinate ?? SearchModel.lastOrigin else { return [] }
        let loaded = CatalogStore.current()
        var recommender = SearchModel.makeRecommender(catalog: loaded?.spots ?? [], islands: loaded?.islands ?? [])
        recommender.spots = UserSpotStore.merged(catalog: loaded?.spots ?? [], user: UserSpotStore().spots)
        let windModel = plan.windModel(UserDefaults.standard.string(forKey: "windModel").flatMap(WindModel.init) ?? .mix)
        let scoring = plan.scoringProfile(profile)

        var ledger = force ? GoAlert.Ledger() : loadLedger()
        let today = DayOption.today.id
        let startHour = (options.slot == .custom ? options.customHours : options.slot.hours).lowerBound
        var sent: [GoAlert.Summary] = []
        for day in GoAlert.days(now: now, sessionStartHour: startHour) where ledger.shouldSend(day: day) {
            var req = SearchModel.request(options, origin: origin, day: day, windModel: windModel)
            if day == today { req.now = now }
            do {
                let result = try await recommender.search(req, profile: scoring, today: today)
                // An offline copy of an old forecast doesn't make a Go worth a notification.
                guard result.stats.staleSince == nil,
                      let rec = GoAlert.pick(result.recommendations),
                      let summary = GoAlert.summary(rec, day: day) else { continue }
                try await post(summary, today: day == today)
                ledger.record(day: day, spotId: summary.spotId, today: today)
                sent.append(summary)
            } catch {
                appLog.error("go check failed for \(day, privacy: .public): \(String(describing: error), privacy: .public)")
            }
        }
        if !force { saveLedger(ledger) }
        return sent
    }

    /// The notification: "Go tomorrow at Castelldefels" / "17–21 kn from 14:00 to 16:00 on your 9 m, 45 min away."
    static func content(_ s: GoAlert.Summary, today: Bool) -> (title: String, body: String) {
        let title = today ? String(localized: "Go today at \(s.spotName)")
                          : String(localized: "Go tomorrow at \(s.spotName)")
        let wind = s.minKn == s.maxKn ? "\(s.minKn)" : "\(s.minKn)–\(s.maxKn)"
        let drive = DriveSteps.label(Double(s.driveMinutes))
        let body: String
        if let kite = s.kiteSize {
            let size = kite.formatted(.number.precision(.fractionLength(0...1)))
            body = String(localized: "\(wind) kn from \(s.windowStart):00 to \(s.windowEnd):00 on your \(size) m, \(drive) away.")
        } else {
            body = String(localized: "\(wind) kn from \(s.windowStart):00 to \(s.windowEnd):00, \(drive) away.")
        }
        return (title, body)
    }

    private static func post(_ s: GoAlert.Summary, today: Bool) async throws {
        let text = content(s, today: today)
        let content = UNMutableNotificationContent()
        content.title = text.title
        content.body = text.body
        content.sound = .default
        content.threadIdentifier = "go-alerts"
        content.userInfo = ["spot": s.spotId, "day": s.day]
        let request = UNNotificationRequest(identifier: "go-\(s.day)", content: content, trigger: nil)
        try await UNUserNotificationCenter.current().add(request)
    }

    private static func loadLedger() -> GoAlert.Ledger {
        UserDefaults.standard.data(forKey: ledgerKey).flatMap { try? JSONDecoder().decode(GoAlert.Ledger.self, from: $0) }
            ?? GoAlert.Ledger()
    }

    private static func saveLedger(_ ledger: GoAlert.Ledger) {
        UserDefaults.standard.set(try? JSONEncoder().encode(ledger), forKey: ledgerKey)
    }
}
