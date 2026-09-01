import SwiftUI
import FamilyControls

struct HomeView: View {
    @EnvironmentObject var store: LockStore

    @State private var editKeypad = false
    @State private var unlockKeypad = false
    @State private var showDurations = false
    @State private var showPicker = false

    var body: some View {
        ZStack {
            PaperBackground()
            ScrollView {
                VStack(spacing: 16) {
                    header
                    heroCard
                    lockboxCard
                    actions
                }
                .padding(.horizontal, 14)
                .padding(.top, 6)
                .padding(.bottom, 24)
            }
        }
        .onAppear { store.reconcileShield() }
        .familyActivityPicker(isPresented: $showPicker, selection: $store.selection)
        .sheet(isPresented: $editKeypad) {
            KeypadView(
                purpose: .verify,
                title: "Editing needs his code",
                subtitle: "The lockbox only changes when he says so."
            ) { _ in
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { showPicker = true }
            }
            .environmentObject(store)
        }
        .sheet(isPresented: $unlockKeypad) {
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
            Button("15 minutes") { store.unlock(minutes: 15) }
            Button("30 minutes") { store.unlock(minutes: 30) }
            Button("1 hour") { store.unlock(minutes: 60) }
            Button("Until I lock it back") { store.unlock(minutes: nil) }
            Button("Cancel", role: .cancel) {}
        }
    }

    private var header: some View {
        HStack(spacing: 11) {
            LockMark(size: 44)
            VStack(alignment: .leading, spacing: 2) {
                Text("Little Lock")
                    .font(quicksand(21))
                    .foregroundColor(Pal.ink)
                Text("my little gatekeeper")
                    .font(.system(size: 11.5, weight: .semibold, design: .rounded))
                    .foregroundColor(Pal.ink2)
            }
            Spacer()
        }
        .padding(.horizontal, 4)
    }

    private var heroCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                VStack(alignment: .leading, spacing: 5) {
                    HStack(spacing: 6) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 11, weight: .bold))
                        Text(store.isShielding ? "GUARDING" : "OPEN FOR NOW")
                            .font(.system(size: 12, weight: .heavy, design: .rounded))
                            .kerning(0.6)
                    }
                    .foregroundColor(Pal.labelLav)

                    Text(store.isShielding ? "\(store.appCount) apps locked" : "Lockbox open")
                        .font(quicksand(31))
                        .foregroundColor(Pal.ink)

                    HStack(spacing: 7) {
                        Circle()
                            .fill(store.isShielding ? Pal.pos : Pal.butterDeep)
                            .frame(width: 8, height: 8)
                        Text(statusLine)
                            .font(.system(size: 12.5, weight: .bold, design: .rounded))
                            .foregroundColor(Pal.ink2)
                    }
                    .padding(.top, 3)
                }
                Spacer()
                LockMark(size: 84, animated: store.isShielding)
            }

            HStack {
                Text("Day \(store.dayCount) of guarding")
                    .font(.system(size: 12.5, weight: .bold, design: .rounded))
                    .foregroundColor(Pal.ink2)
                Spacer()
                Text(store.guardingSince.map { $0.formatted(date: .abbreviated, time: .omitted) } ?? "—")
                    .font(.system(size: 12.5, weight: .heavy, design: .rounded))
                    .foregroundColor(Pal.ink)
            }
            .padding(.horizontal, 13)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Pal.card)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color(hex: 0xE3D2E6), style: StrokeStyle(lineWidth: 1.5, dash: [4, 4]))
                    )
            )
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 22)
                .fill(Pal.cardHero)
                .overlay(RoundedRectangle(cornerRadius: 22).stroke(Pal.border, lineWidth: 1))
                .shadow(color: Pal.blushDeep.opacity(0.16), radius: 8, y: 4)
        )
    }

    private var lockboxCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("In the lockbox")
                    .font(quicksand(16.5))
                    .foregroundColor(Pal.ink)
                Spacer()
                Button {
                    editKeypad = true
                } label: {
                    Text("edit · his code")
                        .font(.system(size: 12.5, weight: .heavy, design: .rounded))
                        .foregroundColor(Color(hex: 0x8A6FC4))
                }
                .buttonStyle(.plain)
            }

            // The real system picker returns opaque tokens (no readable names or
            // icons outside a Label(token)); we show the honest count plus the
            // real app labels iOS renders for us.
            if store.hasApps {
                VStack(spacing: 8) {
                    ForEach(Array(store.selection.applicationTokens), id: \.self) { token in
                        HStack(spacing: 11) {
                            Label(token)
                                .labelStyle(.titleAndIcon)
                                .font(.system(size: 14, weight: .heavy, design: .rounded))
                                .foregroundColor(Pal.ink)
                            Spacer()
                            Image(systemName: "lock.fill")
                                .font(.system(size: 12))
                                .foregroundColor(Pal.blushDeep)
                        }
                        .padding(.vertical, 4)
                    }
                    if !store.selection.categoryTokens.isEmpty {
                        HStack {
                            Text("+ \(store.selection.categoryTokens.count) whole categories")
                                .font(.system(size: 12.5, weight: .bold, design: .rounded))
                                .foregroundColor(Pal.lavText)
                            Spacer()
                        }
                    }
                }
            } else {
                Text("Nothing yet — tap edit to fill the lockbox.")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundColor(Pal.ink3)
                    .padding(.vertical, 8)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 22)
                .fill(Pal.card)
                .overlay(RoundedRectangle(cornerRadius: 22).stroke(Pal.border, lineWidth: 1))
                .shadow(color: Pal.blushDeep.opacity(0.16), radius: 8, y: 4)
        )
    }

    private var actions: some View {
        VStack(spacing: 10) {
            if store.isShielding {
                Button {
                    unlockKeypad = true
                } label: {
                    actionLabel(icon: "key", text: "Unlock — hand him the phone")
                }
                .buttonStyle(.plain)
                Text("only his code opens the lockbox")
                    .font(.system(size: 11.5, weight: .bold, design: .rounded))
                    .foregroundColor(Pal.ink3)
            } else {
                Button {
                    store.relock()
                } label: {
                    actionLabel(icon: "lock", text: "Lock it back up now")
                }
                .buttonStyle(.plain)
                if let until = store.unlockUntil, until < Date().addingTimeInterval(60 * 60 * 24) {
                    Text("locks itself again at \(until.formatted(date: .omitted, time: .shortened))")
                        .font(.system(size: 11.5, weight: .bold, design: .rounded))
                        .foregroundColor(Pal.ink3)
                }
            }
        }
    }

    private func actionLabel(icon: String, text: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
            Text(text)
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

    private var statusLine: String {
        if store.isUnlocked, let until = store.unlockUntil, until < Date().addingTimeInterval(60 * 60 * 24) {
            return "open until \(until.formatted(date: .omitted, time: .shortened))"
        }
        if store.isUnlocked { return "open until you lock it" }
        if let since = store.guardingSince {
            return "guarding since \(since.formatted(date: .abbreviated, time: .omitted))"
        }
        return "getting set up"
    }
}
