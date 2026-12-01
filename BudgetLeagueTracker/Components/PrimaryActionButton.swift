import SwiftUI

/// Full-width primary action. Gold fill, press feedback, 52pt minimum height.
struct PrimaryActionButton: View {
    let title: String
    let action: () -> Void
    var isDisabled: Bool = false
    var accessibilityLabel: String?
    var accessibilityIdentifier: String?
    var disabledAccessibilityHint: String?

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.palette) private var palette

    var body: some View {
        let button = Button(action: action) {
            Text(title)
                .font(.headline)
                .multilineTextAlignment(.center)
                .foregroundStyle(Color(hex: palette.crestText))
                .fixedSize(horizontal: false, vertical: dynamicTypeSize.isAccessibilitySize)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 52)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    Color(hex: palette.gold),
                    in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                )
        }
        .buttonStyle(.pressable)
        .disabled(isDisabled)
        .accessibilityLabel(accessibilityLabel ?? title)
        .accessibilityHintIf(isDisabled ? disabledAccessibilityHint : nil)

        if let accessibilityIdentifier {
            button.accessibilityIdentifier(accessibilityIdentifier)
        } else {
            button
        }
    }
}

#Preview {
    VStack(spacing: 16) {
        PrimaryActionButton(title: "Start scoring") {}
        PrimaryActionButton(title: "Disabled", action: {}, isDisabled: true)
    }
    .padding()
}
