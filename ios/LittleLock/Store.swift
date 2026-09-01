import SwiftUI
import CryptoKit
import FamilyControls
import ManagedSettings

// Pocketbook palette, lifted from budget-tracker/src/styles.css
enum Pal {
    static let paper = Color(hex: 0xFFF9F2)
    static let paperDot = Color(red: 214/255, green: 177/255, blue: 196/255).opacity(0.22)
    static let card = Color(hex: 0xFFFCFE)
    static let cardHero = Color(hex: 0xFFF5F1)
    static let ink = Color(hex: 0x514A59)
    static let ink2 = Color(hex: 0x827786)
    static let ink3 = Color(hex: 0xB3A6B6)
    static let border = Color(hex: 0xEADDE8)
    static let blush = Color(hex: 0xF6C8DD)
    static let blushBorder = Color(hex: 0xE7A5C6)
    static let blushDeep = Color(hex: 0xE39FC1)
    static let blushText = Color(hex: 0x5C3049)
    static let blushPale = Color(hex: 0xFFF4F8)
    static let lavPale = Color(hex: 0xF2EDFB)
    static let lavBorder = Color(hex: 0xCBB8EC)
    static let lavDeep = Color(hex: 0xA88FD9)
    static let lavText = Color(hex: 0x71589E)
    static let labelLav = Color(hex: 0xA08CC9)
    static let posSoft = Color(hex: 0xDDF0E6)
    static let pos = Color(hex: 0x47815F)
    static let butterDeep = Color(hex: 0xD9AE7C)
}

extension Color {
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}

func quicksand(_ size: CGFloat, _ weight: Font.Weight = .bold) -> Font {
    .system(size: size, weight: weight, design: .rounded)
}

@MainActor
final class LockStore: ObservableObject {
    @Published var authorized = false
    @Published var selection = FamilyActivitySelection() { didSet { saveSelection() } }
    @Published var codeSalt: String { didSet { d.set(codeSalt, forKey: "codeSalt") } }
    @Published var codeHash: String { didSet { d.set(codeHash, forKey: "codeHash") } }
    @Published var guarding: Bool { didSet { d.set(guarding, forKey: "guarding"); reconcileShield() } }
    @Published var guardingSince: Date? { didSet { d.set(guardingSince, forKey: "guardingSince") } }
    @Published var unlockUntil: Date? { didSet { d.set(unlockUntil, forKey: "unlockUntil"); reconcileShield() } }
    @Published var setupDone: Bool { didSet { d.set(setupDone, forKey: "setupDone") } }

    private let d = UserDefaults.standard
    private let store = ManagedSettingsStore()

    init() {
        codeSalt = d.string(forKey: "codeSalt") ?? ""
        codeHash = d.string(forKey: "codeHash") ?? ""
        guarding = d.bool(forKey: "guarding")
        guardingSince = d.object(forKey: "guardingSince") as? Date
        unlockUntil = d.object(forKey: "unlockUntil") as? Date
        setupDone = d.bool(forKey: "setupDone")

        if let data = d.data(forKey: "selection"),
           let saved = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data) {
            selection = saved
        }
        authorized = AuthorizationCenter.shared.authorizationStatus == .approved
    }

    // MARK: authorization

    func requestAuthorization() async -> String? {
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
            authorized = AuthorizationCenter.shared.authorizationStatus == .approved
            return nil
        } catch {
            authorized = false
            return "\(error)"
        }
    }

    // MARK: derived

    var hasCode: Bool { !codeHash.isEmpty }
    var hasApps: Bool { !selection.applicationTokens.isEmpty || !selection.categoryTokens.isEmpty }
    var appCount: Int { selection.applicationTokens.count + selection.categoryTokens.count }

    var isUnlocked: Bool {
        if let until = unlockUntil { return until > Date() }
        return false
    }

    var isShielding: Bool { guarding && !isUnlocked && hasApps }

    var dayCount: Int {
        guard let since = guardingSince else { return 0 }
        return (Calendar.current.dateComponents([.day], from: since, to: Date()).day ?? 0) + 1
    }

    // MARK: code (salted SHA-256, no recovery)

    private func hash(_ code: String, salt: String) -> String {
        SHA256.hash(data: Data((salt + code).utf8)).map { String(format: "%02x", $0) }.joined()
    }

    func setCode(_ code: String) {
        let salt = UUID().uuidString
        codeSalt = salt
        codeHash = hash(code, salt: salt)
    }

    func verify(_ code: String) -> Bool {
        guard hasCode else { return false }
        return hash(code, salt: codeSalt) == codeHash
    }

    // MARK: guarding

    func startGuarding() {
        if guardingSince == nil { guardingSince = Date() }
        unlockUntil = nil
        guarding = true
    }

    func unlock(minutes: Int?) {
        if let minutes {
            unlockUntil = Date().addingTimeInterval(TimeInterval(minutes * 60))
        } else {
            // open until she locks it back up
            unlockUntil = Date().addingTimeInterval(60 * 60 * 24 * 365)
        }
    }

    func relock() {
        unlockUntil = nil
    }

    func finishSetup() {
        setupDone = true
        startGuarding()
    }

    // Called on foreground + whenever guarding/unlock/selection change:
    // the ManagedSettingsStore is the real OS-level shield.
    func reconcileShield() {
        guard authorized else { return }
        if isShielding {
            store.shield.applications = selection.applicationTokens.isEmpty ? nil : selection.applicationTokens
            store.shield.applicationCategories = selection.categoryTokens.isEmpty
                ? nil
                : .specific(selection.categoryTokens)
        } else {
            store.shield.applications = nil
            store.shield.applicationCategories = nil
        }
    }

    private func saveSelection() {
        if let data = try? JSONEncoder().encode(selection) {
            d.set(data, forKey: "selection")
        }
        reconcileShield()
    }
}
