import Foundation

/// Host-facing copy for the live league and the night's round.
enum NightCopy {
    static let seatPlayersTitle = "Seat players"
    static let seatPlayersID = "Seat Players"
    static let startScoringTitle = "Start scoring"
    static let startScoringID = "Start Scoring"
    static let doneWithTableTitle = "Done with this table"
    static let doneWithTableID = "Done with Table"
    static let nextTableTitle = "Next table"
    static let nextTableID = "Next Table"
    static let previousTableTitle = "Previous table"
    static let previousTableID = "Previous Table"
    static let undo = "Undo"
    static let fix = "Fix"
    static let liveLeague = "Live league"

    static func weekRound(week: Int, round: Int, roundsPerWeek: Int) -> String {
        "Week \(week) · Round \(round) of \(roundsPerWeek)"
    }

    static func tableProgress(index: Int, count: Int) -> String {
        "Table \(index) of \(count)"
    }

    static func tableSaved(number: Int, namesInFinishOrder: [String]) -> String {
        guard !namesInFinishOrder.isEmpty else { return "Table \(number) saved" }
        return "Table \(number) saved · \(namesInFinishOrder.joined(separator: ", "))"
    }

    /// Next action for the home card, from data already stored on the tournament.
    static func liveAction(
        presentCount: Int,
        tableCount: Int,
        scoringStarted: Bool,
        confirmedCount: Int
    ) -> String {
        if presentCount == 0 { return "Mark attendance" }
        if tableCount == 0 { return seatPlayersTitle }
        if !scoringStarted { return startScoringTitle }
        if confirmedCount < tableCount { return "Score table \(confirmedCount + 1)" }
        return "Finish round"
    }
}
