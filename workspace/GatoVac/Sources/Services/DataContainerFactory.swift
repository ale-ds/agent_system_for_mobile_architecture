import Foundation
import SwiftData

@MainActor
public final class DataContainerFactory {
    public static func createContainer(inMemory: Bool = false) -> ModelContainer {
        let schema = Schema([
            CatProfile.self,
            VaccineRecord.self,
            VaccineCatalogItem.self
        ])
        
        let config = ModelConfiguration(isStoredInMemoryOnly: inMemory)
        
        do {
            let container = try ModelContainer(for: schema, configurations: [config])
            seedCatalogIfNeeded(context: container.mainContext)
            return container
        } catch {
            fatalError("Falha ao inicializar ModelContainer: \(error)")
        }
    }
    
    private static func seedCatalogIfNeeded(context: ModelContext) {
        let descriptor = FetchDescriptor<VaccineCatalogItem>()
        let count = (try? context.fetchCount(descriptor)) ?? 0
        if count == 0 {
            let defaultItems = [
                VaccineCatalogItem(codeName: "v3", displayName: "Tríplice Felina (V3)", descriptionText: "Protege contra Panleucopenia, Calicivirose e Rinotraqueíte.", defaultIntervalDays: 365, isSystemDefault: true),
                VaccineCatalogItem(codeName: "v4", displayName: "Quádrupla Felina (V4)", descriptionText: "Protege contra V3 + Clamidiose.", defaultIntervalDays: 365, isSystemDefault: true),
                VaccineCatalogItem(codeName: "v5", displayName: "Quíntupla Felina (V5)", descriptionText: "Protege contra V4 + FeLV (Leucemia Felina).", defaultIntervalDays: 365, isSystemDefault: true),
                VaccineCatalogItem(codeName: "rabies", displayName: "Antirrábica", descriptionText: "Protege contra a Raiva. Obrigatoria por lei.", defaultIntervalDays: 365, isSystemDefault: true),
                VaccineCatalogItem(codeName: "felv_single", displayName: "Vacina FeLV (Isolada)", descriptionText: "Imunização específica contra o vírus da leucemia felina.", defaultIntervalDays: 365, isSystemDefault: true)
            ]
            
            for item in defaultItems {
                context.insert(item)
            }
            try? context.save()
        }
    }
}
