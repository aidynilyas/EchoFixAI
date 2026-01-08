import SwiftUI

@main
struct EchoFixApp: App {
    @StateObject private var scanStore = ScanStore()

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environmentObject(scanStore)
        }
    }
}
