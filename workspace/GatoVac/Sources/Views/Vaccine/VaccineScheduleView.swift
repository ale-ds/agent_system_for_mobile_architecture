import SwiftUI
import SwiftData

public enum ScheduleScope: String, CaseIterable, Identifiable {
    case overdue = "Atrasadas"
    case upcoming = "Próximas (30d)"
    case all = "Todas"
    
    public var id: String { rawValue }
}

public struct VaccineScheduleView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var records: [VaccineRecord]
    
    @State private var selectedScope: ScheduleScope = .upcoming
    @State private var showingAddVaccineSheet: Bool = false
    
    public init() {}
    
    private var filteredRecords: [VaccineRecord] {
        let sorted = records.sorted(by: { ($0.nextDoseDate ?? Date()) < ($1.nextDoseDate ?? Date()) })
        switch selectedScope {
        case .overdue:
            return sorted.filter { record in
                guard let next = record.nextDoseDate else { return false }
                return !record.isApplied || next < Date()
            }
        case .upcoming:
            return sorted.filter { record in
                guard let next = record.nextDoseDate else { return false }
                let thirtyDaysFromNow = Calendar.current.date(byAdding: .day, value: 30, to: Date()) ?? Date()
                return next <= thirtyDaysFromNow
            }
        case .all:
            return sorted
        }
    }
    
    public var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Scope Picker
                Picker("Filtro de Período", selection: $selectedScope) {
                    ForEach(ScheduleScope.allCases) { scope in
                        Text(scope.rawValue).tag(scope)
                    }
                }
                .pickerStyle(.segmented)
                .padding(SpacingTokens.md)
                .background(Color(.systemGroupedBackground))
                
                if filteredRecords.isEmpty {
                    EmptyStateView(
                        systemImageName: "calendar.badge.clock",
                        title: "Nenhum lembrete para esta exibição",
                        description: "Todas as vacinas dos seus felinos estão organizadas ou nenhuma dose foi agendada.",
                        actionButtonTitle: "Registrar Vacina"
                    ) {
                        showingAddVaccineSheet = true
                    }
                } else {
                    List {
                        ForEach(filteredRecords, id: \.id) { record in
                            if let cat = record.cat {
                                VaccineStatusCard(
                                    record: record,
                                    cat: cat,
                                    onQuickApply: record.isApplied ? nil : {
                                        markAsApplied(record: record)
                                    },
                                    onTapDetails: {}
                                )
                                .listRowSeparator(.hidden)
                                .listRowBackground(Color.clear)
                                .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                            }
                        }
                    }
                    .listStyle(.plain)
                    .background(Color(.systemGroupedBackground))
                }
            }
            .navigationTitle("Calendário Vacinal")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button(action: { showingAddVaccineSheet = true }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                    .frame(minWidth: 44, minHeight: 44)
                    .accessibilityLabel("Registrar nova vacina")
                }
            }
            .sheet(isPresented: $showingAddVaccineSheet) {
                AddVaccineRecordView()
            }
        }
    }
    
    private func markAsApplied(record: VaccineRecord) {
        record.isApplied = true
        record.applicationDate = Date()
        
        // Calculate next annual dose automatically
        let nextYear = Calendar.current.date(byAdding: .year, value: 1, to: Date())
        record.nextDoseDate = nextYear
        
        try? modelContext.save()
        
        if let catName = record.cat?.name {
            NotificationService.shared.scheduleVaccineReminder(for: record, catName: catName)
        }
    }
}
