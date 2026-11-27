import SwiftUI
import UserNotifications

public struct SettingsView: View {
    @State private var notificationStatus: String = "Habilitadas"
    
    public init() {}
    
    public var body: some View {
        NavigationStack {
            List {
                Section("Notificações e Lembretes") {
                    HStack {
                        Image(systemName: "bell.badge.fill")
                            .foregroundColor(ColorTokens.brandPrimaryColor)
                        Text("Alertas de Reforço Vacinal")
                        Spacer()
                        Text(notificationStatus)
                            .foregroundColor(.secondary)
                    }
                    
                    Text("O GatoVac envia lembretes automáticos com 30, 7, 1 dia e no dia do vencimento da vacina do seu felino.")
                        .font(FontTokens.footnote)
                        .foregroundColor(.secondary)
                }
                
                Section("Armazenamento e Sincronização") {
                    HStack {
                        Image(systemName: "icloud.fill")
                            .foregroundColor(.blue)
                        Text("Sincronização Local e iCloud")
                        Spacer()
                        Text("Ativo")
                            .foregroundColor(.secondary)
                    }
                    
                    Text("Os dados dos seus gatos são salvos localmente no dispositivo e sincronizados com a sua conta iCloud privada com total segurança e privacidade.")
                        .font(FontTokens.footnote)
                        .foregroundColor(.secondary)
                }
                
                Section("Sobre o PurrVax") {
                    HStack {
                        Text("Versão do Aplicativo")
                        Spacer()
                        Text("1.0.0 (MVP)")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("Desenvolvimento")
                        Spacer()
                        Text("Swift 5.10 / SwiftUI / SwiftData")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("Ajustes")
            .task {
                let settings = await UNUserNotificationCenter.current().notificationSettings()
                if settings.authorizationStatus == .authorized {
                    notificationStatus = "Ativadas"
                } else if settings.authorizationStatus == .denied {
                    notificationStatus = "Desativadas nas Ajustes"
                } else {
                    notificationStatus = "Não solicitadas"
                }
            }
        }
    }
}
