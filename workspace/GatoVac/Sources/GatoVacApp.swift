import SwiftUI
import SwiftData

@main
public struct GatoVacApp: App {
    public init() {}
    
    public var body: some Scene {
        WindowGroup {
            RootTabView()
                .modelContainer(DataContainerFactory.createContainer())
        }
    }
}
