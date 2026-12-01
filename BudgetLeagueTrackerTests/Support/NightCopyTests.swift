import Testing
@testable import BudgetLeagueTracker

@Suite("Night copy")
struct NightCopyTests {
    @Test("Live action follows the night")
    func liveAction() {
        #expect(NightCopy.liveAction(presentCount: 0, tableCount: 0, scoringStarted: false, confirmedCount: 0) == "Mark attendance")
        #expect(NightCopy.liveAction(presentCount: 8, tableCount: 0, scoringStarted: false, confirmedCount: 0) == "Seat players")
        #expect(NightCopy.liveAction(presentCount: 8, tableCount: 2, scoringStarted: false, confirmedCount: 0) == "Start scoring")
        #expect(NightCopy.liveAction(presentCount: 8, tableCount: 2, scoringStarted: true, confirmedCount: 0) == "Score table 1")
        #expect(NightCopy.liveAction(presentCount: 8, tableCount: 2, scoringStarted: true, confirmedCount: 2) == "Finish round")
    }

    @Test("Saved table lists finish order")
    func tableSaved() {
        #expect(NightCopy.tableSaved(number: 2, namesInFinishOrder: ["Ada", "Bea"]) == "Table 2 saved · Ada, Bea")
    }
}
