import Foundation
import KiteCore

/// The rider profile is entered once and reused for every search.
@MainActor @Observable
final class ProfileStore {
    private static let key = "riderProfile"
    private static let disclaimerKey = "disclaimerAccepted"
    private static let windModelKey = "windModel"

    /// The forecast the grade is built on (WHE-240). Pro only: `PlanStore.windModel` falls back
    /// to the mix on the free plan.
    var windModel: WindModel {
        didSet { UserDefaults.standard.set(windModel.rawValue, forKey: Self.windModelKey) }
    }

    /// The rider accepted that scores are estimates and they ride at their own risk.
    var disclaimerAccepted: Bool {
        didSet { UserDefaults.standard.set(disclaimerAccepted, forKey: Self.disclaimerKey) }
    }

    var profile: RiderProfile? {
        didSet {
            if let profile, let data = try? JSONEncoder().encode(profile) {
                UserDefaults.standard.set(data, forKey: Self.key)
            }
        }
    }

    init() {
        #if DEBUG
        // UI tests start from a fresh install state.
        if ProcessInfo.processInfo.arguments.contains("-resetProfile") {
            UserDefaults.standard.removeObject(forKey: Self.key)
            UserDefaults.standard.removeObject(forKey: "searchOptions")
            UserDefaults.standard.removeObject(forKey: Self.disclaimerKey)
            UserDefaults.standard.removeObject(forKey: Self.windModelKey)
            for key in ["goAlertsEnabled", "goAlertLedger", "lastSearchOrigin"] { UserDefaults.standard.removeObject(forKey: key) }
        }
        #endif
        disclaimerAccepted = UserDefaults.standard.bool(forKey: Self.disclaimerKey)
        windModel = UserDefaults.standard.string(forKey: Self.windModelKey).flatMap(WindModel.init) ?? .mix
        if let data = UserDefaults.standard.data(forKey: Self.key) {
            profile = try? JSONDecoder().decode(RiderProfile.self, from: data)
        }
    }
}
