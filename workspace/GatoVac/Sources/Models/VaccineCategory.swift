import Foundation

public enum VaccineCategory: String, Codable, CaseIterable, Identifiable {
    case v3 = "v3"
    case v4 = "v4"
    case v5 = "v5"
    case rabies = "rabies"
    case felvSingle = "felv_single"
    case custom = "custom"
    
    public var id: String { rawValue }
    
    public var displayName: String {
        switch self {
        case .v3:
            return "Tríplice Felina (V3)"
        case .v4:
            return "Quádrupla Felina (V4)"
        case .v5:
            return "Quíntupla Felina (V5)"
        case .rabies:
            return "Antirrábica"
        case .felvSingle:
            return "Vacina FeLV"
        case .custom:
            return "Outra / Personalizada"
        }
    }
}
