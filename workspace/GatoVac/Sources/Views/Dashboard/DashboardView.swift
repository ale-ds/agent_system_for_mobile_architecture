import SwiftUI
import SwiftData

public struct DashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \CatProfile.name) private var cats: [CatProfile]
    @Query(sort: \VaccineRecord.applicationDate) private var allRecords: [VaccineRecord]
    
    @State private var selectedCatId: UUID? = nil
    @State private var showingAddCatSheet: Bool = false
    @State private var showingAddVaccineSheet: Bool = false
    @State private var showingPDFExportSheet: Bool = false
    
    public init() {}
    
    private var activeCat: CatProfile? {
        if let id = selectedCatId, let found = cats.first(where: { $0.id == id }) {
            return found
        }
        return cats.first
    }
    
    private var upcomingVaccinesForActiveCat: [VaccineRecord] {
        guard let cat = activeCat else { return [] }
        let records = cat.vaccineRecords ?? []
        return records.filter { !$0.isApplied || ($0.nextDoseDate ?? Date()) >= Date() }
            .sorted(by: { ($0.nextDoseDate ?? Date()) < ($1.nextDoseDate ?? Date()) })
    }
    
    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: SpacingTokens.lg) {
                    if cats.isEmpty {
                        EmptyStateView(
                            systemImageName: "cat.fill",
                            title: "Bem-vindo ao GatoVac!",
                            description: "Organize o controle sanitário e vacinal dos seus felinos com facilidade e privacidade.",
                            actionButtonTitle: "Cadastrar Primeiro Gato"
                        ) {
                            showingAddCatSheet = true
                        }
                        .padding(.top, 40)
                    } else {
                        // Profile Switcher Carousel
                        VStack(alignment: .leading, spacing: SpacingTokens.xs) {
                            Text("Meus Felinos")
                                .font(FontTokens.title3)
                                .padding(.horizontal, SpacingTokens.md)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: SpacingTokens.sm) {
                                    ForEach(cats) { cat in
                                        ProfileSwitcherCard(
                                            cat: cat,
                                            isSelected: cat.id == (activeCat?.id ?? UUID())
                                        ) {
                                            selectedCatId = cat.id
                                        }
                                    }
                                    
                                    Button(action: { showingAddCatSheet = true }) {
                                        VStack(spacing: SpacingTokens.xs) {
                                            ZStack {
                                                Circle().fill(ColorTokens.brandPrimaryColor.opacity(0.15))
                                                Image(systemName: "plus")
                                                    .font(.title2)
                                                    .foregroundColor(ColorTokens.brandPrimaryColor)
                                            }
                                            .frame(width: 64, height: 64)
                                            
                                            Text("Novo Gato")
                                                .font(FontTokens.callout)
                                                .foregroundColor(ColorTokens.brandPrimaryColor)
                                        }
                                        .padding(SpacingTokens.sm)
                                        .frame(width: 90, height: 110)
                                        .background(Color(.secondarySystemGroupedBackground))
                                        .clipShape(RoundedRectangle(cornerRadius: SpacingTokens.cardCornerRadius))
                                    }
                                    .buttonStyle(.plain)
                                }
                                .padding(.horizontal, SpacingTokens.md)
                            }
                        }
                        
                        // Active Cat Health Summary Card
                        if let cat = activeCat {
                            VStack(alignment: .leading, spacing: SpacingTokens.md) {
                                HStack(spacing: SpacingTokens.md) {
                                    CatAvatarView(
                                        photoFilename: cat.photoFilename,
                                        catName: cat.name,
                                        healthStatus: overallStatus(for: cat),
                                        size: .large,
                                        isInteractive: false
                                    )
                                    
                                    VStack(alignment: .leading, spacing: SpacingTokens.xxs) {
                                        Text(cat.name)
                                            .font(FontTokens.title2)
                                            .foregroundColor(Color(.label))
                                        
                                        Text("Raça: \(cat.breed)")
                                            .font(FontTokens.subheadline)
                                            .foregroundColor(Color(.secondaryLabel))
                                        
                                        Text("FIV/FeLV: \(cat.fivFelvStatus.displayName)")
                                            .font(FontTokens.footnote)
                                            .foregroundColor(Color(.secondaryLabel))
                                    }
                                    Spacer()
                                }
                                
                                Divider()
                                
                                HStack(spacing: SpacingTokens.md) {
                                    PrimaryButton(title: "Registrar Vacina", iconSystemName: "syringe.fill") {
                                        showingAddVaccineSheet = true
                                    }
                                    
                                    SecondaryButton(title: "Carteira PDF", iconSystemName: "doc.text.fill") {
                                        showingPDFExportSheet = true
                                    }
                                }
                            }
                            .padding(SpacingTokens.md)
                            .background(Color(.secondarySystemGroupedBackground))
                            .clipShape(RoundedRectangle(cornerRadius: SpacingTokens.cardCornerRadius))
                            .padding(.horizontal, SpacingTokens.md)
                        }
                        
                        // Upcoming Vaccines Timeline Section
                        if let cat = activeCat {
                            VStack(alignment: .leading, spacing: SpacingTokens.md) {
                                HStack {
                                    Text("Próximas Vacinas de \(cat.name)")
                                        .font(FontTokens.title3)
                                    Spacer()
                                }
                                .padding(.horizontal, SpacingTokens.md)
                                
                                let upcoming = upcomingVaccinesForActiveCat
                                if upcoming.isEmpty {
                                    EmptyStateView(
                                        systemImageName: "checkmark.shield.fill",
                                        title: "Tudo em dia!",
                                        description: "Nenhuma vacina pendente para este felino no momento.",
                                        actionButtonTitle: "Adicionar Nova Dose"
                                    ) {
                                        showingAddVaccineSheet = true
                                    }
                                } else {
                                    VStack(spacing: SpacingTokens.sm) {
                                        ForEach(upcoming, id: \.id) { record in
                                            VaccineStatusCard(
                                                record: record,
                                                cat: cat,
                                                onQuickApply: record.isApplied ? nil : {
                                                    markAsApplied(record: record)
                                                },
                                                onTapDetails: {}
                                            )
                                        }
                                    }
                                    .padding(.horizontal, SpacingTokens.md)
                                }
                            }
                        }
                    }
                }
                .padding(.vertical, SpacingTokens.md)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("PurrVax")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button(action: { showingAddVaccineSheet = true }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                    .frame(minWidth: 44, minHeight: 44)
                    .accessibilityLabel("Adicionar nova vacina")
                }
            }
            .sheet(isPresented: $showingAddCatSheet) {
                AddCatView()
            }
            .sheet(isPresented: $showingAddVaccineSheet) {
                AddVaccineRecordView(preselectedCat: activeCat)
            }
            .sheet(isPresented: $showingPDFExportSheet) {
                if let cat = activeCat {
                    PassportPDFExportView(cat: cat)
                }
            }
        }
    }
    
    private func overallStatus(for cat: CatProfile) -> VaccineStatus {
        let records = cat.vaccineRecords ?? []
        let pending = records.filter { !$0.isApplied }
        guard let earliest = pending.min(by: { ($0.nextDoseDate ?? Date()) < ($1.nextDoseDate ?? Date()) }) else {
            return .upToDate
        }
        return earliest.computedStatus
    }
    
    private func markAsApplied(record: VaccineRecord) {
        record.isApplied = true
        record.applicationDate = Date()
        record.nextDoseDate = Calendar.current.date(byAdding: .year, value: 1, to: Date())
        try? modelContext.save()
        
        if let catName = record.cat?.name {
            NotificationService.shared.scheduleVaccineReminder(for: record, catName: catName)
        }
    }
}
