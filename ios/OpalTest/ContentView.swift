import SwiftUI
import FamilyControls
import ManagedSettings

struct ContentView: View {
    @State private var status = AuthorizationCenter.shared.authorizationStatus
    @State private var lastError: String?
    @State private var selection = FamilyActivitySelection()
    @State private var pickerPresented = false
    @State private var shieldActive = UserDefaults.standard.bool(forKey: "shieldActive")

    private let store = ManagedSettingsStore()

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
                    Text("Step 1 — Entitlement test")
                } footer: {
                    Text("If this app installed and the request above shows the system Screen Time prompt, the Family Controls entitlement survived signing. That is the whole test.")
                }

                if status == .approved {
                    Section("Step 2 — Pick apps to block") {
                        Button("Choose apps (\(selection.applicationTokens.count) apps, \(selection.categoryTokens.count) categories selected)") {
                            pickerPresented = true
                        }
                    }
                    Section("Step 3 — Shield") {
                        Toggle("Block selected apps", isOn: $shieldActive)
                            .onChange(of: shieldActive) { applyShield($0) }
                    }
                }
            }
            .navigationTitle("Little Lock")
            .familyActivityPicker(isPresented: $pickerPresented, selection: $selection)
            .onChange(of: selection) { saveSelection($0) }
            .onAppear {
                status = AuthorizationCenter.shared.authorizationStatus
                restoreSelection()
            }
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
            // Raw error on purpose: the exact code is the diagnostic for whether
            // the signing service carried the entitlement.
            lastError = "\(error)"
        }
        status = AuthorizationCenter.shared.authorizationStatus
    }

    private func applyShield(_ on: Bool) {
        if on, !(selection.applicationTokens.isEmpty && selection.categoryTokens.isEmpty) {
            store.shield.applications = selection.applicationTokens.isEmpty ? nil : selection.applicationTokens
            store.shield.applicationCategories = selection.categoryTokens.isEmpty ? nil : .specific(selection.categoryTokens)
        } else {
            store.shield.applications = nil
            store.shield.applicationCategories = nil
        }
        UserDefaults.standard.set(on, forKey: "shieldActive")
    }

    private func saveSelection(_ newValue: FamilyActivitySelection) {
        if let data = try? JSONEncoder().encode(newValue) {
            UserDefaults.standard.set(data, forKey: "selection")
        }
        if shieldActive { applyShield(true) }
    }

    private func restoreSelection() {
        guard let data = UserDefaults.standard.data(forKey: "selection"),
              let saved = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data)
        else { return }
        selection = saved
    }
}
