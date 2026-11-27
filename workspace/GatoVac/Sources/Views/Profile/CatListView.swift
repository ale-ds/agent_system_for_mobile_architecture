import SwiftUI
import SwiftData

public struct CatListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \CatProfile.name) private var cats: [CatProfile]
    
    @State private var showingAddCatSheet: Bool = false
    
    public init() {}
    
    public var body: some View {
        NavigationStack {
            Group {
                if cats.isEmpty {
                    EmptyStateView(
                        systemImageName: "cat.fill",
                        title: "Nenhum felino cadastrado",
                        description: "Adicione o perfil dos seus gatos para organizar o controle de vacinas.",
                        actionButtonTitle: "Cadastrar Gato"
                    ) {
                        showingAddCatSheet = true
                    }
                } else {
                    ScrollView {
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: SpacingTokens.md) {
                            ForEach(cats) { cat in
                                NavigationLink(destination: CatDetailView(cat: cat)) {
                                    CatGridCard(cat: cat)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(SpacingTokens.md)
                    }
                    .background(Color(.systemGroupedBackground))
                }
            }
            .navigationTitle("Meus Gatos")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button(action: { showingAddCatSheet = true }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                    .frame(minWidth: 44, minHeight: 44)
                    .accessibilityLabel("Cadastrar novo felino")
                    .accessibilityAddTraits(.isButton)
                }
            }
            .sheet(isPresented: $showingAddCatSheet) {
                AddCatView()
            }
        }
    }
}

private struct CatGridCard: View {
    let cat: CatProfile
    
    private var overallStatus: VaccineStatus {
        let records = cat.vaccineRecords ?? []
        let pending = records.filter { !$0.isApplied }
        guard let earliest = pending.min(by: { ($0.nextDoseDate ?? Date()) < ($1.nextDoseDate ?? Date()) }) else {
            return .upToDate
        }
        return earliest.computedStatus
    }
    
    var body: some View {
        VStack(spacing: SpacingTokens.sm) {
            CatAvatarView(
                photoFilename: cat.photoFilename,
                catName: cat.name,
                healthStatus: overallStatus,
                size: .medium,
                isInteractive: false
            )
            
            VStack(spacing: 2) {
                Text(cat.name)
                    .font(FontTokens.headline)
                    .foregroundColor(Color(.label))
                    .lineLimit(1)
                
                Text(cat.breed)
                    .font(FontTokens.caption1)
                    .foregroundColor(Color(.secondaryLabel))
                    .lineLimit(1)
            }
            
            PillBadge(status: overallStatus)
        }
        .padding(SpacingTokens.md)
        .frame(maxWidth: .infinity)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: SpacingTokens.cardCornerRadius))
        .overlay(
            RoundedRectangle(cornerRadius: SpacingTokens.cardCornerRadius)
                .stroke(Color(.systemGray5), lineWidth: 1)
        )
        .accessibilityLabel("Gato \(cat.name), raça \(cat.breed), status vacinal: \(overallStatus.titleText).")
        .accessibilityHint("Toque duas vezes para abrir o perfil completo.")
    }
}
