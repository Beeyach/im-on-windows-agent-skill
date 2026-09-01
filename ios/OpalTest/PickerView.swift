import SwiftUI

struct PickerView: View {
    @EnvironmentObject var store: LockStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            PaperBackground()
            VStack(spacing: 14) {
                Capsule()
                    .fill(Pal.border)
                    .frame(width: 44, height: 5)
                    .padding(.top, 10)

                VStack(spacing: 3) {
                    Text("What tempts you?")
                        .font(quicksand(22))
                        .foregroundColor(Pal.ink)
                    Text("pick what goes in the lockbox")
                        .font(.system(size: 12.5, weight: .semibold, design: .rounded))
                        .foregroundColor(Pal.ink2)
                }

                ScrollView {
                    VStack(spacing: 0) {
                        ForEach(CatalogApp.all) { app in
                            let isOn = store.selected.contains(app.id)
                            Button {
                                if isOn {
                                    store.selected.remove(app.id)
                                } else {
                                    store.selected.insert(app.id)
                                }
                            } label: {
                                HStack(spacing: 11) {
                                    Text(app.initials)
                                        .font(.system(size: 12, weight: .heavy, design: .rounded))
                                        .foregroundColor(.white)
                                        .frame(width: 38, height: 38)
                                        .background(RoundedRectangle(cornerRadius: 13).fill(app.tint))
                                    Text(app.name)
                                        .font(.system(size: 14.5, weight: .heavy, design: .rounded))
                                        .foregroundColor(isOn ? Pal.ink : Pal.ink2)
                                    Spacer()
                                    Capsule()
                                        .fill(isOn ? Pal.blush : Color(hex: 0xF3ECF3))
                                        .overlay(Capsule().stroke(isOn ? Pal.blushBorder : Pal.border, lineWidth: 1.5))
                                        .frame(width: 46, height: 28)
                                        .overlay(
                                            Circle()
                                                .fill(Color.white)
                                                .shadow(color: Pal.ink.opacity(0.2), radius: 1, y: 1)
                                                .frame(width: 21, height: 21)
                                                .offset(x: isOn ? 8 : -8)
                                        )
                                        .animation(.easeInOut(duration: 0.15), value: isOn)
                                }
                                .padding(.vertical, 9)
                            }
                            .buttonStyle(.plain)
                            if app.id != CatalogApp.all.last?.id {
                                Rectangle()
                                    .fill(Color(hex: 0xF0E6EF))
                                    .frame(height: 1)
                            }
                        }
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 22)
                            .fill(Pal.card)
                            .overlay(RoundedRectangle(cornerRadius: 22).stroke(Pal.border, lineWidth: 1))
                    )
                    .padding(.horizontal, 14)
                }

                HStack(spacing: 12) {
                    Text("\(store.selected.count) in the lockbox")
                        .font(.system(size: 12, weight: .heavy, design: .rounded))
                        .foregroundColor(Pal.lavText)
                        .padding(.horizontal, 11)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(Pal.lavPale))

                    Button {
                        dismiss()
                    } label: {
                        HStack(spacing: 7) {
                            Image(systemName: "checkmark")
                                .font(.system(size: 14, weight: .bold))
                            Text("Lock these in")
                                .font(.system(size: 15, weight: .heavy, design: .rounded))
                        }
                        .foregroundColor(Pal.blushText)
                        .frame(maxWidth: .infinity, minHeight: 52)
                        .background(
                            Capsule()
                                .fill(Pal.blush)
                                .overlay(Capsule().stroke(Pal.blushBorder, lineWidth: 1.5))
                                .shadow(color: Pal.blushBorder, radius: 0, y: 3)
                        )
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 14)
                .padding(.bottom, 18)
            }
        }
    }
}

// Per-app walkthrough for creating the Shortcuts automations that make the
// bounce-blocking work. Automations can only be created by hand in the
// Shortcuts app — this screen is the recipe card.
struct AutomationGuideView: View {
    @EnvironmentObject var store: LockStore
    @Environment(\.openURL) private var openURL

    var body: some View {
        ZStack {
            PaperBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Capsule()
                        .fill(Pal.border)
                        .frame(width: 44, height: 5)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 10)

                    Text("Wire up the traps")
                        .font(quicksand(24))
                        .foregroundColor(Pal.ink)
                    Text("One automation per locked app, about a minute each. This is what bounces you into Little Lock.")
                        .font(.system(size: 13.5, weight: .semibold, design: .rounded))
                        .foregroundColor(Pal.ink2)

                    ForEach(Array(store.selectedApps.enumerated()), id: \.element.id) { index, app in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(spacing: 9) {
                                Text(app.initials)
                                    .font(.system(size: 11, weight: .heavy, design: .rounded))
                                    .foregroundColor(.white)
                                    .frame(width: 30, height: 30)
                                    .background(RoundedRectangle(cornerRadius: 10).fill(app.tint))
                                Text("\(index + 1). \(app.name)")
                                    .font(quicksand(15.5))
                                    .foregroundColor(Pal.ink)
                            }
                            Text("Shortcuts → Automation → + → App → choose \(app.name) → \"Is Opened\" → Run Immediately → New Blank Automation → Add Action → \"Open URLs\" → paste:")
                                .font(.system(size: 12.5, weight: .semibold, design: .rounded))
                                .foregroundColor(Pal.ink2)
                            Text("littlelock://blocked?app=\(app.id)")
                                .font(.system(size: 12.5, weight: .bold, design: .monospaced))
                                .foregroundColor(Pal.lavText)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 7)
                                .background(RoundedRectangle(cornerRadius: 10).fill(Pal.lavPale))
                                .textSelection(.enabled)
                        }
                        .padding(14)
                        .background(
                            RoundedRectangle(cornerRadius: 18)
                                .fill(Pal.card)
                                .overlay(RoundedRectangle(cornerRadius: 18).stroke(Pal.border, lineWidth: 1))
                        )
                    }

                    Button {
                        if let url = URL(string: "shortcuts://") {
                            openURL(url)
                        }
                    } label: {
                        Text("Open Shortcuts")
                            .font(.system(size: 14.5, weight: .heavy, design: .rounded))
                            .foregroundColor(Pal.blushText)
                            .frame(maxWidth: .infinity, minHeight: 48)
                            .background(
                                Capsule()
                                    .fill(Pal.blush)
                                    .overlay(Capsule().stroke(Pal.blushBorder, lineWidth: 1.5))
                                    .shadow(color: Pal.blushBorder, radius: 0, y: 3)
                            )
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 4)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }
        }
    }
}
