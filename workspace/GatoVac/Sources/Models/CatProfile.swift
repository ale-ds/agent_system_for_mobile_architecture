import Foundation
import SwiftData

@Model
public final class CatProfile {
    public var id: UUID = UUID()
    public var name: String = ""
    public var birthDate: Date? = nil
    public var isEstimatedAge: Bool = false
    public var genderRaw: String = Gender.unknown.rawValue
    public var breed: String = "SRD"
    public var coatColor: String? = nil
    public var microchipNumber: String? = nil
    public var isNeutered: Bool = false
    public var fivFelvStatusRaw: String = FivFelvStatus.untested.rawValue
    public var photoFilename: String? = nil
    public var createdAt: Date = Date()
    public var updatedAt: Date = Date()
    
    @Relationship(deleteRule: .cascade, inverse: \VaccineRecord.cat)
    public var vaccineRecords: [VaccineRecord]? = []

    public init(
        id: UUID = UUID(),
        name: String,
        birthDate: Date? = nil,
        isEstimatedAge: Bool = false,
        gender: Gender = .unknown,
        breed: String = "SRD",
        coatColor: String? = nil,
        microchipNumber: String? = nil,
        isNeutered: Bool = false,
        fivFelvStatus: FivFelvStatus = .untested,
        photoFilename: String? = nil
    ) {
        self.id = id
        self.name = name
        self.birthDate = birthDate
        self.isEstimatedAge = isEstimatedAge
        self.genderRaw = gender.rawValue
        self.breed = breed
        self.coatColor = coatColor
        self.microchipNumber = microchipNumber
        self.isNeutered = isNeutered
        self.fivFelvStatusRaw = fivFelvStatus.rawValue
        self.photoFilename = photoFilename
        self.createdAt = Date()
        self.updatedAt = Date()
        self.vaccineRecords = []
    }
    
    public var gender: Gender {
        get { Gender(rawValue: genderRaw) ?? .unknown }
        set { genderRaw = newValue.rawValue }
    }
    
    public var fivFelvStatus: FivFelvStatus {
        get { FivFelvStatus(rawValue: fivFelvStatusRaw) ?? .untested }
        set { fivFelvStatusRaw = newValue.rawValue }
    }
    
    public var formattedAge: String {
        guard let birthDate = birthDate else {
            return isEstimatedAge ? "Idade estimada" : "Data não informada"
        }
        
        let calendar = Calendar.current
        let now = Date()
        let components = calendar.dateComponents([.year, .month], from: birthDate, to: now)
        let years = components.year ?? 0
        let months = components.month ?? 0
        
        if years > 0 && months > 0 {
            return "\(years) ano\(years > 1 ? "s" : "") e \(months) m\(months > 1 ? "eses" : "ês")"
        } else if years > 0 {
            return "\(years) ano\(years > 1 ? "s" : "")"
        } else if months > 0 {
            return "\(months) m\(months > 1 ? "eses" : "ês")"
        } else {
            return "Menos de 1 mês"
        }
    }
}
