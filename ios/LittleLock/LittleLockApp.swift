import SwiftUI

@main
struct LittleLockApp: App {
    @StateObject private var store = LockStore()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .onChange(of: scenePhase) { phase in
                    // Re-apply the shield the moment a timed unlock has lapsed.
                    if phase == .active { store.reconcileShield() }
                }
        }
    }
}

struct RootView: View {
    @EnvironmentObject var store: LockStore

    var body: some View {
        Group {
            if store.setupDone {
                HomeView()
            } else {
                SetupView()
            }
        }
    }
}
