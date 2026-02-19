import SwiftUI
import Combine

// MARK: - ViewModel (View ↔ Presenter Bridge)

final class AurumRitualChamberViewModel: ObservableObject {
    
    // MARK: - Display State
    
    @Published var rituals: [RitualGlyph] = []
    @Published var activeRituals: [RitualGlyph] = []
    @Published var weeklyTimeline: [RitualTimelinePoint] = []
    @Published var totalCompleted: Int = 0
    
    // MARK: - UI State
    
    @Published var showBuilder: Bool = false
    @Published var showEditor: Bool = false
    @Published var editingRitual: RitualGlyph? = nil
    @Published var showDeleteConfirm: Bool = false
    @Published var deletingRitualID: UUID? = nil
    @Published var showCompletionFlash: Bool = false
    @Published var completedRitualName: String = ""
    
    // MARK: - Builder Form State
    
    @Published var builderTitle: String = ""
    @Published var builderDuration: Int = 15
    @Published var builderFrequency: RitualCadence = .daily
    @Published var builderReward: Int = 20
    @Published var builderTier: RitualAuraTier = .bronze
    
    // MARK: - Dependencies
    
    private let presenter: AurumRitualChamberPresenter
    private let router: AurumRitualChamberRouter
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Init
    
    init() {
        let module = AurumRitualChamberModule.build()
        self.presenter = module.presenter
        self.router = module.router
        bindPresenter()
    }
    
    // MARK: - Bind Presenter → ViewModel
    
    private func bindPresenter() {
        presenter.$rituals
            .assign(to: &$rituals)
        
        presenter.$activeRituals
            .assign(to: &$activeRituals)
        
        presenter.$totalRitualsCompleted
            .assign(to: &$totalCompleted)
        
        presenter.$weeklyCompletionMap
            .receive(on: DispatchQueue.main)
            .sink { [weak self] map in
                self?.rebuildTimeline(from: map)
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Timeline
    
    private func rebuildTimeline(from map: [String: Int]) {
        let maxPerDay = max(activeRituals.count, 1)
        weeklyTimeline = RitualTimelineBuilder.buildTimeline(
            from: map,
            maxPerDay: maxPerDay
        )
    }
    
    // MARK: - Lifecycle
    
    func onScreenAppear() {
        presenter.onAppear()
    }
    
    // MARK: - Completion State for a Ritual
    
    func completionState(for ritual: RitualGlyph) -> RitualCompletionState {
        let engine = VaultStateEngine.shared
        let todayCompleted = engine.todayLog.ritualsCompleted.contains(ritual.id)
        return RitualCompletionState(
            ritual: ritual,
            isCompletedToday: todayCompleted
        )
    }
    
    // MARK: - Create Ritual
    
    func tapCreateRitual() {
        resetBuilderForm()
        showBuilder = true
    }
    
    func confirmCreateRitual() {
        guard !builderTitle.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        
        var newRitual = RitualGlyph.templateGlyph
        newRitual.title = builderTitle.trimmingCharacters(in: .whitespaces)
        newRitual.durationMinutes = builderDuration
        newRitual.frequency = builderFrequency
        newRitual.energyReward = builderReward
        newRitual.auraTier = builderTier
        
        presenter.createRitual(newRitual)
        showBuilder = false
        resetBuilderForm()
    }
    
    // MARK: - Edit Ritual
    
    func tapEditRitual(_ ritual: RitualGlyph) {
        editingRitual = ritual
        builderTitle = ritual.title
        builderDuration = ritual.durationMinutes
        builderFrequency = ritual.frequency
        builderReward = ritual.energyReward
        builderTier = ritual.auraTier
        showEditor = true
    }
    
    func confirmEditRitual() {
        guard var editing = editingRitual else { return }
        guard !builderTitle.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        
        editing.title = builderTitle.trimmingCharacters(in: .whitespaces)
        editing.durationMinutes = builderDuration
        editing.frequency = builderFrequency
        editing.energyReward = builderReward
        editing.auraTier = builderTier
        
        presenter.updateRitual(editing)
        showEditor = false
        editingRitual = nil
        resetBuilderForm()
    }
    
    // MARK: - Delete Ritual
    
    func tapDeleteRitual(id: UUID) {
        deletingRitualID = id
        showDeleteConfirm = true
    }
    
    func confirmDeleteRitual() {
        guard let id = deletingRitualID else { return }
        presenter.deleteRitual(id: id)
        showDeleteConfirm = false
        deletingRitualID = nil
    }
    
    func cancelDelete() {
        showDeleteConfirm = false
        deletingRitualID = nil
    }
    
    // MARK: - Complete Ritual
    
    func tapCompleteRitual(id: UUID) {
        guard let ritual = rituals.first(where: { $0.id == id }) else { return }
        
        let state = completionState(for: ritual)
        guard !state.isCompletedToday else { return }
        
        presenter.completeRitual(id: id)
        completedRitualName = ritual.title
        
        withAnimation(MotionSensitivity.quickSpring) {
            showCompletionFlash = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [weak self] in
            withAnimation {
                self?.showCompletionFlash = false
            }
        }
    }
    
    // MARK: - Builder Form Reset
    
    private func resetBuilderForm() {
        builderTitle = ""
        builderDuration = 15
        builderFrequency = .daily
        builderReward = 20
        builderTier = .bronze
    }
    
    // MARK: - Builder Validation
    
    var isBuilderValid: Bool {
        !builderTitle.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    // MARK: - Display Helpers
    
    var hasRituals: Bool {
        !rituals.isEmpty
    }
    
    var summaryText: String {
        let active = activeRituals.count
        let total = totalCompleted
        return "\(active) active · \(total) total completions"
    }
    
    func tierEmoji(for tier: RitualAuraTier) -> String {
        switch tier {
        case .bronze:   return "🟤"
        case .gold:     return "🟡"
        case .obsidian: return "⚫"
        }
    }
    
    func frequencyLabel(for cadence: RitualCadence) -> String {
        cadence.rawValue
    }
    
    func durationLabel(minutes: Int) -> String {
        if minutes >= 60 {
            let h = minutes / 60
            let m = minutes % 60
            return m > 0 ? "\(h)h \(m)m" : "\(h)h"
        }
        return "\(minutes)m"
    }
    
    func auraProgressText(for ritual: RitualGlyph) -> String {
        if ritual.hasUnlockedAura {
            return "Aura Unlocked ✦"
        }
        let remaining = max(7 - ritual.completionCount, 0)
        return "\(remaining) to unlock aura"
    }
}
