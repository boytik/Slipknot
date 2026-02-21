import SwiftUI

// MARK: - Sanctum Main Screen

struct ObsidianSanctumView: View {
    
    @StateObject private var viewModel = ObsidianSanctumViewModel()
    
    var body: some View {
        ZStack {
            AurumAtmosphereView()
            
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 20) {
                    // Header
                    SanctumHeader(alias: viewModel.displayAlias)
                        .padding(.top, 8)
                    
                    // Avatar Card
                    SanctumAvatarCard(
                        emoji: viewModel.avatarEmoji,
                        frame: viewModel.auraFrame,
                        glowColor: viewModel.currentGlowColor,
                        level: viewModel.currentLevel,
                        tier: viewModel.essenceTier,
                        alias: viewModel.displayAlias,
                        memberSince: viewModel.memberSinceDisplay,
                        onCustomize: { viewModel.tapCustomizeAvatar() },
                        onEditAlias: { viewModel.tapEditAlias() }
                    )
                    
                    // Weekly Stats
                    AurumSectionHeader(title: "Energy Statistics")
                    
                    SanctumStatsGrid(
                        weeklyXP: viewModel.weeklyXP,
                        streak: viewModel.currentStreak,
                        bestStreak: viewModel.longestStreak,
                        avgSleep: viewModel.avgSleepDisplay,
                        focusTime: viewModel.focusDisplay,
                        rituals: viewModel.weeklyRituals,
                        totalXP: viewModel.totalXPEarned
                    )
                    
                    // Actions
                    AurumSectionHeader(title: "Sanctum Actions")
                    
                    SanctumActionList(
                        onShare: { viewModel.tapShareCard() },
                        onSettings: { viewModel.tapSettings() },
                        onDataVault: { viewModel.tapDataVault() }
                    )
                    
                    Spacer(minLength: 100)
                }
                .padding(.horizontal, 20)
            }
            .scrollDismissesKeyboard(.interactively)
            
            // Export success toast
            if viewModel.showExportSuccess {
                SanctumToast(
                    icon: "📦",
                    title: "Export Successful",
                    message: "Vault data saved to file"
                )
                .transition(.move(edge: .top).combined(with: .opacity))
                .zIndex(10)
            }
        }
        .onAppear {
            viewModel.onScreenAppear()
        }
        // Avatar Builder Sheet
        .sheet(isPresented: $viewModel.showAvatarBuilder) {
            SanctumAvatarBuilderSheet(
                selectedEmoji: $viewModel.builderEmoji,
                selectedFrame: $viewModel.builderFrame,
                selectedGlow: $viewModel.builderGlow,
                glowColor: viewModel.glowColor,
                onConfirm: viewModel.confirmAvatarChanges
            )
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
        }
        // Share Card Sheet
        .sheet(isPresented: $viewModel.showShareCard) {
            SanctumShareCardSheet(data: viewModel.shareCardData)
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
        // Settings Sheet
        .sheet(isPresented: $viewModel.showSettings) {
            SanctumSettingsSheet(
                notificationSettings: $viewModel.notificationSettings,
                onSave: viewModel.saveNotificationSettings
            )
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
        }
        // Data Vault Sheet
        .sheet(isPresented: $viewModel.showDataVault) {
            SanctumDataVaultSheet(
                vaultSize: viewModel.vaultSizeDisplay,
                onExport: viewModel.tapExportData,
                onImport: viewModel.tapImportData,
                onReset: viewModel.tapResetVault
            )
            .presentationDetents([.medium])
            .presentationDragIndicator(.visible)
        }
        // Alias Editor Alert
        .alert("Edit Name", isPresented: $viewModel.showAliasEditor) {
            TextField("Your name", text: $viewModel.aliasInput)
            Button("Save") { viewModel.confirmAliasChange() }
                .disabled(!viewModel.isAliasValid)
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Choose a display name for your profile")
        }
        // Reset Confirmation
        .alert("Reset All Data?", isPresented: $viewModel.showResetConfirm) {
            Button("Reset Everything", role: .destructive) {
                viewModel.confirmReset()
            }
            Button("Cancel", role: .cancel) {
                viewModel.cancelReset()
            }
        } message: {
            Text("This will permanently erase all progress, rituals, and stats. This action cannot be undone.")
        }
    }
}

// MARK: - Header

struct SanctumHeader: View {
    
    let alias: String
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Sanctum")
                    .font(AurumFont.displayLarge())
                    .foregroundColor(.softIvory)
                
                Text("Your personal vault")
                    .font(AurumFont.captionGlyph())
                    .foregroundColor(.ashVeil)
            }
            Spacer()
        }
    }
}

// MARK: - Avatar Card

struct SanctumAvatarCard: View {
    
    let emoji: String
    let frame: AuraFrameGlyph
    let glowColor: Color
    let level: Int
    let tier: EssenceTier
    let alias: String
    let memberSince: String
    let onCustomize: () -> Void
    let onEditAlias: () -> Void
    
    @State private var glowPulse: Bool = false
    
    var body: some View {
        VStack(spacing: 16) {
            // Avatar with frame shape
            ZStack {
                // Outer glow
                AuraFrameShape(frame: frame)
                    .fill(glowColor.opacity(glowPulse ? 0.25 : 0.1))
                    .frame(width: 120, height: 120)
                    .blur(radius: 16)
                
                // Frame ring
                AuraFrameShape(frame: frame)
                    .stroke(glowColor.opacity(0.6), lineWidth: 3)
                    .frame(width: 96, height: 96)
                
                // Inner fill
                AuraFrameShape(frame: frame)
                    .fill(Color.mutedAura.opacity(0.6))
                    .frame(width: 88, height: 88)
                
                // Emoji
                Text(emoji)
                    .font(.system(size: 44))
            }
            .onAppear {
                guard !MotionSensitivity.prefersReducedMotion else { return }
                withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) {
                    glowPulse = true
                }
            }
            
            // Name + Level
            VStack(spacing: 6) {
                Button(action: onEditAlias) {
                    HStack(spacing: 6) {
                        Text(alias)
                            .font(AurumFont.headlinePulse())
                            .foregroundColor(.softIvory)
                        
                        Image(systemName: "pencil.circle.fill")
                            .font(.system(size: 14))
                            .foregroundColor(.ashVeil)
                    }
                }
                
                EssenceLevelBadge(level: level, tier: tier)
                
                Text("Member since \(memberSince)")
                    .font(AurumFont.microGlyph())
                    .foregroundColor(.ashVeil)
                    .padding(.top, 2)
            }
            
            // Customize button
            Button("Customize Avatar", action: onCustomize)
                .buttonStyle(AurumGhostButtonStyle())
        }
        .padding(24)
        .aurumCard()
    }
}

// MARK: - Stats Grid

struct SanctumStatsGrid: View {
    
    let weeklyXP: Int
    let streak: Int
    let bestStreak: Int
    let avgSleep: String
    let focusTime: String
    let rituals: Int
    let totalXP: Int
    
    let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]
    
    var body: some View {
        VStack(spacing: 12) {
            // Top row
            LazyVGrid(columns: columns, spacing: 12) {
                EssenceStatTile(
                    icon: "⚡",
                    label: "Weekly XP",
                    value: "\(weeklyXP)",
                    accentColor: .liquidGold
                )
                
                EssenceStatTile(
                    icon: "🔥",
                    label: "Streak",
                    value: "\(streak)d",
                    accentColor: .emberGold
                )
                
                EssenceStatTile(
                    icon: "🏆",
                    label: "Best Streak",
                    value: "\(bestStreak)d",
                    accentColor: .dawnAmber
                )
            }
            
            // Bottom row
            LazyVGrid(columns: columns, spacing: 12) {
                EssenceStatTile(
                    icon: "🌙",
                    label: "Avg Sleep",
                    value: avgSleep,
                    accentColor: .softIvory
                )
                
                EssenceStatTile(
                    icon: "🧘",
                    label: "Focus",
                    value: focusTime,
                    accentColor: .liquidGold
                )
                
                EssenceStatTile(
                    icon: "✦",
                    label: "Rituals",
                    value: "\(rituals)",
                    accentColor: .vitalGreen
                )
            }
            
            // Total XP banner
            HStack {
                Text("Total Energy Earned")
                    .font(AurumFont.captionGlyph())
                    .foregroundColor(.ashVeil)
                
                Spacer()
                
                Text("\(totalXP) XP")
                    .font(AurumFont.xpCounter())
                    .foregroundColor(.liquidGold)
            }
            .padding(14)
            .aurumCard()
        }
    }
}

// MARK: - Action List

struct SanctumActionList: View {
    
    let onShare: () -> Void
    let onSettings: () -> Void
    let onDataVault: () -> Void
    
    var body: some View {
        VStack(spacing: 10) {
            QuickActionPulseButton(
                icon: "📤",
                title: "Share Energy Card",
                subtitle: "Generate a golden stat card",
                action: onShare
            )
            
            QuickActionPulseButton(
                icon: "🔔",
                title: "Notifications",
                subtitle: "Reminders for rituals and sleep",
                action: onSettings
            )
            
            QuickActionPulseButton(
                icon: "🗄️",
                title: "Data Vault",
                subtitle: "Export, import, or reset data",
                action: onDataVault
            )
        }
    }
}

// MARK: - Settings Sheet

struct SanctumSettingsSheet: View {
    
    @Binding var notificationSettings: AurumNotificationSettings
    let onSave: () -> Void
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            Color.midnightCarbon.ignoresSafeArea()
            
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 24) {
                    Text("Notifications")
                        .font(AurumFont.headlinePulse())
                        .foregroundColor(.softIvory)
                        .padding(.top, 20)
                    
                    Text("Stay on track with gentle reminders")
                        .font(AurumFont.captionGlyph())
                        .foregroundColor(.ashVeil)
                    
                    // Morning reminder
                    SanctumNotificationToggle(
                        title: "Morning Reminder",
                        subtitle: "Start your day",
                        isOn: $notificationSettings.morningReminderEnabled,
                        hour: $notificationSettings.morningReminderHour,
                        minute: $notificationSettings.morningReminderMinute
                    )
                    
                    // Evening sleep reminder
                    SanctumNotificationToggle(
                        title: "Log Sleep Reminder",
                        subtitle: "Record your sleep",
                        isOn: $notificationSettings.eveningSleepReminderEnabled,
                        hour: $notificationSettings.eveningReminderHour,
                        minute: $notificationSettings.eveningReminderMinute
                    )
                    
                    // Streak warning
                    SanctumNotificationToggle(
                        title: "Streak Warning",
                        subtitle: "Don't lose your streak!",
                        isOn: $notificationSettings.streakWarningEnabled,
                        hour: $notificationSettings.streakWarningHour,
                        minute: $notificationSettings.streakWarningMinute
                    )
                    
                    Spacer(minLength: 40)
                    
                    Button("Save") {
                        onSave()
                        dismiss()
                    }
                    .buttonStyle(AurumGoldButtonStyle())
                    
                    Button("Cancel") { dismiss() }
                        .font(AurumFont.bodyEssence())
                        .foregroundColor(.ashVeil)
                        .padding(.bottom, 32)
                }
                .padding(.horizontal, 24)
            }
        }
    }
}

// MARK: - Notification Toggle Row

struct SanctumNotificationToggle: View {
    
    let title: String
    let subtitle: String
    @Binding var isOn: Bool
    @Binding var hour: Int
    @Binding var minute: Int
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(AurumFont.bodyEssenceBold())
                        .foregroundColor(.softIvory)
                    
                    Text(subtitle)
                        .font(AurumFont.microGlyph())
                        .foregroundColor(.ashVeil)
                }
                
                Spacer()
                
                Toggle("", isOn: $isOn)
                    .labelsHidden()
                    .tint(.liquidGold)
            }
            
            if isOn {
                HStack(spacing: 12) {
                    Picker("Hour", selection: $hour) {
                        ForEach(0..<24, id: \.self) { h in
                            Text("\(h):00").tag(h)
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(.liquidGold)
                    
                    Picker("Minute", selection: $minute) {
                        ForEach([0, 15, 30, 45], id: \.self) { m in
                            Text(String(format: ":%02d", m)).tag(m)
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(.liquidGold)
                }
            }
        }
        .padding(16)
        .aurumCard()
    }
}

// MARK: - Avatar Builder Sheet

struct SanctumAvatarBuilderSheet: View {
    
    @Binding var selectedEmoji: String
    @Binding var selectedFrame: AuraFrameGlyph
    @Binding var selectedGlow: AuraGlowTint
    
    let glowColor: (AuraGlowTint) -> Color
    let onConfirm: () -> Void
    
    @Environment(\.dismiss) private var dismiss
    
    private let emojiGrid = [
        "🧘", "🔥", "⚡", "💎", "🌊", "🌙",
        "☀️", "🦁", "🐉", "🏔️", "🌿", "👑",
        "🦅", "🐺", "🌸", "💫", "🪷", "🧿"
    ]
    
    var body: some View {
        ZStack {
            Color.midnightCarbon.ignoresSafeArea()
            
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 24) {
                    Text("Aura Avatar")
                        .font(AurumFont.headlinePulse())
                        .foregroundColor(.softIvory)
                        .padding(.top, 20)
                    
                    // Preview
                    ZStack {
                        AuraFrameShape(frame: selectedFrame)
                            .fill(glowColor(selectedGlow).opacity(0.15))
                            .frame(width: 120, height: 120)
                            .blur(radius: 16)
                        
                        AuraFrameShape(frame: selectedFrame)
                            .stroke(glowColor(selectedGlow).opacity(0.6), lineWidth: 3)
                            .frame(width: 96, height: 96)
                        
                        AuraFrameShape(frame: selectedFrame)
                            .fill(Color.mutedAura.opacity(0.6))
                            .frame(width: 88, height: 88)
                        
                        Text(selectedEmoji)
                            .font(.system(size: 44))
                    }
                    .padding(.vertical, 8)
                    
                    // Emoji Selection
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Emoji Base")
                            .font(AurumFont.captionGlyph())
                            .foregroundColor(.ashVeil)
                        
                        LazyVGrid(
                            columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 6),
                            spacing: 10
                        ) {
                            ForEach(emojiGrid, id: \.self) { emoji in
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
                                                        ? Color.liquidGold : Color.clear,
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
                    
                    // Frame Selection
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Aura Frame")
                            .font(AurumFont.captionGlyph())
                            .foregroundColor(.ashVeil)
                        
                        HStack(spacing: 10) {
                            ForEach(AuraFrameGlyph.allCases) { frame in
                                Button {
                                    selectedFrame = frame
                                } label: {
                                    VStack(spacing: 6) {
                                        Image(systemName: frame.systemIcon)
                                            .font(.system(size: 22))
                                            .foregroundColor(
                                                selectedFrame == frame
                                                    ? .liquidGold : .ashVeil
                                            )
                                        
                                        Text(frame.displayLabel)
                                            .font(AurumFont.microGlyph())
                                            .foregroundColor(
                                                selectedFrame == frame
                                                    ? .liquidGold : .ashVeil
                                            )
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(
                                        selectedFrame == frame
                                            ? Color.liquidGold.opacity(0.12)
                                            : Color.mutedAura.opacity(0.5)
                                    )
                                    .cornerRadius(10)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 10)
                                            .stroke(
                                                selectedFrame == frame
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
                    
                    // Glow Color Selection
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Aura Glow")
                            .font(AurumFont.captionGlyph())
                            .foregroundColor(.ashVeil)
                        
                        HStack(spacing: 10) {
                            ForEach(AuraGlowTint.allCases) { tint in
                                Button {
                                    selectedGlow = tint
                                } label: {
                                    VStack(spacing: 6) {
                                        Circle()
                                            .fill(glowColor(tint))
                                            .frame(width: 28, height: 28)
                                            .overlay(
                                                Circle()
                                                    .stroke(
                                                        Color.white.opacity(
                                                            selectedGlow == tint ? 0.8 : 0
                                                        ),
                                                        lineWidth: 2
                                                    )
                                            )
                                        
                                        Text(tint.rawValue)
                                            .font(AurumFont.microGlyph())
                                            .foregroundColor(
                                                selectedGlow == tint
                                                    ? .softIvory : .ashVeil
                                            )
                                    }
                                    .frame(maxWidth: .infinity)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(16)
                    .aurumCard()
                    
                    // Confirm
                    Button("Save Avatar") {
                        onConfirm()
                        dismiss()
                    }
                    .buttonStyle(AurumGoldButtonStyle())
                    .padding(.top, 8)
                    
                    Button("Cancel") { dismiss() }
                        .font(AurumFont.bodyEssence())
                        .foregroundColor(.ashVeil)
                        .padding(.bottom, 32)
                }
                .padding(.horizontal, 24)
            }
        }
    }
}

// MARK: - Share Card Sheet

struct SanctumShareCardSheet: View {
    
    let data: EnergyShareCardData
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            Color.midnightCarbon.ignoresSafeArea()
            
            VStack(spacing: 24) {
                Text("Energy Card")
                    .font(AurumFont.headlinePulse())
                    .foregroundColor(.softIvory)
                    .padding(.top, 20)
                
                // Card Preview
                SanctumGoldenCard(data: data)
                    .padding(.horizontal, 16)
                
                Text("Share your progress with friends")
                    .font(AurumFont.captionGlyph())
                    .foregroundColor(.ashVeil)
                
                HStack(spacing: 12) {
                    Button {
                        shareCardImage()
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "square.and.arrow.up")
                            Text("Share")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(AurumGoldButtonStyle())
                    
                    Button("Done") { dismiss() }
                        .buttonStyle(AurumGhostButtonStyle())
                }
                .padding(.horizontal, 16)
                
                Spacer()
            }
            .padding(.horizontal, 24)
        }
    }
    
    private func shareCardImage() {
        let cardView = SanctumGoldenCard(data: data)
            .frame(width: 340, height: 240)
        
        let renderer = ImageRenderer(content: cardView)
        renderer.scale = UIScreen.main.scale
        
        guard let image = renderer.uiImage else { return }
        
        guard let windowScene = UIApplication.shared.connectedScenes
            .first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene,
              let rootVC = windowScene.windows.first?.rootViewController else {
            return
        }
        
        var topVC = rootVC
        while let presented = topVC.presentedViewController {
            topVC = presented
        }
        
        let activityVC = UIActivityViewController(
            activityItems: [image],
            applicationActivities: nil
        )
        
        if let popover = activityVC.popoverPresentationController {
            popover.sourceView = topVC.view
            popover.sourceRect = CGRect(x: topVC.view.bounds.midX, y: topVC.view.bounds.midY, width: 0, height: 0)
            popover.permittedArrowDirections = []
        }
        
        topVC.present(activityVC, animated: true)
    }
}

// MARK: - Golden Stat Card

struct SanctumGoldenCard: View {
    
    let data: EnergyShareCardData
    
    var body: some View {
        VStack(spacing: 16) {
            // Top: avatar + name
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(Color.liquidGold.opacity(0.2))
                        .frame(width: 56, height: 56)
                    
                    Text(data.emoji)
                        .font(.system(size: 28))
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(data.alias)
                        .font(AurumFont.headlinePulse())
                        .foregroundColor(.softIvory)
                    
                    Text("\(data.tier.icon) Level \(data.level) · \(data.tier.rawValue)")
                        .font(AurumFont.captionGlyph())
                        .foregroundColor(.liquidGold)
                }
                
                Spacer()
            }
            
            // Divider
            Rectangle()
                .fill(Color.liquidGold.opacity(0.3))
                .frame(height: 1)
            
            // Stats grid
            HStack(spacing: 0) {
                ShareCardStat(label: "Streak", value: "\(data.streak)d", icon: "🔥")
                ShareCardStat(label: "Weekly XP", value: "\(data.weeklyXP)", icon: "⚡")
                ShareCardStat(label: "Rituals", value: "\(data.ritualsCount)", icon: "✦")
            }
            
            // Bottom branding
            HStack {
                Text("AurumPulse")
                    .font(AurumFont.microGlyph())
                    .foregroundColor(.liquidGold.opacity(0.6))
                
                Spacer()
                
                Text("✦ Wellness Energy Engine")
                    .font(AurumFont.microGlyph())
                    .foregroundColor(.ashVeil.opacity(0.6))
            }
        }
        .padding(20)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.obsidianDepth)
                
                RoundedRectangle(cornerRadius: 20)
                    .fill(AurumGradients.cardGlow)
                
                // Gold border
                RoundedRectangle(cornerRadius: 20)
                    .stroke(
                        AurumGradients.goldShimmer,
                        lineWidth: 2
                    )
            }
        )
        .shadow(color: Color.liquidGold.opacity(0.15), radius: 20, y: 8)
    }
}

struct ShareCardStat: View {
    let label: String
    let value: String
    let icon: String
    
    var body: some View {
        VStack(spacing: 6) {
            Text(icon)
                .font(.system(size: 18))
            
            Text(value)
                .font(AurumFont.xpCounter())
                .foregroundColor(.liquidGold)
            
            Text(label)
                .font(AurumFont.microGlyph())
                .foregroundColor(.ashVeil)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Data Vault Sheet

struct SanctumDataVaultSheet: View {
    
    let vaultSize: String
    let onExport: () -> Void
    let onImport: () -> Void
    let onReset: () -> Void
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            Color.midnightCarbon.ignoresSafeArea()
            
            VStack(spacing: 20) {
                Text("Data Vault")
                    .font(AurumFont.headlinePulse())
                    .foregroundColor(.softIvory)
                    .padding(.top, 20)
                
                // Vault info
                HStack {
                    Text("Vault Size")
                        .font(AurumFont.bodyEssence())
                        .foregroundColor(.ashVeil)
                    
                    Spacer()
                    
                    Text(vaultSize)
                        .font(AurumFont.bodyEssenceBold())
                        .foregroundColor(.softIvory)
                }
                .padding(14)
                .aurumCard()
                
                // Export
                Button(action: {
                    onExport()
                    dismiss()
                }) {
                    HStack {
                        Image(systemName: "square.and.arrow.up")
                        Text("Export JSON")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(AurumGoldButtonStyle())
                
                // Import
                Button(action: {
                    onImport()
                }) {
                    HStack {
                        Image(systemName: "square.and.arrow.down")
                        Text("Restore from File")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(AurumGhostButtonStyle())
                
                Spacer()
                
                // Reset
                Button(action: {
                    dismiss()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        onReset()
                    }
                }) {
                    HStack {
                        Image(systemName: "trash")
                        Text("Reset All Progress")
                    }
                    .font(AurumFont.bodyEssenceBold())
                    .foregroundColor(.pulseRed)
                }
                .padding(.bottom, 32)
            }
            .padding(.horizontal, 24)
        }
    }
}

// MARK: - Toast

struct SanctumToast: View {
    
    let icon: String
    let title: String
    let message: String
    
    var body: some View {
        VStack {
            HStack(spacing: 12) {
                Text(icon)
                    .font(.system(size: 24))
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(AurumFont.bodyEssenceBold())
                        .foregroundColor(.softIvory)
                    
                    Text(message)
                        .font(AurumFont.captionGlyph())
                        .foregroundColor(.ashVeil)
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

struct ObsidianSanctumView_Previews: PreviewProvider {
    static var previews: some View {
        ObsidianSanctumView()
    }
}
