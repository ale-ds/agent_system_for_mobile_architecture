import SwiftUI
import SwiftData

public struct CatDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable public var cat: CatProfile
    
    @State private var showingEditSheet: Bool = false
    @State private var showingAddVaccineSheet: Bool = false
    @State private var showingPDFExportSheet: Bool = false
    @State private var copiedMicrochipAlert: Bool = false
    
    public init(cat: CatProfile) {
        self.cat = cat
    }
    
    public var body: some View {
        ScrollView {
            VStack(spacing: SpacingTokens.lg) {
                // Header Card
                VStack(spacing: SpacingTokens.md) {
                    CatAvatarView(
                        photoFilename: cat.photoFilename,
                        catName: cat.name,
                        healthStatus: nil,
                        size: .large,
                        isInteractive: false
                    )
                    
                    VStack(spacing: SpacingTokens.xxs) {
                        Text(cat.name)
                            .font(FontTokens.title1)
                            .foregroundColor(Color(.label))
                        
                        Text("\(cat.breed) • \(cat.gender.displayName)")
                            .font(FontTokens.subheadline)
                            .foregroundColor(Color(.secondaryLabel))
                    }
                    
                    // Info Chips Grid
                    HStack(spacing: SpacingTokens.sm) {
                        infoChip(title: "Idade", value: cat.formattedAge, icon: "calendar")
                        infoChip(title: "Castrado(a)", value: cat.isNeutered ? "Sim" : "Não", icon: "heart.fill")
                    }
                    
                    HStack(spacing: SpacingTokens.sm) {
                        infoChip(title: "FIV / FeLV", value: cat.fivFelvStatus.displayName, icon: "cross.case.fill")
                    }
                    
                    if let microchip = cat.microchipNumber, !microchip.isEmpty {
                        Button(action: {
                            UIPasteboard.general.string = microchip
                            copiedMicrochipAlert = true
                        }) {
                            HStack {
                                Image(systemName: "number.square.fill")
                                    .foregroundColor(ColorTokens.brandPrimaryColor)
                                Text("Microchip: \(microchip)")
                                    .font(FontTokens.callout)
                                    .foregroundColor(Color(.label))
                                Spacer()
                                Image(systemName: "doc.on.doc")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .padding(SpacingTokens.sm)
                            .background(Color(.tertiarySystemGroupedBackground))
                            .clipShape(RoundedRectangle(cornerRadius: SpacingTokens.buttonCornerRadius))
                        }
                        .frame(minHeight: 44)
                        .accessibilityLabel("Número do microchip: \(microchip)")
                        .accessibilityHint("Toque duas vezes para copiar o número.")
                    }
                }
                .padding(SpacingTokens.md)
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: SpacingTokens.cardCornerRadius))
                .padding(.horizontal, SpacingTokens.md)
                
                // Actions Bar
                HStack(spacing: SpacingTokens.md) {
                    PrimaryButton(title: "Nova Vacina", iconSystemName: "syringe.fill") {
                        showingAddVaccineSheet = true
                    }
                    
                    SecondaryButton(title: "Exportar PDF", iconSystemName: "doc.text.fill") {
                        showingPDFExportSheet = true
                    }
                }
                .padding(.horizontal, SpacingTokens.md)
                
                // Vaccine History Section
                VStack(alignment: .leading, spacing: SpacingTokens.md) {
                    HStack {
                        Text("Histórico de Vacinas")
                            .font(FontTokens.title2)
                        Spacer()
                    }
                    .padding(.horizontal, SpacingTokens.md)
                    
                    let records = cat.vaccineRecords ?? []
                    if records.isEmpty {
                        EmptyStateView(
                            systemImageName: "syringe",
                            title: "Nenhum registro",
                            description: "Adicione a primeira vacina deste felino.",
                            actionButtonTitle: "Adicionar Vacina"
                        ) {
                            showingAddVaccineSheet = true
                        }
                    } else {
                        VStack(spacing: SpacingTokens.sm) {
                            ForEach(records.sorted(by: { $0.applicationDate > $1.applicationDate }), id: \.id) { record in
                                VaccineHistoryRow(record: record)
                            }
                        }
                        .padding(.horizontal, SpacingTokens.md)
                    }
                }
            }
            .padding(.vertical, SpacingTokens.md)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(cat.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(action: { showingEditSheet = true }) {
                    Image(systemName: "pencil.circle.fill")
                        .font(.title2)
                }
                .frame(minWidth: 44, minHeight: 44)
                .accessibilityLabel("Editar perfil de \(cat.name)")
                .accessibilityAddTraits(.isButton)
            }
        }
        .sheet(isPresented: $showingEditSheet) {
            EditCatView(cat: cat)
        }
        .sheet(isPresented: $showingAddVaccineSheet) {
            AddVaccineRecordView(preselectedCat: cat)
        }
        .sheet(isPresented: $showingPDFExportSheet) {
            PassportPDFExportView(cat: cat)
        }
        .alert("Microchip copiado", isPresented: $copiedMicrochipAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("O número do microchip foi copiado para a área de transferência.")
        }
    }
    
    @ViewBuilder
    private func infoChip(title: String, value: String, icon: String) -> some View {
        HStack(spacing: SpacingTokens.xs) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(ColorTokens.brandPrimaryColor)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(FontTokens.caption2)
                    .foregroundColor(Color(.secondaryLabel))
                Text(value)
                    .font(FontTokens.callout)
                    .foregroundColor(Color(.label))
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
        }
        .padding(SpacingTokens.sm)
        .background(Color(.tertiarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: SpacingTokens.buttonCornerRadius))
    }
}

private struct VaccineHistoryRow: View {
    let record: VaccineRecord
    
    var body: some View {
        HStack(spacing: SpacingTokens.md) {
            ZStack {
                Circle()
                    .fill(record.isApplied ? ColorTokens.statusUpToDate.opacity(0.15) : ColorTokens.statusDueSoon.opacity(0.15))
                Image(systemName: record.isApplied ? "checkmark" : "clock")
                    .foregroundColor(record.isApplied ? ColorTokens.statusUpToDate : ColorTokens.statusDueSoon)
                    .font(.caption.bold())
            }
            .frame(width: 36, height: 36)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(record.vaccineName)
                    .font(FontTokens.headline)
                    .foregroundColor(Color(.label))
                
                Text("Aplicada em: \(record.applicationDate.formatted(date: .numeric, time: .omitted))")
                    .font(FontTokens.caption1)
                    .foregroundColor(Color(.secondaryLabel))
                
                if let next = record.nextDoseDate {
                    Text("Reforço: \(next.formatted(date: .numeric, time: .omitted))")
                        .font(FontTokens.caption1)
                        .foregroundColor(ColorTokens.brandPrimaryColor)
                }
            }
            
            Spacer()
            
            if record.isApplied {
                PillBadge(status: .upToDate, customText: "Aplicada")
            } else {
                PillBadge(status: record.computedStatus)
            }
        }
        .padding(SpacingTokens.md)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: SpacingTokens.cardCornerRadius))
        .accessibilityLabel("Vacina \(record.vaccineName), aplicada em \(record.applicationDate.formatted(date: .numeric, time: .omitted)).")
    }
}
