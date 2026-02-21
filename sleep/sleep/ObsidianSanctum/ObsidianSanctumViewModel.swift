import SwiftUI
import Combine

// MARK: - ViewModel (View ↔ Presenter Bridge)

final class ObsidianSanctumViewModel: ObservableObject {
    
    // MARK: - Display State
    
    @Published var displayAlias: String = "Seeker"
    @Published var avatarEmoji: String = "🧘"
    @Published var currentLevel: Int = 1
    @Published var essenceTier: EssenceTier = .spark
    @Published var currentStreak: Int = 0
    @Published var longestStreak: Int = 0
    @Published var totalXPEarned: Int = 0
    @Published var auraFrame: AuraFrameGlyph = .circle
    @Published var auraGlow: AuraGlowTint = .gold
    
    // MARK: - Weekly Stats
    
    @Published var weeklyXP: Int = 0
    @Published var avgSleepHours: Double = 0
    @Published var weeklyFocusMinutes: Int = 0
    @Published var weeklyRituals: Int = 0
    @Published var vaultSizeKB: Double = 0
    
    // MARK: - UI State
    
    @Published var showAvatarBuilder: Bool = false
    @Published var showShareCard: Bool = false
    @Published var showDataVault: Bool = false
    @Published var showSettings: Bool = false
    @Published var showResetConfirm: Bool = false
    @Published var showExportSuccess: Bool = false
    @Published var showImportPicker: Bool = false
    @Published var showAliasEditor: Bool = false
    
    @Published var notificationSettings: AurumNotificationSettings = .default
    
    // MARK: - Avatar Builder State
    
    @Published var builderEmoji: String = "🧘"
    @Published var builderFrame: AuraFrameGlyph = .circle
    @Published var builderGlow: AuraGlowTint = .gold
    
    // MARK: - Alias Editor State
    
    @Published var aliasInput: String = ""
    
    // MARK: - Dependencies
    
    private let presenter: ObsidianSanctumPresenter
    private let router: ObsidianSanctumRouter
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Init
    
    init() {
        let module = ObsidianSanctumModule.build()
        self.presenter = module.presenter
        self.router = module.router
        bindPresenter()
    }
    
    // MARK: - Bind Presenter → ViewModel
    
    private func bindPresenter() {
        notificationSettings = VaultStateEngine.shared.notificationSettings
        
        presenter.$profile
            .receive(on: DispatchQueue.main)
            .sink { [weak self] profile in
                self?.mapProfile(profile)
            }
            .store(in: &cancellables)
        
        presenter.$weeklySummary
            .receive(on: DispatchQueue.main)
            .sink { [weak self] summary in
                self?.mapWeeklySummary(summary)
            }
            .store(in: &cancellables)
        
        presenter.$vaultSizeKB
            .assign(to: &$vaultSizeKB)
    }
    
    // MARK: - State Mapping
    
    private func mapProfile(_ profile: VitalEssenceProfile) {
        displayAlias = profile.displayAlias
        avatarEmoji = profile.avatarEmoji
        currentLevel = profile.level
        essenceTier = profile.essenceTier
        currentStreak = profile.currentStreak
        longestStreak = profile.longestStreak
        totalXPEarned = profile.totalXPEarned
        auraFrame = profile.auraFrame
        auraGlow = profile.auraGlowTint
    }
    
    private func mapWeeklySummary(_ summary: WeeklyPulseSummary) {
        weeklyXP = summary.totalXP
        avgSleepHours = summary.averageSleepHours
        weeklyFocusMinutes = summary.totalFocusMinutes
        weeklyRituals = summary.ritualsCompletedCount
    }
    
    // MARK: - Lifecycle
    
    func onScreenAppear() {
        presenter.onAppear()
    }
    
    // MARK: - Avatar Builder
    
    func tapCustomizeAvatar() {
        builderEmoji = avatarEmoji
        builderFrame = auraFrame
        builderGlow = auraGlow
        showAvatarBuilder = true
    }
    
    func confirmAvatarChanges() {
        presenter.updateAvatar(
            emoji: builderEmoji,
            frame: builderFrame,
            glow: builderGlow
        )
        showAvatarBuilder = false
    }
    
    // MARK: - Alias Editor
    
    func tapEditAlias() {
        aliasInput = displayAlias
        showAliasEditor = true
    }
    
    func confirmAliasChange() {
        let trimmed = aliasInput.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        presenter.updateAlias(trimmed)
        showAliasEditor = false
    }
    
    var isAliasValid: Bool {
        !aliasInput.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    // MARK: - Share Card
    
    func tapShareCard() {
        showShareCard = true
    }
    
    var shareCardData: EnergyShareCardData {
        EnergyShareCardData.fromState(
            profile: presenter.profile,
            summary: presenter.weeklySummary
        )
    }
    
    // MARK: - Data Vault
    
    func tapSettings() {
        notificationSettings = VaultStateEngine.shared.notificationSettings
        Task {
            _ = await AurumNotificationManager.shared.requestPermission()
            await MainActor.run {
                showSettings = true
            }
        }
    }
    
    func saveNotificationSettings() {
        VaultStateEngine.shared.notificationSettings = notificationSettings
        AurumNotificationManager.shared.applySettings(notificationSettings, streakDays: presenter.profile.currentStreak)
    }
    
    func tapDataVault() {
        showDataVault = true
    }
    
    func tapExportData() {
        guard let data = presenter.exportData() else { return }
        
        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("AurumVault_backup.json")
        
        do {
            try data.write(to: tempURL, options: .atomic)
            shareFile(at: tempURL)
            showExportSuccess = true
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [weak self] in
                self?.showExportSuccess = false
            }
        } catch {
            debugPrint("[Sanctum] Export write failed: \(error)")
        }
    }
    
    func tapImportData() {
        showImportPicker = true
    }
    
    func handleImportedFile(_ data: Data) {
        let success = presenter.importData(data)
        if success {
            presenter.onAppear()
        }
    }
    
    // MARK: - Reset
    
    func tapResetVault() {
        showResetConfirm = true
    }
    
    func confirmReset() {
        presenter.resetVault()
        showResetConfirm = false
    }
    
    func cancelReset() {
        showResetConfirm = false
    }
    
    // MARK: - Display Helpers
    
    var tierDisplayText: String {
        "\(essenceTier.icon) \(essenceTier.rawValue)"
    }
    
    var avgSleepDisplay: String {
        if avgSleepHours == 0 { return "—" }
        return String(format: "%.1fh", avgSleepHours)
    }
    
    var focusDisplay: String {
        if weeklyFocusMinutes == 0 { return "—" }
        if weeklyFocusMinutes >= 60 {
            let h = weeklyFocusMinutes / 60
            let m = weeklyFocusMinutes % 60
            return m > 0 ? "\(h)h \(m)m" : "\(h)h"
        }
        return "\(weeklyFocusMinutes)m"
    }
    
    var vaultSizeDisplay: String {
        if vaultSizeKB < 1 { return "<1 KB" }
        if vaultSizeKB >= 1024 {
            return String(format: "%.1f MB", vaultSizeKB / 1024.0)
        }
        return String(format: "%.0f KB", vaultSizeKB)
    }
    
    var memberSinceDisplay: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.locale = Locale(identifier: "en_US")
        return formatter.string(from: presenter.profile.createdAt)
    }
    
    // MARK: - Glow Color for SwiftUI
    
    func glowColor(for tint: AuraGlowTint) -> Color {
        let rgb = tint.displayColor
        return Color(red: rgb.r, green: rgb.g, blue: rgb.b)
    }
    
    var currentGlowColor: Color {
        glowColor(for: auraGlow)
    }
    
    // MARK: - Share Utility
    
    private func shareFile(at url: URL) {
        guard let windowScene = UIApplication.shared.connectedScenes
            .first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene,
              let rootVC = windowScene.windows.first?.rootViewController else {
            return
        }
        
        let activityVC = UIActivityViewController(
            activityItems: [url],
            applicationActivities: nil
        )
        
        // iPad support
        activityVC.popoverPresentationController?.sourceView = rootVC.view
        activityVC.popoverPresentationController?.sourceRect = CGRect(
            x: rootVC.view.bounds.midX,
            y: rootVC.view.bounds.midY,
            width: 0, height: 0
        )
        
        rootVC.present(activityVC, animated: true)
    }
}
