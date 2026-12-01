import SwiftUI

/// Guided round flow: seat players, score one at a time, review, then finish the round.
struct RoundFlowView: View {
    @Bindable var viewModel: TournamentDetailViewModel
    var showsSeatPlayersCoachMark: Bool = false
    var onDismissSeatPlayersCoachMark: (() -> Void)? = nil
    var onShowToast: (String) -> Void
    var onTableSaved: (Int) -> Void
    var onRequestFinishRound: () -> Void
    var onRequestEditLastRound: () -> Void
    var onRequestReopenScoring: () -> Void
    var onRequestUndoLastTable: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @Environment(\.leagueWindowWidth) private var windowWidth

    private var usesSidebarLayout: Bool {
        AdaptiveLayout.usesTwoColumnLayout(
            horizontalSizeClass: horizontalSizeClass,
            verticalSizeClass: verticalSizeClass,
            containerWidth: windowWidth
        )
    }

    private var usesStackedSidebar: Bool {
        AdaptiveLayout.usesStackedSidebarLayout(
            dynamicType: dynamicTypeSize,
            horizontalSizeClass: horizontalSizeClass,
            verticalSizeClass: verticalSizeClass,
            containerWidth: windowWidth
        )
    }

    var body: some View {
        Group {
            if !viewModel.hasPresentPlayers {
                attendanceRequiredState
            } else {
                roundContent
            }
        }
    }

    // MARK: - States

    @ViewBuilder
    private var attendanceRequiredState: some View {
        VStack(spacing: 16) {
            Spacer()
            HintText(message: "Mark attendance before seating players.")
            Button {
                viewModel.goToAttendance()
            } label: {
                Text("Mark Attendance")
            }
            .buttonStyle(.borderedProminent)
            .accessibilityLabel("Mark attendance")
            Spacer()
        }
    }

    @ViewBuilder
    private var roundContent: some View {
        Group {
            if usesSidebarLayout {
                AdaptiveSidebarLayout {
                    if usesStackedSidebar {
                        roundSidebarPanels
                            .frame(maxWidth: .infinity, alignment: .leading)
                    } else {
                        ScrollView {
                            roundSidebarPanels
                        }
                        .scrollBounceBehavior(.basedOnSize)
                    }
                } main: {
                    roundPhaseMainContent
                }
                .padding(.horizontal, 16)
            } else {
                roundPhaseMainContent
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            roundStickyActionsBar
        }
    }

    @ViewBuilder
    private var roundPhaseMainContent: some View {
        VStack(spacing: 0) {
            if let issue = viewModel.tableLoadIssueMessage {
                HintText(message: issue)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
            }

            switch viewModel.roundPhase {
            case .seating, .seatingsReady:
                RoundSeatingView(
                    viewModel: viewModel,
                    showsSeatPlayersCoachMark: showsSeatPlayersCoachMark,
                    onDismissSeatPlayersCoachMark: onDismissSeatPlayersCoachMark,
                    usesSidebarLayout: usesSidebarLayout,
                    horizontalSizeClass: horizontalSizeClass,
                    includeSidebarSections: !usesSidebarLayout,
                    onMovePlayerFeedback: movePlayerWithFeedback
                )
            case .scoring:
                RoundScoringView(
                    viewModel: viewModel,
                    usesSidebarLayout: usesSidebarLayout,
                    includeBonusesInList: !usesSidebarLayout
                )
            case .review:
                RoundReviewView(
                    viewModel: viewModel,
                    usesSidebarLayout: usesSidebarLayout,
                    horizontalSizeClass: horizontalSizeClass,
                    includeSidebarSections: !usesSidebarLayout
                )
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    @ViewBuilder
    private var roundSidebarPanels: some View {
        VStack(alignment: .leading, spacing: 16) {
            RoundAchievementsPreviewPanel(viewModel: viewModel)

            if viewModel.roundPhase == .review, viewModel.hasWeeklyStandingsToShow {
                RoundWeeklyStandingsPreviewPanel(viewModel: viewModel)
            }

            if let hint = viewModel.tableLayoutHint {
                HintText(message: hint)
            }

            if viewModel.roundPhase == .scoring,
               viewModel.achievementsOnThisWeek,
               !viewModel.activeAchievements.isEmpty {
                RoundScoringBonusesPanel(viewModel: viewModel)
            }
        }
        .padding(.vertical, 8)
    }

    // MARK: - Sticky actions

    @ViewBuilder
    private var roundStickyActionsBar: some View {
        StickyBottomActionBar {
            HStack(alignment: .center, spacing: 12) {
                if hasFixActions {
                    fixMenu
                }
                primaryActionContent
            }
            .frame(maxWidth: .infinity)
        }
    }

    private var hasFixActions: Bool {
        switch viewModel.roundPhase {
        case .seatingsReady:
            return true
        case .scoring:
            return viewModel.canUndoLastTable
        case .review:
            return true
        case .seating:
            return false
        }
    }

    private var fixMenu: some View {
        Menu {
            if viewModel.roundPhase == .seatingsReady {
                Button("Reshuffle tables", action: reshuffleWithFeedback)
                    .accessibilityIdentifier("Reshuffle Tables")
                if viewModel.canUndoLastTable, !viewModel.tables.isEmpty {
                    Button("Undo last table", role: .destructive, action: onRequestUndoLastTable)
                        .accessibilityIdentifier("Undo Last Table")
                }
            }
            if viewModel.roundPhase == .scoring, viewModel.canUndoLastTable {
                Button("Undo last table", role: .destructive, action: onRequestUndoLastTable)
                    .accessibilityIdentifier("Undo Last Table")
            }
            if viewModel.roundPhase == .review {
                Button("Back to scoring", action: onRequestReopenScoring)
                if viewModel.canEdit {
                    Button("Edit scored round", action: onRequestEditLastRound)
                        .accessibilityIdentifier("Edit Last Round")
                }
            }
        } label: {
            Image(systemName: "wrench.and.screwdriver")
                .font(.body.weight(.semibold))
                .frame(width: 44, height: 52)
        }
        .accessibilityLabel(NightCopy.fix)
        .accessibilityIdentifier("Round Fix")
    }

    @ViewBuilder
    private var primaryActionContent: some View {
        switch viewModel.roundPhase {
        case .seating:
            PrimaryActionButton(
                title: NightCopy.seatPlayersTitle,
                action: seatPlayersWithFeedback,
                isDisabled: !viewModel.canSeatPlayers,
                accessibilityLabel: NightCopy.seatPlayersTitle,
                accessibilityIdentifier: NightCopy.seatPlayersID
            )

        case .seatingsReady:
            PrimaryActionButton(
                title: NightCopy.startScoringTitle,
                action: startScoringWithFeedback,
                accessibilityLabel: NightCopy.startScoringTitle,
                accessibilityIdentifier: NightCopy.startScoringID
            )

        case .scoring:
            if !viewModel.isTableConfirmed(viewModel.currentScoringTableIndex) {
                PrimaryActionButton(
                    title: NightCopy.doneWithTableTitle,
                    action: confirmCurrentTableWithFeedback,
                    accessibilityLabel: NightCopy.doneWithTableTitle,
                    accessibilityIdentifier: NightCopy.doneWithTableID
                )
            } else if let next = viewModel.tables.indices.first(where: { !viewModel.isTableConfirmed($0) }) {
                PrimaryActionButton(
                    title: NightCopy.nextTableTitle,
                    action: { viewModel.selectScoringTable(next) },
                    accessibilityLabel: NightCopy.nextTableTitle,
                    accessibilityIdentifier: NightCopy.nextTableID
                )
            }

        case .review:
            PrimaryActionButton(
                title: viewModel.nextRoundButtonTitle,
                action: onRequestFinishRound,
                isDisabled: !viewModel.canNextRound,
                accessibilityLabel: viewModel.nextRoundButtonTitle,
                accessibilityIdentifier: "Next Round"
            )
            .accessibilityHintIf(
                viewModel.canNextRound ? nil : "Score every table before finishing the round."
            )
        }
    }

    // MARK: - Actions

    private func seatPlayersWithFeedback() {
        viewModel.seatPlayers()
        onDismissSeatPlayersCoachMark?()
        AppHaptics.lightImpact()
        onShowToast("Tables ready for Round \(viewModel.currentRound) — review seatings, then start scoring")
    }

    private func reshuffleWithFeedback() {
        viewModel.reshuffleTables()
        AppHaptics.lightImpact()
        onShowToast("Tables reshuffled for Round \(viewModel.currentRound)")
    }

    private func startScoringWithFeedback() {
        viewModel.startScoring()
        AppHaptics.lightImpact()
        onShowToast("Score Table 1 — set finish order, then tap Done with This Table")
    }

    private func confirmCurrentTableWithFeedback() {
        let tableIndex = viewModel.currentScoringTableIndex
        viewModel.confirmTable(at: tableIndex)
        AppHaptics.success()
        onTableSaved(tableIndex)
    }

    private func movePlayerWithFeedback(toTable tableNumber: Int) {
        AppHaptics.lightImpact()
        onShowToast("Player moved to Table \(tableNumber)")
    }
}
