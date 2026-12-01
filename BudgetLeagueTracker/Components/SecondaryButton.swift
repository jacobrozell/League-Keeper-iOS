import SwiftUI

/// Full-width secondary action on a muted surface.
struct SecondaryButton: View {
    let title: String
    let action: () -> Void
    var isDisabled: Bool = false
    var accessibilityLabel: String?
    var accessibilityIdentifier: String?

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.palette) private var palette

    var body: some View {
        let button = Button(action: action) {
            Text(title)
                .font(.headline)
                .multilineTextAlignment(.center)
                .foregroundStyle(Color(hex: palette.ink))
                .fixedSize(horizontal: false, vertical: dynamicTypeSize.isAccessibilitySize)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 52)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    Color(hex: palette.surface2),
                    in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                )
        }
        .buttonStyle(.pressable)
        .disabled(isDisabled)
        .accessibilityLabel(accessibilityLabel ?? title)

        if let accessibilityIdentifier {
            button.accessibilityIdentifier(accessibilityIdentifier)
        } else {
            button
        }
    }
}

#Preview {
    VStack(spacing: 16) {
        SecondaryButton(title: "Cancel") {}
        SecondaryButton(title: "Disabled", action: {}, isDisabled: true)
    }
    .padding()
}
