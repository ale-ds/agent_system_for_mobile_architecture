import SwiftUI

public struct PillBadge: View {
    public let status: VaccineStatus
    public let customText: String?
    
    public init(status: VaccineStatus, customText: String? = nil) {
        self.status = status
        self.customText = customText
    }
    
    private var text: String {
        if let customText = customText { return customText }
        return status.titleText
    }
    
    private var badgeColor: Color {
        switch status {
        case .upToDate:
            return ColorTokens.statusUpToDate
        case .dueSoon:
            return ColorTokens.statusDueSoon
        case .overdue:
            return ColorTokens.statusOverdue
        }
    }
    
    public var body: some View {
        HStack(spacing: 6) {
            Image(systemName: status.iconSystemName)
                .font(.caption2.bold())
            Text(text)
                .font(FontTokens.caption1)
                .lineLimit(1)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(badgeColor.opacity(0.18))
        .foregroundColor(badgeColor)
        .clipShape(Capsule())
        .accessibilityLabel("Status de vacinação: \(text)")
//        .accessibilityTraits(.staticText)
    }
}
