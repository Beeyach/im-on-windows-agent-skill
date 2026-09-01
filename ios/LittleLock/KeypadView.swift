import SwiftUI

enum KeypadPurpose {
    case setCode
    case verify
}

// The "hand this to your husband" keypad. Used both to set the code (twice)
// and to verify it. Never shows or stores the plain code.
struct KeypadView: View {
    let purpose: KeypadPurpose
    let title: String
    let subtitle: String
    var onSuccess: (String) -> Void

    @EnvironmentObject var store: LockStore
    @Environment(\.dismiss) private var dismiss

    @State private var entry = ""
    @State private var firstPass: String?
    @State private var errorText: String?

    private let codeLength = 6

    var body: some View {
        VStack(spacing: 18) {
            Capsule()
                .fill(Pal.border)
                .frame(width: 44, height: 5)
                .padding(.top, 10)

            VStack(spacing: 6) {
                Text(stageTitle)
                    .font(quicksand(22))
                    .foregroundColor(Pal.ink)
                    .multilineTextAlignment(.center)
                Text(stageSubtitle)
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundColor(Pal.ink2)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }

            HStack(spacing: 13) {
                ForEach(0..<codeLength, id: \.self) { i in
                    Circle()
                        .fill(i < entry.count ? Pal.blushDeep : Pal.card)
                        .overlay(Circle().stroke(i < entry.count ? Pal.blushDeep : Pal.border, lineWidth: 1.5))
                        .frame(width: 15, height: 15)
                }
            }
            .padding(.top, 2)

            if let errorText {
                Text(errorText)
                    .font(.system(size: 12.5, weight: .bold, design: .rounded))
                    .foregroundColor(Color(hex: 0xB3566B))
            }

            let cols = [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())]
            LazyVGrid(columns: cols, spacing: 11) {
                ForEach(1...9, id: \.self) { n in
                    key("\(n)")
                }
                Color.clear.frame(height: 62)
                key("0")
                Button {
                    if !entry.isEmpty { entry.removeLast() }
                } label: {
                    Image(systemName: "delete.left")
                        .font(.system(size: 22, weight: .medium))
                        .foregroundColor(Pal.ink2)
                        .frame(maxWidth: .infinity, minHeight: 62)
                }
            }
            .padding(.horizontal, 22)

            Spacer(minLength: 8)
        }
        .background(Pal.paper.ignoresSafeArea())
        .presentationDetents([.height(520)])
    }

    private var stageTitle: String {
        switch purpose {
        case .verify: return title
        case .setCode: return firstPass == nil ? title : "Once more"
        }
    }

    private var stageSubtitle: String {
        switch purpose {
        case .verify: return subtitle
        case .setCode: return firstPass == nil ? subtitle : "Type the same code again to be sure."
        }
    }

    private func key(_ label: String) -> some View {
        Button {
            tap(label)
        } label: {
            Text(label)
                .font(quicksand(24))
                .foregroundColor(Pal.ink)
                .frame(maxWidth: .infinity, minHeight: 62)
                .background(
                    RoundedRectangle(cornerRadius: 18)
                        .fill(Pal.card)
                        .overlay(RoundedRectangle(cornerRadius: 18).stroke(Pal.border, lineWidth: 1.5))
                        .shadow(color: Pal.border, radius: 0, y: 2)
                )
        }
        .buttonStyle(.plain)
    }

    private func tap(_ label: String) {
        guard entry.count < codeLength else { return }
        errorText = nil
        entry += label
        guard entry.count == codeLength else { return }

        switch purpose {
        case .verify:
            if store.verify(entry) {
                let code = entry
                dismiss()
                onSuccess(code)
            } else {
                errorText = "Not the code. He keeps it for a reason."
                entry = ""
            }
        case .setCode:
            if let first = firstPass {
                if first == entry {
                    store.setCode(entry)
                    let code = entry
                    dismiss()
                    onSuccess(code)
                } else {
                    errorText = "Those didn't match — start over."
                    firstPass = nil
                    entry = ""
                }
            } else {
                firstPass = entry
                entry = ""
            }
        }
    }
}
