import Foundation

/// "A spot within your drive turns Go" alerts (WHE-557), worked out on the phone.
///
/// The app checks in the background (iOS app refresh) with the rider's own search: start
/// point, drive, session, profile. Nothing about the rider leaves the phone, there's no account
/// and no push key, and the forecasts come through the Worker's scan cache, so a check costs
/// no extra Open-Meteo calls. This type holds the rules, so they're testable here.
public enum GoAlert {
    /// The days a check looks at: today while the session hasn't started yet (there's still
    /// time to drive there), and tomorrow (the evening check is the useful one).
    /// `sessionStartHour` is the first hour of the rider's session, in local time.
    public static func days(now: Date, sessionStartHour: Int, calendar: Calendar = .current) -> [String] {
        let f = DayString.formatter(timeZone: calendar.timeZone)
        let hour = calendar.component(.hour, from: now)
        var out: [String] = []
        if hour < sessionStartHour { out.append(f.string(from: now)) }
        if let tomorrow = calendar.date(byAdding: .day, value: 1, to: now) { out.append(f.string(from: tomorrow)) }
        return out
    }

    /// The spot to announce: the best-ranked Go. A grade capped because the models couldn't be
    /// compared, or the tide is unknown, is never a Go, so the alert keeps the results' promise
    /// (WHE-271, WHE-570).
    public static func pick(_ recommendations: [SpotRecommendation]) -> SpotRecommendation? {
        recommendations.first { $0.kiteVerdict == .go && !$0.chanceUnchecked && !$0.tideUnchecked && $0.window != nil }
    }

    /// What the notification says, from the picked spot.
    public struct Summary: Equatable, Sendable {
        public var spotId: String
        public var spotName: String
        public var day: String
        /// Best window, local hours [start, end).
        public var windowStart: Int
        public var windowEnd: Int
        /// Mean wind over the window's hours, lowest and highest hour (knots, rounded).
        public var minKn: Int
        public var maxKn: Int
        /// The rider's kite the window is best for (the one picked most often), nil if none.
        public var kiteSize: Double?
        public var driveMinutes: Int

        public init(spotId: String, spotName: String, day: String, windowStart: Int, windowEnd: Int,
                    minKn: Int, maxKn: Int, kiteSize: Double?, driveMinutes: Int) {
            self.spotId = spotId
            self.spotName = spotName
            self.day = day
            self.windowStart = windowStart
            self.windowEnd = windowEnd
            self.minKn = minKn
            self.maxKn = maxKn
            self.kiteSize = kiteSize
            self.driveMinutes = driveMinutes
        }
    }

    public static func summary(_ rec: SpotRecommendation, day: String) -> Summary? {
        guard let w = rec.window else { return nil }
        let hours = rec.hours.filter { $0.wind.hour >= w.start && $0.wind.hour < w.end }
        guard !hours.isEmpty else { return nil }
        let speeds = hours.map(\.wind.speedKn)
        let sizes = hours.compactMap { $0.kite?.size }
        let kite = Dictionary(grouping: sizes, by: { $0 })
            .max { a, b in a.value.count != b.value.count ? a.value.count < b.value.count : a.key > b.key }?.key
        return Summary(spotId: rec.spot.id, spotName: rec.spot.name, day: day,
                       windowStart: w.start, windowEnd: w.end,
                       minKn: Int(speeds.min()!.rounded()), maxKn: Int(speeds.max()!.rounded()),
                       kiteSize: kite, driveMinutes: Int(rec.driveMinutes.rounded()))
    }

    /// Days already announced, so a rider gets at most one alert per day, whatever the number
    /// of checks iOS runs. Stored on the phone.
    public struct Ledger: Codable, Equatable, Sendable {
        /// Day ("yyyy-MM-dd") → spot id announced.
        public var sent: [String: String] = [:]

        public init(sent: [String: String] = [:]) { self.sent = sent }

        public func shouldSend(day: String) -> Bool { sent[day] == nil }

        /// Records an alert and forgets days before `today`.
        public mutating func record(day: String, spotId: String, today: String) {
            sent[day] = spotId
            sent = sent.filter { $0.key >= today }
        }
    }
}
