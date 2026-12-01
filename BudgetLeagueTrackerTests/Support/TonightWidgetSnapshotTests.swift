import Foundation
import Testing
@testable import BudgetLeagueTracker

struct TonightWidgetSnapshotTests {
    @Test("snapshot round-trips through user defaults")
    func roundTrip() {
        let defaults = UserDefaults(suiteName: "TonightWidgetSnapshotTests")!
        defaults.removePersistentDomain(forName: "TonightWidgetSnapshotTests")
        TonightWidgetSnapshotStore.save(.placeholder, defaults: defaults, reload: false)
        let loaded = TonightWidgetSnapshotStore.load(defaults: defaults)
        #expect(loaded?.leagueName == TonightWidgetSnapshot.placeholder.leagueName)
        #expect(loaded?.statusLine == "Week 2 · Round 1 of 3")
        #expect(loaded?.actionTitle == "Score table 2")
        #expect(loaded?.hasLeague == true)
    }

    @Test("empty snapshot has no live league")
    func emptyHasNoLeague() {
        #expect(!TonightWidgetSnapshot.empty.hasLeague)
        #expect(
            NightCopy.liveAction(
                presentCount: 4,
                tableCount: 2,
                scoringStarted: true,
                confirmedCount: 1
            ) == "Score table 2"
        )
    }
}
