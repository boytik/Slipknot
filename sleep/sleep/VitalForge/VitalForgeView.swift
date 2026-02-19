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
                displayText: viewModel.sleepDisplayText,
                onAdjust: viewModel.adjustSleep,
                onConfirm: viewModel.confirmSleepLog
            )
            .presentationDetents([.medium])
            .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $viewModel.showFocusSheet) {
            VitalForgeFocusSheet(
                onConfirm: viewModel.confirmFocusRitual
            )
            .presentationDetents([.medium])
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
    let displayText: String
    let onAdjust: (Double) -> Void
    let onConfirm: () -> Void
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            Color.midnightCarbon.ignoresSafeArea()
            
            VStack(spacing: 28) {
                // Handle area
                RoundedRectangle(cornerRadius: 3)
                    .fill(Color.ashVeil.opacity(0.3))
                    .frame(width: 40, height: 5)
                    .padding(.top, 12)
                
                Text("Log Sleep")
                    .font(AurumFont.headlinePulse())
                    .foregroundColor(.softIvory)
                
                Text("🌙")
                    .font(.system(size: 48))
                
                // Hours display
                HStack(spacing: 24) {
                    Button {
                        onAdjust(-0.5)
                    } label: {
                        Image(systemName: "minus.circle.fill")
                            .font(.system(size: 36))
                            .foregroundColor(.liquidGold)
                    }
                    
                    Text(displayText)
                        .font(AurumFont.statValue())
                        .foregroundColor(.softIvory)
                        .frame(minWidth: 90, alignment: .center)
                    
                    Button {
                        onAdjust(0.5)
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 36))
                            .foregroundColor(.liquidGold)
                    }
                }
                
                Text("hours of rest")
                    .font(AurumFont.captionGlyph())
                    .foregroundColor(.ashVeil)
                
                Spacer()
                
                // Confirm
                Button("Save & Earn +\(EssenceProgression.fullSleepLogXP) XP") {
                    onConfirm()
                    dismiss()
                }
                .buttonStyle(AurumGoldButtonStyle())
                
                // Cancel
                Button("Cancel") {
                    dismiss()
                }
                .font(AurumFont.bodyEssence())
                .foregroundColor(.ashVeil)
                .padding(.bottom, 16)
            }
            .padding(.horizontal, 24)
        }
    }
}

// MARK: - Focus Ritual Sheet

struct VitalForgeFocusSheet: View {
    
    let onConfirm: () -> Void
    
    @Environment(\.dismiss) private var dismiss
    @State private var breatheScale: CGFloat = 0.8
    
    var body: some View {
        ZStack {
            Color.midnightCarbon.ignoresSafeArea()
            
            VStack(spacing: 28) {
                RoundedRectangle(cornerRadius: 3)
                    .fill(Color.ashVeil.opacity(0.3))
                    .frame(width: 40, height: 5)
                    .padding(.top, 12)
                
                Text("Focus Ritual")
                    .font(AurumFont.headlinePulse())
                    .foregroundColor(.softIvory)
                
                // Breathing circle
                ZStack {
                    Circle()
                        .fill(Color.liquidGold.opacity(0.08))
                        .frame(width: 120, height: 120)
                        .scaleEffect(breatheScale)
                    
                    Circle()
                        .stroke(Color.liquidGold.opacity(0.3), lineWidth: 2)
                        .frame(width: 120, height: 120)
                        .scaleEffect(breatheScale)
                    
                    Text("🧘")
                        .font(.system(size: 44))
                }
                .onAppear {
                    guard !MotionSensitivity.prefersReducedMotion else { return }
                    withAnimation(
                        .easeInOut(duration: 3.0)
                        .repeatForever(autoreverses: true)
                    ) {
                        breatheScale = 1.15
                    }
                }
                
                VStack(spacing: 8) {
                    Text("Take a moment to center yourself")
                        .font(AurumFont.bodyEssence())
                        .foregroundColor(.ashVeil)
                    
                    Text("+\(EssenceProgression.ritualXP) XP")
                        .font(AurumFont.xpCounter())
                        .foregroundColor(.liquidGold)
                }
                
                Spacer()
                
                Button("Complete Ritual") {
                    onConfirm()
                    dismiss()
                }
                .buttonStyle(AurumGoldButtonStyle())
                
                Button("Not Now") {
                    dismiss()
                }
                .font(AurumFont.bodyEssence())
                .foregroundColor(.ashVeil)
                .padding(.bottom, 16)
            }
            .padding(.horizontal, 24)
        }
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
