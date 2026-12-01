import SwiftUI
import SwiftData

/// Tournaments view - displays list of ongoing and completed tournaments.
/// This is the main entry point of the app (renamed from Dashboard).
struct TournamentsView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var viewModel: TournamentsViewModel
    @Binding var navigationPath: [Tournament]
    @State private var toastMessage: String?
    
    var body: some View {
        Group {
            if viewModel.hasTournaments {
                tournamentsList
            } else {
                emptyState
            }
        }
        .navigationTitle("Leagues")
        .adaptiveContentWidth()
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    viewModel.createNewTournament()
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel("Add tournament")
                .accessibilityIdentifier("Add")
            }
        }
        .sheet(isPresented: $viewModel.showNewTournamentSheet, onDismiss: {
            viewModel.dismissNewTournamentSheet()
        }) {
            if let vm = viewModel.newTournamentSheetViewModel {
                NavigationStack {
                    NewTournamentView(viewModel: vm, isSheetMode: true, onCreated: {
                        viewModel.dismissNewTournamentSheet()
                    }, onCancel: {
                        viewModel.dismissNewTournamentSheet()
                    })
                }
                .presentationDetents([.large])
            }
        }
        .sheet(item: $viewModel.editingTournament, onDismiss: {
            viewModel.editingTournament = nil
        }) { tournament in
            EditTournamentView(viewModel: viewModel, tournament: tournament)
        }
        .sheet(item: $viewModel.completedTournamentForSheet, onDismiss: {
            viewModel.closeCompletedStandingsSheet()
        }) { tournament in
            completedStandingsSheet(tournament: tournament)
        }
        .alert("Delete Tournament", isPresented: Binding(
            get: { viewModel.tournamentToDelete != nil },
            set: { if !$0 { viewModel.tournamentToDelete = nil } }
        )) {
            Button("Cancel", role: .cancel) {
                viewModel.tournamentToDelete = nil
            }
            Button("Delete", role: .destructive) {
                viewModel.confirmDelete()
            }
        } message: {
            Text("Delete this tournament? This cannot be undone.")
        }
        .onAppear {
            viewModel.refresh()
        }
        .onPersistenceError(viewModel.persistenceErrorMessage, showToast: showToast, clearError: viewModel.clearPersistenceError)
        .toastOverlay(toastMessage)
    }

    private func showToast(_ message: String) {
        ToastPresentation.show(message, binding: $toastMessage)
    }
    
    // MARK: - Tournament List
    
    @ViewBuilder
    private var tournamentsList: some View {
        List {
            if let featured = viewModel.ongoingTournaments.first {
                Section {
                    NavigationLink(value: featured) {
                        LiveLeagueCard(
                            name: featured.name,
                            statusLine: NightCopy.weekRound(
                                week: featured.currentWeek,
                                round: featured.currentRound,
                                roundsPerWeek: AppConstants.League.roundsPerWeek
                            ),
                            actionTitle: viewModel.liveActionTitle(for: featured)
                        )
                    }
                    .buttonStyle(.plain)
                    .navigationLinkIndicatorVisibility(.hidden)
                    .listRowInsets(EdgeInsets(top: 12, leading: 16, bottom: 8, trailing: 16))
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    .accessibilityIdentifier("tournament-\(featured.name)")
                    .contextMenu {
                        Button {
                            viewModel.openEdit(featured)
                        } label: {
                            Label("Edit", systemImage: "pencil")
                        }
                        Button(role: .destructive) {
                            viewModel.requestDelete(featured)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
            }

            let otherOngoing = Array(viewModel.ongoingTournaments.dropFirst())
            if !otherOngoing.isEmpty {
                Section {
                    ForEach(otherOngoing, id: \.id) { tournament in
                        NavigationLink(value: tournament) {
                            TournamentCell(
                                tournament: tournament,
                                subtitle: viewModel.listSubtitle(for: tournament),
                                winnerName: nil
                            )
                        }
                        .brandedInsetListRow()
                        .accessibilityIdentifier("tournament-\(tournament.name)")
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button {
                                viewModel.openEdit(tournament)
                            } label: {
                                Label("Edit", systemImage: "pencil")
                            }
                            .tint(.accentColor)
                            
                            Button(role: .destructive) {
                                viewModel.requestDelete(tournament)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                        .contextMenu {
                            Button {
                                viewModel.openEdit(tournament)
                            } label: {
                                Label("Edit", systemImage: "pencil")
                            }
                            Button(role: .destructive) {
                                viewModel.requestDelete(tournament)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                } header: {
                    Text("Other leagues")
                        .accessibilityAddTraits(.isHeader)
                }
            }
            
            // Completed tournaments section (tap opens standings sheet, not push)
            if viewModel.hasCompletedTournaments {
                Section {
                    ForEach(viewModel.completedTournaments, id: \.id) { tournament in
                        Button {
                            viewModel.openCompletedStandings(tournament)
                        } label: {
                            TournamentCell(
                                tournament: tournament,
                                subtitle: viewModel.listSubtitle(for: tournament),
                                winnerName: viewModel.winnerName(for: tournament)
                            )
                        }
                        .buttonStyle(.plain)
                        .brandedInsetListRow()
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button {
                                viewModel.openEdit(tournament)
                            } label: {
                                Label("Edit", systemImage: "pencil")
                            }
                            .tint(.accentColor)
                            
                            Button(role: .destructive) {
                                viewModel.requestDelete(tournament)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                        .contextMenu {
                            Button {
                                viewModel.openEdit(tournament)
                            } label: {
                                Label("Edit", systemImage: "pencil")
                            }
                            Button(role: .destructive) {
                                viewModel.requestDelete(tournament)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                        .accessibilityIdentifier("completed-tournament-\(tournament.name)")
                    }
                } header: {
                    Text("Completed")
                        .accessibilityAddTraits(.isHeader)
                }
            }
        }
        .brandedListChrome()
    }
    
    @ViewBuilder
    private func completedStandingsSheet(tournament: Tournament) -> some View {
        TournamentStandingsView(viewModel: TournamentStandingsViewModel(context: modelContext))
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("See full detail") {
                        navigationPath.append(tournament)
                        viewModel.closeCompletedStandingsSheet()
                    }
                }
            }
    }
    
    // MARK: - Empty State
    
    @ViewBuilder
    private var emptyState: some View {
        VStack(spacing: 24) {
            Spacer()
            
            EmptyStateView(
                message: "No tournaments yet",
                hint: "Create a tournament to track weekly game nights, seating, and scores.",
                systemImage: "trophy"
            )
            
            Spacer()
            
            PrimaryActionButton(
                title: "Create Tournament",
                action: { viewModel.createNewTournament() },
                accessibilityLabel: "Create Tournament"
            )
            .accessibilityIdentifier("Create Tournament")
            .padding(.horizontal)
            .padding(.bottom, 32)
        }
        .adaptiveEmptyStateLayout()
    }
}

/// Home card for the league the host is running now.
private struct LiveLeagueCard: View {
    let name: String
    let statusLine: String
    let actionTitle: String

    @Environment(\.palette) private var palette

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(NightCopy.liveLeague)
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color(hex: palette.gold))
                .textCase(.uppercase)

            Text(name)
                .font(.system(.title2, design: .serif).weight(.semibold))
                .foregroundStyle(Color(hex: palette.ink))
                .fixedSize(horizontal: false, vertical: true)

            Text(statusLine)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text(actionTitle)
                .font(.headline)
                .foregroundStyle(Color(hex: palette.crestText))
                .frame(maxWidth: .infinity)
                .frame(minHeight: 52)
                .background(
                    Color(hex: palette.gold),
                    in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                )
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(hex: palette.surface), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(Color(hex: palette.line).opacity(0.5), lineWidth: 0.5)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(NightCopy.liveLeague), \(name), \(statusLine), \(actionTitle)")
    }
}

#Preview {
    NavigationStack {
        TournamentsView(viewModel: TournamentsViewModel(context: PreviewContainer.shared.mainContext), navigationPath: .constant([]))
    }
}
