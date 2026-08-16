import SwiftUI

@main
struct MgDetectionApp: App {
    @StateObject private var coordinator = ScanCoordinator()
    @AppStorage("autoScan") private var autoScan = true

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                HomeView()
                    .environmentObject(coordinator)
            }
            .preferredColorScheme(.dark)
            .task {
                if autoScan {
                    await coordinator.scan(deep: true)
                }
            }
        }
    }
}
