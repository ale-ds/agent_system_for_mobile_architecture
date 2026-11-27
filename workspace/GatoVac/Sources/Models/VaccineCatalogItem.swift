import Foundation
import SwiftData

@Model
public final class VaccineCatalogItem {
    public var id: UUID = UUID()
    public var codeName: String = ""
    public var displayName: String = ""
    public var descriptionText: String = ""
    public var defaultIntervalDays: Int? = 365
    public var isSystemDefault: Bool = true

    public init(
        id: UUID = UUID(),
        codeName: String,
        displayName: String,
        descriptionText: String,
        defaultIntervalDays: Int? = 365,
        isSystemDefault: Bool = true
    ) {
        self.id = id
        self.codeName = codeName
        self.displayName = displayName
        self.descriptionText = descriptionText
        self.defaultIntervalDays = defaultIntervalDays
        self.isSystemDefault = isSystemDefault
    }
}
