import Foundation

public enum VaccineStatus: Equatable {
    case upToDate
    case dueSoon(days: Int)
    case overdue(days: Int)
    
    public var titleText: String {
        switch self {
        case .upToDate:
            return "Em dia"
        case .dueSoon(let days):
            if days <= 0 {
                return "Vence hoje"
            } else if days == 1 {
                return "Vence amanhã"
            } else {
                return "Vence em \(days) dias"
            }
        case .overdue(let days):
            if days == 1 {
                return "Atrasada há 1 dia"
            } else {
                return "Atrasada há \(days) dias"
            }
        }
    }
    
    public var iconSystemName: String {
        switch self {
        case .upToDate:
            return "checkmark.shield.fill"
        case .dueSoon:
            return "exclamationmark.triangle.fill"
        case .overdue:
            return "xmark.octagon.fill"
        }
    }
}
