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
    var focusMinutes: Int
    var energyPointsEarned: Int
    var ritualsCompleted: [UUID]
    var reflectionNote: String?
    var bonusClaimed: Bool
    
    var completionRatio: Double {
        let sleepScore = (sleepHours ?? 0) > 0 ? 0.33 : 0.0
        let focusScore = focusMinutes > 0 ? 0.33 : 0.0
        let ritualScore = ritualsCompleted.isEmpty ? 0.0 : 0.34
        return sleepScore + focusScore + ritualScore
    }
    
    static func emptyLog(for date: String) -> DailyPulseLog {
        DailyPulseLog(
            id: UUID(),
            date: date,
            sleepHours: nil,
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

// MARK: - Aurum Vault (Root Container)

struct AurumVault: Codable {
    var profile: VitalEssenceProfile
    var rituals: [RitualGlyph]
    var dailyLogs: [DailyPulseLog]
    var onboardingComplete: Bool
    var vaultVersion: Int
    
    static var genesisVault: AurumVault {
        AurumVault(
            profile: .genesisProfile,
            rituals: [],
            dailyLogs: [],
            onboardingComplete: false,
            vaultVersion: 1
        )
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
