import SwiftUI
import SwiftData

public struct PassportPDFExportView: View {
    @Environment(\.dismiss) private var dismiss
    public let cat: CatProfile
    
    @State private var pdfURL: URL? = nil
    @State private var showingShareSheet: Bool = false
    
    public init(cat: CatProfile) {
        self.cat = cat
    }
    
    public var body: some View {
        NavigationStack {
            VStack(spacing: SpacingTokens.lg) {
                VStack(spacing: SpacingTokens.md) {
                    Image(systemName: "doc.text.fill")
                        .font(.system(size: 64))
                        .foregroundColor(ColorTokens.brandPrimaryColor)
                    
                    Text("Carteira de Vacinação Digital")
                        .font(FontTokens.title2)
                        .multilineTextAlignment(.center)
                    
                    Text("Documento em formato PDF gerado para o felino \(cat.name). Pronto para envio a veterinários ou hotéis felinos.")
                        .font(FontTokens.body)
                        .multilineTextAlignment(.center)
                        .foregroundColor(Color(.secondaryLabel))
                }
                .padding(SpacingTokens.xl)
                
                PrimaryButton(title: "Compartilhar / Salvar PDF", iconSystemName: "square.and.arrow.up") {
                    if let url = PDFExportService.shared.generatePDF(for: cat, records: cat.vaccineRecords ?? []) {
                        pdfURL = url
                        showingShareSheet = true
                    }
                }
                .padding(.horizontal, SpacingTokens.xl)
                
                Spacer()
            }
            .padding(.top, SpacingTokens.xl)
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Exportar PDF")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Concluir") { dismiss() }
                        .frame(minWidth: 44, minHeight: 44)
                }
            }
            .sheet(isPresented: $showingShareSheet) {
                if let url = pdfURL {
                    ShareSheet(activityItems: [url])
                }
            }
        }
    }
}
