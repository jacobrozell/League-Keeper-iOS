import SwiftUI

/// Brief transient status message shown at the top of a screen.
struct ToastBanner: View {
    let message: String
    var actionTitle: String?
    var action: (() -> Void)?

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @Environment(\.leagueWindowWidth) private var windowWidth
    @Environment(\.palette) private var palette

    private var maxBannerWidth: CGFloat {
        AdaptiveLayout.usesReadableContentWidth(
            horizontalSizeClass: horizontalSizeClass,
            verticalSizeClass: verticalSizeClass,
            containerWidth: windowWidth
        ) ? 480 : .infinity
    }

    var body: some View {
        HStack(spacing: 12) {
            Text(message)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(Color(hex: palette.ink))
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)

            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color(hex: palette.gold))
                    .accessibilityIdentifier("toastAction")
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .frame(maxWidth: maxBannerWidth)
        .background(Color(hex: palette.surface), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(Color(hex: palette.line).opacity(0.6), lineWidth: 0.5)
        }
        .shadow(color: .black.opacity(0.06), radius: 6, y: 2)
        .frame(maxWidth: .infinity)
        .padding(.horizontal)
        .accessibilityElement(children: .contain)
        .onAppear {
            AppAccessibility.announce(message)
        }
    }
}

// MARK: - Toast presentation

enum ToastPresentation {
    static let defaultDuration: Duration = .seconds(2.5)

    @MainActor
    static func show(_ message: String, binding: Binding<String?>, duration: Duration = defaultDuration) {
        binding.wrappedValue = message
        let shown = message
        Task {
            try? await Task.sleep(for: duration)
            if binding.wrappedValue == shown {
                binding.wrappedValue = nil
            }
        }
    }
}

private struct ToastOverlayModifier: ViewModifier {
    let message: String?
    var actionTitle: String?
    var action: (() -> Void)?

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .top) {
                if let message {
                    ToastBanner(message: message, actionTitle: actionTitle, action: action)
                        .padding(.top, 8)
                        .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
            .animation(.easeInOut(duration: 0.2), value: message != nil)
    }
}

extension View {
    func toastOverlay(
        _ message: String?,
        actionTitle: String? = nil,
        action: (() -> Void)? = nil
    ) -> some View {
        modifier(ToastOverlayModifier(message: message, actionTitle: actionTitle, action: action))
    }

    func onPersistenceError(
        _ message: String?,
        showToast: @escaping (String) -> Void,
        clearError: @escaping () -> Void
    ) -> some View {
        onChange(of: message) { _, newMessage in
            if let newMessage {
                showToast(newMessage)
                clearError()
            }
        }
    }
}

#Preview {
    ToastBanner(message: "Round 1 saved")
        .padding(.top)
}
