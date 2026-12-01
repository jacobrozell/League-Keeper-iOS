import Foundation
import SwiftData

/// ViewModel for the Tournaments view.
/// Manages tournament list display and navigation.
@MainActor
@Observable
final class TournamentsViewModel {
    private let context: ModelContext
    
    // MARK: - Published State
    
    var ongoingTournaments: [Tournament] = []
    var completedTournaments: [Tournament] = []
    var players: [Player] = []
    
    /// Tournament being edited (nil when sheet is dismissed).
    var editingTournament: Tournament?
    /// Tournament pending delete confirmation.
    var tournamentToDelete: Tournament?
    /// Completed tournament whose standings are shown in a sheet (nil when sheet dismissed).
    var completedTournamentForSheet: Tournament?
    var editName: String = ""
    var editWeeks: Int = AppConstants.League.defaultTotalWeeks
    var editRandomPerWeek: Int = AppConstants.League.defaultRandomAchievementsPerWeek
    var editStandingsBasedSeating: Bool = AppConstants.League.defaultStandingsBasedSeating
    var editRules: TournamentRules = AppConstants.TournamentRulesDefaults.simpleLeagueRules
    var editPreset: LeaguePreset = .simpleLeague
    var showEditSaveConfirmation = false
    var pendingEditWarningMessages: [String] = []
    private(set) var persistenceErrorMessage: String?
    
    // MARK: - Computed Properties
    
    var hasOngoingTournaments: Bool {
        !ongoingTournaments.isEmpty
    }
    
    var hasCompletedTournaments: Bool {
        !completedTournaments.isEmpty
    }
    
    var hasTournaments: Bool {
        hasOngoingTournaments || hasCompletedTournaments
    }
    
    // MARK: - Initialization
    
    init(context: ModelContext) {
        self.context = context
        refresh()
    }
    
    // MARK: - Actions
    
    /// Refreshes tournament data from SwiftData.
    func refresh() {
        // Fetch all tournaments
        let tournamentDescriptor = FetchDescriptor<Tournament>(
            sortBy: [SortDescriptor(\.startDate, order: .reverse)]
        )
        let allTournaments = (try? context.fetch(tournamentDescriptor)) ?? []
        
        // Split by status
        ongoingTournaments = allTournaments.filter { $0.status == .ongoing }
        completedTournaments = allTournaments.filter { $0.status == .completed }
        
        // Fetch all players for counts and winner lookup
        let playerDescriptor = FetchDescriptor<Player>(sortBy: [SortDescriptor(\.name)])
        players = (try? context.fetch(playerDescriptor)) ?? []
    }
    
    /// Returns the number of players who participated in a tournament.
    /// For ongoing tournaments, returns present player count.
    /// For completed tournaments, queries GameResults.
    func playerCount(for tournament: Tournament) -> Int {
        if tournament.status == .ongoing {
            return tournament.presentPlayerIds.count
        }
        
        // For completed tournaments, count unique players from GameResults
        let descriptor = FetchDescriptor<GameResult>()
        let allResults = (try? context.fetch(descriptor)) ?? []
        let results = allResults.filter { $0.tournamentId == tournament.id }
        let uniquePlayerIds = Set(results.map { $0.playerId })
        return uniquePlayerIds.count
    }

    /// Active achievement count for an ongoing tournament week.
    func activeAchievementCount(for tournament: Tournament) -> Int {
        tournament.activeAchievementIds.count
    }

    /// Player count for list display: present players when set, otherwise full roster.
    func rosterCount(for tournament: Tournament) -> Int {
        if tournament.status == .ongoing {
            let presentCount = tournament.presentPlayerIds.count
            return presentCount > 0 ? presentCount : players.count
        }
        return playerCount(for: tournament)
    }

    /// Short next step for the live-league card.
    func liveActionTitle(for tournament: Tournament) -> String {
        NightCopy.liveAction(
            presentCount: tournament.presentPlayerIds.count,
            tableCount: tournament.currentRoundPodsPlayerIds.count,
            scoringStarted: tournament.roundScoringStarted,
            confirmedCount: tournament.confirmedTableIndices.count
        )
    }

    /// Subtitle shown in the tournament list cell.
    func listSubtitle(for tournament: Tournament) -> String {
        switch tournament.status {
        case .ongoing:
            var segments: [String]
            if tournament.presentPlayerIds.isEmpty {
                segments = ["Continue Week \(tournament.currentWeek)"]
            } else {
                segments = ["Week \(tournament.currentWeek), Round \(tournament.currentRound)"]
            }
            let count = rosterCount(for: tournament)
            if count > 0 {
                segments.append("\(count) players")
            }
            return segments.joined(separator: " · ")
        case .completed:
            if let winner = winnerName(for: tournament) {
                return "Winner: \(winner) · \(tournament.totalWeeks) weeks"
            }
            return "\(tournament.totalWeeks) weeks · \(tournament.dateRangeString)"
        }
    }
    
    /// Returns the winner's name for a completed tournament.
    /// The winner is the player with the most total points in that tournament's GameResults.
    func winnerName(for tournament: Tournament) -> String? {
        guard tournament.status == .completed else { return nil }
        
        let descriptor = FetchDescriptor<GameResult>()
        let allResults = (try? context.fetch(descriptor)) ?? []
        let results = allResults.filter { $0.tournamentId == tournament.id }
        
        guard !results.isEmpty else { return nil }
        
        // Sum points per player
        var pointsByPlayer: [String: Int] = [:]
        for result in results {
            pointsByPlayer[result.playerId, default: 0] += result.totalPoints
        }
        
        // Find player with most points (deterministic tiebreak)
        guard let winner = StandingsRanking.winnerPlayer(from: pointsByPlayer, among: players) else {
            return nil
        }

        return winner.name
    }
    
    /// Presents the new tournament sheet (single-screen create, like React modal).
    var showNewTournamentSheet: Bool = false
    var newTournamentSheetViewModel: NewTournamentViewModel?
    
    /// Opens the new tournament sheet instead of pushing a screen.
    func createNewTournament() {
        let vm = NewTournamentViewModel(context: context)
        vm.isSheetMode = true
        newTournamentSheetViewModel = vm
        showNewTournamentSheet = true
    }
    
    /// Dismisses the new tournament sheet and refreshes the list.
    func dismissNewTournamentSheet() {
        showNewTournamentSheet = false
        newTournamentSheetViewModel = nil
        refresh()
    }
    
    /// Sets a tournament as the active tournament (for context when navigating).
    @discardableResult
    func setActiveTournament(_ tournament: Tournament) -> Bool {
        guard let state = LeagueEngine.fetchLeagueState(context: context) else { return false }
        state.activeTournamentId = tournament.id
        guard PersistenceSave.save(context: context, event: .tournament) else {
            persistenceErrorMessage = PersistenceError.saveFailed.toastMessage
            return false
        }
        return true
    }

    func clearPersistenceError() {
        persistenceErrorMessage = nil
    }
    
    /// Opens the edit sheet for the given tournament.
    func openEdit(_ tournament: Tournament) {
        editingTournament = tournament
        editName = tournament.name
        editWeeks = tournament.totalWeeks
        editRandomPerWeek = tournament.randomAchievementsPerWeek
        editStandingsBasedSeating = tournament.standingsBasedSeating
        editRules = tournament.rules
        editPreset = tournament.leaguePreset ?? (tournament.rules.includesDeckBudgetRules ? .budgetCommander : .simpleLeague)
    }
    
    /// Saves the current edit and dismisses the sheet.
    func requestSaveEdit() {
        guard let tournament = editingTournament else { return }
        let warnings = LeagueEngine.tournamentEditWarnings(
            for: tournament,
            totalWeeks: editWeeks,
            standingsBasedSeating: editStandingsBasedSeating,
            rules: editRules
        )
        if warnings.requiresConfirmation {
            pendingEditWarningMessages = warnings.messages
            showEditSaveConfirmation = true
        } else {
            saveEdit()
        }
    }

    @discardableResult
    func saveEdit() -> Bool {
        guard let tournament = editingTournament else { return false }
        guard LeagueEngine.updateTournament(
            context: context,
            id: tournament.id,
            name: editName,
            totalWeeks: editWeeks,
            randomPerWeek: editRandomPerWeek,
            standingsBasedSeating: editStandingsBasedSeating,
            rules: editRules
        ) else {
            persistenceErrorMessage = PersistenceError.saveFailed.toastMessage
            return false
        }
        showEditSaveConfirmation = false
        pendingEditWarningMessages = []
        editingTournament = nil
        refresh()
        return true
    }
    
    /// Requests delete confirmation for the given tournament.
    func requestDelete(_ tournament: Tournament) {
        tournamentToDelete = tournament
    }
    
    /// Confirms and performs the delete, then clears the pending tournament.
    func confirmDelete() {
        guard let tournament = tournamentToDelete else { return }
        guard LeagueEngine.deleteTournament(context: context, id: tournament.id) else {
            persistenceErrorMessage = PersistenceError.saveFailed.toastMessage
            return
        }
        tournamentToDelete = nil
        refresh()
    }
    
    /// Opens the standings sheet for a completed tournament (stays on list).
    func openCompletedStandings(_ tournament: Tournament) {
        setActiveTournament(tournament)
        completedTournamentForSheet = tournament
    }
    
    /// Dismisses the completed standings sheet.
    func closeCompletedStandingsSheet() {
        completedTournamentForSheet = nil
    }
}
