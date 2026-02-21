import Foundation
import Combine

// MARK: - Vault Storage (FileManager + JSON)

final class AurumVaultStorage {
    
    static let shared = AurumVaultStorage()
    
    private let vaultFileName = "AurumVault.json"
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder
    
    private init() {
        encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = .prettyPrinted
        
        decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
    }
    
    // MARK: - File Path
    
    private var vaultFileURL: URL {
        let documents = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask
        ).first!
        return documents.appendingPathComponent(vaultFileName)
    }
    
    // MARK: - Load
    
    func loadVault() -> AurumVault {
        guard FileManager.default.fileExists(atPath: vaultFileURL.path) else {
            let genesis = AurumVault.genesisVault
            saveVault(genesis)
            return genesis
        }
        
        do {
            let data = try Data(contentsOf: vaultFileURL)
            let vault = try decoder.decode(AurumVault.self, from: data)
            return vault
        } catch {
            debugPrint("[AurumVault] ⚠️ Decode failed: \(error.localizedDescription)")
            let genesis = AurumVault.genesisVault
            saveVault(genesis)
            return genesis
        }
    }
    
    // MARK: - Save
    
    @discardableResult
    func saveVault(_ vault: AurumVault) -> Bool {
        do {
            let data = try encoder.encode(vault)
            try data.write(to: vaultFileURL, options: [.atomic, .completeFileProtection])
            return true
        } catch {
            debugPrint("[AurumVault] ⚠️ Save failed: \(error.localizedDescription)")
            return false
        }
    }
    
    // MARK: - Export (returns raw JSON Data)
    
    func exportVaultData() -> Data? {
        do {
            let data = try Data(contentsOf: vaultFileURL)
            return data
        } catch {
            debugPrint("[AurumVault] ⚠️ Export failed: \(error.localizedDescription)")
            return nil
        }
    }
    
    // MARK: - Import (restore from Data)
    
    func importVaultData(_ data: Data) -> AurumVault? {
        do {
            let vault = try decoder.decode(AurumVault.self, from: data)
            saveVault(vault)
            return vault
        } catch {
            debugPrint("[AurumVault] ⚠️ Import failed: \(error.localizedDescription)")
            return nil
        }
    }
    
    // MARK: - Reset
    
    func purgeVault() -> AurumVault {
        let genesis = AurumVault.genesisVault
        saveVault(genesis)
        return genesis
    }
    
    // MARK: - File Info
    
    var vaultFileSizeKB: Double {
        guard let attrs = try? FileManager.default.attributesOfItem(atPath: vaultFileURL.path),
              let size = attrs[.size] as? Int else {
            return 0
        }
        return Double(size) / 1024.0
    }
    
    var vaultExists: Bool {
        FileManager.default.fileExists(atPath: vaultFileURL.path)
    }
}

// MARK: - Vault State Engine (Observable Cache)

final class VaultStateEngine: ObservableObject {
    
    static let shared = VaultStateEngine()
    
    @Published var vault: AurumVault
    @Published var todayLog: DailyPulseLog
    
    private let storage = AurumVaultStorage.shared
    
    private init() {
        let loaded = AurumVaultStorage.shared.loadVault()
        self.vault = loaded
        
        let today = AurumDateUtil.todayString()
        if let existing = loaded.dailyLogs.first(where: { $0.date == today }) {
            self.todayLog = existing
        } else {
            self.todayLog = DailyPulseLog.emptyLog(for: today)
        }
    }
    
    // MARK: - Profile Shortcuts
    
    var profile: VitalEssenceProfile {
        get { vault.profile }
        set {
            vault.profile = newValue
            persist()
        }
    }
    
    var rituals: [RitualGlyph] {
        get { vault.rituals }
        set {
            vault.rituals = newValue
            persist()
        }
    }
    
    // MARK: - Daily Log Management
    
    func ensureTodayLog() {
        let today = AurumDateUtil.todayString()
        if todayLog.date != today {
            todayLog = DailyPulseLog.emptyLog(for: today)
        }
    }
    
    func commitTodayLog() {
        ensureTodayLog()
        if let index = vault.dailyLogs.firstIndex(where: { $0.date == todayLog.date }) {
            vault.dailyLogs[index] = todayLog
        } else {
            vault.dailyLogs.append(todayLog)
        }
        persist()
    }
    
    // MARK: - XP & Level Operations
    
    func awardXP(_ amount: Int) {
        vault.profile.currentXP += amount
        vault.profile.totalXPEarned += amount
        todayLog.energyPointsEarned += amount
        
        // Level-up check
        while vault.profile.currentXP >= vault.profile.xpForNextLevel {
            vault.profile.level += 1
        }
        
        commitTodayLog()
    }
    
    // MARK: - Streak Management
    
    func refreshStreak() {
        let today = AurumDateUtil.todayString()
        let lastActive = vault.profile.lastActiveDate
        
        if lastActive == today {
            return
        }
        
        if AurumDateUtil.isYesterday(lastActive) {
            vault.profile.currentStreak += 1
        } else if lastActive != today {
            vault.profile.currentStreak = 1
        }
        
        if vault.profile.currentStreak > vault.profile.longestStreak {
            vault.profile.longestStreak = vault.profile.currentStreak
        }
        
        vault.profile.lastActiveDate = today
        persist()
    }
    
    // MARK: - Sleep Logging
    
    func logSleep(hours: Double, bedTime: Date? = nil, wakeTime: Date? = nil, quality: Int? = nil) {
        ensureTodayLog()
        todayLog.sleepHours = hours
        todayLog.sleepBedTime = bedTime
        todayLog.sleepWakeTime = wakeTime
        todayLog.sleepQuality = quality
        awardXP(EssenceProgression.fullSleepLogXP)
    }
    
    // MARK: - Focus Logging
    
    func logFocus(minutes: Int) {
        ensureTodayLog()
        todayLog.focusMinutes += minutes
        awardXP(EssenceProgression.ritualXP)
    }
    
    // MARK: - Ritual Templates
    
    func addRitualsFromTemplates(_ templateIds: [String]) {
        let templateMap: [String: (title: String, duration: Int)] = [
            "meditation": ("Meditation", 10),
            "breathing": ("Breathing", 5),
            "gratitude": ("Gratitude Journal", 5),
            "stretching": ("Stretching", 10),
            "hydration": ("Hydration Check", 2),
            "reading": ("Reading", 20),
            "journaling": ("Journaling", 15),
            "evening-walk": ("Evening Walk", 15),
            "no-screen": ("No Screen Before Bed", 30),
            "morning-pages": ("Morning Pages", 15)
        ]
        
        for id in templateIds {
            guard let template = templateMap[id] else { continue }
            var ritual = RitualGlyph.templateGlyph
            ritual.title = template.title
            ritual.durationMinutes = template.duration
            ritual.frequency = .daily
            ritual.energyReward = 20
            ritual.auraTier = .bronze
            ritual.difficultyMultiplier = 1.0
            ritual.completionCount = 0
            ritual.isActive = true
            ritual.id = UUID()
            ritual.createdAt = Date()
            vault.rituals.append(ritual)
        }
        persist()
    }
    
    // MARK: - Ritual Completion
    
    func completeRitual(_ ritualID: UUID) {
        ensureTodayLog()
        
        guard let index = vault.rituals.firstIndex(where: { $0.id == ritualID }) else { return }
        
        vault.rituals[index].completionCount += 1
        todayLog.ritualsCompleted.append(ritualID)
        
        let xp = vault.rituals[index].effectiveXP
        awardXP(xp)
    }
    
    // MARK: - Bonus Claim
    
    func claimDailyBonus() -> Bool {
        ensureTodayLog()
        guard !todayLog.bonusClaimed else { return false }
        
        todayLog.bonusClaimed = true
        awardXP(EssenceProgression.bonusClaimXP)
        return true
    }
    
    // MARK: - Weekly Summary
    
    func weeklyPulseSummary() -> WeeklyPulseSummary {
        let last7 = AurumDateUtil.last7Days()
        let logs = vault.dailyLogs.filter { last7.contains($0.date) }
        
        let totalXP = logs.reduce(0) { $0 + $1.energyPointsEarned }
        let sleepLogs = logs.compactMap { $0.sleepHours }
        let avgSleep = sleepLogs.isEmpty ? 0 : sleepLogs.reduce(0, +) / Double(sleepLogs.count)
        let totalFocus = logs.reduce(0) { $0 + $1.focusMinutes }
        let ritualsDone = logs.reduce(0) { $0 + $1.ritualsCompleted.count }
        
        return WeeklyPulseSummary(
            weekStartDate: last7.first ?? AurumDateUtil.todayString(),
            totalXP: totalXP,
            averageSleepHours: avgSleep,
            totalFocusMinutes: totalFocus,
            ritualsCompletedCount: ritualsDone,
            streakDays: vault.profile.currentStreak
        )
    }
    
    // MARK: - Data Operations
    
    func exportData() -> Data? {
        storage.exportVaultData()
    }
    
    func importData(_ data: Data) -> Bool {
        guard let restored = storage.importVaultData(data) else { return false }
        vault = restored
        ensureTodayLog()
        return true
    }
    
    func resetVault() {
        vault = storage.purgeVault()
        todayLog = DailyPulseLog.emptyLog(for: AurumDateUtil.todayString())
    }
    
    // MARK: - Notification Settings
    
    var notificationSettings: AurumNotificationSettings {
        get { vault.notificationSettings }
        set {
            vault.notificationSettings = newValue
            persist()
        }
    }
    
    // MARK: - Onboarding
    
    var isOnboardingComplete: Bool {
        get { vault.onboardingComplete }
        set {
            vault.onboardingComplete = newValue
            persist()
        }
    }
    
    // MARK: - Persist
    
    private func persist() {
        storage.saveVault(vault)
    }
}
