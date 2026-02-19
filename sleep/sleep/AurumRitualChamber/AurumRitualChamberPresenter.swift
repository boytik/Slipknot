import Foundation
import Combine

// MARK: - Presenter Protocol

protocol AurumRitualChamberPresenting: ObservableObject {
    var rituals: [RitualGlyph] { get }
    var activeRituals: [RitualGlyph] { get }
    var weeklyCompletionMap: [String: Int] { get }
    var totalRitualsCompleted: Int { get }
    
    func onAppear()
    func createRitual(_ ritual: RitualGlyph)
    func updateRitual(_ ritual: RitualGlyph)
    func deleteRitual(id: UUID)
    func completeRitual(id: UUID)
}

// MARK: - Presenter Implementation

final class AurumRitualChamberPresenter: AurumRitualChamberPresenting {
    
    // MARK: Published State
    
    @Published var rituals: [RitualGlyph] = []
    @Published var activeRituals: [RitualGlyph] = []
    @Published var weeklyCompletionMap: [String: Int] = [:]
    @Published var totalRitualsCompleted: Int = 0
    
    // MARK: Dependencies
    
    private let interactor: AurumRitualChamberInteracting
    private let router: AurumRitualChamberRouting
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: Init
    
    init(interactor: AurumRitualChamberInteracting, router: AurumRitualChamberRouting) {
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
                self?.mapRituals(vault.rituals)
                self?.buildWeeklyMap(vault.dailyLogs)
            }
            .store(in: &cancellables)
    }
    
    // MARK: - State Mapping
    
    private func mapRituals(_ source: [RitualGlyph]) {
        rituals = source.sorted { $0.createdAt > $1.createdAt }
        activeRituals = source.filter { $0.isActive }
        totalRitualsCompleted = source.reduce(0) { $0 + $1.completionCount }
    }
    
    private func buildWeeklyMap(_ logs: [DailyPulseLog]) {
        let last7 = AurumDateUtil.last7Days()
        var map: [String: Int] = [:]
        
        for day in last7 {
            if let log = logs.first(where: { $0.date == day }) {
                map[day] = log.ritualsCompleted.count
            } else {
                map[day] = 0
            }
        }
        
        weeklyCompletionMap = map
    }
    
    // MARK: - Actions
    
    func onAppear() {
        interactor.refreshRituals()
    }
    
    func createRitual(_ ritual: RitualGlyph) {
        interactor.addRitual(ritual)
    }
    
    func updateRitual(_ ritual: RitualGlyph) {
        interactor.editRitual(ritual)
    }
    
    func deleteRitual(id: UUID) {
        interactor.removeRitual(id: id)
    }
    
    func completeRitual(id: UUID) {
        interactor.markRitualComplete(id: id)
    }
}

// MARK: - Interactor Protocol

protocol AurumRitualChamberInteracting {
    var vaultEngine: VaultStateEngine { get }
    
    func refreshRituals()
    func addRitual(_ ritual: RitualGlyph)
    func editRitual(_ ritual: RitualGlyph)
    func removeRitual(id: UUID)
    func markRitualComplete(id: UUID)
}

// MARK: - Interactor Implementation

final class AurumRitualChamberInteractor: AurumRitualChamberInteracting {
    
    let vaultEngine: VaultStateEngine
    
    init(engine: VaultStateEngine = .shared) {
        self.vaultEngine = engine
    }
    
    func refreshRituals() {
        vaultEngine.ensureTodayLog()
    }
    
    func addRitual(_ ritual: RitualGlyph) {
        var newRitual = ritual
        newRitual.id = UUID()
        newRitual.createdAt = Date()
        newRitual.completionCount = 0
        newRitual.isActive = true
        
        // Apply tier multiplier
        newRitual.difficultyMultiplier = newRitual.auraTier.multiplier
        
        vaultEngine.rituals.append(newRitual)
    }
    
    func editRitual(_ ritual: RitualGlyph) {
        guard let index = vaultEngine.rituals.firstIndex(where: { $0.id == ritual.id }) else {
            return
        }
        
        var updated = ritual
        updated.difficultyMultiplier = ritual.auraTier.multiplier
        vaultEngine.rituals[index] = updated
    }
    
    func removeRitual(id: UUID) {
        vaultEngine.rituals.removeAll { $0.id == id }
    }
    
    func markRitualComplete(id: UUID) {
        vaultEngine.completeRitual(id)
    }
}

// MARK: - Router Protocol

protocol AurumRitualChamberRouting {
    func openRitualBuilder()
    func openRitualEditor(ritual: RitualGlyph)
}

// MARK: - Router Implementation

final class AurumRitualChamberRouter: AurumRitualChamberRouting {
    
    @Published var activeSheet: RitualChamberSheet?
    
    func openRitualBuilder() {
        activeSheet = .builder
    }
    
    func openRitualEditor(ritual: RitualGlyph) {
        activeSheet = .editor(ritual)
    }
}

// MARK: - Navigation Enum

enum RitualChamberSheet: Identifiable {
    case builder
    case editor(RitualGlyph)
    
    var id: String {
        switch self {
        case .builder:           return "builder"
        case .editor(let r):     return "editor-\(r.id.uuidString)"
        }
    }
}

// MARK: - Ritual Completion State Helper

struct RitualCompletionState {
    let ritual: RitualGlyph
    let isCompletedToday: Bool
    
    var tierLabel: String {
        ritual.auraTier.rawValue
    }
    
    var progressToAura: Double {
        min(Double(ritual.completionCount) / 7.0, 1.0)
    }
    
    var completionsRemaining: Int {
        max(7 - ritual.completionCount, 0)
    }
    
    var effectiveXPDisplay: String {
        "+\(ritual.effectiveXP) XP"
    }
    
    var tierColor: (primary: String, secondary: String) {
        switch ritual.auraTier {
        case .bronze:   return ("🟤", "Bronze")
        case .gold:     return ("🟡", "Gold")
        case .obsidian: return ("⚫", "Obsidian")
        }
    }
}

// MARK: - Weekly Timeline Data Point

struct RitualTimelinePoint: Identifiable {
    let id: String // date string
    let dayLabel: String
    let count: Int
    let maxCount: Int
    
    var fillRatio: Double {
        guard maxCount > 0 else { return 0 }
        return Double(count) / Double(maxCount)
    }
}

struct RitualTimelineBuilder {
    
    static func buildTimeline(
        from completionMap: [String: Int],
        maxPerDay: Int
    ) -> [RitualTimelinePoint] {
        let days = AurumDateUtil.last7Days()
        let dayFormatter = DateFormatter()
        dayFormatter.dateFormat = "EEE"
        dayFormatter.locale = Locale(identifier: "en_US_POSIX")
        
        return days.map { dateStr in
            let count = completionMap[dateStr] ?? 0
            var dayLabel = dateStr
            
            if let date = AurumDateUtil.dateFromString(dateStr) {
                dayLabel = dayFormatter.string(from: date)
            }
            
            return RitualTimelinePoint(
                id: dateStr,
                dayLabel: dayLabel,
                count: count,
                maxCount: max(maxPerDay, 1)
            )
        }
    }
}

// MARK: - Module Assembly

struct AurumRitualChamberModule {
    
    static func build(engine: VaultStateEngine = .shared) -> (
        presenter: AurumRitualChamberPresenter,
        router: AurumRitualChamberRouter
    ) {
        let router = AurumRitualChamberRouter()
        let interactor = AurumRitualChamberInteractor(engine: engine)
        let presenter = AurumRitualChamberPresenter(
            interactor: interactor,
            router: router
        )
        return (presenter, router)
    }
}
