import SwiftUI
import FamilyControls

struct SetupView: View {
    @EnvironmentObject var store: LockStore

    @State private var showPicker = false
    @State private var showCodeKeypad = false
    @State private var authError: String?
    @State private var authInFlight = false

    var body: some View {
        ZStack {
            PaperBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(spacing: 11) {
                        LockMark(size: 44)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Little Lock")
                                .font(quicksand(21))
                                .foregroundColor(Pal.ink)
                            Text("one-time setup")
                                .font(.system(size: 11.5, weight: .semibold, design: .rounded))
                                .foregroundColor(Pal.ink2)
                        }
                    }
                    .padding(.top, 8)

                    VStack(alignment: .leading, spacing: 5) {
                        Text("Ten minutes, once.")
                            .font(quicksand(27))
                            .foregroundColor(Pal.ink)
                        Text("Then it just guards. Three little steps.")
                            .font(.system(size: 13.5, weight: .semibold, design: .rounded))
                            .foregroundColor(Pal.ink2)
                    }

                    stepCard(
                        number: 1,
                        done: store.authorized,
                        title: "Let Little Lock guard",
                        detail: store.authorized
                            ? "Screen Time access granted."
                            : "Give it permission to lock apps — that's Apple's real shield, not a workaround.",
                        buttonLabel: authInFlight ? "Asking…" : (store.authorized ? "Granted" : "Grant access")
                    ) {
                        Task {
                            authInFlight = true
                            authError = await store.requestAuthorization()
                            authInFlight = false
                        }
                    }

                    if let authError {
                        Text(authError)
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                            .foregroundColor(Color(hex: 0xB3566B))
                            .padding(.horizontal, 4)
                    }

                    stepCard(
                        number: 2,
                        done: store.hasApps,
                        title: "Pick your apps",
                        detail: store.hasApps
                            ? "\(store.appCount) in the lockbox"
                            : "Choose from your real apps — Little Lock shows every app on this phone.",
                        buttonLabel: store.hasApps ? "Change picks" : "Choose apps",
                        disabled: !store.authorized
                    ) { showPicker = true }

                    stepCard(
                        number: 3,
                        done: store.hasCode,
                        title: "He sets the secret code",
                        detail: store.hasCode
                            ? "Code set. Even we can't read it back."
                            : "Hand the phone over. He types a six-digit code twice, you look away.",
                        buttonLabel: store.hasCode ? "Change code" : "Hand it over now"
                    ) { showCodeKeypad = true }

                    if ready {
                        Button {
                            store.finishSetup()
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "lock")
                                    .font(.system(size: 16, weight: .semibold))
                                Text("Start guarding")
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
                        .padding(.top, 2)
                    }

                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "checkmark.shield")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(Pal.pos)
                        Text("Make it truly locked: have him also set the iPhone's Screen Time passcode (Settings → Screen Time) — then Little Lock can't be deleted or its access revoked without his code either. His passcode is also the always-there rescue if anything breaks.")
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                            .foregroundColor(Color(hex: 0x3D7A5C))
                    }
                    .padding(13)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color(hex: 0xFFFDFE))
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color(hex: 0xE3D2E6), style: StrokeStyle(lineWidth: 1.5, dash: [4, 4]))
                            )
                    )
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }
        }
        .familyActivityPicker(isPresented: $showPicker, selection: $store.selection)
        .sheet(isPresented: $showCodeKeypad) {
            KeypadView(
                purpose: .setCode,
                title: "His turn — set the code",
                subtitle: "Six digits, typed twice. She looks away."
            ) { _ in }
            .environmentObject(store)
        }
    }

    private var ready: Bool {
        store.authorized && store.hasApps && store.hasCode
    }

    private func stepCard(
        number: Int,
        done: Bool,
        title: String,
        detail: String,
        buttonLabel: String,
        disabled: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Group {
                if done {
                    Image(systemName: "checkmark")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(Pal.pos)
                        .frame(width: 38, height: 38)
                        .background(RoundedRectangle(cornerRadius: 13).fill(Pal.posSoft))
                } else {
                    Text("\(number)")
                        .font(quicksand(16))
                        .foregroundColor(Pal.blushText)
                        .frame(width: 38, height: 38)
                        .background(RoundedRectangle(cornerRadius: 13).fill(Pal.blush))
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.system(size: 15, weight: .heavy, design: .rounded))
                    .foregroundColor(Pal.ink)
                Text(detail)
                    .font(.system(size: 12.5, weight: .semibold, design: .rounded))
                    .foregroundColor(Pal.ink2)
                Button(action: action) {
                    Text(buttonLabel)
                        .font(.system(size: 12.5, weight: .heavy, design: .rounded))
                        .foregroundColor(done ? Pal.lavText : Pal.blushText)
                        .padding(.horizontal, 15)
                        .frame(minHeight: 38)
                        .background(
                            Capsule()
                                .fill(done ? Pal.lavPale : Pal.blush)
                                .overlay(Capsule().stroke(done ? Pal.lavBorder : Pal.blushBorder, lineWidth: 1.5))
                        )
                }
                .buttonStyle(.plain)
                .disabled(disabled)
                .opacity(disabled ? 0.4 : 1)
            }
            Spacer(minLength: 0)
        }
        .padding(15)
        .background(
            RoundedRectangle(cornerRadius: 22)
                .fill(done ? Pal.card : Pal.cardHero)
                .overlay(RoundedRectangle(cornerRadius: 22).stroke(done ? Pal.border : Pal.blushBorder, lineWidth: done ? 1 : 1.5))
                .shadow(color: Pal.blushDeep.opacity(0.16), radius: 8, y: 4)
        )
    }
}
