import Foundation

/// Writes the live league into the Tonight widget snapshot.
enum TonightWidgetPublisher {
    static func publish(tournaments: [Tournament]) {
        let live = tournaments.first { $0.status == .ongoing }
        let snapshot: TonightWidgetSnapshot
        if let live {
            snapshot = TonightWidgetSnapshot(
                leagueName: live.name,
                statusLine: NightCopy.weekRound(
                    week: live.currentWeek,
                    round: live.currentRound,
                    roundsPerWeek: AppConstants.League.roundsPerWeek
                ),
                actionTitle: NightCopy.liveAction(
                    presentCount: live.presentPlayerIds.count,
                    tableCount: live.currentRoundPodsPlayerIds.count,
                    scoringStarted: live.roundScoringStarted,
                    confirmedCount: live.confirmedTableIndices.count
                ),
                updatedAt: Date()
            )
        } else {
            snapshot = TonightWidgetSnapshot(
                leagueName: TonightWidgetSnapshot.empty.leagueName,
                statusLine: TonightWidgetSnapshot.empty.statusLine,
                actionTitle: TonightWidgetSnapshot.empty.actionTitle,
                updatedAt: Date()
            )
        }
        TonightWidgetSnapshotStore.save(snapshot)
    }
}
