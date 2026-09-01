import SwiftUI
import CryptoKit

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
    static let powderDeep = Color(hex: 0x87B6D9)
    static let butterSoft = Color(hex: 0xFAF0CD)
    static let butterDeep = Color(hex: 0xD9AE7C)
    static let mint = Color(hex: 0x8CC3A7)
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

struct CatalogApp: Identifiable, Hashable {
    let id: String
    let name: String
    let initials: String
    let scheme: String
    let tint: Color

    static let all: [CatalogApp] = [
        CatalogApp(id: "instagram", name: "Instagram", initials: "Ig", scheme: "instagram://", tint: Pal.blushDeep),
        CatalogApp(id: "tiktok", name: "TikTok", initials: "Tt", scheme: "tiktok://", tint: Pal.lavDeep),
        CatalogApp(id: "youtube", name: "YouTube", initials: "Yt", scheme: "youtube://", tint: Pal.powderDeep),
        CatalogApp(id: "facebook", name: "Facebook", initials: "Fb", scheme: "fb://", tint: Pal.mint),
        CatalogApp(id: "threads", name: "Threads", initials: "Th", scheme: "barcelona://", tint: Pal.blushDeep),
        CatalogApp(id: "reddit", name: "Reddit", initials: "Rd", scheme: "reddit://", tint: Pal.butterDeep),
        CatalogApp(id: "netflix", name: "Netflix", initials: "Nf", scheme: "nflx://", tint: Pal.lavDeep),
    ]

    static func by(id: String) -> CatalogApp? { all.first { $0.id == id } }
}

final class LockStore: ObservableObject {
    @Published var codeSalt: String { didSet { save() } }
    @Published var codeHash: String { didSet { save() } }
    @Published var selected: Set<String> { didSet { save() } }
    @Published var guardingSince: Date? { didSet { save() } }
    @Published var unlockUntil: Date? { didSet { save() } }
    @Published var setupDone: Bool { didSet { save() } }

    // set when opened via littlelock://blocked?app=<id>
    @Published var pendingAppID: String?

    private let d = UserDefaults.standard

    init() {
        codeSalt = d.string(forKey: "codeSalt") ?? ""
        codeHash = d.string(forKey: "codeHash") ?? ""
        selected = Set(d.stringArray(forKey: "selected") ?? [])
        guardingSince = d.object(forKey: "guardingSince") as? Date
        unlockUntil = d.object(forKey: "unlockUntil") as? Date
        setupDone = d.bool(forKey: "setupDone")
    }

    private func save() {
        d.set(codeSalt, forKey: "codeSalt")
        d.set(codeHash, forKey: "codeHash")
        d.set(Array(selected), forKey: "selected")
        d.set(guardingSince, forKey: "guardingSince")
        d.set(unlockUntil, forKey: "unlockUntil")
        d.set(setupDone, forKey: "setupDone")
    }

    var hasCode: Bool { !codeHash.isEmpty }

    var isUnlocked: Bool {
        if let until = unlockUntil { return until > Date() }
        return false
    }

    var dayCount: Int {
        guard let since = guardingSince else { return 0 }
        return (Calendar.current.dateComponents([.day], from: since, to: Date()).day ?? 0) + 1
    }

    var selectedApps: [CatalogApp] {
        CatalogApp.all.filter { selected.contains($0.id) }
    }

    private func hash(_ code: String, salt: String) -> String {
        let data = Data((salt + code).utf8)
        return SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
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

    func unlock(minutes: Int) {
        unlockUntil = Date().addingTimeInterval(TimeInterval(minutes * 60))
    }

    func relock() {
        unlockUntil = nil
    }

    func finishSetup() {
        setupDone = true
        if guardingSince == nil { guardingSince = Date() }
    }

    func handle(url: URL) {
        guard url.scheme == "littlelock" else { return }
        let comps = URLComponents(url: url, resolvingAgainstBaseURL: false)
        if let id = comps?.queryItems?.first(where: { $0.name == "app" })?.value {
            pendingAppID = id
        } else {
            pendingAppID = selected.first
        }
    }
}
