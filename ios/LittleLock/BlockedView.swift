import SwiftUI

// Full-screen bounce target: a Shortcuts automation opens
// littlelock://blocked?app=<id> whenever a locked app launches.
struct BlockedView: View {
    let app: CatalogApp

    @EnvironmentObject var store: LockStore
    @Environment(\.openURL) private var openURL

    @State private var showKeypad = false
    @State private var showDurations = false

    var body: some View {
        ZStack {
            PaperBackground()
            VStack(spacing: 20) {
                Spacer()

                LockMark(size: 130, animated: true)

                VStack(spacing: 8) {
                    Text("Locked, love.")
                        .font(quicksand(32))
                        .foregroundColor(Pal.ink)
                    Text("\(app.name) is in the lockbox.")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundColor(Pal.ink2)
                }

                HStack(spacing: 8) {
                    Circle().fill(Pal.pos).frame(width: 8, height: 8)
                    Text("Day \(store.dayCount) of guarding")
                        .font(.system(size: 12.5, weight: .bold, design: .rounded))
                        .foregroundColor(Pal.ink2)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(Pal.card)
                        .overlay(Capsule().stroke(Pal.border, lineWidth: 1.5))
                )

                Spacer()

                VStack(spacing: 10) {
                    Button {
                        showKeypad = true
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "key")
                                .font(.system(size: 16, weight: .semibold))
                            Text("Unlock — hand him the phone")
                                .font(.system(size: 15.5, weight: .heavy, design: .rounded))
                        }
                        .foregroundColor(Pal.blushText)
                        .frame(maxWidth: .infinity, minHeight: 54)
                        .background(
                            Capsule()
                                .fill(Pal.blush)
                                .overlay(Capsule().stroke(Pal.blushBorder, lineWidth: 1.5))
                                .shadow(color: Pal.blushBorder, radius: 0, y: 3)
                        )
                    }
                    .buttonStyle(.plain)

                    Button {
                        goHome()
                    } label: {
                        Text("Nevermind, I'll do something else")
                            .font(.system(size: 13.5, weight: .bold, design: .rounded))
                            .foregroundColor(Pal.lavText)
                            .frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 22)
                .padding(.bottom, 26)
            }
        }
        .onAppear {
            // Inside an unlock window: bounce straight back to the app.
            if store.isUnlocked {
                bounceBack()
            }
        }
        .sheet(isPresented: $showKeypad) {
            KeypadView(
                purpose: .verify,
                title: "Hand this to your husband",
                subtitle: "Little Lock only opens with the code he set. No hints, no resets."
            ) { _ in
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { showDurations = true }
            }
            .environmentObject(store)
        }
        .confirmationDialog("Open everything for…", isPresented: $showDurations, titleVisibility: .visible) {
            Button("15 minutes") { unlock(15) }
            Button("30 minutes") { unlock(30) }
            Button("1 hour") { unlock(60) }
            Button("Cancel", role: .cancel) {}
        }
    }

    private func unlock(_ minutes: Int) {
        store.unlock(minutes: minutes)
        bounceBack()
    }

    private func bounceBack() {
        let target = app
        store.pendingAppID = nil
        if let url = URL(string: target.scheme) {
            openURL(url)
        }
    }

    private func goHome() {
        store.pendingAppID = nil
    }
}
