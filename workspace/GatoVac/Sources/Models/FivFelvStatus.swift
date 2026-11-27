import Foundation

public enum FivFelvStatus: String, Codable, CaseIterable, Identifiable {
    case negative = "negative"
    case fivPositive = "fiv_positive"
    case felvPositive = "felv_positive"
    case doublePositive = "double_positive"
    case untested = "untested"
    
    public var id: String { rawValue }
    
    public var displayName: String {
        switch self {
        case .negative:
            return "Negativo (FIV e FeLV)"
        case .fivPositive:
            return "FIV Positivo"
        case .felvPositive:
            return "FeLV Positivo"
        case .doublePositive:
            return "Positivo para ambos"
        case .untested:
            return "Nao testado"
        }
    }
}
