import SwiftUI

public struct SecondaryButton: View {
    public let title: String
    public let iconSystemName: String?
    public let action: () -> Void
    
    public init(
        title: String,
        iconSystemName: String? = nil,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.iconSystemName = iconSystemName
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
            .background(Color(.secondarySystemGroupedBackground))
            .foregroundColor(ColorTokens.brandPrimaryColor)
            .overlay(
                RoundedRectangle(cornerRadius: SpacingTokens.buttonCornerRadius)
                    .stroke(Color(.systemGray4), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: SpacingTokens.buttonCornerRadius))
        }
        .accessibilityLabel(title)
        .accessibilityHint("Toque duas vezes para executar esta ação.")
        .accessibilityAddTraits(.isButton)
    }
}
