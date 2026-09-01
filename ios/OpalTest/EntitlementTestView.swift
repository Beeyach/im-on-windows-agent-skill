import SwiftUI
import FamilyControls

// The original Signulous entitlement test, kept around: if a future signing
// ever carries com.apple.developer.family-controls, this flips to approved
// and the real OS-level shield becomes buildable.
struct EntitlementTestView: View {
    @State private var status = AuthorizationCenter.shared.authorizationStatus
    @State private var lastError: String?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    LabeledContent("Status", value: statusLabel)
                    Button("Request Screen Time access") {
                        Task { await requestAuthorization() }
                    }
                    if let lastError {
                        Text(lastError)
                            .font(.footnote)
                            .foregroundStyle(.red)
                            .textSelection(.enabled)
                    }
                } header: {
                    Text("Family Controls entitlement test")
                } footer: {
                    Text("If the system Screen Time prompt appears here, the entitlement survived signing and Little Lock can grow the real OS-level shield. A FamilyControlsAgent error means the current signing can't grant it.")
                }
            }
            .navigationTitle("Screen Time test")
        }
    }

    private var statusLabel: String {
        switch status {
        case .approved: return "✅ approved"
        case .denied: return "❌ denied"
        case .notDetermined: return "not determined"
        @unknown default: return "unknown"
        }
    }

    private func requestAuthorization() async {
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
            lastError = nil
        } catch {
            lastError = "\(error)"
        }
        status = AuthorizationCenter.shared.authorizationStatus
    }
}
