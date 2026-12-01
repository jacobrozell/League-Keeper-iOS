import SwiftUI

/// Root shell: branded splash → main app content.
struct AppShell: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("themePreference") private var themeRaw = ThemePreference.system.rawValue
    @State private var showSplash = !AppInfo.isUITesting

    private var theme: ThemePreference {
        ThemePreference.resolved(storedRaw: themeRaw)
    }

    private var screenshotColorScheme: ColorScheme? {
        if ProcessInfo.processInfo.arguments.contains("UI-Testing-DarkTheme") { return .dark }
        if ProcessInfo.processInfo.arguments.contains("UI-Testing-LightTheme") { return .light }
        return nil
    }

    private var preferredColorScheme: ColorScheme? {
        screenshotColorScheme ?? theme.colorScheme
    }

    var body: some View {
        ZStack {
            rootContent

            if showSplash {
                SplashView()
                    .transition(.opacity)
                    .zIndex(1)
            }
        }
        .preferredColorScheme(preferredColorScheme)
        .leagueWindowChrome()
        .task(id: showSplash) {
            guard showSplash else { return }
            // Brief branded moment so the loader reads as intentional, not a flash.
            try? await Task.sleep(for: .milliseconds(AppInfo.isUITesting ? 0 : 1_400))
            if reduceMotion {
                showSplash = false
            } else {
                withAnimation(.easeOut(duration: 0.4)) {
                    showSplash = false
                }
            }
        }
    }

    @ViewBuilder
    private var rootContent: some View {
        if ProcessInfo.processInfo.arguments.contains("UI-Testing-Accessibility") {
            ContentView()
                .environment(\.dynamicTypeSize, .accessibility5)
        } else {
            ContentView()
        }
    }
}

#Preview {
    AppShell()
        .modelContainer(for: [Player.self, Achievement.self, LeagueState.self, Tournament.self, GameResult.self], inMemory: true)
}
