import SwiftUI

public struct RootTabView: View {
    public init() {}
    
    public var body: some View {
        TabView {
            DashboardView()
                .tabItem {
                    Label("Início", systemImage: "house.fill")
                }
            
            CatListView()
                .tabItem {
                    Label("Gatos", systemImage: "cat.fill")
                }
            
            VaccineScheduleView()
                .tabItem {
                    Label("Calendário", systemImage: "calendar.badge.clock")
                }
            
            SettingsView()
                .tabItem {
                    Label("Ajustes", systemImage: "gearshape.fill")
                }
        }
        .accentColor(ColorTokens.brandPrimaryColor)
    }
}
