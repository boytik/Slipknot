import Foundation
import Combine

// MARK: - Presenter Protocol

protocol VitalForgePresenting: ObservableObject {
    var energyRingProgress: Double { get }
    var currentXP: Int { get }
    var xpToNextLevel: Int { get }
    var levelProgress: Double { get }
    var currentLevel: Int { get }
    var essenceTier: EssenceTier { get }
    var currentStreak: Int { get }
    var longestStreak: Int { get }
    var todayEnergyPoints: Int { get }
    var dailyCompletionRatio: Double { get }
    var canClaimBonus: Bool { get }
    var showLevelUpCelebration: Bool { get set }
    
    func onAppear()
    func startFocusRitual(minutes: Int)
    func logSleep(hours: Double, bedTime: Date?, wakeTime: Date?, quality: Int?)
    func claimEnergyBonus()
    
    var sleepTargetHours: Double { get }
}

// MARK: - Presenter Implementation

final class VitalForgePresenter: VitalForgePresenting {
    
    // MARK: Published State
    
    @Published var energyRingProgress: Double = 0
    @Published var currentXP: Int = 0
    @Published var xpToNextLevel: Int = 0
    @Published var levelProgress: Double = 0
    @Published var currentLevel: Int = 1
    @Published var essenceTier: EssenceTier = .spark
    @Published var currentStreak: Int = 0
    @Published var longestStreak: Int = 0
    @Published var todayEnergyPoints: Int = 0
    @Published var dailyCompletionRatio: Double = 0
    @Published var canClaimBonus: Bool = true
    @Published var showLevelUpCelebration: Bool = false
    @Published var weeklySleepData: [SleepChartPoint] = []
    
    // MARK: Dependencies
    
    private let interactor: VitalForgeInteracting
    private let router: VitalForgeRouting
    private var cancellables = Set<AnyCancellable>()
    private var previousLevel: Int = 1
    
    // MARK: Init
    
    init(interactor: VitalForgeInteracting, router: VitalForgeRouting) {
        self.interactor = interactor
        self.router = router
        bindToEngine()
    }
    
    // MARK: - Bind to VaultStateEngine
    
    private func bindToEngine() {
        let engine = interactor.vaultEngine
        
        engine.$vault
            .receive(on: DispatchQueue.main)
            .sink { [weak self] vault in
                self?.updateFromVault(vault)
            }
            .store(in: &cancellables)
        
        engine.$todayLog
            .receive(on: DispatchQueue.main)
            .sink { [weak self] log in
                self?.updateFromTodayLog(log)
            }
            .store(in: &cancellables)
    }
    
    // MARK: - State Mapping
    
    private func updateFromVault(_ vault: AurumVault) {
        let profile = vault.profile
        
        previousLevel = currentLevel
        currentXP = profile.currentXP
        xpToNextLevel = profile.xpForNextLevel
        levelProgress = profile.levelProgress
        currentLevel = profile.level
        essenceTier = profile.essenceTier
        currentStreak = profile.currentStreak
        longestStreak = profile.longestStreak
        
        // Weekly sleep chart
        weeklySleepData = buildWeeklySleepData(from: vault.dailyLogs)
        
        // Level up detection
        if currentLevel > previousLevel && previousLevel > 0 {
            showLevelUpCelebration = true
        }
    }
    
    private func buildWeeklySleepData(from logs: [DailyPulseLog]) -> [SleepChartPoint] {
        let days = AurumDateUtil.last7Days()
        let dayFormatter = DateFormatter()
        dayFormatter.dateFormat = "EEE"
        dayFormatter.locale = Locale(identifier: "en_US_POSIX")
        
        let maxHours = max(
            logs.compactMap { $0.effectiveSleepHours }.max() ?? 8,
            8.0
        )
        
        return days.map { dateStr in
            let hours = logs.first(where: { $0.date == dateStr })?.effectiveSleepHours ?? 0
            var dayLabel = dateStr
            if let date = AurumDateUtil.dateFromString(dateStr) {
                dayLabel = dayFormatter.string(from: date)
            }
            return SleepChartPoint(
                id: dateStr,
                dayLabel: dayLabel,
                hours: hours,
                maxHours: maxHours
            )
        }
    }
    
    private func updateFromTodayLog(_ log: DailyPulseLog) {
        todayEnergyPoints = log.energyPointsEarned
        dailyCompletionRatio = log.completionRatio
        energyRingProgress = log.completionRatio
        canClaimBonus = !log.bonusClaimed
    }
    
    // MARK: - Actions
    
    func onAppear() {
        interactor.refreshDailyState()
    }
    
    func startFocusRitual(minutes: Int) {
        interactor.logFocusSession(minutes: minutes)
    }
    
    func logSleep(hours: Double, bedTime: Date?, wakeTime: Date?, quality: Int?) {
        interactor.logSleepSession(hours: hours, bedTime: bedTime, wakeTime: wakeTime, quality: quality)
    }
    
    var sleepTargetHours: Double {
        interactor.vaultEngine.profile.sleepTargetHours
    }
    
    func claimEnergyBonus() {
        let claimed = interactor.claimDailyBonus()
        if claimed {
            canClaimBonus = false
        }
    }
}

// MARK: - Interactor Protocol

protocol VitalForgeInteracting {
    var vaultEngine: VaultStateEngine { get }
    
    func refreshDailyState()
    func logFocusSession(minutes: Int)
    func logSleepSession(hours: Double, bedTime: Date?, wakeTime: Date?, quality: Int?)
    func claimDailyBonus() -> Bool
}

// MARK: - Interactor Implementation

final class VitalForgeInteractor: VitalForgeInteracting {
    
    let vaultEngine: VaultStateEngine
    
    init(engine: VaultStateEngine = .shared) {
        self.vaultEngine = engine
    }
    
    func refreshDailyState() {
        vaultEngine.ensureTodayLog()
        vaultEngine.refreshStreak()
    }
    
    func logFocusSession(minutes: Int) {
        vaultEngine.logFocus(minutes: minutes)
    }
    
    func logSleepSession(hours: Double, bedTime: Date?, wakeTime: Date?, quality: Int?) {
        vaultEngine.logSleep(hours: hours, bedTime: bedTime, wakeTime: wakeTime, quality: quality)
    }
    
    func claimDailyBonus() -> Bool {
        vaultEngine.claimDailyBonus()
    }
}

// MARK: - Router Protocol

protocol VitalForgeRouting {
    func navigateToRitualDetail(ritualID: UUID)
    func navigateToSleepLog()
    func navigateToFocusSession()
}

// MARK: - Router Implementation

final class VitalForgeRouter: VitalForgeRouting {
    
    // Navigation state published for SwiftUI
    @Published var activeSheet: VitalForgeSheet?
    @Published var activeAlert: VitalForgeAlert?
    
    func navigateToRitualDetail(ritualID: UUID) {
        activeSheet = .ritualDetail(ritualID)
    }
    
    func navigateToSleepLog() {
        activeSheet = .sleepLog
    }
    
    func navigateToFocusSession() {
        activeSheet = .focusSession
    }
}

// MARK: - Navigation Enums

enum VitalForgeSheet: Identifiable {
    case ritualDetail(UUID)
    case sleepLog
    case focusSession
    
    var id: String {
        switch self {
        case .ritualDetail(let uuid): return "ritual-\(uuid.uuidString)"
        case .sleepLog:               return "sleep-log"
        case .focusSession:           return "focus-session"
        }
    }
}

enum VitalForgeAlert: Identifiable {
    case bonusClaimed(xp: Int)
    case levelUp(newLevel: Int)
    
    var id: String {
        switch self {
        case .bonusClaimed(let xp):    return "bonus-\(xp)"
        case .levelUp(let lvl):        return "levelup-\(lvl)"
        }
    }
}

// MARK: - Module Assembly

struct VitalForgeModule {
    
    static func build(engine: VaultStateEngine = .shared) -> (
        presenter: VitalForgePresenter,
        router: VitalForgeRouter
    ) {
        let router = VitalForgeRouter()
        let interactor = VitalForgeInteractor(engine: engine)
        let presenter = VitalForgePresenter(
            interactor: interactor,
            router: router
        )
        return (presenter, router)
    }
}
