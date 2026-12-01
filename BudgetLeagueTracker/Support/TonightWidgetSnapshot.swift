import Foundation
import WidgetKit

/// Home-screen snapshot of the live league. Shared by the app and the Tonight widget.
struct TonightWidgetSnapshot: Codable, Equatable {
    var leagueName: String
    var statusLine: String
    var actionTitle: String
    var updatedAt: Date

    var hasLeague: Bool { !leagueName.isEmpty }

    static let empty = TonightWidgetSnapshot(
        leagueName: "",
        statusLine: "No league tonight",
        actionTitle: "Open League Keeper",
        updatedAt: .distantPast
    )

    static let placeholder = TonightWidgetSnapshot(
        leagueName: "Weekly Game Night",
        statusLine: "Week 2 · Round 1 of 3",
        actionTitle: "Score table 2",
        updatedAt: .distantPast
    )
}

enum TonightWidgetSnapshotStore {
    static let appGroupID = "group.com.jacobrozell.leaguekeeper"
    static let kind = "TonightWidget"
    static let defaultsKey = "tonightWidgetSnapshot"

    static func save(
        _ snapshot: TonightWidgetSnapshot,
        defaults: UserDefaults? = nil,
        reload: Bool = true
    ) {
        let store = defaults ?? UserDefaults(suiteName: appGroupID) ?? .standard
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(snapshot) else { return }
        store.set(data, forKey: defaultsKey)
        if reload {
            WidgetCenter.shared.reloadTimelines(ofKind: kind)
        }
    }

    static func load(defaults: UserDefaults? = nil) -> TonightWidgetSnapshot? {
        let store = defaults ?? UserDefaults(suiteName: appGroupID) ?? .standard
        guard let data = store.data(forKey: defaultsKey) else { return nil }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try? decoder.decode(TonightWidgetSnapshot.self, from: data)
    }
}
