import SwiftUI
import SwiftData
import PhotosUI

public struct AddCatView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var name: String = ""
    @State private var birthDate: Date = Date()
    @State private var hasBirthDate: Bool = false
    @State private var isEstimatedAge: Bool = false
    @State private var gender: Gender = .unknown
    @State private var breed: String = "SRD"
    @State private var coatColor: String = ""
    @State private var microchipNumber: String = ""
    @State private var isNeutered: Bool = false
    @State private var fivFelvStatus: FivFelvStatus = .untested
    
    @State private var selectedPhotoItem: PhotosPickerItem? = nil
    @State private var selectedImage: UIImage? = nil
    
    public init() {}
    
    public var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        Spacer()
                        VStack(spacing: SpacingTokens.xs) {
                            if let selectedImage = selectedImage {
                                Image(uiImage: selectedImage)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 90, height: 90)
                                    .clipShape(Circle())
                            } else {
                                ZStack {
                                    Circle().fill(ColorTokens.brandPrimaryColor.opacity(0.15))
                                    Image(systemName: "camera.fill")
                                        .font(.system(size: 32))
                                        .foregroundColor(ColorTokens.brandPrimaryColor)
                                }
                                .frame(width: 90, height: 90)
                            }
                            
                            PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                                Text(selectedImage == nil ? "Adicionar Foto" : "Alterar Foto")
                                    .font(FontTokens.caption1)
                                    .foregroundColor(ColorTokens.brandPrimaryColor)
                            }
                            .frame(minWidth: 44, minHeight: 44)
                            .contentShape(Rectangle())
                            .accessibilityLabel("Foto de perfil do felino")
                            .accessibilityHint("Toque duas vezes para selecionar uma foto da galeria.")
                            .accessibilityAddTraits(.isButton)
                            .onChange(of: selectedPhotoItem) { _, newItem in
                                Task {
                                    if let data = try? await newItem?.loadTransferable(type: Data.self),
                                       let uiImage = UIImage(data: data) {
                                        selectedImage = uiImage
                                    }
                                }
                            }
                        }
                        Spacer()
                    }
                    .listRowBackground(Color.clear)
                }
                
                Section("Identificação") {
                    TextField("Nome do Gato", text: $name)
                        .accessibilityLabel("Nome do felino")
                    
                    Picker("Sexo", selection: $gender) {
                        ForEach(Gender.allCases) { g in
                            Text(g.displayName).tag(g)
                        }
                    }
                    
                    TextField("Raça (ex: SRD, Persa, Siamês)", text: $breed)
                        .accessibilityLabel("Raça do felino")
                    
                    TextField("Cor / Pelagem (opcional)", text: $coatColor)
                        .accessibilityLabel("Cor ou pelagem do felino")
                }
                
                Section("Idade e Saúde") {
                    Toggle("Informar Data de Nascimento", isOn: $hasBirthDate)
                    
                    if hasBirthDate {
                        DatePicker("Nascimento", selection: $birthDate, displayedComponents: [.date])
                            .accessibilityLabel("Data de nascimento do felino")
                    }
                    
                    Toggle("Idade Estimada", isOn: $isEstimatedAge)
                        .accessibilityLabel("Marcar data de nascimento como idade estimada")
                    
                    Toggle("Castrado(a)", isOn: $isNeutered)
                        .accessibilityLabel("Status de castração")
                    
                    Picker("Exame FIV / FeLV", selection: $fivFelvStatus) {
                        ForEach(FivFelvStatus.allCases) { status in
                            Text(status.displayName).tag(status)
                        }
                    }
                    
                    TextField("Número do Microchip (opcional)", text: $microchipNumber)
                        .accessibilityLabel("Número do microchip")
                }
            }
            .navigationTitle("Novo Felino")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") {
                        dismiss()
                    }
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(Rectangle())
                    .accessibilityLabel("Cancelar cadastro")
                    .accessibilityAddTraits(.isButton)
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Salvar") {
                        saveCat()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(Rectangle())
                    .accessibilityLabel("Salvar perfil")
                    .accessibilityAddTraits(.isButton)
                }
            }
        }
    }
    
    private func saveCat() {
        var photoFilename: String? = nil
        if let image = selectedImage {
            photoFilename = ImageStoreService.shared.saveImage(image)
        }
        
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedBreed = breed.trimmingCharacters(in: .whitespacesAndNewlines)
        
        let cat = CatProfile(
            name: trimmedName,
            birthDate: hasBirthDate ? birthDate : nil,
            isEstimatedAge: isEstimatedAge,
            gender: gender,
            breed: trimmedBreed.isEmpty ? "SRD" : trimmedBreed,
            coatColor: coatColor.isEmpty ? nil : coatColor,
            microchipNumber: microchipNumber.isEmpty ? nil : microchipNumber,
            isNeutered: isNeutered,
            fivFelvStatus: fivFelvStatus,
            photoFilename: photoFilename
        )
        
        modelContext.insert(cat)
        try? modelContext.save()
        
        seedDefaultVaccines(for: cat)
        
        dismiss()
    }
    
    private func seedDefaultVaccines(for cat: CatProfile) {
        let v4Record = VaccineRecord(
            vaccineName: "Quádrupla Felina (V4)",
            category: .v4,
            applicationDate: Date(),
            nextDoseDate: Calendar.current.date(byAdding: .day, value: 30, to: Date()),
            isApplied: false,
            notes: "Protocolo inicial sugerido",
            cat: cat
        )
        
        let rabiesRecord = VaccineRecord(
            vaccineName: "Antirrábica",
            category: .rabies,
            applicationDate: Date(),
            nextDoseDate: Calendar.current.date(byAdding: .day, value: 365, to: Date()),
            isApplied: false,
            notes: "Reforço anual sugerido",
            cat: cat
        )
        
        modelContext.insert(v4Record)
        modelContext.insert(rabiesRecord)
        try? modelContext.save()
        
        NotificationService.shared.scheduleVaccineReminder(for: v4Record, catName: cat.name)
        NotificationService.shared.scheduleVaccineReminder(for: rabiesRecord, catName: cat.name)
    }
}
