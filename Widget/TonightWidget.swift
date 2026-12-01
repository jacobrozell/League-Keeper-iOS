import SwiftUI
import WidgetKit

@main
struct TonightWidgetBundle: WidgetBundle {
    var body: some Widget {
        TonightWidget()
    }
}

struct TonightWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: TonightWidgetSnapshotStore.kind, provider: TonightWidgetProvider()) { entry in
            TonightWidgetView(entry: entry)
        }
        .configurationDisplayName("Tonight")
        .description("The live league and the next thing to do.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct TonightWidgetEntry: TimelineEntry {
    let date: Date
    let snapshot: TonightWidgetSnapshot
}

struct TonightWidgetProvider: TimelineProvider {
    func placeholder(in context: Context) -> TonightWidgetEntry {
        TonightWidgetEntry(date: Date(), snapshot: .placeholder)
    }

    func getSnapshot(in context: Context, completion: @escaping (TonightWidgetEntry) -> Void) {
        if context.isPreview, TonightWidgetSnapshotStore.load() == nil {
            completion(TonightWidgetEntry(date: Date(), snapshot: .placeholder))
            return
        }
        completion(currentEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<TonightWidgetEntry>) -> Void) {
        let snapshot = TonightWidgetSnapshotStore.load() ?? .empty
        let entry = TonightWidgetEntry(date: Date(), snapshot: snapshot)
        completion(Timeline(entries: [entry], policy: .never))
    }

    private func currentEntry() -> TonightWidgetEntry {
        TonightWidgetEntry(date: Date(), snapshot: TonightWidgetSnapshotStore.load() ?? .empty)
    }
}

struct TonightWidgetView: View {
    @Environment(\.colorScheme) private var colorScheme
    let entry: TonightWidgetEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(entry.snapshot.hasLeague ? "LIVE LEAGUE" : "LEAGUE KEEPER")
                .font(.caption.weight(.semibold))
                .foregroundStyle(gold)
            Text(entry.snapshot.hasLeague ? entry.snapshot.leagueName : "No league tonight")
                .font(.headline)
                .foregroundStyle(ink)
                .lineLimit(2)
            if entry.snapshot.hasLeague {
                Text(entry.snapshot.statusLine)
                    .font(.subheadline)
                    .foregroundStyle(ink.opacity(0.72))
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
            Text(entry.snapshot.actionTitle)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(gold)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .containerBackground(bg, for: .widget)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
    }

    private var accessibilityText: String {
        if entry.snapshot.hasLeague {
            return "\(entry.snapshot.leagueName). \(entry.snapshot.statusLine). \(entry.snapshot.actionTitle)"
        }
        return "No league tonight. \(entry.snapshot.actionTitle)"
    }

    private var bg: Color {
        Color(hex: colorScheme == .dark ? 0x0B0C0F : 0xF4F1EA)
    }

    private var gold: Color {
        Color(hex: colorScheme == .dark ? 0xC9A44C : 0x9A7428)
    }

    private var ink: Color {
        Color(hex: colorScheme == .dark ? 0xE8E5DC : 0x1A1814)
    }
}

private extension Color {
    init(hex: UInt) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}
