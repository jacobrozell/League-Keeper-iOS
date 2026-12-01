import SwiftUI
import Testing
@testable import BudgetLeagueTracker

@Suite("AdaptiveLayout")
@MainActor
struct AdaptiveLayoutTests {

    @Test("uses stacked label picker row at accessibility sizes")
    func stackedLabelPickerRow() {
        #expect(AdaptiveLayout.usesStackedLabelPickerRow(dynamicType: .accessibility1))
        #expect(!AdaptiveLayout.usesStackedLabelPickerRow(dynamicType: .large))
    }

    @Test("uses stacked row layout in iPhone landscape compact height")
    func stackedInLandscape() {
        #expect(
            AdaptiveLayout.usesStackedRowLayout(
                dynamicType: .large,
                verticalSizeClass: .compact,
                horizontalSizeClass: .regular,
                containerWidth: 874
            )
        )
        #expect(
            !AdaptiveLayout.usesStackedRowLayout(
                dynamicType: .large,
                verticalSizeClass: .compact,
                horizontalSizeClass: .regular,
                containerWidth: 1180
            )
        )
    }

    @Test("uses stacked row layout for accessibility text sizes")
    func stackedForAccessibilityText() {
        #expect(
            AdaptiveLayout.usesStackedRowLayout(
                dynamicType: .accessibility1,
                verticalSizeClass: .regular
            )
        )
    }

    @Test("does not stack in portrait at default text size")
    func portraitDefaultNotStacked() {
        #expect(
            !AdaptiveLayout.usesStackedRowLayout(
                dynamicType: .large,
                verticalSizeClass: .regular
            )
        )
    }

    @Test("readable width on regular horizontal size class")
    func readableWidthOnRegular() {
        #expect(AdaptiveLayout.usesReadableContentWidth(horizontalSizeClass: .regular))
        #expect(!AdaptiveLayout.usesReadableContentWidth(horizontalSizeClass: .compact))
        #expect(
            AdaptiveLayout.usesReadableContentWidth(
                horizontalSizeClass: .regular,
                verticalSizeClass: .regular
            )
        )
    }

    @Test("two-column layout on regular horizontal size class")
    func twoColumnOnRegular() {
        #expect(AdaptiveLayout.usesTwoColumnLayout(horizontalSizeClass: .regular))
        #expect(!AdaptiveLayout.usesTwoColumnLayout(horizontalSizeClass: .compact))
        #expect(AdaptiveLayout.usesTwoColumnPlayerGrid(horizontalSizeClass: .regular))
        #expect(!AdaptiveLayout.usesTwoColumnPlayerGrid(horizontalSizeClass: .compact))
        #expect(
            AdaptiveLayout.usesTwoColumnLayout(
                horizontalSizeClass: .regular,
                verticalSizeClass: .regular
            )
        )
    }

    @Test("iPhone landscape uses phone layout, not iPad two-column")
    func iPhoneLandscapeUsesPhoneLayout() {
        #expect(
            !AdaptiveLayout.usesTwoColumnLayout(
                horizontalSizeClass: .regular,
                verticalSizeClass: .compact,
                containerWidth: 874
            )
        )
        #expect(
            AdaptiveLayout.usesTwoColumnLayout(
                horizontalSizeClass: .compact,
                verticalSizeClass: .regular,
                containerWidth: 800
            )
        )
        #expect(
            AdaptiveLayout.usesTwoColumnLayout(
                horizontalSizeClass: .regular,
                verticalSizeClass: .compact,
                containerWidth: 1180
            )
        )
    }

    @Test("uses menu section picker for accessibility text sizes")
    func menuPickerForAccessibilityText() {
        #expect(
            AdaptiveLayout.usesMenuSectionPicker(
                dynamicType: .accessibility1,
                verticalSizeClass: .regular
            )
        )
        #expect(
            AdaptiveLayout.usesMenuPickerStyle(
                dynamicType: .accessibility5,
                verticalSizeClass: .regular
            )
        )
    }

    @Test("uses menu section picker in landscape at default text")
    func menuSectionPickerInLandscape() {
        #expect(
            AdaptiveLayout.usesMenuSectionPicker(
                dynamicType: .large,
                verticalSizeClass: .compact
            )
        )
    }

    @Test("stacks pods action bar for accessibility text sizes and iPhone landscape")
    func stackedPodsActionBarForAccessibility() {
        #expect(AdaptiveLayout.usesStackedPodsActionBar(dynamicType: .accessibility1))
        #expect(!AdaptiveLayout.usesStackedPodsActionBar(dynamicType: .large))

        #expect(
            AdaptiveLayout.usesStackedPodsActionBar(
                dynamicType: .large,
                verticalSizeClass: .compact,
                horizontalSizeClass: .regular,
                containerWidth: 874
            )
        )
        #expect(
            !AdaptiveLayout.usesStackedPodsActionBar(
                dynamicType: .large,
                verticalSizeClass: .compact,
                horizontalSizeClass: .regular,
                containerWidth: 1180
            )
        )
    }

    @Test("wide landscape uses compact vertical chrome")
    func iPadLandscapeCompactChrome() {
        #expect(
            AdaptiveLayout.usesCompactVerticalChrome(
                horizontalSizeClass: .regular,
                verticalSizeClass: .compact,
                containerWidth: 1180
            )
        )
        #expect(
            !AdaptiveLayout.usesCompactVerticalChrome(
                horizontalSizeClass: .regular,
                verticalSizeClass: .compact,
                containerWidth: 874
            )
        )
        #expect(
            AdaptiveLayout.chromeVerticalPadding(
                horizontalSizeClass: .regular,
                verticalSizeClass: .compact,
                containerWidth: 1180
            ) == 4
        )
    }

    @Test("wide landscape keeps segmented menu pickers at default text")
    func iPadLandscapeSegmentedPickers() {
        #expect(
            !AdaptiveLayout.usesMenuPickerStyle(
                dynamicType: .large,
                verticalSizeClass: .compact,
                horizontalSizeClass: .regular,
                containerWidth: 1180
            )
        )
        #expect(
            AdaptiveLayout.usesMenuPickerStyle(
                dynamicType: .large,
                verticalSizeClass: .compact,
                horizontalSizeClass: .regular,
                containerWidth: 874
            )
        )
    }

    @Test("does not use menu picker in portrait at default text size")
    func portraitDefaultUsesSegmentedStyle() {
        #expect(
            !AdaptiveLayout.usesMenuPickerStyle(
                dynamicType: .large,
                verticalSizeClass: .regular,
                horizontalSizeClass: .compact
            )
        )
    }

    @Test("layout width tokens")
    func layoutWidthTokens() {
        #expect(AdaptiveLayout.contentMaxWidth == 920)
        #expect(AdaptiveLayout.sidebarWidth == 320)
        #expect(AdaptiveLayout.sidebarMinimumWidth == 300)
        #expect(AdaptiveLayout.sidebarMaximumWidth == 420)
        #expect(AdaptiveLayout.columnSpacing == 20)
    }

    @Test("stacks iPad sidebar at accessibility text sizes")
    func stackedSidebarAtAccessibility() {
        #expect(
            AdaptiveLayout.usesStackedSidebarLayout(
                dynamicType: .accessibility1,
                horizontalSizeClass: .regular,
                verticalSizeClass: .regular
            )
        )
        #expect(
            !AdaptiveLayout.usesStackedSidebarLayout(
                dynamicType: .large,
                horizontalSizeClass: .regular,
                verticalSizeClass: .regular
            )
        )
        #expect(
            !AdaptiveLayout.usesStackedSidebarLayout(
                dynamicType: .accessibility1,
                horizontalSizeClass: .compact,
                verticalSizeClass: .regular
            )
        )
    }

    @Test("sidebar width scales with container")
    func sidebarWidthScaling() {
        let defaultWidth = AdaptiveLayout.sidebarWidth(for: .large, containerWidth: 920)
        #expect(defaultWidth >= AdaptiveLayout.sidebarMinimumWidth)
        #expect(defaultWidth <= AdaptiveLayout.sidebarMaximumWidth)

        let accessibilityWidth = AdaptiveLayout.sidebarWidth(for: .accessibility3, containerWidth: 920)
        #expect(accessibilityWidth >= defaultWidth)
    }

    @Test("table card grid columns")
    func tableCardGridColumns() {
        #expect(AdaptiveLayout.tableCardGridColumns(tableCount: 0, horizontalSizeClass: .compact).count == 1)
        #expect(AdaptiveLayout.tableCardGridColumns(tableCount: 4, horizontalSizeClass: .compact).count == 1)
        #expect(AdaptiveLayout.tableCardGridColumns(tableCount: 1, horizontalSizeClass: .regular).count == 1)
        #expect(AdaptiveLayout.tableCardGridColumns(tableCount: 2, horizontalSizeClass: .regular).count == 2)
        #expect(AdaptiveLayout.tableCardGridColumns(tableCount: 6, horizontalSizeClass: .regular).count == 2)
    }
}
