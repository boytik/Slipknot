import Foundation

// MARK: - Vital Essence Profile (Main User Profile)

struct VitalEssenceProfile: Codable, Identifiable {
    var id: UUID
    var displayAlias: String
    var avatarEmoji: String
    var level: Int
    var currentXP: Int
    var totalXPEarned: Int
    var currentStreak: Int
    var longestStreak: Int
    var lastActiveDate: String // ISO8601 "yyyy-MM-dd"
    var dailyFocusGoalMinutes: Int
    var sleepTargetHours: Double
    var auraFrame: AuraFrameGlyph
    var auraGlowTint: AuraGlowTint
    var createdAt: Date
    
    // MARK: - XP Progression
    
    var xpForNextLevel: Int {
        EssenceProgression.xpRequired(for: level + 1)
    }
    
    var levelProgress: Double {
        let base = EssenceProgression.xpRequired(for: level)
        let next = EssenceProgression.xpRequired(for: level + 1)
        let range = next - base
        guard range > 0 else { return 1.0 }
        return Double(currentXP - base) / Double(range)
    }
    
    var essenceTier: EssenceTier {
        switch level {
        case 0...4:   return .spark
        case 5...9:   return .ember
        case 10...19: return .flame
        case 20...34: return .blaze
        case 35...49: return .radiance
        default:      return .aurora
        }
    }
    
    // MARK: - Defaults
    
    static var genesisProfile: VitalEssenceProfile {
        VitalEssenceProfile(
            id: UUID(),
            displayAlias: "Seeker",
            avatarEmoji: "🧘",
            level: 1,
            currentXP: 0,
            totalXPEarned: 0,
            currentStreak: 0,
            longestStreak: 0,
            lastActiveDate: AurumDateUtil.todayString(),
            dailyFocusGoalMinutes: 30,
            sleepTargetHours: 8.0,
            auraFrame: .circle,
            auraGlowTint: .gold,
            createdAt: Date()
        )
    }
}

// MARK: - Essence Tier

enum EssenceTier: String, Codable, CaseIterable {
    case spark     = "Spark"
    case ember     = "Ember"
    case flame     = "Flame"
    case blaze     = "Blaze"
    case radiance  = "Radiance"
    case aurora    = "Aurora"
    
    var icon: String {
        switch self {
        case .spark:     return "✦"
        case .ember:     return "🔥"
        case .flame:     return "⚡"
        case .blaze:     return "💎"
        case .radiance:  return "👑"
        case .aurora:    return "🌌"
        }
    }
}

// MARK: - XP Progression Math

struct EssenceProgression {
    /// XP needed to reach a given level (cumulative)
    static func xpRequired(for level: Int) -> Int {
        guard level > 1 else { return 0 }
        // Formula: 80 * level^1.6
        return Int(80.0 * pow(Double(level), 1.6))
    }
    
    static let ritualXP       = 20
    static let fullSleepLogXP = 30
    static let reflectionXP   = 10
    static let bonusClaimXP   = 15
    static let streakBonusXP  = 25
}

// MARK: - Aura Avatar Components

enum AuraFrameGlyph: String, Codable, CaseIterable, Identifiable {
    case circle    = "Circle"
    case hexagon   = "Hexagon"
    case diamond   = "Diamond"
    case shield    = "Shield"
    case flame     = "Flame"
    
    var id: String { rawValue }
}

enum AuraGlowTint: String, Codable, CaseIterable, Identifiable {
    case gold      = "Gold"
    case silver    = "Silver"
    case emerald   = "Emerald"
    case amethyst  = "Amethyst"
    case crimson   = "Crimson"
    case ice       = "Ice"
    
    var id: String { rawValue }
}

// MARK: - Ritual Glyph (Ritual Model)

struct RitualGlyph: Codable, Identifiable {
    var id: UUID
    var title: String
    var durationMinutes: Int
    var frequency: RitualCadence
    var energyReward: Int
    var difficultyMultiplier: Double
    var auraTier: RitualAuraTier
    var completionCount: Int
    var isActive: Bool
    var createdAt: Date
    
    var hasUnlockedAura: Bool {
        completionCount >= 7
    }
    
    var effectiveXP: Int {
        Int(Double(energyReward) * difficultyMultiplier)
    }
    
    static var templateGlyph: RitualGlyph {
        RitualGlyph(
            id: UUID(),
            title: "",
            durationMinutes: 15,
            frequency: .daily,
            energyReward: 20,
            difficultyMultiplier: 1.0,
            auraTier: .bronze,
            completionCount: 0,
            isActive: true,
            createdAt: Date()
        )
    }
}

enum RitualCadence: String, Codable, CaseIterable, Identifiable {
    case daily     = "Daily"
    case weekdays  = "Weekdays"
    case weekends  = "Weekends"
    case thrice    = "3x / Week"
    case custom    = "Custom"
    
    var id: String { rawValue }
}

enum RitualAuraTier: String, Codable, CaseIterable, Identifiable {
    case bronze   = "Bronze"
    case gold     = "Gold"
    case obsidian = "Obsidian"
    
    var id: String { rawValue }
    
    var multiplier: Double {
        switch self {
        case .bronze:   return 1.0
        case .gold:     return 1.5
        case .obsidian: return 2.0
        }
    }
}

// MARK: - Daily Pulse Log

struct DailyPulseLog: Codable, Identifiable {
    var id: UUID
    var date: String // "yyyy-MM-dd"
    var sleepHours: Double?
    var sleepBedTime: Date?   // When user went to bed
    var sleepWakeTime: Date?  // When user woke up
    var sleepQuality: Int?    // 1-5 stars
    var focusMinutes: Int
    var energyPointsEarned: Int
    var ritualsCompleted: [UUID]
    var reflectionNote: String?
    var bonusClaimed: Bool
    
    enum CodingKeys: String, CodingKey {
        case id, date, sleepHours, focusMinutes, energyPointsEarned, ritualsCompleted, reflectionNote, bonusClaimed
        case sleepBedTime, sleepWakeTime, sleepQuality
    }
    
    init(id: UUID, date: String, sleepHours: Double?, sleepBedTime: Date?, sleepWakeTime: Date?, sleepQuality: Int?,
         focusMinutes: Int, energyPointsEarned: Int, ritualsCompleted: [UUID], reflectionNote: String?, bonusClaimed: Bool) {
        self.id = id
        self.date = date
        self.sleepHours = sleepHours
        self.sleepBedTime = sleepBedTime
        self.sleepWakeTime = sleepWakeTime
        self.sleepQuality = sleepQuality
        self.focusMinutes = focusMinutes
        self.energyPointsEarned = energyPointsEarned
        self.ritualsCompleted = ritualsCompleted
        self.reflectionNote = reflectionNote
        self.bonusClaimed = bonusClaimed
    }
    
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        date = try c.decode(String.self, forKey: .date)
        sleepHours = try c.decodeIfPresent(Double.self, forKey: .sleepHours)
        sleepBedTime = try c.decodeIfPresent(Date.self, forKey: .sleepBedTime)
        sleepWakeTime = try c.decodeIfPresent(Date.self, forKey: .sleepWakeTime)
        sleepQuality = try c.decodeIfPresent(Int.self, forKey: .sleepQuality)
        focusMinutes = try c.decodeIfPresent(Int.self, forKey: .focusMinutes) ?? 0
        energyPointsEarned = try c.decodeIfPresent(Int.self, forKey: .energyPointsEarned) ?? 0
        ritualsCompleted = try c.decodeIfPresent([UUID].self, forKey: .ritualsCompleted) ?? []
        reflectionNote = try c.decodeIfPresent(String.self, forKey: .reflectionNote)
        bonusClaimed = try c.decodeIfPresent(Bool.self, forKey: .bonusClaimed) ?? false
    }
    
    /// Computed sleep hours from bed/wake times if available
    var effectiveSleepHours: Double? {
        if let bed = sleepBedTime, let wake = sleepWakeTime {
            let interval = wake.timeIntervalSince(bed)
            return max(0, min(14, interval / 3600.0))
        }
        return sleepHours
    }
    
    var completionRatio: Double {
        let sleepScore = (effectiveSleepHours ?? sleepHours ?? 0) > 0 ? 0.33 : 0.0
        let focusScore = focusMinutes > 0 ? 0.33 : 0.0
        let ritualScore = ritualsCompleted.isEmpty ? 0.0 : 0.34
        return sleepScore + focusScore + ritualScore
    }
    
    static func emptyLog(for date: String) -> DailyPulseLog {
        DailyPulseLog(
            id: UUID(),
            date: date,
            sleepHours: nil,
            sleepBedTime: nil,
            sleepWakeTime: nil,
            sleepQuality: nil,
            focusMinutes: 0,
            energyPointsEarned: 0,
            ritualsCompleted: [],
            reflectionNote: nil,
            bonusClaimed: false
        )
    }
}

// MARK: - Weekly Pulse Summary

struct WeeklyPulseSummary: Codable {
    var weekStartDate: String
    var totalXP: Int
    var averageSleepHours: Double
    var totalFocusMinutes: Int
    var ritualsCompletedCount: Int
    var streakDays: Int
}

// MARK: - Notification Settings

struct AurumNotificationSettings: Codable {
    var morningReminderEnabled: Bool
    var morningReminderHour: Int
    var morningReminderMinute: Int
    var eveningSleepReminderEnabled: Bool
    var eveningReminderHour: Int
    var eveningReminderMinute: Int
    var streakWarningEnabled: Bool
    var streakWarningHour: Int
    var streakWarningMinute: Int
    
    static var `default`: AurumNotificationSettings {
        AurumNotificationSettings(
            morningReminderEnabled: false,
            morningReminderHour: 8,
            morningReminderMinute: 0,
            eveningSleepReminderEnabled: false,
            eveningReminderHour: 21,
            eveningReminderMinute: 0,
            streakWarningEnabled: false,
            streakWarningHour: 18,
            streakWarningMinute: 0
        )
    }
}

// MARK: - Aurum Vault (Root Container)

struct AurumVault: Codable {
    var profile: VitalEssenceProfile
    var rituals: [RitualGlyph]
    var dailyLogs: [DailyPulseLog]
    var notificationSettings: AurumNotificationSettings
    var onboardingComplete: Bool
    var vaultVersion: Int
    
    enum CodingKeys: String, CodingKey {
        case profile, rituals, dailyLogs, onboardingComplete, vaultVersion
        case notificationSettings
    }
    
    init(profile: VitalEssenceProfile, rituals: [RitualGlyph], dailyLogs: [DailyPulseLog],
         notificationSettings: AurumNotificationSettings, onboardingComplete: Bool, vaultVersion: Int) {
        self.profile = profile
        self.rituals = rituals
        self.dailyLogs = dailyLogs
        self.notificationSettings = notificationSettings
        self.onboardingComplete = onboardingComplete
        self.vaultVersion = vaultVersion
    }
    
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        profile = try c.decode(VitalEssenceProfile.self, forKey: .profile)
        rituals = try c.decode([RitualGlyph].self, forKey: .rituals)
        dailyLogs = try c.decode([DailyPulseLog].self, forKey: .dailyLogs)
        notificationSettings = try c.decodeIfPresent(AurumNotificationSettings.self, forKey: .notificationSettings)
            ?? .default
        onboardingComplete = try c.decode(Bool.self, forKey: .onboardingComplete)
        vaultVersion = try c.decodeIfPresent(Int.self, forKey: .vaultVersion) ?? 1
    }
    
    static var genesisVault: AurumVault {
        AurumVault(
            profile: .genesisProfile,
            rituals: [],
            dailyLogs: [],
            notificationSettings: .default,
            onboardingComplete: false,
            vaultVersion: 2
        )
    }
}

// MARK: - Sleep Chart Data Point

struct SleepChartPoint: Identifiable {
    let id: String
    let dayLabel: String
    let hours: Double
    let maxHours: Double
    
    var fillRatio: Double {
        guard maxHours > 0 else { return 0 }
        return min(Double(hours) / maxHours, 1.0)
    }
}

// MARK: - Date Utility

struct AurumDateUtil {
    
    private static let formatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.locale = Locale(identifier: "en_US_POSIX")
        return f
    }()
    
    static func todayString() -> String {
        formatter.string(from: Date())
    }
    
    static func dateFromString(_ str: String) -> Date? {
        formatter.date(from: str)
    }
    
    static func stringFromDate(_ date: Date) -> String {
        formatter.string(from: date)
    }
    
    static func isToday(_ dateString: String) -> Bool {
        dateString == todayString()
    }
    
    static func isYesterday(_ dateString: String) -> Bool {
        guard let date = dateFromString(dateString) else { return false }
        return Calendar.current.isDateInYesterday(date)
    }
    
    static func daysBetween(_ from: String, _ to: String) -> Int? {
        guard let d1 = dateFromString(from),
              let d2 = dateFromString(to) else { return nil }
        return Calendar.current.dateComponents([.day], from: d1, to: d2).day
    }
    
    static func last7Days() -> [String] {
        (0..<7).compactMap { offset in
            guard let date = Calendar.current.date(byAdding: .day, value: -offset, to: Date()) else {
                return nil
            }
            return stringFromDate(date)
        }.reversed()
    }
}
