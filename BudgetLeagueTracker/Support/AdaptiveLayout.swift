import SwiftUI

/// Shared size-class and Dynamic Type helpers for adaptive navigation and list chrome.
enum AdaptiveLayout {
    /// Max content width on regular horizontal size class (iPad, wide layouts).
    static let contentMaxWidth: CGFloat = 920

    /// Fixed width for sidebar panels in two-column iPad layouts.
    static let sidebarWidth: CGFloat = 320

    /// Minimum sidebar width when using proportional sizing on iPad.
    static let sidebarMinimumWidth: CGFloat = 300

    /// Maximum sidebar width when using proportional sizing on iPad.
    static let sidebarMaximumWidth: CGFloat = 420

    /// Horizontal gap between sidebar and main column.
    static let columnSpacing: CGFloat = 20

    /// Tall windows at least this wide use the iPad column, even if the size class is wrong.
    static let wideWindowMinWidth: CGFloat = 744

    /// Short windows (landscape) only use the wide layout above a phone's width.
    static let shortWideWindowMinWidth: CGFloat = 1000

    /// Extra bottom inset so empty-state actions clear the tab bar at large Dynamic Type.
    static func tabBarClearance(for dynamicType: DynamicTypeSize) -> CGFloat {
        if dynamicType >= .accessibility5 { return 220 }
        if dynamicType >= .accessibility3 { return 160 }
        if dynamicType.isAccessibilitySize { return 120 }
        return 88
    }

    /// Bottom scroll inset so list content clears sticky primary action bars.
    static func stickyActionBarClearance(for dynamicType: DynamicTypeSize) -> CGFloat {
        if dynamicType >= .accessibility5 { return 180 }
        if dynamicType.isAccessibilitySize { return 140 }
        return 96
    }

    /// Wide short windows (iPad landscape, large Stage Manager) use tighter chrome.
    static func usesCompactVerticalChrome(
        horizontalSizeClass: UserInterfaceSizeClass?,
        verticalSizeClass: UserInterfaceSizeClass? = nil,
        containerWidth: CGFloat = 0
    ) -> Bool {
        guard verticalSizeClass == .compact else { return false }
        return usesRegularWidthLayout(
            horizontalSizeClass: horizontalSizeClass,
            verticalSizeClass: verticalSizeClass,
            containerWidth: containerWidth
        )
    }

    /// Tighter vertical padding for chrome bars on wide landscape windows.
    static func chromeVerticalPadding(
        horizontalSizeClass: UserInterfaceSizeClass?,
        verticalSizeClass: UserInterfaceSizeClass? = nil,
        containerWidth: CGFloat = 0
    ) -> CGFloat {
        usesCompactVerticalChrome(
            horizontalSizeClass: horizontalSizeClass,
            verticalSizeClass: verticalSizeClass,
            containerWidth: containerWidth
        ) ? 4 : 8
    }

    /// Prefer vertical row layout when text is large or horizontal space is tight.
    static func usesStackedRowLayout(
        dynamicType: DynamicTypeSize,
        verticalSizeClass: UserInterfaceSizeClass? = nil,
        horizontalSizeClass: UserInterfaceSizeClass? = nil,
        containerWidth: CGFloat = 0
    ) -> Bool {
        if dynamicType.isAccessibilitySize { return true }
        guard verticalSizeClass == .compact else { return false }
        return !usesRegularWidthLayout(
            horizontalSizeClass: horizontalSizeClass,
            verticalSizeClass: verticalSizeClass,
            containerWidth: containerWidth
        )
    }

    /// Prefer menu-style pickers when labels won't fit segmented controls (landscape or large text).
    static func usesMenuPickerStyle(
        dynamicType: DynamicTypeSize,
        verticalSizeClass: UserInterfaceSizeClass? = nil,
        horizontalSizeClass: UserInterfaceSizeClass? = nil,
        containerWidth: CGFloat = 0
    ) -> Bool {
        if dynamicType.isAccessibilitySize { return true }
        guard verticalSizeClass == .compact else { return false }
        return !usesRegularWidthLayout(
            horizontalSizeClass: horizontalSizeClass,
            verticalSizeClass: verticalSizeClass,
            containerWidth: containerWidth
        )
    }

    /// Use menu-style section pickers when segmented labels won't fit (landscape or large text).
    static func usesMenuSectionPicker(
        dynamicType: DynamicTypeSize,
        verticalSizeClass: UserInterfaceSizeClass?
    ) -> Bool {
        dynamicType.isAccessibilitySize || verticalSizeClass == .compact
    }

    /// Stack label + menu picker vertically at accessibility text sizes.
    static func usesStackedLabelPickerRow(dynamicType: DynamicTypeSize) -> Bool {
        dynamicType.isAccessibilitySize
    }

    /// Stack the pods action bar vertically in iPhone landscape or at large accessibility text sizes.
    static func usesStackedPodsActionBar(
        dynamicType: DynamicTypeSize,
        verticalSizeClass: UserInterfaceSizeClass? = nil,
        horizontalSizeClass: UserInterfaceSizeClass? = nil,
        containerWidth: CGFloat = 0
    ) -> Bool {
        usesStackedRowLayout(
            dynamicType: dynamicType,
            verticalSizeClass: verticalSizeClass,
            horizontalSizeClass: horizontalSizeClass,
            containerWidth: containerWidth
        )
    }

    /// Wide layout from the measured window, not the device type.
    /// A short window counts only when it is wider than a phone in landscape.
    /// A tall window counts at 744pt even if the size class is still compact.
    static func usesRegularWidthLayout(
        horizontalSizeClass: UserInterfaceSizeClass?,
        verticalSizeClass: UserInterfaceSizeClass? = nil,
        containerWidth: CGFloat = 0
    ) -> Bool {
        if verticalSizeClass == .compact {
            return containerWidth >= shortWideWindowMinWidth
        }
        if containerWidth >= wideWindowMinWidth { return true }
        if containerWidth > 0 { return false }
        return horizontalSizeClass == .regular
    }

    /// Whether content should use the readable max width (iPad and other regular-width layouts).
    static func usesReadableContentWidth(
        horizontalSizeClass: UserInterfaceSizeClass?,
        verticalSizeClass: UserInterfaceSizeClass? = nil,
        containerWidth: CGFloat = 0
    ) -> Bool {
        usesRegularWidthLayout(
            horizontalSizeClass: horizontalSizeClass,
            verticalSizeClass: verticalSizeClass,
            containerWidth: containerWidth
        )
    }

    /// Side-by-side sidebar + main content on wide windows.
    static func usesTwoColumnLayout(
        horizontalSizeClass: UserInterfaceSizeClass?,
        verticalSizeClass: UserInterfaceSizeClass? = nil,
        containerWidth: CGFloat = 0
    ) -> Bool {
        usesRegularWidthLayout(
            horizontalSizeClass: horizontalSizeClass,
            verticalSizeClass: verticalSizeClass,
            containerWidth: containerWidth
        )
    }

    /// Stack sidebar panels above main content when side-by-side columns are too narrow for large text.
    static func usesStackedSidebarLayout(
        dynamicType: DynamicTypeSize,
        horizontalSizeClass: UserInterfaceSizeClass?,
        verticalSizeClass: UserInterfaceSizeClass? = nil,
        containerWidth: CGFloat = 0
    ) -> Bool {
        guard dynamicType.isAccessibilitySize else { return false }
        return usesRegularWidthLayout(
            horizontalSizeClass: horizontalSizeClass,
            verticalSizeClass: verticalSizeClass,
            containerWidth: containerWidth
        )
    }

    /// Sidebar column width for iPad two-column layouts.
    static func sidebarWidth(for dynamicType: DynamicTypeSize, containerWidth: CGFloat) -> CGFloat {
        let proportion: CGFloat = dynamicType.isAccessibilitySize ? 0.4 : 0.35
        let minimum: CGFloat = dynamicType.isAccessibilitySize ? 360 : sidebarMinimumWidth
        let maximum = min(sidebarMaximumWidth, containerWidth * 0.45)
        return min(maximum, max(minimum, containerWidth * proportion))
    }

    /// Two-column grid for player toggle lists on regular-width layouts.
    static func usesTwoColumnPlayerGrid(
        horizontalSizeClass: UserInterfaceSizeClass?,
        verticalSizeClass: UserInterfaceSizeClass? = nil,
        containerWidth: CGFloat = 0
    ) -> Bool {
        usesRegularWidthLayout(
            horizontalSizeClass: horizontalSizeClass,
            verticalSizeClass: verticalSizeClass,
            containerWidth: containerWidth
        )
    }

    /// Grid columns for table cards on regular-width layouts.
    static func tableCardGridColumns(
        tableCount: Int,
        horizontalSizeClass: UserInterfaceSizeClass?,
        verticalSizeClass: UserInterfaceSizeClass? = nil,
        containerWidth: CGFloat = 0
    ) -> [GridItem] {
        guard usesRegularWidthLayout(
            horizontalSizeClass: horizontalSizeClass,
            verticalSizeClass: verticalSizeClass,
            containerWidth: containerWidth
        ) else {
            return [GridItem(.flexible())]
        }
        let columnCount = tableCount <= 1 ? 1 : 2
        return Array(repeating: GridItem(.flexible(), spacing: 16), count: columnCount)
    }
}

private struct AdaptiveContentWidth: ViewModifier {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @Environment(\.leagueWindowWidth) private var windowWidth

    func body(content: Content) -> some View {
        if AdaptiveLayout.usesReadableContentWidth(
            horizontalSizeClass: horizontalSizeClass,
            verticalSizeClass: verticalSizeClass,
            containerWidth: windowWidth
        ) {
            content
                .frame(maxWidth: AdaptiveLayout.contentMaxWidth)
                .frame(maxWidth: .infinity, alignment: .center)
        } else {
            content
        }
    }
}

private struct AdaptiveEmptyStateLayout: ViewModifier {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    func body(content: Content) -> some View {
        let clearance = AdaptiveLayout.tabBarClearance(for: dynamicTypeSize)
        if dynamicTypeSize.isAccessibilitySize {
            ScrollView {
                content
                    .frame(maxWidth: .infinity, alignment: .top)
                    .padding(.top, 8)
                    .padding(.bottom, clearance)
            }
            .scrollBounceBehavior(.basedOnSize)
        } else {
            content.safeAreaPadding(.bottom, clearance)
        }
    }
}

/// Sidebar + main column on iPad; stacked vertically on iPhone or at accessibility text sizes.
struct AdaptiveSidebarLayout<Sidebar: View, Main: View>: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.leagueWindowWidth) private var windowWidth
    @ViewBuilder let sidebar: () -> Sidebar
    @ViewBuilder let main: () -> Main

    private var usesRegularWidth: Bool {
        AdaptiveLayout.usesTwoColumnLayout(
            horizontalSizeClass: horizontalSizeClass,
            verticalSizeClass: verticalSizeClass,
            containerWidth: windowWidth
        )
    }

    private var usesSideBySideColumns: Bool {
        usesRegularWidth
            && !AdaptiveLayout.usesStackedSidebarLayout(
                dynamicType: dynamicTypeSize,
                horizontalSizeClass: horizontalSizeClass,
                verticalSizeClass: verticalSizeClass,
                containerWidth: windowWidth
            )
    }

    var body: some View {
        if usesSideBySideColumns {
            GeometryReader { proxy in
                let width = AdaptiveLayout.sidebarWidth(
                    for: dynamicTypeSize,
                    containerWidth: proxy.size.width
                )
                HStack(alignment: .top, spacing: AdaptiveLayout.columnSpacing) {
                    sidebar()
                        .frame(width: width, alignment: .topLeading)
                        .frame(maxHeight: .infinity, alignment: .top)
                    main()
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
        } else if usesRegularWidth {
            VStack(alignment: .leading, spacing: 16) {
                sidebar()
                    .frame(maxWidth: .infinity, alignment: .leading)
                main()
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        } else {
            VStack(spacing: 0) {
                sidebar()
                main()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
    }
}

private struct LeagueWindowWidthKey: EnvironmentKey {
    static let defaultValue: CGFloat = 0
}

extension EnvironmentValues {
    /// Measured width of the app window. Zero until the root view reports it.
    var leagueWindowWidth: CGFloat {
        get { self[LeagueWindowWidthKey.self] }
        set { self[LeagueWindowWidthKey.self] = newValue }
    }
}

extension View {
    /// Records the width offered to this view so layout can follow a resized window.
    func readLeagueWindowWidth(into width: Binding<CGFloat>) -> some View {
        background {
            GeometryReader { proxy in
                Color.clear
                    .onAppear { width.wrappedValue = proxy.size.width }
                    .onChange(of: proxy.size.width) { _, newWidth in
                        width.wrappedValue = newWidth
                    }
            }
        }
    }

    /// Centers content in a readable column on iPad (regular horizontal size class).
    /// Pair with a full-width `brandedScreenBackground()` on an ancestor, or use `brandedAdaptiveScreen()`.
    func adaptiveContentWidth() -> some View {
        modifier(AdaptiveContentWidth())
    }

    /// Insets grouped list scroll content so lists center on iPad like other screens.
    func adaptiveListLayout() -> some View {
        modifier(AdaptiveListSideInset())
    }

    /// Scrollable empty states with tab-bar clearance for accessibility text sizes.
    func adaptiveEmptyStateLayout() -> some View {
        modifier(AdaptiveEmptyStateLayout())
    }
}

private struct AdaptiveListSideInset: ViewModifier {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @Environment(\.leagueWindowWidth) private var windowWidth
    @State private var sideInset: CGFloat = 0

    private var appliesInset: Bool {
        AdaptiveLayout.usesReadableContentWidth(
            horizontalSizeClass: horizontalSizeClass,
            verticalSizeClass: verticalSizeClass,
            containerWidth: windowWidth
        )
    }

    func body(content: Content) -> some View {
        content
            .background {
                if appliesInset {
                    GeometryReader { proxy in
                        Color.clear
                            .onAppear {
                                sideInset = Self.inset(for: proxy.size.width)
                            }
                            .onChange(of: proxy.size.width) { _, width in
                                sideInset = Self.inset(for: width)
                            }
                    }
                }
            }
            .contentMargins(.horizontal, appliesInset ? sideInset : 0, for: .scrollContent)
    }

    private static func inset(for width: CGFloat) -> CGFloat {
        max(0, (width - AdaptiveLayout.contentMaxWidth) / 2)
    }
}
