import SwiftUI
import SwiftData
import PhotosUI

public struct EditCatView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @Bindable public var cat: CatProfile
    
    @State private var name: String
    @State private var birthDate: Date
    @State private var hasBirthDate: Bool
    @State private var isEstimatedAge: Bool
    @State private var gender: Gender
    @State private var breed: String
    @State private var coatColor: String
    @State private var microchipNumber: String
    @State private var isNeutered: Bool
    @State private var fivFelvStatus: FivFelvStatus
    
    @State private var selectedPhotoItem: PhotosPickerItem? = nil
    @State private var selectedImage: UIImage? = nil
    @State private var removePhotoFlag: Bool = false
    
    public init(cat: CatProfile) {
        self.cat = cat
        _name = State(initialValue: cat.name)
        _birthDate = State(initialValue: cat.birthDate ?? Date())
        _hasBirthDate = State(initialValue: cat.birthDate != nil)
        _isEstimatedAge = State(initialValue: cat.isEstimatedAge)
        _gender = State(initialValue: cat.gender)
        _breed = State(initialValue: cat.breed)
        _coatColor = State(initialValue: cat.coatColor ?? "")
        _microchipNumber = State(initialValue: cat.microchipNumber ?? "")
        _isNeutered = State(initialValue: cat.isNeutered)
        _fivFelvStatus = State(initialValue: cat.fivFelvStatus)
    }
    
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
                            } else if !removePhotoFlag, let filename = cat.photoFilename, let img = ImageStoreService.shared.loadImage(named: filename) {
                                Image(uiImage: img)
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
                                Text("Alterar Foto")
                                    .font(FontTokens.caption1)
                                    .foregroundColor(ColorTokens.brandPrimaryColor)
                            }
                            .frame(minWidth: 44, minHeight: 44)
                            .contentShape(Rectangle())
                            .onChange(of: selectedPhotoItem) { _, newItem in
                                Task {
                                    if let data = try? await newItem?.loadTransferable(type: Data.self),
                                       let uiImage = UIImage(data: data) {
                                        selectedImage = uiImage
                                        removePhotoFlag = false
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
                    Picker("Sexo", selection: $gender) {
                        ForEach(Gender.allCases) { g in
                            Text(g.displayName).tag(g)
                        }
                    }
                    TextField("Raça", text: $breed)
                    TextField("Cor / Pelagem", text: $coatColor)
                }
                
                Section("Idade e Saúde") {
                    Toggle("Informar Data de Nascimento", isOn: $hasBirthDate)
                    if hasBirthDate {
                        DatePicker("Nascimento", selection: $birthDate, displayedComponents: [.date])
                    }
                    Toggle("Idade Estimada", isOn: $isEstimatedAge)
                    Toggle("Castrado(a)", isOn: $isNeutered)
                    Picker("Exame FIV / FeLV", selection: $fivFelvStatus) {
                        ForEach(FivFelvStatus.allCases) { status in
                            Text(status.displayName).tag(status)
                        }
                    }
                    TextField("Número do Microchip", text: $microchipNumber)
                }
            }
            .navigationTitle("Editar Felino")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                        .frame(minWidth: 44, minHeight: 44)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Salvar") {
                        updateCat()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                    .frame(minWidth: 44, minHeight: 44)
                }
            }
        }
    }
    
    private func updateCat() {
        if let image = selectedImage {
            if let old = cat.photoFilename {
                ImageStoreService.shared.deleteImage(named: old)
            }
            cat.photoFilename = ImageStoreService.shared.saveImage(image)
        }
        
        cat.name = name.trimmingCharacters(in: .whitespaces)
        cat.birthDate = hasBirthDate ? birthDate : nil
        cat.isEstimatedAge = isEstimatedAge
        cat.gender = gender
        cat.breed = breed.isEmpty ? "SRD" : breed
        cat.coatColor = coatColor.isEmpty ? nil : coatColor
        cat.microchipNumber = microchipNumber.isEmpty ? nil : microchipNumber
        cat.isNeutered = isNeutered
        cat.fivFelvStatus = fivFelvStatus
        cat.updatedAt = Date()
        
        try? modelContext.save()
        dismiss()
    }
}
