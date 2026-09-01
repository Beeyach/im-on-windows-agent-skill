import SwiftUI

struct SetupView: View {
    @EnvironmentObject var store: LockStore

    @State private var showPicker = false
    @State private var showCodeKeypad = false
    @State private var showGuide = false
    @State private var trapsWired = false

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
                        Text("Then it just guards. Three steps, one of them his.")
                            .font(.system(size: 13.5, weight: .semibold, design: .rounded))
                            .foregroundColor(Pal.ink2)
                    }

                    stepCard(
                        number: 1,
                        done: !store.selected.isEmpty,
                        title: "Pick your apps",
                        detail: store.selected.isEmpty
                            ? "Choose what goes in the lockbox."
                            : "\(store.selected.count) in the lockbox",
                        buttonLabel: store.selected.isEmpty ? "Choose apps" : "Change picks"
                    ) { showPicker = true }

                    stepCard(
                        number: 2,
                        done: store.hasCode,
                        title: "He sets the secret code",
                        detail: store.hasCode
                            ? "Code set. Even we can't read it back."
                            : "Hand the phone over. He types a six-digit code twice, you look away. Little Lock keeps it scrambled — even we can't read it back.",
                        buttonLabel: store.hasCode ? "Change code" : "Hand it over now"
                    ) { showCodeKeypad = true }

                    stepCard(
                        number: 3,
                        done: trapsWired,
                        title: "Wire up the traps",
                        detail: "One Shortcuts automation per app bounces you into Little Lock when temptation opens. Recipe inside.",
                        buttonLabel: trapsWired ? "Review guide" : "Show me how"
                    ) { showGuide = true }

                    if !trapsWired {
                        Button {
                            trapsWired = true
                        } label: {
                            Text("I've made the automations")
                                .font(.system(size: 13, weight: .heavy, design: .rounded))
                                .foregroundColor(Pal.lavText)
                                .frame(maxWidth: .infinity, minHeight: 44)
                                .background(
                                    Capsule()
                                        .fill(Pal.lavPale)
                                        .overlay(Capsule().stroke(Pal.lavBorder, lineWidth: 1.5))
                                )
                        }
                        .buttonStyle(.plain)
                    }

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
                        Text("Rescue promise: nothing here can brick your phone. Deleting the app or its automations always frees you — which is also why his Screen Time passcode matters for the strict version someday.")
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
        .sheet(isPresented: $showPicker) {
            PickerView().environmentObject(store)
        }
        .sheet(isPresented: $showCodeKeypad) {
            KeypadView(
                purpose: .setCode,
                title: "His turn — set the code",
                subtitle: "Six digits, typed twice. She looks away."
            ) { _ in }
            .environmentObject(store)
        }
        .sheet(isPresented: $showGuide) {
            AutomationGuideView().environmentObject(store)
        }
    }

    private var ready: Bool {
        !store.selected.isEmpty && store.hasCode && trapsWired
    }

    private func stepCard(
        number: Int,
        done: Bool,
        title: String,
        detail: String,
        buttonLabel: String,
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
                    .strikethrough(done && number == 1)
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
