import SwiftUI

// MARK: - Onboarding Flow

struct GenesisOnboardingView: View {
    
    @ObservedObject var engine: VaultStateEngine
    @State private var currentPage: Int = 0
    @State private var appeared = false
    
    // Setup values
    @State private var selectedFocusGoal: Int = 30
    @State private var selectedSleepTarget: Double = 8.0
    @State private var selectedEmoji: String = "🧘"
    @State private var selectedRitualTemplates: Set<String> = []
    
    private let totalPages = 5 // 3 intro + 1 XP + 1 setup
    
    var body: some View {
        ZStack {
            Color.obsidianDepth.ignoresSafeArea()
            
            // Subtle background glow
            RadialGradient(
                colors: [
                    Color.liquidGold.opacity(0.06),
                    Color.clear
                ],
                center: .center,
                startRadius: 50,
                endRadius: 400
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Page indicator
                GenesisPageIndicator(
                    current: currentPage,
                    total: totalPages
                )
                .padding(.top, 16)
                
                // Content
                TabView(selection: $currentPage) {
                    GenesisSlideOne(appeared: appeared)
                        .tag(0)
                    
                    GenesisSlideTwo(appeared: appeared)
                        .tag(1)
                    
                    GenesisSlideThree(appeared: appeared)
                        .tag(2)
                    
                    GenesisSlideXP(appeared: appeared)
                        .tag(3)
                    
                    GenesisSetupSlide(
                        focusGoal: $selectedFocusGoal,
                        sleepTarget: $selectedSleepTarget,
                        selectedEmoji: $selectedEmoji,
                        selectedRituals: $selectedRitualTemplates
                    )
                    .tag(4)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(MotionSensitivity.standardSpring, value: currentPage)
                
                // Bottom controls
                GenesisBottomControls(
                    currentPage: $currentPage,
                    totalPages: totalPages,
                    onComplete: completeOnboarding
                )
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                withAnimation(.easeOut(duration: 0.6)) {
                    appeared = true
                }
            }
        }
    }
    
    // MARK: - Complete
    
    private func completeOnboarding() {
        engine.profile.dailyFocusGoalMinutes = selectedFocusGoal
        engine.profile.sleepTargetHours = selectedSleepTarget
        engine.profile.avatarEmoji = selectedEmoji
        engine.addRitualsFromTemplates(Array(selectedRitualTemplates))
        engine.isOnboardingComplete = true
        engine.refreshStreak()
        
        Task {
            _ = await AurumNotificationManager.shared.requestPermission()
        }
    }
}

// MARK: - Slide 1: Energy Is Built

struct GenesisSlideOne: View {
    
    let appeared: Bool
    @State private var orbPulse: CGFloat = 0.8
    @State private var raysRotation: Double = 0
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Animated icon
            ZStack {
                // Rotating rays
                ForEach(0..<6, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.liquidGold.opacity(0.15))
                        .frame(width: 2, height: 30)
                        .offset(y: -60)
                        .rotationEffect(.degrees(Double(i) * 60 + raysRotation))
                }
                
                PulsingGoldRing(diameter: 100)
                
                Text("⚡")
                    .font(.system(size: 48))
                    .scaleEffect(orbPulse)
            }
            .frame(height: 160)
            .offset(y: appeared ? 0 : 30)
            .opacity(appeared ? 1 : 0)
            
            // Text
            VStack(spacing: 16) {
                Text("Energy is built.")
                    .font(AurumFont.displayMedium())
                    .foregroundColor(.softIvory)
                
                Text("Not found.")
                    .font(AurumFont.displayMedium())
                    .foregroundColor(.liquidGold)
                
                Text("Transform daily micro-actions into\na powerful energy engine.")
                    .font(AurumFont.bodyEssence())
                    .foregroundColor(.ashVeil)
                    .multilineTextAlignment(.center)
                    .padding(.top, 8)
            }
            .offset(y: appeared ? 0 : 20)
            .opacity(appeared ? 1 : 0)
            
            Spacer()
            Spacer()
        }
        .padding(.horizontal, 32)
        .onAppear {
            guard !MotionSensitivity.prefersReducedMotion else { return }
            withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                orbPulse = 1.1
            }
            withAnimation(.linear(duration: 12).repeatForever(autoreverses: false)) {
                raysRotation = 360
            }
        }
    }
}

// MARK: - Slide 2: Golden Momentum

struct GenesisSlideTwo: View {
    
    let appeared: Bool
    @State private var streakBars: [Bool] = Array(repeating: false, count: 7)
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Animated streak visualization
            ZStack {
                PulsingGoldRing(diameter: 120)
                
                HStack(spacing: 6) {
                    ForEach(0..<7, id: \.self) { i in
                        RoundedRectangle(cornerRadius: 4)
                            .fill(
                                streakBars[i]
                                    ? AurumGradients.goldShimmer
                                    : LinearGradient(
                                        colors: [Color.mutedAura],
                                        startPoint: .bottom,
                                        endPoint: .top
                                    )
                            )
                            .frame(width: 10, height: streakBars[i] ? CGFloat(25 + i * 5) : 15)
                            .animation(
                                MotionSensitivity.standardSpring.delay(Double(i) * 0.12),
                                value: streakBars[i]
                            )
                    }
                }
            }
            .frame(height: 160)
            .offset(y: appeared ? 0 : 30)
            .opacity(appeared ? 1 : 0)
            
            VStack(spacing: 16) {
                Text("Small rituals create")
                    .font(AurumFont.displayMedium())
                    .foregroundColor(.softIvory)
                
                Text("golden momentum.")
                    .font(AurumFont.displayMedium())
                    .foregroundColor(.liquidGold)
                
                Text("Build streaks, earn energy points,\nand watch your aura evolve.")
                    .font(AurumFont.bodyEssence())
                    .foregroundColor(.ashVeil)
                    .multilineTextAlignment(.center)
                    .padding(.top, 8)
            }
            .offset(y: appeared ? 0 : 20)
            .opacity(appeared ? 1 : 0)
            
            Spacer()
            Spacer()
        }
        .padding(.horizontal, 32)
        .onAppear {
            guard appeared else { return }
            animateBars()
        }
        .onChange(of: appeared) { val in
            if val { animateBars() }
        }
    }
    
    private func animateBars() {
        for i in 0..<7 {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.15 + 0.3) {
                streakBars[i] = true
            }
        }
    }
}

// MARK: - Slide 3: Level Up

struct GenesisSlideThree: View {
    
    let appeared: Bool
    @State private var ringProgress: Double = 0
    @State private var levelNumber: Int = 0
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Animated level ring
            ZStack {
                EnergyPulseRing(
                    progress: ringProgress,
                    lineWidth: 8,
                    diameter: 120
                )
                
                VStack(spacing: 2) {
                    Text("Lv.")
                        .font(AurumFont.captionGlyph())
                        .foregroundColor(.ashVeil)
                    
                    Text("\(levelNumber)")
                        .font(AurumFont.statValue())
                        .foregroundColor(.liquidGold)
                }
            }
            .frame(height: 160)
            .offset(y: appeared ? 0 : 30)
            .opacity(appeared ? 1 : 0)
            
            VStack(spacing: 16) {
                Text("You level up through")
                    .font(AurumFont.displayMedium())
                    .foregroundColor(.softIvory)
                
                Text("consistency.")
                    .font(AurumFont.displayMedium())
                    .foregroundColor(.liquidGold)
                
                Text("Track sleep, focus, and recovery.\nEvery action fuels your ascension.")
                    .font(AurumFont.bodyEssence())
                    .foregroundColor(.ashVeil)
                    .multilineTextAlignment(.center)
                    .padding(.top, 8)
            }
            .offset(y: appeared ? 0 : 20)
            .opacity(appeared ? 1 : 0)
            
            Spacer()
            Spacer()
        }
        .padding(.horizontal, 32)
        .onAppear {
            guard appeared else { return }
            animateLevel()
        }
        .onChange(of: appeared) { val in
            if val { animateLevel() }
        }
    }
    
    private func animateLevel() {
        withAnimation(.easeOut(duration: 1.5).delay(0.3)) {
            ringProgress = 0.72
        }
        animateCounter(to: 12, duration: 1.5)
    }
    
    private func animateCounter(to target: Int, duration: Double) {
        let steps = target
        let interval = duration / Double(steps)
        for i in 1...steps {
            DispatchQueue.main.asyncAfter(deadline: .now() + interval * Double(i) + 0.3) {
                levelNumber = i
            }
        }
    }
}

// MARK: - Slide 4: XP & Energy Points

struct GenesisSlideXP: View {
    
    let appeared: Bool
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            Text("⚡")
                .font(.system(size: 56))
                .offset(y: appeared ? 0 : 20)
                .opacity(appeared ? 1 : 0)
            
            VStack(spacing: 16) {
                Text("Energy Points (XP)")
                    .font(AurumFont.displayMedium())
                    .foregroundColor(.liquidGold)
                
                Text("Earn XP by completing focus sessions,\nlogging sleep, and doing rituals.\nLevel up to unlock new aura tiers.")
                    .font(AurumFont.bodyEssence())
                    .foregroundColor(.ashVeil)
                    .multilineTextAlignment(.center)
                
                Text("In 7 days you'll see your first streak milestone! 🔥")
                    .font(AurumFont.captionGlyph())
                    .foregroundColor(.emberGold)
                    .padding(.top, 8)
            }
            .offset(y: appeared ? 0 : 20)
            .opacity(appeared ? 1 : 0)
            
            Spacer()
            Spacer()
        }
        .padding(.horizontal, 32)
    }
}

// MARK: - Ritual Templates

struct RitualTemplate: Identifiable {
    let id: String
    let title: String
    let emoji: String
    let duration: Int
    let category: String
}

private let ritualTemplates: [RitualTemplate] = [
    RitualTemplate(id: "meditation", title: "Meditation", emoji: "🧘", duration: 10, category: "Mindfulness"),
    RitualTemplate(id: "breathing", title: "Breathing", emoji: "🌬️", duration: 5, category: "Mindfulness"),
    RitualTemplate(id: "gratitude", title: "Gratitude Journal", emoji: "📝", duration: 5, category: "Mindfulness"),
    RitualTemplate(id: "stretching", title: "Stretching", emoji: "💪", duration: 10, category: "Body"),
    RitualTemplate(id: "hydration", title: "Hydration Check", emoji: "💧", duration: 2, category: "Body"),
    RitualTemplate(id: "reading", title: "Reading", emoji: "📚", duration: 20, category: "Growth"),
    RitualTemplate(id: "journaling", title: "Journaling", emoji: "✍️", duration: 15, category: "Growth"),
    RitualTemplate(id: "evening-walk", title: "Evening Walk", emoji: "🌙", duration: 15, category: "Recovery"),
    RitualTemplate(id: "no-screen", title: "No Screen Before Bed", emoji: "📵", duration: 30, category: "Recovery"),
    RitualTemplate(id: "morning-pages", title: "Morning Pages", emoji: "☀️", duration: 15, category: "Morning")
]

// MARK: - Setup Slide (Page 5)

struct GenesisSetupSlide: View {
    
    @Binding var focusGoal: Int
    @Binding var sleepTarget: Double
    @Binding var selectedEmoji: String
    @Binding var selectedRituals: Set<String>
    
    private let emojiOptions = [
        "🧘", "🔥", "⚡", "💎", "🌊", "🌙",
        "☀️", "🦁", "🐉", "🏔️", "🌿", "👑"
    ]
    
    private let sleepOptions: [Double] = [6, 6.5, 7, 7.5, 8, 8.5, 9]
    
    var body: some View {
        KeyboardAdaptiveScrollView {
            VStack(spacing: 28) {
                // Header
                VStack(spacing: 8) {
                    Text("Forge Your Path")
                        .font(AurumFont.displayMedium())
                        .foregroundColor(.softIvory)
                    
                    Text("Set your daily intentions")
                        .font(AurumFont.bodyEssence())
                        .foregroundColor(.ashVeil)
                }
                .padding(.top, 24)
                
                // Avatar Selection
                VStack(alignment: .leading, spacing: 12) {
                    Text("Choose Your Avatar")
                        .font(AurumFont.bodyEssenceBold())
                        .foregroundColor(.softIvory)
                    
                    LazyVGrid(
                        columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 6),
                        spacing: 12
                    ) {
                        ForEach(emojiOptions, id: \.self) { emoji in
                            Button {
                                selectedEmoji = emoji
                            } label: {
                                Text(emoji)
                                    .font(.system(size: 28))
                                    .frame(width: 48, height: 48)
                                    .background(
                                        selectedEmoji == emoji
                                            ? Color.liquidGold.opacity(0.2)
                                            : Color.mutedAura.opacity(0.5)
                                    )
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(
                                                selectedEmoji == emoji
                                                    ? Color.liquidGold
                                                    : Color.clear,
                                                lineWidth: 2
                                            )
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(16)
                .aurumCard()
                
                // Ritual Templates
                VStack(alignment: .leading, spacing: 12) {
                    Text("Add 2-3 rituals to start")
                        .font(AurumFont.headlinePulse())
                        .foregroundColor(.softIvory)
                    
                    Text("Quick-add from templates")
                        .font(AurumFont.bodyEssence())
                        .foregroundColor(.ashVeil)
                    
                    LazyVGrid(
                        columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 2),
                        spacing: 8
                    ) {
                        ForEach(ritualTemplates) { template in
                            Button {
                                if selectedRituals.contains(template.id) {
                                    selectedRituals.remove(template.id)
                                } else if selectedRituals.count < 5 {
                                    selectedRituals.insert(template.id)
                                }
                            } label: {
                                HStack(spacing: 10) {
                                    Text(template.emoji)
                                        .font(.system(size: 24))
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(template.title)
                                            .font(AurumFont.bodyEssence())
                                            .foregroundColor(.softIvory)
                                            .lineLimit(1)
                                        
                                        Text("\(template.duration)m")
                                            .font(AurumFont.captionGlyph())
                                            .foregroundColor(.ashVeil)
                                    }
                                    
                                    Spacer()
                                    
                                    if selectedRituals.contains(template.id) {
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.system(size: 22))
                                            .foregroundColor(.liquidGold)
                                    }
                                }
                                .padding(12)
                                .background(
                                    selectedRituals.contains(template.id)
                                        ? Color.liquidGold.opacity(0.15)
                                        : Color.mutedAura.opacity(0.5)
                                )
                                .cornerRadius(10)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(
                                            selectedRituals.contains(template.id)
                                                ? Color.liquidGold.opacity(0.5) : Color.clear,
                                            lineWidth: 1
                                        )
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(16)
                .aurumCard()
                
                // Focus Goal
                VStack(alignment: .leading, spacing: 12) {
                    Text("Daily Focus Goal")
                        .font(AurumFont.bodyEssenceBold())
                        .foregroundColor(.softIvory)
                    
                    HStack(spacing: 8) {
                        ForEach([15, 30, 45, 60], id: \.self) { mins in
                            Button {
                                focusGoal = mins
                            } label: {
                                Text("\(mins)m")
                                    .font(AurumFont.captionGlyph())
                                    .foregroundColor(
                                        focusGoal == mins ? .obsidianDepth : .softIvory
                                    )
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(
                                        focusGoal == mins
                                            ? AurumGradients.goldShimmer
                                            : LinearGradient(
                                                colors: [Color.mutedAura.opacity(0.5)],
                                                startPoint: .top,
                                                endPoint: .bottom
                                            )
                                    )
                                    .cornerRadius(10)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(16)
                .aurumCard()
                
                // Sleep Target
                VStack(alignment: .leading, spacing: 12) {
                    Text("Sleep Target")
                        .font(AurumFont.bodyEssenceBold())
                        .foregroundColor(.softIvory)
                    
                    HStack(spacing: 6) {
                        ForEach(sleepOptions, id: \.self) { hours in
                            Button {
                                sleepTarget = hours
                            } label: {
                                Text(hours.truncatingRemainder(dividingBy: 1) == 0
                                     ? "\(Int(hours))h"
                                     : String(format: "%.1fh", hours))
                                    .font(AurumFont.microGlyph())
                                    .foregroundColor(
                                        sleepTarget == hours ? .obsidianDepth : .softIvory
                                    )
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(
                                        sleepTarget == hours
                                            ? AurumGradients.goldShimmer
                                            : LinearGradient(
                                                colors: [Color.mutedAura.opacity(0.5)],
                                                startPoint: .top,
                                                endPoint: .bottom
                                            )
                                    )
                                    .cornerRadius(8)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(16)
                .aurumCard()
                
                Spacer(minLength: 40)
            }
            .padding(.horizontal, 24)
        }
    }
}

// MARK: - Page Indicator

struct GenesisPageIndicator: View {
    
    let current: Int
    let total: Int
    
    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<total, id: \.self) { i in
                Capsule()
                    .fill(i == current ? Color.liquidGold : Color.mutedAura)
                    .frame(
                        width: i == current ? 24 : 8,
                        height: 8
                    )
                    .animation(MotionSensitivity.quickSpring, value: current)
            }
        }
        .padding(.vertical, 8)
    }
}

// MARK: - Bottom Controls

struct GenesisBottomControls: View {
    
    @Binding var currentPage: Int
    let totalPages: Int
    let onComplete: () -> Void
    
    private var isLastPage: Bool {
        currentPage == totalPages - 1
    }
    
    var body: some View {
        HStack {
            // Skip / Back
            if currentPage > 0 {
                Button {
                    withAnimation(MotionSensitivity.quickSpring) {
                        currentPage -= 1
                    }
                } label: {
                    Text("Back")
                        .font(AurumFont.bodyEssenceBold())
                        .foregroundColor(.ashVeil)
                }
            } else {
                Spacer().frame(width: 60)
            }
            
            Spacer()
            
            // Next / Begin Ascension
            Button {
                if isLastPage {
                    onComplete()
                } else {
                    withAnimation(MotionSensitivity.quickSpring) {
                        currentPage += 1
                    }
                }
            } label: {
                HStack(spacing: 8) {
                    Text(isLastPage ? "Begin Ascension" : "Next")
                        .font(AurumFont.bodyEssenceBold())
                    
                    if !isLastPage {
                        Image(systemName: "arrow.right")
                            .font(.system(size: 14, weight: .bold))
                    }
                }
                .foregroundColor(.obsidianDepth)
                .padding(.horizontal, isLastPage ? 28 : 24)
                .padding(.vertical, 14)
                .background(AurumGradients.goldShimmer)
                .cornerRadius(14)
            }
        }
    }
}

// MARK: - Preview

struct GenesisOnboardingView_Previews: PreviewProvider {
    static var previews: some View {
        GenesisOnboardingView(engine: VaultStateEngine.shared)
    }
}
