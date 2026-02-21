import SwiftUI

// MARK: - Pulse Main Screen

struct VitalForgeView: View {
    
    @StateObject private var viewModel = VitalForgeViewModel()
    
    var body: some View {
        ZStack {
            // Animated background
            AurumAtmosphereView()
            
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 20) {
                    // Top bar
                    VitalForgeTopBar(
                        levelBadge: viewModel.levelBadgeText,
                        tier: viewModel.essenceTier
                    )
                    .padding(.top, 8)
                    
                    // Energy Ring Block
                    VitalForgeEnergyRingBlock(
                        progress: viewModel.energyRingProgress,
                        energyPoints: viewModel.energyDisplayText,
                        completionPercent: viewModel.completionPercentText
                    )
                    
                    // Streak Counter
                    StreakFlameCounter(
                        currentStreak: viewModel.currentStreak,
                        longestStreak: viewModel.longestStreak
                    )
                    
                    // Weekly Sleep Chart
                    if !viewModel.weeklySleepData.isEmpty {
                        VitalForgeSleepChart(
                            data: viewModel.weeklySleepData,
                            targetHours: viewModel.sleepTargetHours
                        )
                    }
                    
                    // Quick Action Trinity
                    AurumSectionHeader(title: "Daily Pulse")
                    
                    VitalForgeActionTrinity(
                        onFocus: { viewModel.tapStartFocusRitual() },
                        onSleep: { viewModel.tapLogSleep() },
                        onBonus: { viewModel.tapClaimEnergyBonus() },
                        canClaimBonus: viewModel.canClaimBonus
                    )
                    
                    // Level Progress Card
                    VitalForgeLevelCard(
                        level: viewModel.currentLevel,
                        tier: viewModel.essenceTier,
                        progress: viewModel.levelProgress,
                        xpText: viewModel.xpProgressText
                    )
                    
                    Spacer(minLength: 100)
                }
                .padding(.horizontal, 20)
            }
            .scrollDismissesKeyboard(.interactively)
            
            // Level up confetti
            GoldenConfettiBurst(isActive: $viewModel.showLevelUpBurst)
            
            // Bonus toast
            if viewModel.showBonusConfirmation {
                VitalForgeBonusToast()
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .zIndex(10)
            }
        }
        .onAppear {
            viewModel.onScreenAppear()
        }
        .sheet(isPresented: $viewModel.showSleepSheet) {
            VitalForgeSleepSheet(
                sleepHours: $viewModel.sleepInputHours,
                sleepBedTime: $viewModel.sleepBedTime,
                sleepWakeTime: $viewModel.sleepWakeTime,
                sleepQuality: $viewModel.sleepQuality,
                sleepTargetHours: viewModel.sleepTargetHours,
                onConfirm: viewModel.confirmSleepLog
            )
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $viewModel.showFocusSheet) {
            VitalForgeFocusSheet(
                onComplete: viewModel.confirmFocusRitual
            )
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
    }
}

// MARK: - Top Bar

struct VitalForgeTopBar: View {
    
    let levelBadge: String
    let tier: EssenceTier
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Pulse")
                    .font(AurumFont.displayLarge())
                    .foregroundColor(.softIvory)
                
                Text("Daily energy dashboard")
                    .font(AurumFont.captionGlyph())
                    .foregroundColor(.ashVeil)
            }
            
            Spacer()
            
            EssenceLevelBadge(level: 0, tier: tier)
                .overlay(
                    Text(levelBadge)
                        .font(AurumFont.microGlyph())
                        .foregroundColor(.liquidGold)
                        .opacity(0) // badge renders its own content
                )
        }
    }
}

// MARK: - Energy Ring Block

struct VitalForgeEnergyRingBlock: View {
    
    let progress: Double
    let energyPoints: String
    let completionPercent: String
    
    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                EnergyPulseRing(
                    progress: progress,
                    lineWidth: 12,
                    diameter: 180
                )
                
                VStack(spacing: 4) {
                    Text(energyPoints)
                        .font(AurumFont.statValue())
                        .foregroundColor(.liquidGold)
                    
                    Text("energy")
                        .font(AurumFont.captionGlyph())
                        .foregroundColor(.ashVeil)
                    
                    Text(completionPercent)
                        .font(AurumFont.xpCounter())
                        .foregroundColor(.softIvory)
                        .padding(.top, 2)
                }
            }
            .frame(height: 200)
        }
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity)
        .aurumCard()
    }
}

// MARK: - Quick Action Trinity

struct VitalForgeActionTrinity: View {
    
    let onFocus: () -> Void
    let onSleep: () -> Void
    let onBonus: () -> Void
    let canClaimBonus: Bool
    
    var body: some View {
        VStack(spacing: 10) {
            QuickActionPulseButton(
                icon: "🧘",
                title: "Start Focus Ritual",
                subtitle: "+\(EssenceProgression.ritualXP) XP · Sharpen your mind",
                action: onFocus
            )
            
            QuickActionPulseButton(
                icon: "🌙",
                title: "Log Sleep",
                subtitle: "+\(EssenceProgression.fullSleepLogXP) XP · Record last night",
                action: onSleep
            )
            
            QuickActionPulseButton(
                icon: canClaimBonus ? "✨" : "✅",
                title: canClaimBonus ? "Claim Energy Bonus" : "Bonus Claimed",
                subtitle: canClaimBonus
                    ? "+\(EssenceProgression.bonusClaimXP) XP · Daily reward"
                    : "Come back tomorrow",
                action: onBonus
            )
            .opacity(canClaimBonus ? 1.0 : 0.5)
            .disabled(!canClaimBonus)
        }
    }
}

// MARK: - Weekly Sleep Chart

struct VitalForgeSleepChart: View {
    
    let data: [SleepChartPoint]
    let targetHours: Double
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            AurumSectionHeader(title: "Sleep This Week")
            
            HStack(alignment: .bottom, spacing: 8) {
                ForEach(data) { point in
                    VStack(spacing: 6) {
                        ZStack(alignment: .bottom) {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.mutedAura)
                                .frame(width: 28, height: 80)
                            
                            RoundedRectangle(cornerRadius: 4)
                                .fill(
                                    point.hours >= targetHours && targetHours > 0
                                        ? LinearGradient(colors: [Color.vitalGreen], startPoint: .leading, endPoint: .trailing)
                                        : AurumGradients.goldShimmer
                                )
                                .frame(
                                    width: 28,
                                    height: max(4, 80 * point.fillRatio)
                                )
                        }
                        .frame(height: 80)
                        
                        Text(point.hours > 0 ? String(format: "%.1f", point.hours) : "—")
                            .font(AurumFont.microGlyph())
                            .foregroundColor(point.hours > 0 ? .liquidGold : .ashVeil)
                        
                        Text(point.dayLabel)
                            .font(AurumFont.microGlyph())
                            .foregroundColor(.ashVeil)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            
            if targetHours > 0 {
                Text("Goal: \(String(format: "%.1f", targetHours))h · Green = goal met")
                    .font(AurumFont.microGlyph())
                    .foregroundColor(.ashVeil)
            }
        }
        .padding(16)
        .aurumCard()
    }
}

// MARK: - Level Progress Card

struct VitalForgeLevelCard: View {
    
    let level: Int
    let tier: EssenceTier
    let progress: Double
    let xpText: String
    
    @State private var appeared = false
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                AurumSectionHeader(title: "Ascension")
                Spacer()
            }
            
            HStack(spacing: 16) {
                // Level circle
                ZStack {
                    Circle()
                        .fill(Color.liquidGold.opacity(0.12))
                        .frame(width: 64, height: 64)
                    
                    Circle()
                        .stroke(Color.liquidGold.opacity(0.3), lineWidth: 2)
                        .frame(width: 64, height: 64)
                    
                    VStack(spacing: 0) {
                        Text(tier.icon)
                            .font(.system(size: 18))
                        
                        Text("\(level)")
                            .font(AurumFont.xpCounter())
                            .foregroundColor(.liquidGold)
                    }
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(tier.rawValue)
                            .font(AurumFont.bodyEssenceBold())
                            .foregroundColor(.softIvory)
                        
                        Spacer()
                        
                        Text(xpText)
                            .font(AurumFont.microGlyph())
                            .foregroundColor(.ashVeil)
                    }
                    
                    EssenceProgressBar(
                        progress: appeared ? progress : 0,
                        height: 10
                    )
                }
            }
        }
        .padding(16)
        .aurumCard()
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                withAnimation(MotionSensitivity.standardSpring) {
                    appeared = true
                }
            }
        }
    }
}

// MARK: - Sleep Log Sheet

struct VitalForgeSleepSheet: View {
    
    @Binding var sleepHours: Double
    @Binding var sleepBedTime: Date
    @Binding var sleepWakeTime: Date
    @Binding var sleepQuality: Int
    let sleepTargetHours: Double
    let onConfirm: () -> Void
    
    @Environment(\.dismiss) private var dismiss
    
    private static let qualityEmojis = ["😴", "😐", "🙂", "😊", "✨"]
    
    var body: some View {
        ZStack {
            Color.midnightCarbon.ignoresSafeArea()
            
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 24) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.ashVeil.opacity(0.3))
                        .frame(width: 40, height: 5)
                        .padding(.top, 12)
                    
                    Text("Log Sleep")
                        .font(AurumFont.headlinePulse())
                        .foregroundColor(.softIvory)
                    
                    Text("🌙")
                        .font(.system(size: 40))
                    
                    // Bed time
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Went to bed")
                            .font(AurumFont.captionGlyph())
                            .foregroundColor(.ashVeil)
                        
                        DatePicker("", selection: $sleepBedTime, displayedComponents: .hourAndMinute)
                            .datePickerStyle(.compact)
                            .labelsHidden()
                            .colorScheme(.dark)
                            .accentColor(.liquidGold)
                    }
                    .padding(14)
                    .aurumCard()
                    
                    // Wake time
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Woke up")
                            .font(AurumFont.captionGlyph())
                            .foregroundColor(.ashVeil)
                        
                        DatePicker("", selection: $sleepWakeTime, displayedComponents: .hourAndMinute)
                            .datePickerStyle(.compact)
                            .labelsHidden()
                            .colorScheme(.dark)
                            .accentColor(.liquidGold)
                    }
                    .padding(14)
                    .aurumCard()
                    
                    // Duration (auto-calculated)
                    HStack {
                        Text("Duration")
                            .font(AurumFont.bodyEssence())
                            .foregroundColor(.ashVeil)
                        
                        Spacer()
                        
                        Text(sleepDurationText)
                            .font(AurumFont.statValue())
                            .foregroundColor(.liquidGold)
                    }
                    .padding(14)
                    .aurumCard()
                    
                    // Sleep goal indicator
                    if sleepTargetHours > 0 {
                        HStack {
                            Text("Your goal: \(String(format: "%.1f", sleepTargetHours))h")
                                .font(AurumFont.captionGlyph())
                                .foregroundColor(.ashVeil)
                            
                            Spacer()
                            
                            Text(sleepGoalStatus)
                                .font(AurumFont.microGlyph())
                                .foregroundColor(sleepGoalMet ? .vitalGreen : .cautiousAmber)
                        }
                        .padding(12)
                        .background(Color.mutedAura.opacity(0.3))
                        .cornerRadius(12)
                    }
                    
                    // Quality
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Sleep quality")
                            .font(AurumFont.captionGlyph())
                            .foregroundColor(.ashVeil)
                        
                        HStack(spacing: 12) {
                            ForEach(1...5, id: \.self) { star in
                                Button {
                                    sleepQuality = star
                                } label: {
                                    Text(Self.qualityEmojis[star - 1])
                                        .font(.system(size: 32))
                                        .opacity(sleepQuality >= star ? 1 : 0.4)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(14)
                    .aurumCard()
                    
                    Spacer(minLength: 20)
                    
                    Button("Save & Earn +\(EssenceProgression.fullSleepLogXP) XP") {
                        onConfirm()
                        dismiss()
                    }
                    .buttonStyle(AurumGoldButtonStyle())
                    
                    Button("Cancel") { dismiss() }
                        .font(AurumFont.bodyEssence())
                        .foregroundColor(.ashVeil)
                        .padding(.bottom, 24)
                }
                .padding(.horizontal, 24)
            }
        }
    }
    
    private var sleepDurationText: String {
        let hours = calculatedSleepHours
        if hours.truncatingRemainder(dividingBy: 1) == 0 {
            return "\(Int(hours))h"
        }
        return String(format: "%.1fh", hours)
    }
    
    private var calculatedSleepHours: Double {
        var bed = sleepBedTime
        var wake = sleepWakeTime
        if wake < bed {
            wake = Calendar.current.date(byAdding: .day, value: 1, to: wake) ?? wake
        }
        let interval = wake.timeIntervalSince(bed)
        return max(0, min(14, interval / 3600.0))
    }
    
    private var sleepGoalMet: Bool {
        calculatedSleepHours >= sleepTargetHours
    }
    
    private var sleepGoalStatus: String {
        if sleepGoalMet {
            return "Goal met ✓"
        }
        let diff = sleepTargetHours - calculatedSleepHours
        return String(format: "%.1fh to goal", diff)
    }
}

// MARK: - Focus Ritual Sheet (Timer)

struct VitalForgeFocusSheet: View {
    
    let onComplete: (Int) -> Void
    
    @StateObject private var focusTimer = AurumFocusTimer()
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            Color.midnightCarbon.ignoresSafeArea()
            
            VStack(spacing: 24) {
                RoundedRectangle(cornerRadius: 3)
                    .fill(Color.ashVeil.opacity(0.3))
                    .frame(width: 40, height: 5)
                    .padding(.top, 12)
                
                switch focusTimer.phase {
                case .idle:
                    focusSetupView
                case .running(let rem, let tot, let paused), .breakTime(let rem, let tot, let paused):
                    focusCountdownView(remaining: rem, total: tot, isPaused: paused, isBreak: focusTimer.phase.isBreak)
                case .completed(let minutes):
                    focusCompletedView(minutes: minutes)
                }
                
                Spacer()
            }
            .padding(.horizontal, 24)
        }
    }
    
    // MARK: - Setup View
    
    private var focusSetupView: some View {
        VStack(spacing: 24) {
            Text("Focus Ritual")
                .font(AurumFont.headlinePulse())
                .foregroundColor(.softIvory)
            
            Text("Choose duration · XP awarded on completion")
                .font(AurumFont.captionGlyph())
                .foregroundColor(.ashVeil)
            
            // Duration picker
            VStack(alignment: .leading, spacing: 10) {
                Text("Duration")
                    .font(AurumFont.captionGlyph())
                    .foregroundColor(.ashVeil)
                
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(AurumFocusTimer.durationOptions, id: \.self) { mins in
                            Button {
                                focusTimer.selectedDurationMinutes = mins
                            } label: {
                                Text("\(mins)m")
                                    .font(AurumFont.bodyEssenceBold())
                                    .foregroundColor(
                                        focusTimer.selectedDurationMinutes == mins
                                            ? .obsidianDepth : .softIvory
                                    )
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 12)
                                    .background(
                                        focusTimer.selectedDurationMinutes == mins
                                            ? AurumGradients.goldShimmer
                                            : LinearGradient(
                                                colors: [Color.mutedAura.opacity(0.5)],
                                                startPoint: .top,
                                                endPoint: .bottom
                                            )
                                    )
                                    .cornerRadius(12)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            
            // Pomodoro toggle
            Button {
                focusTimer.isPomodoroMode.toggle()
            } label: {
                HStack {
                    Text("🍅")
                        .font(.system(size: 24))
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Pomodoro Mode")
                            .font(AurumFont.bodyEssenceBold())
                            .foregroundColor(.softIvory)
                        
                        Text("25 min focus + 5 min break")
                            .font(AurumFont.microGlyph())
                            .foregroundColor(.ashVeil)
                    }
                    
                    Spacer()
                    
                    Image(systemName: focusTimer.isPomodoroMode ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 24))
                        .foregroundColor(focusTimer.isPomodoroMode ? .liquidGold : .ashVeil)
                }
                .padding(16)
                .aurumCard()
            }
            .buttonStyle(.plain)
            
            Text("+\(focusTimer.isPomodoroMode ? EssenceProgression.ritualXP : EssenceProgression.ritualXP) XP on completion")
                .font(AurumFont.xpCounter())
                .foregroundColor(.liquidGold)
            
            Button("Start Focus") {
                focusTimer.start()
            }
            .buttonStyle(AurumGoldButtonStyle())
            
            Button("Cancel") { dismiss() }
                .font(AurumFont.bodyEssence())
                .foregroundColor(.ashVeil)
        }
    }
    
    // MARK: - Countdown View
    
    private func focusCountdownView(remaining: Int, total: Int, isPaused: Bool, isBreak: Bool) -> some View {
        VStack(spacing: 24) {
            Text(isBreak ? "Break Time" : "Focus")
                .font(AurumFont.headlinePulse())
                .foregroundColor(.softIvory)
            
            ZStack {
                // Track
                Circle()
                    .stroke(Color.mutedAura, lineWidth: 10)
                    .frame(width: 200, height: 200)
                
                // Progress ring
                Circle()
                    .trim(from: 0, to: total > 0 ? CGFloat(remaining) / CGFloat(total) : 0)
                    .stroke(
                        isBreak ? LinearGradient(colors: [Color.vitalGreen], startPoint: .leading, endPoint: .trailing) : AurumGradients.goldShimmer,
                        style: StrokeStyle(lineWidth: 10, lineCap: .round)
                    )
                    .frame(width: 200, height: 200)
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 1), value: remaining)
                
                VStack(spacing: 4) {
                    Text(formatTime(remaining))
                        .font(.system(size: 44, weight: .bold, design: .monospaced))
                        .foregroundColor(.softIvory)
                    
                    Text(isPaused ? "Paused" : (isBreak ? "Relax" : "Stay focused"))
                        .font(AurumFont.captionGlyph())
                        .foregroundColor(.ashVeil)
                }
            }
            
            HStack(spacing: 16) {
                if isPaused {
                    Button("Resume") {
                        focusTimer.resume()
                    }
                    .buttonStyle(AurumGoldButtonStyle())
                } else {
                    Button("Pause") {
                        focusTimer.pause()
                    }
                    .buttonStyle(AurumGhostButtonStyle())
                }
                
                Button("Stop") {
                    focusTimer.stop()
                    dismiss()
                }
                .font(AurumFont.bodyEssence())
                .foregroundColor(.ashVeil)
            }
        }
    }
    
    // MARK: - Completed View
    
    private func focusCompletedView(minutes: Int) -> some View {
        VStack(spacing: 24) {
            Text("✨")
                .font(.system(size: 64))
            
            Text("Focus Complete!")
                .font(AurumFont.headlinePulse())
                .foregroundColor(.softIvory)
            
            Text("+\(EssenceProgression.ritualXP) XP earned")
                .font(AurumFont.xpCounter())
                .foregroundColor(.liquidGold)
            
            Button("Done") {
                onComplete(minutes)
                dismiss()
            }
            .buttonStyle(AurumGoldButtonStyle())
        }
    }
    
    private func formatTime(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%d:%02d", m, s)
    }
}

// MARK: - Phase Helper

extension FocusTimerPhase {
    var isBreak: Bool {
        if case .breakTime = self { return true }
        return false
    }
}

// MARK: - Bonus Toast

struct VitalForgeBonusToast: View {
    
    var body: some View {
        VStack {
            HStack(spacing: 12) {
                Text("✨")
                    .font(.system(size: 24))
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Energy Bonus Claimed!")
                        .font(AurumFont.bodyEssenceBold())
                        .foregroundColor(.softIvory)
                    
                    Text("+\(EssenceProgression.bonusClaimXP) XP added")
                        .font(AurumFont.captionGlyph())
                        .foregroundColor(.liquidGold)
                }
                
                Spacer()
            }
            .padding(16)
            .background(Color.mutedAura)
            .cornerRadius(14)
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(Color.liquidGold.opacity(0.3), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.4), radius: 20, y: 8)
            .padding(.horizontal, 20)
            .padding(.top, 60)
            
            Spacer()
        }
    }
}

// MARK: - Preview

struct VitalForgeView_Previews: PreviewProvider {
    static var previews: some View {
        VitalForgeView()
    }
}
