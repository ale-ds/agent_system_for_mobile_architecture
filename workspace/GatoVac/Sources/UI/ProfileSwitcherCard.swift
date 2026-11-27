import SwiftUI

public struct ProfileSwitcherCard: View {
    public let cat: CatProfile
    public let isSelected: Bool
    public let onSelect: () -> Void
    
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    
    public init(cat: CatProfile, isSelected: Bool, onSelect: @escaping () -> Void) {
        self.cat = cat
        self.isSelected = isSelected
        self.onSelect = onSelect
    }
    
    public var body: some View {
        Button(action: onSelect) {
            VStack(spacing: SpacingTokens.xs) {
                CatAvatarView(
                    photoFilename: cat.photoFilename,
                    catName: cat.name,
                    healthStatus: nil,
                    size: .medium,
                    isInteractive: false
                )
                
                Text(cat.name)
                    .font(FontTokens.callout)
                    .lineLimit(1)
                    .foregroundColor(isSelected ? ColorTokens.brandPrimaryColor : Color(.label))
            }
            .padding(SpacingTokens.sm)
            .frame(width: 90, height: 110)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: SpacingTokens.cardCornerRadius))
            .overlay(
                RoundedRectangle(cornerRadius: SpacingTokens.cardCornerRadius)
                    .stroke(isSelected ? ColorTokens.brandPrimaryColor : Color(.systemGray4), lineWidth: isSelected ? 2.5 : 1)
            )
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.2), value: isSelected)
        }
        .buttonStyle(.plain)
        .frame(minWidth: 44, minHeight: 44)
        .accessibilityLabel("Perfil do gato \(cat.name)")
        .accessibilityValue(isSelected ? "Selecionado" : "Não selecionado")
        .accessibilityHint("Toque duas vezes para alternar para o perfil de \(cat.name).")
        .accessibilityAddTraits(.isButton)
    }
}
