import Foundation

public enum Gender: String, Codable, CaseIterable, Identifiable {
    case male = "male"
    case female = "female"
    case unknown = "unknown"
    
    public var id: String { rawValue }
    
    public var displayName: String {
        switch self {
        case .male:
            return "Macho"
        case .female:
            return "Femea"
        case .unknown:
            return "Nao informado"
        }
    }
}
