import SwiftUI

@main
struct LittleLockApp: App {
    @StateObject private var store = LockStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .onOpenURL { url in
                    store.handle(url: url)
                }
        }
    }
}

struct RootView: View {
    @EnvironmentObject var store: LockStore

    var body: some View {
        ZStack {
            if store.setupDone {
                HomeView()
            } else {
                SetupView()
            }

            if let id = store.pendingAppID, let app = CatalogApp.by(id: id) {
                BlockedView(app: app)
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: store.pendingAppID)
    }
}
