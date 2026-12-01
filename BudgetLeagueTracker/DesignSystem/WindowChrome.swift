import SwiftUI
import UIKit

extension View {
    /// Brand fill behind Liquid Glass bars. No-op before iOS 26.
    func leagueNavigationBarBackground() -> some View {
        modifier(LeagueNavigationBarBackground())
    }

    /// Paints the app window with parchment so Duo's uncovered edges stay on-brand.
    func leagueWindowChrome() -> some View {
        background(LeagueWindowBackground())
    }

    /// Keeps content out from under a vertical Duo tab bar, which is not in the safe area.
    func verticalTabBarClearance() -> some View {
        modifier(VerticalTabBarClearance())
    }
}

private struct LeagueNavigationBarBackground: ViewModifier {
    @Environment(\.palette) private var palette

    func body(content: Content) -> some View {
        if #available(iOS 26, *) {
            content.containerBackground(Color(hex: palette.bg), for: .navigation)
        } else {
            content
        }
    }
}

private struct LeagueWindowBackground: UIViewRepresentable {
    func makeUIView(context: Context) -> LeagueWindowBackgroundView {
        LeagueWindowBackgroundView()
    }

    func updateUIView(_ uiView: LeagueWindowBackgroundView, context: Context) {
        uiView.applyBackground()
    }
}

private final class LeagueWindowBackgroundView: UIView {
    override func didMoveToWindow() {
        super.didMoveToWindow()
        applyBackground()
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        applyBackground()
    }

    func applyBackground() {
        backgroundColor = .clear
        let scheme: ColorScheme = traitCollection.userInterfaceStyle == .dark ? .dark : .light
        let hex = Tokens.palette(for: scheme).bg
        let color = UIColor(Color(hex: hex))
        for scene in UIApplication.shared.connectedScenes {
            guard let windowScene = scene as? UIWindowScene else { continue }
            for sceneWindow in windowScene.windows where Self.isAppWindow(sceneWindow) {
                sceneWindow.backgroundColor = color
            }
        }
    }

    /// Keyboard and input hosts are their own windows. Painting them blanks the visible screen.
    private static func isAppWindow(_ window: UIWindow) -> Bool {
        guard window.windowLevel == .normal else { return false }
        guard window.bounds.width > 20, window.bounds.height > 20 else { return false }
        let name = NSStringFromClass(type(of: window))
        if name.contains("TextEffects") || name.contains("Keyboard") || name.contains("Remote") {
            return false
        }
        if let rootName = window.rootViewController.map({ NSStringFromClass(type(of: $0)) }) {
            if rootName.contains("Input") || rootName.contains("Keyboard") || rootName.contains("Text") {
                return false
            }
        }
        return true
    }
}

private struct VerticalTabBarClearance: ViewModifier {
    static let width: CGFloat = 64

    func body(content: Content) -> some View {
        if #available(iOS 27.1, *) {
            content.modifier(VerticalTabBarClearanceOn27())
        } else {
            content
        }
    }
}

@available(iOS 27.1, *)
private struct VerticalTabBarClearanceOn27: ViewModifier {
    @Environment(\.toolbarVerticalEdge) private var toolbarVerticalEdge

    func body(content: Content) -> some View {
        content.padding(.trailing, toolbarVerticalEdge == .trailing ? VerticalTabBarClearance.width : 0)
    }
}
