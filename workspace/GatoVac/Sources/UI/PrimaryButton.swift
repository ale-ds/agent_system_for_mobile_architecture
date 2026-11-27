import SwiftUI

public struct PrimaryButton: View {
    public let title: String
    public let iconSystemName: String?
    public let isDisabled: Bool
    public let action: () -> Void
    
    public init(
        title: String,
        iconSystemName: String? = nil,
        isDisabled: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.iconSystemName = iconSystemName
        self.isDisabled = isDisabled
        self.action = action
    }
    
    public var body: some View {
        Button(action: action) {
            HStack(spacing: SpacingTokens.xs) {
                if let icon = iconSystemName {
                    Image(systemName: icon)
                        .font(FontTokens.headline)
                }
                Text(title)
                    .font(FontTokens.headline)
            }
            .frame(maxWidth: .infinity)
            .frame(minHeight: 50)
            .background(ColorTokens.brandPrimaryColor)
            .foregroundColor(.white)
            .clipShape(RoundedRectangle(cornerRadius: SpacingTokens.buttonCornerRadius))
            .opacity(isDisabled ? 0.5 : 1.0)
        }
        .disabled(isDisabled)
        .accessibilityLabel(title)
        .accessibilityHint("Toque duas vezes para executar esta ação.")
        .accessibilityValue(isDisabled ? "Desabilitado" : "")
        .accessibilityAddTraits(.isButton)
    }
}
