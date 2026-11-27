import SwiftUI
import PDFKit

@MainActor
public final class PDFExportService {
    public static let shared = PDFExportService()
    
    private init() {}
    
    public func generatePDF(for cat: CatProfile, records: [VaccineRecord]) -> URL? {
        let pdfView = PassportPDFDocumentView(cat: cat, records: records)
        let renderer = ImageRenderer(content: pdfView)
        renderer.scale = 2.0
        
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("Carteira_Vacitacao_\(cat.name).pdf")
        
        // A4 page size in points at 72 DPI: 595.2 x 841.8
        var pageRect = CGRect(x: 0, y: 0, width: 595.2, height: 841.8)
        
        let cfURL = url as CFURL
        guard let pdfContext = CGContext(cfURL, mediaBox: &pageRect, nil as CFDictionary?) else {
            return nil
        }
        
        pdfContext.beginPDFPage(nil)
        
        renderer.render { size, context in
            pdfContext.saveGState()
            context(pdfContext)
            pdfContext.restoreGState()
        }
        
        pdfContext.endPDFPage()
        pdfContext.closePDF()
        
        return url
    }
}

private struct PassportPDFDocumentView: View {
    let cat: CatProfile
    let records: [VaccineRecord]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            HStack(spacing: 16) {
                if let photoFilename = cat.photoFilename, let uiImage = ImageStoreService.shared.loadImage(named: photoFilename) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 70, height: 70)
                        .clipShape(Circle())
                } else {
                    ZStack {
                        Circle().fill(Color.orange.opacity(0.2))
                        Image(systemName: "cat.fill")
                            .font(.system(size: 30))
                            .foregroundColor(.orange)
                    }
                    .frame(width: 70, height: 70)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("GatoVac - Carteira de Vacinação Digital")
                        .font(.caption)
                        .foregroundColor(.gray)
                    Text(cat.name)
                        .font(.title2)
                        .fontWeight(.bold)
                    Text("Raça: \(cat.breed) | Sexo: \(cat.gender.displayName)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                Spacer()
            }
            .padding(.bottom, 8)
            
            Divider()
            
            // Basic Info Grid
            VStack(alignment: .leading, spacing: 6) {
                Text("Dados Cadastrais")
                    .font(.headline)
                
                HStack(spacing: 24) {
                    VStack(alignment: .leading) {
                        Text("Idade / Nascimento").font(.caption).foregroundColor(.secondary)
                        Text(cat.formattedAge).font(.subheadline).fontWeight(.bold)
                    }
                    VStack(alignment: .leading) {
                        Text("Castrado(a)").font(.caption).foregroundColor(.secondary)
                        Text(cat.isNeutered ? "Sim" : "Não").font(.subheadline).fontWeight(.bold)
                    }
                    VStack(alignment: .leading) {
                        Text("FIV / FeLV").font(.caption).foregroundColor(.secondary)
                        Text(cat.fivFelvStatus.displayName).font(.subheadline).fontWeight(.bold)
                    }
                }
                
                if let microchip = cat.microchipNumber, !microchip.isEmpty {
                    Text("Microchip: \(microchip)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
            .padding(.vertical, 4)
            
            Divider()
            
            // Vaccine Table
            VStack(alignment: .leading, spacing: 8) {
                Text("Histórico de Vacinação")
                    .font(.headline)
                
                if records.isEmpty {
                    Text("Nenhum registro de vacina cadastrado.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .italic()
                        .padding(.top, 8)
                } else {
                    VStack(spacing: 0) {
                        // Table Header
                        HStack {
                            Text("Vacina").fontWeight(.bold).frame(maxWidth: .infinity, alignment: .leading)
                            Text("Aplicação").fontWeight(.bold).frame(width: 90, alignment: .center)
                            Text("Reforço").fontWeight(.bold).frame(width: 90, alignment: .center)
                            Text("Lote").fontWeight(.bold).frame(width: 80, alignment: .center)
                        }
                        .font(.caption)
                        .padding(8)
                        .background(Color.gray.opacity(0.15))
                        
                        ForEach(records, id: \.id) { record in
                            HStack {
                                Text(record.vaccineName)
                                    .font(.subheadline)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                Text(record.applicationDate.formatted(date: .numeric, time: .omitted))
                                    .font(.caption)
                                    .frame(width: 90, alignment: .center)
                                Text(record.nextDoseDate?.formatted(date: .numeric, time: .omitted) ?? "-")
                                    .font(.caption)
                                    .frame(width: 90, alignment: .center)
                                Text(record.batchNumber ?? "-")
                                    .font(.caption)
                                    .frame(width: 80, alignment: .center)
                            }
                            .padding(8)
                            Divider()
                        }
                    }
                }
            }
            
            Spacer()
            
            // Footer
            HStack {
                Text("Emitido por GatoVac - App iOS Nativo")
                    .font(.caption2)
                    .foregroundColor(.gray)
                Spacer()
                Text("Data: \(Date().formatted(date: .numeric, time: .omitted))")
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
        }
        .padding(32)
        .frame(width: 595.2, height: 841.8)
        .background(Color.white)
        .foregroundColor(.black)
    }
}
