import Foundation
import Combine

// MARK: - Presenter Protocol

protocol ObsidianSanctumPresenting: ObservableObject {
    var profile: VitalEssenceProfile { get }
    var weeklySummary: WeeklyPulseSummary { get }
    var vaultSizeKB: Double { get }
    
    func onAppear()
    func updateAvatar(emoji: String, frame: AuraFrameGlyph, glow: AuraGlowTint)
    func updateAlias(_ name: String)
    func exportData() -> Data?
    func importData(_ data: Data) -> Bool
    func resetVault()
}

// MARK: - Presenter Implementation

final class ObsidianSanctumPresenter: ObsidianSanctumPresenting {
    
    // MARK: Published State
    
    @Published var profile: VitalEssenceProfile = .genesisProfile
    @Published var weeklySummary: WeeklyPulseSummary = WeeklyPulseSummary(
        weekStartDate: "",
        totalXP: 0,
        averageSleepHours: 0,
        totalFocusMinutes: 0,
        ritualsCompletedCount: 0,
        streakDays: 0
    )
    @Published var vaultSizeKB: Double = 0
    
    // MARK: Dependencies
    
    private let interactor: ObsidianSanctumInteracting
    private let router: ObsidianSanctumRouting
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: Init
    
    init(interactor: ObsidianSanctumInteracting, router: ObsidianSanctumRouting) {
        self.interactor = interactor
        self.router = router
        bindToEngine()
    }
    
    // MARK: - Bind
    
    private func bindToEngine() {
        let engine = interactor.vaultEngine
        
        engine.$vault
            .receive(on: DispatchQueue.main)
            .sink { [weak self] vault in
                self?.profile = vault.profile
                self?.refreshSummary()
                self?.refreshVaultSize()
            }
            .store(in: &cancellables)
    }
    
    // MARK: - State Refresh
    
    private func refreshSummary() {
        weeklySummary = interactor.vaultEngine.weeklyPulseSummary()
    }
    
    private func refreshVaultSize() {
        vaultSizeKB = AurumVaultStorage.shared.vaultFileSizeKB
    }
    
    // MARK: - Actions
    
    func onAppear() {
        refreshSummary()
        refreshVaultSize()
    }
    
    func updateAvatar(emoji: String, frame: AuraFrameGlyph, glow: AuraGlowTint) {
        interactor.saveAvatarConfig(emoji: emoji, frame: frame, glow: glow)
    }
    
    func updateAlias(_ name: String) {
        interactor.saveAlias(name)
    }
    
    func exportData() -> Data? {
        interactor.exportVaultData()
    }
    
    func importData(_ data: Data) -> Bool {
        interactor.importVaultData(data)
    }
    
    func resetVault() {
        interactor.purgeAndReset()
        refreshSummary()
        refreshVaultSize()
    }
}

// MARK: - Interactor Protocol

protocol ObsidianSanctumInteracting {
    var vaultEngine: VaultStateEngine { get }
    
    func saveAvatarConfig(emoji: String, frame: AuraFrameGlyph, glow: AuraGlowTint)
    func saveAlias(_ name: String)
    func exportVaultData() -> Data?
    func importVaultData(_ data: Data) -> Bool
    func purgeAndReset()
}

// MARK: - Interactor Implementation

final class ObsidianSanctumInteractor: ObsidianSanctumInteracting {
    
    let vaultEngine: VaultStateEngine
    
    init(engine: VaultStateEngine = .shared) {
        self.vaultEngine = engine
    }
    
    func saveAvatarConfig(emoji: String, frame: AuraFrameGlyph, glow: AuraGlowTint) {
        var updatedProfile = vaultEngine.profile
        updatedProfile.avatarEmoji = emoji
        updatedProfile.auraFrame = frame
        updatedProfile.auraGlowTint = glow
        vaultEngine.profile = updatedProfile
    }
    
    func saveAlias(_ name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        var updatedProfile = vaultEngine.profile
        updatedProfile.displayAlias = trimmed
        vaultEngine.profile = updatedProfile
    }
    
    func exportVaultData() -> Data? {
        vaultEngine.exportData()
    }
    
    func importVaultData(_ data: Data) -> Bool {
        vaultEngine.importData(data)
    }
    
    func purgeAndReset() {
        vaultEngine.resetVault()
    }
}

// MARK: - Router Protocol

protocol ObsidianSanctumRouting {
    func openAvatarBuilder()
    func openShareCard()
    func openDataVault()
}

// MARK: - Router Implementation

final class ObsidianSanctumRouter: ObsidianSanctumRouting {
    
    @Published var activeSheet: SanctumSheet?
    
    func openAvatarBuilder() {
        activeSheet = .avatarBuilder
    }
    
    func openShareCard() {
        activeSheet = .shareCard
    }
    
    func openDataVault() {
        activeSheet = .dataVault
    }
}

// MARK: - Navigation Enum

enum SanctumSheet: Identifiable {
    case avatarBuilder
    case shareCard
    case dataVault
    
    var id: String {
        switch self {
        case .avatarBuilder: return "avatar-builder"
        case .shareCard:     return "share-card"
        case .dataVault:     return "data-vault"
        }
    }
}

// MARK: - Share Card Data

struct EnergyShareCardData {
    let alias: String
    let emoji: String
    let level: Int
    let tier: EssenceTier
    let streak: Int
    let weeklyXP: Int
    let avgSleep: Double
    let ritualsCount: Int
    
    static func fromState(
        profile: VitalEssenceProfile,
        summary: WeeklyPulseSummary
    ) -> EnergyShareCardData {
        EnergyShareCardData(
            alias: profile.displayAlias,
            emoji: profile.avatarEmoji,
            level: profile.level,
            tier: profile.essenceTier,
            streak: profile.currentStreak,
            weeklyXP: summary.totalXP,
            avgSleep: summary.averageSleepHours,
            ritualsCount: summary.ritualsCompletedCount
        )
    }
}

// MARK: - Aura Glow Color Mapping

extension AuraGlowTint {
    
    var displayColor: (r: Double, g: Double, b: Double) {
        switch self {
        case .gold:     return (0.831, 0.686, 0.216)
        case .silver:   return (0.753, 0.753, 0.753)
        case .emerald:  return (0.298, 0.784, 0.471)
        case .amethyst: return (0.608, 0.349, 0.878)
        case .crimson:  return (0.878, 0.267, 0.298)
        case .ice:      return (0.529, 0.808, 0.922)
        }
    }
    
    var swiftUIColor: (primary: String, hex: String) {
        switch self {
        case .gold:     return ("Gold",     "#D4AF37")
        case .silver:   return ("Silver",   "#C0C0C0")
        case .emerald:  return ("Emerald",  "#4CC878")
        case .amethyst: return ("Amethyst", "#9B59E0")
        case .crimson:  return ("Crimson",  "#E0444C")
        case .ice:      return ("Ice",      "#87CEEB")
        }
    }
}

// MARK: - Aura Frame Shape Mapping

extension AuraFrameGlyph {
    
    var systemIcon: String {
        switch self {
        case .circle:  return "circle"
        case .hexagon: return "hexagon"
        case .diamond: return "diamond"
        case .shield:  return "shield"
        case .flame:   return "flame"
        }
    }
    
    var displayLabel: String {
        rawValue
    }
}

// MARK: - Module Assembly

struct ObsidianSanctumModule {
    
    static func build(engine: VaultStateEngine = .shared) -> (
        presenter: ObsidianSanctumPresenter,
        router: ObsidianSanctumRouter
    ) {
        let router = ObsidianSanctumRouter()
        let interactor = ObsidianSanctumInteractor(engine: engine)
        let presenter = ObsidianSanctumPresenter(
            interactor: interactor,
            router: router
        )
        return (presenter, router)
    }
}
