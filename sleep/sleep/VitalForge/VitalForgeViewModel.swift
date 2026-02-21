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
    @Published var weeklySleepData: [SleepChartPoint] = []
    
    // MARK: - UI State
    
    @Published var showSleepSheet: Bool = false
    @Published var showFocusSheet: Bool = false
    @Published var showLevelUpBurst: Bool = false
    @Published var showBonusConfirmation: Bool = false
    @Published var sleepInputHours: Double = 8.0
    @Published var sleepBedTime: Date = Date()
    @Published var sleepWakeTime: Date = Date()
    @Published var sleepQuality: Int = 3
    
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
        
        presenter.$weeklySleepData
            .assign(to: &$weeklySleepData)
        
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
    
    func confirmFocusRitual(minutes: Int) {
        presenter.startFocusRitual(minutes: minutes)
        showFocusSheet = false
    }
    
    func tapLogSleep() {
        // Default: bed 23:00, wake 7:00 (8h)
        let cal = Calendar.current
        var bed = cal.startOfDay(for: Date())
        bed = cal.date(bySettingHour: 23, minute: 0, second: 0, of: bed) ?? bed
        var wake = cal.startOfDay(for: Date())
        wake = cal.date(bySettingHour: 7, minute: 0, second: 0, of: wake) ?? wake
        wake = cal.date(byAdding: .day, value: 1, to: wake) ?? wake
        
        sleepBedTime = bed
        sleepWakeTime = wake
        sleepInputHours = 8.0
        sleepQuality = 3
        showSleepSheet = true
    }
    
    func confirmSleepLog() {
        // Calculate hours from bed/wake times
        var wake = sleepWakeTime
        if wake < sleepBedTime {
            wake = Calendar.current.date(byAdding: .day, value: 1, to: wake) ?? wake
        }
        let interval = wake.timeIntervalSince(sleepBedTime)
        let hours = max(0, min(14, interval / 3600.0))
        
        presenter.logSleep(
            hours: hours,
            bedTime: sleepBedTime,
            wakeTime: sleepWakeTime,
            quality: sleepQuality
        )
        showSleepSheet = false
    }
    
    var sleepTargetHours: Double {
        presenter.sleepTargetHours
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
}
