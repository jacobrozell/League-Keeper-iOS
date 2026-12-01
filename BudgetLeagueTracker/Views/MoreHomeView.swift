import SwiftUI

/// Destinations that used to be their own tabs.
enum MoreDestination: Hashable {
    case players
    case achievements
    case stats
    case settings
}

/// Library for roster, bonuses, season numbers, and settings.
struct MoreHomeView: View {
    @Environment(\.palette) private var palette

    var body: some View {
        List {
            Section {
                moreLink(.players, title: "Players", subtitle: "Roster and player history", systemImage: "person.2", identifier: "morePlayers")
                moreLink(.achievements, title: "Achievements", subtitle: "Bonuses you can award at a table", systemImage: "star", identifier: "moreAchievements")
                moreLink(.stats, title: "Stats", subtitle: "Season numbers and charts", systemImage: "chart.bar", identifier: "moreStats")
            } header: {
                Text("League")
            }

            Section {
                moreLink(.settings, title: "Settings", subtitle: "Backup, theme, and about", systemImage: "gearshape", identifier: "moreSettings")
            }
        }
        .navigationTitle("More")
        .brandedListChrome()
    }

    private func moreLink(
        _ destination: MoreDestination,
        title: String,
        subtitle: String,
        systemImage: String,
        identifier: String
    ) -> some View {
        NavigationLink(value: destination) {
            HStack(spacing: 12) {
                Image(systemName: systemImage)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Color(hex: palette.gold))
                    .frame(width: 36, height: 36)
                    .background(
                        Color(hex: palette.gold).opacity(0.14),
                        in: RoundedRectangle(cornerRadius: 8, style: .continuous)
                    )
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Color(hex: palette.ink))
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(minHeight: AppConstants.UI.minTouchTargetHeight)
        }
        .accessibilityLabel(title)
        .accessibilityIdentifier(identifier)
        .brandedInsetListRow()
    }
}
