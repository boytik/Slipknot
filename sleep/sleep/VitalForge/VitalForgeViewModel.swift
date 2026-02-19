import SwiftUI
import Combine

// MARK: - ViewModel (View ↔ Presenter Bridge)

final class VitalForgeViewModel: ObservableObject {
    
    // MARK: - Display State
    
    @Published var energyRingProgress: Double = 0
    @Published var currentXP: Int = 0
    @Published var xpToNextLevel: Int = 0
    @Published var levelProgress: Double = 0
    @Published var currentLevel: Int = 1
    @Published var essenceTier: EssenceTier = .spark
    @Published var currentStreak: Int = 0
    @Published var longestStreak: Int = 0
    @Published var todayEnergyPoints: Int = 0
    @Published var canClaimBonus: Bool = true
    
    // MARK: - UI State
    
    @Published var showSleepSheet: Bool = false
    @Published var showFocusSheet: Bool = false
    @Published var showLevelUpBurst: Bool = false
    @Published var showBonusConfirmation: Bool = false
    @Published var sleepInputHours: Double = 8.0
    
    // MARK: - Sheet Navigation
    
    @Published var activeSheet: VitalForgeSheet?
    
    // MARK: - Dependencies
    
    private let presenter: VitalForgePresenter
    private let router: VitalForgeRouter
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Init
    
    init() {
        let module = VitalForgeModule.build()
        self.presenter = module.presenter
        self.router = module.router
        bindPresenter()
        bindRouter()
    }
    
    // MARK: - Bind Presenter → ViewModel
    
    private func bindPresenter() {
        presenter.$energyRingProgress
            .assign(to: &$energyRingProgress)
        
        presenter.$currentXP
            .assign(to: &$currentXP)
        
        presenter.$xpToNextLevel
            .assign(to: &$xpToNextLevel)
        
        presenter.$levelProgress
            .assign(to: &$levelProgress)
        
        presenter.$currentLevel
            .assign(to: &$currentLevel)
        
        presenter.$essenceTier
            .assign(to: &$essenceTier)
        
        presenter.$currentStreak
            .assign(to: &$currentStreak)
        
        presenter.$longestStreak
            .assign(to: &$longestStreak)
        
        presenter.$todayEnergyPoints
            .assign(to: &$todayEnergyPoints)
        
        presenter.$canClaimBonus
            .assign(to: &$canClaimBonus)
        
        presenter.$showLevelUpCelebration
            .receive(on: DispatchQueue.main)
            .sink { [weak self] show in
                if show {
                    self?.triggerLevelUpCelebration()
                }
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Bind Router → ViewModel
    
    private func bindRouter() {
        router.$activeSheet
            .assign(to: &$activeSheet)
    }
    
    // MARK: - View Lifecycle
    
    func onScreenAppear() {
        presenter.onAppear()
    }
    
    // MARK: - User Actions
    
    func tapStartFocusRitual() {
        showFocusSheet = true
    }
    
    func confirmFocusRitual() {
        presenter.startFocusRitual()
        showFocusSheet = false
    }
    
    func tapLogSleep() {
        sleepInputHours = 8.0
        showSleepSheet = true
    }
    
    func confirmSleepLog() {
        presenter.logSleep(hours: sleepInputHours)
        showSleepSheet = false
    }
    
    func tapClaimEnergyBonus() {
        presenter.claimEnergyBonus()
        showBonusConfirmation = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [weak self] in
            self?.showBonusConfirmation = false
        }
    }
    
    // MARK: - Celebrations
    
    private func triggerLevelUpCelebration() {
        showLevelUpBurst = true
        presenter.showLevelUpCelebration = false
    }
    
    // MARK: - Formatted Display Values
    
    var energyDisplayText: String {
        "\(todayEnergyPoints)"
    }
    
    var xpProgressText: String {
        "\(currentXP) / \(xpToNextLevel) XP"
    }
    
    var completionPercentText: String {
        "\(Int(energyRingProgress * 100))%"
    }
    
    var streakEmoji: String {
        switch currentStreak {
        case 0:      return "💤"
        case 1...6:  return "🔥"
        case 7...13: return "⚡"
        case 14...29: return "💎"
        default:     return "👑"
        }
    }
    
    var tierDisplayName: String {
        essenceTier.rawValue
    }
    
    var levelBadgeText: String {
        "\(essenceTier.icon) Lv.\(currentLevel)"
    }
    
    // MARK: - Sleep Input Helpers
    
    var sleepDisplayText: String {
        if sleepInputHours.truncatingRemainder(dividingBy: 1) == 0 {
            return "\(Int(sleepInputHours))h"
        }
        return String(format: "%.1fh", sleepInputHours)
    }
    
    func adjustSleep(by delta: Double) {
        let newValue = sleepInputHours + delta
        if newValue >= 1.0 && newValue <= 14.0 {
            sleepInputHours = newValue
        }
    }
}
