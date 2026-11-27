import SwiftUI

public struct VaccineStatusCard: View {
    public let record: VaccineRecord
    public let cat: CatProfile
    public let onQuickApply: (() -> Void)?
    public let onTapDetails: () -> Void
    
    public init(
        record: VaccineRecord,
        cat: CatProfile,
        onQuickApply: (() -> Void)? = nil,
        onTapDetails: @escaping () -> Void
    ) {
        self.record = record
        self.cat = cat
        self.onQuickApply = onQuickApply
        self.onTapDetails = onTapDetails
    }
    
    private var statusText: String {
        record.computedStatus.titleText
    }
    
    private var formattedDueDate: String {
        guard let date = record.nextDoseDate else { return "Não agendada" }
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        formatter.locale = Locale(identifier: "pt_BR")
        return formatter.string(from: date)
    }
    
    public var body: some View {
        Button(action: onTapDetails) {
            VStack(alignment: .leading, spacing: SpacingTokens.xs) {
                AdaptiveStack(horizontalAlignment: .leading, verticalAlignment: .center, spacing: SpacingTokens.xs) {
                    VStack(alignment: .leading, spacing: SpacingTokens.xxs) {
                        Text(record.vaccineName)
                            .font(FontTokens.title3)
                            .foregroundColor(Color(.label))
                            .lineLimit(nil)
                            .fixedSize(horizontal: false, vertical: true)
                        
                        Text("Gato: \(cat.name)")
                            .font(FontTokens.subheadline)
                            .foregroundColor(Color(.secondaryLabel))
                    }
                    
                    Spacer(minLength: 0)
                    
                    PillBadge(status: record.computedStatus)
                }
                
                Divider()
                
                HStack {
                    Image(systemName: "calendar")
                        .font(.caption)
                        .foregroundColor(Color(.secondaryLabel))
                    Text("Reforço previsto: \(formattedDueDate)")
                        .font(FontTokens.callout)
                        .foregroundColor(Color(.secondaryLabel))
                    
                    Spacer()
                    
                    if let quickApply = onQuickApply {
                        Button(action: quickApply) {
                            HStack(spacing: 4) {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 20))
                                Text("Aplicar")
                                    .font(FontTokens.caption1)
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(ColorTokens.statusUpToDate.opacity(0.15))
                            .foregroundColor(ColorTokens.statusUpToDate)
                            .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        .frame(minWidth: 44, minHeight: 44)
                        .contentShape(Rectangle())
                        .accessibilityLabel("Marcar vacina \(record.vaccineName) de \(cat.name) como aplicada")
                        .accessibilityHint("Confirma a aplicação da dose e remove a pendência.")
                        .accessibilityAddTraits(.isButton)
                    }
                }
            }
            .padding(SpacingTokens.md)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: SpacingTokens.cardCornerRadius))
            .overlay(
                RoundedRectangle(cornerRadius: SpacingTokens.cardCornerRadius)
                    .stroke(Color(.systemGray5), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Vacina \(record.vaccineName) para o gato \(cat.name). Vencimento: \(formattedDueDate). Status: \(statusText).")
        .accessibilityHint("Toque duas vezes para ver os detalhes da dose.")
        .accessibilityAddTraits(.isButton)
    }
}
