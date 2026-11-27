import SwiftUI

public enum AvatarSize {
    case small
    case medium
    case large
    
    var dimension: CGFloat {
        switch self {
        case .small: return 40
        case .medium: return 64
        case .large: return 96
        }
    }
}

public struct CatAvatarView: View {
    public let photoFilename: String?
    public let catName: String
    public let healthStatus: VaccineStatus?
    public let size: AvatarSize
    public let isInteractive: Bool
    
    public init(
        photoFilename: String?,
        catName: String,
        healthStatus: VaccineStatus? = nil,
        size: AvatarSize = .medium,
        isInteractive: Bool = false
    ) {
        self.photoFilename = photoFilename
        self.catName = catName
        self.healthStatus = healthStatus
        self.size = size
        self.isInteractive = isInteractive
    }
    
    private var ringColor: Color {
        guard let status = healthStatus else { return .clear }
        switch status {
        case .upToDate: return ColorTokens.statusUpToDate
        case .dueSoon: return ColorTokens.statusDueSoon
        case .overdue: return ColorTokens.statusOverdue
        }
    }
    
    public var body: some View {
        ZStack {
            if let photoFilename = photoFilename, let uiImage = ImageStoreService.shared.loadImage(named: photoFilename) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: size.dimension, height: size.dimension)
                    .clipShape(Circle())
            } else {
                ZStack {
                    Circle()
                        .fill(ColorTokens.brandPrimaryColor.opacity(0.15))
                    Image(systemName: "cat.fill")
                        .font(.system(size: size.dimension * 0.45))
                        .foregroundColor(ColorTokens.brandPrimaryColor)
                }
                .frame(width: size.dimension, height: size.dimension)
            }
            
            if healthStatus != nil {
                Circle()
                    .stroke(ringColor, lineWidth: size == .large ? 4 : 2.5)
                    .frame(width: size.dimension + 4, height: size.dimension + 4)
            }
        }
        .frame(minWidth: max(44, size.dimension), minHeight: max(44, size.dimension))
        .contentShape(Rectangle())
        .accessibilityLabel("Foto de perfil do gato \(catName)\(healthStatus != nil ? ". Status: \(healthStatus!.titleText)" : "")")
        .accessibilityHint(isInteractive ? "Toque duas vezes para selecionar este felino." : "")
        .modifier(AvatarAccessibilityModifier(isInteractive: isInteractive))
    }
}

private struct AvatarAccessibilityModifier: ViewModifier {
    let isInteractive: Bool
    
    func body(content: Content) -> some View {
        if isInteractive {
            content.accessibilityAddTraits(.isButton)
        } else {
            content.accessibilityAddTraits(.isImage)
        }
    }
}
