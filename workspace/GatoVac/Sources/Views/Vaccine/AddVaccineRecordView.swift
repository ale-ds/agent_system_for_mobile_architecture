import SwiftUI
import SwiftData
import PhotosUI

public struct AddVaccineRecordView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @Query(sort: \CatProfile.name) private var cats: [CatProfile]
    @Query(sort: \VaccineCatalogItem.displayName) private var catalogItems: [VaccineCatalogItem]
    
    @State private var selectedCat: CatProfile?
    @State private var selectedCatalogItem: VaccineCatalogItem?
    @State private var customVaccineName: String = ""
    @State private var useCatalogItem: Bool = true
    
    @State private var applicationDate: Date = Date()
    @State private var hasNextDose: Bool = true
    @State private var nextDoseDate: Date = Calendar.current.date(byAdding: .year, value: 1, to: Date()) ?? Date()
    
    @State private var batchNumber: String = ""
    @State private var manufacturer: String = ""
    @State private var veterinarianName: String = ""
    @State private var clinicName: String = ""
    @State private var isApplied: Bool = true
    @State private var notes: String = ""
    
    @State private var selectedPhotoItem: PhotosPickerItem? = nil
    @State private var selectedImage: UIImage? = nil
    
    public init(preselectedCat: CatProfile? = nil) {
        _selectedCat = State(initialValue: preselectedCat)
    }
    
    public var body: some View {
        NavigationStack {
            Form {
                Section("Gato Beneficiário") {
                    if cats.isEmpty {
                        Text("Cadastre um gato primeiro.")
                            .foregroundColor(.red)
                    } else {
                        Picker("Selecione o Felino", selection: $selectedCat) {
                            Text("Selecione...").tag(CatProfile?.none)
                            ForEach(cats) { cat in
                                Text(cat.name).tag(CatProfile?.some(cat))
                            }
                        }
                    }
                }
                
                Section("Dados da Vacina") {
                    Toggle("Escolher do Catálogo Felino", isOn: $useCatalogItem)
                    
                    if useCatalogItem {
                        Picker("Vacina do Catálogo", selection: $selectedCatalogItem) {
                            Text("Selecione...").tag(VaccineCatalogItem?.none)
                            ForEach(catalogItems) { item in
                                Text(item.displayName).tag(VaccineCatalogItem?.some(item))
                            }
                        }
                        .onChange(of: selectedCatalogItem) { _, newItem in
                            if let interval = newItem?.defaultIntervalDays, hasNextDose {
                                nextDoseDate = Calendar.current.date(byAdding: .day, value: interval, to: applicationDate) ?? nextDoseDate
                            }
                        }
                    } else {
                        TextField("Nome da Vacina", text: $customVaccineName)
                    }
                    
                    Toggle("Já Foi Aplicada", isOn: $isApplied)
                    
                    DatePicker("Data de Aplicação", selection: $applicationDate, displayedComponents: [.date])
                        .onChange(of: applicationDate) { _, newDate in
                            if let interval = selectedCatalogItem?.defaultIntervalDays, hasNextDose {
                                nextDoseDate = Calendar.current.date(byAdding: .day, value: interval, to: newDate) ?? nextDoseDate
                            }
                        }
                }
                
                Section("Reforço / Próxima Dose") {
                    Toggle("Agendar Reforço", isOn: $hasNextDose)
                    
                    if hasNextDose {
                        DatePicker("Data do Reforço", selection: $nextDoseDate, displayedComponents: [.date])
                    }
                }
                
                Section("Informações Adicionais (Opcional)") {
                    TextField("Número do Lote", text: $batchNumber)
                    TextField("Fabricante / Laboratório", text: $manufacturer)
                    TextField("Nome do Veterinário", text: $veterinarianName)
                    TextField("Clínica Veterinária", text: $clinicName)
                    TextField("Observações Gerais", text: $notes)
                }
                
                Section("Comprovante / Rótulo") {
                    HStack {
                        if let image = selectedImage {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFit()
                                .frame(height: 80)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        
                        PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                            HStack {
                                Image(systemName: "photo.badge.plus")
                                Text(selectedImage == nil ? "Anexar Foto do Rótulo" : "Alterar Imagem")
                            }
                        }
                        .frame(minWidth: 44, minHeight: 44)
                        .onChange(of: selectedPhotoItem) { _, newItem in
                            Task {
                                if let data = try? await newItem?.loadTransferable(type: Data.self),
                                   let uiImage = UIImage(data: data) {
                                    selectedImage = uiImage
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Registrar Vacina")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                        .frame(minWidth: 44, minHeight: 44)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Salvar") {
                        saveVaccineRecord()
                    }
                    .disabled(!canSave)
                    .frame(minWidth: 44, minHeight: 44)
                }
            }
            .onAppear {
                if selectedCat == nil, let first = cats.first {
                    selectedCat = first
                }
                if selectedCatalogItem == nil, let firstCatalog = catalogItems.first {
                    selectedCatalogItem = firstCatalog
                }
            }
        }
    }
    
    private var canSave: Bool {
        guard let _ = selectedCat else { return false }
        if useCatalogItem {
            return selectedCatalogItem != nil
        } else {
            return !customVaccineName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
    }
    
    private func saveVaccineRecord() {
        guard let cat = selectedCat else { return }
        
        let vaccineNameStr: String
        let category: VaccineCategory
        
        if useCatalogItem, let item = selectedCatalogItem {
            vaccineNameStr = item.displayName
            category = VaccineCategory(rawValue: item.codeName) ?? .custom
        } else {
            vaccineNameStr = customVaccineName.trimmingCharacters(in: .whitespacesAndNewlines)
            category = .custom
        }
        
        var photoFilename: String? = nil
        if let img = selectedImage {
            photoFilename = ImageStoreService.shared.saveImage(img)
        }
        
        let record = VaccineRecord(
            vaccineName: vaccineNameStr,
            category: category,
            applicationDate: applicationDate,
            nextDoseDate: hasNextDose ? nextDoseDate : nil,
            batchNumber: batchNumber.isEmpty ? nil : batchNumber,
            manufacturer: manufacturer.isEmpty ? nil : manufacturer,
            veterinarianName: veterinarianName.isEmpty ? nil : veterinarianName,
            clinicName: clinicName.isEmpty ? nil : clinicName,
            photoFilename: photoFilename,
            isApplied: isApplied,
            notes: notes.isEmpty ? nil : notes,
            cat: cat
        )
        
        modelContext.insert(record)
        try? modelContext.save()
        
        if hasNextDose {
            NotificationService.shared.scheduleVaccineReminder(for: record, catName: cat.name)
        }
        
        dismiss()
    }
}
