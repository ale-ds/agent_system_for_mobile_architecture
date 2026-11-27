import Foundation
import SwiftData

@Model
public final class VaccineRecord {
    public var id: UUID = UUID()
    public var vaccineName: String = ""
    public var categoryRaw: String = VaccineCategory.custom.rawValue
    public var applicationDate: Date = Date()
    public var nextDoseDate: Date? = nil
    public var batchNumber: String? = nil
    public var manufacturer: String? = nil
    public var veterinarianName: String? = nil
    public var clinicName: String? = nil
    public var photoFilename: String? = nil
    public var isApplied: Bool = true
    public var notes: String? = nil
    
    public var cat: CatProfile? = nil

    public init(
        id: UUID = UUID(),
        vaccineName: String,
        category: VaccineCategory = .custom,
        applicationDate: Date = Date(),
        nextDoseDate: Date? = nil,
        batchNumber: String? = nil,
        manufacturer: String? = nil,
        veterinarianName: String? = nil,
        clinicName: String? = nil,
        photoFilename: String? = nil,
        isApplied: Bool = true,
        notes: String? = nil,
        cat: CatProfile? = nil
    ) {
        self.id = id
        self.vaccineName = vaccineName
        self.categoryRaw = category.rawValue
        self.applicationDate = applicationDate
        self.nextDoseDate = nextDoseDate
        self.batchNumber = batchNumber
        self.manufacturer = manufacturer
        self.veterinarianName = veterinarianName
        self.clinicName = clinicName
        self.photoFilename = photoFilename
        self.isApplied = isApplied
        self.notes = notes
        self.cat = cat
    }
    
    public var category: VaccineCategory {
        get { VaccineCategory(rawValue: categoryRaw) ?? .custom }
        set { categoryRaw = newValue.rawValue }
    }
    
    public var computedStatus: VaccineStatus {
        guard let nextDose = nextDoseDate else {
            return .upToDate
        }
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let target = calendar.startOfDay(for: nextDose)
        let components = calendar.dateComponents([.day], from: today, to: target)
        let days = components.day ?? 0
        
        if days < 0 {
            return .overdue(days: abs(days))
        } else if days <= 30 {
            return .dueSoon(days: days)
        } else {
            return .upToDate
        }
    }
}
