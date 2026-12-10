import Foundation
import KiteCore

/// Spots the rider starred (WHE-306): catalogue or own spots, by id, newest last. Stored on the
/// device only (UserDefaults), never sent anywhere.
@MainActor @Observable
final class FavoriteStore {
    private(set) var ids: [String]

    private let defaults: UserDefaults
    static let key = "favoriteSpots"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-resetProfile") { defaults.removeObject(forKey: Self.key) }
        #endif
        ids = defaults.stringArray(forKey: Self.key) ?? []
    }

    func contains(_ id: String) -> Bool { ids.contains(id) }

    func toggle(_ id: String) {
        if let i = ids.firstIndex(of: id) { ids.remove(at: i) } else { ids.append(id) }
        defaults.set(ids, forKey: Self.key)
    }

    func remove(_ id: String) {
        guard contains(id) else { return }
        toggle(id)
    }
}
