import SwiftUI

public struct EmptyStateView: View {
    public let systemImageName: String
    public let title: String
    public let description: String
    public let actionButtonTitle: String?
    public let action: (() -> Void)?
    
    public init(
        systemImageName: String,
        title: String,
        description: String,
        actionButtonTitle: String? = nil,
        action: (() -> Void)? = nil
    ) {
        self.systemImageName = systemImageName
        self.title = title
        self.description = description
        self.actionButtonTitle = actionButtonTitle
        self.action = action
    }
    
    public var body: some View {
        VStack(spacing: SpacingTokens.md) {
            Image(systemName: systemImageName)
                .font(.system(size: 48))
                .foregroundColor(ColorTokens.brandPrimaryColor)
                .padding(.bottom, SpacingTokens.xs)
            
            Text(title)
                .font(FontTokens.title2)
                .multilineTextAlignment(.center)
                .foregroundColor(Color(.label))
                .lineLimit(nil)
            
            Text(description)
                .font(FontTokens.body)
                .multilineTextAlignment(.center)
                .foregroundColor(Color(.secondaryLabel))
                .lineLimit(nil)
            
            if let buttonTitle = actionButtonTitle, let action = action {
                PrimaryButton(title: buttonTitle, action: action)
                    .padding(.top, SpacingTokens.sm)
            }
        }
        .padding(SpacingTokens.xl)
        .frame(maxWidth: .infinity)
        .accessibilityLabel("\(title). \(description)")
        .accessibilityHint(actionButtonTitle != nil ? "Utilize o botão para realizar a ação." : "")
//        .accessibilityTraits(.staticText)
    }
}
