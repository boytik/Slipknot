import SwiftUI

// MARK: - Rituals Main Screen

struct AurumRitualChamberView: View {
    
    @StateObject private var viewModel = AurumRitualChamberViewModel()
    
    var body: some View {
        ZStack {
            AurumAtmosphereView()
            
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 20) {
                    // Header
                    RitualChamberHeader(
                        summary: viewModel.summaryText,
                        onCreate: { viewModel.tapCreateRitual() }
                    )
                    .padding(.top, 8)
                    
                    // Weekly Timeline
                    if !viewModel.weeklyTimeline.isEmpty {
                        RitualWeeklyTimeline(
                            points: viewModel.weeklyTimeline
                        )
                    }
                    
                    // Ritual Grid
                    if viewModel.hasRituals {
                        AurumSectionHeader(
                            title: "Your Rituals",
                            trailing: "\(viewModel.activeRituals.count) active"
                        )
                        
                        RitualCardGrid(
                            rituals: viewModel.rituals,
                            completionState: viewModel.completionState,
                            onComplete: viewModel.tapCompleteRitual,
                            onEdit: viewModel.tapEditRitual,
                            onDelete: viewModel.tapDeleteRitual,
                            auraProgressText: viewModel.auraProgressText,
                            durationLabel: viewModel.durationLabel
                        )
                    } else {
                        AurumEmptyState(
                            icon: "🕯️",
                            title: "No Rituals Yet",
                            message: "Create your first ritual to start earning energy and building streaks.",
                            actionTitle: "Create Ritual",
                            action: { viewModel.tapCreateRitual() }
                        )
                        .frame(minHeight: 300)
                    }
                    
                    Spacer(minLength: 100)
                }
                .padding(.horizontal, 20)
            }
            .scrollDismissesKeyboard(.interactively)
            
            // Completion flash toast
            if viewModel.showCompletionFlash {
                RitualCompletionToast(name: viewModel.completedRitualName)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .zIndex(10)
            }
        }
        .onAppear {
            viewModel.onScreenAppear()
        }
        .sheet(isPresented: $viewModel.showBuilder) {
            RitualBuilderSheet(
                title: $viewModel.builderTitle,
                duration: $viewModel.builderDuration,
                frequency: $viewModel.builderFrequency,
                reward: $viewModel.builderReward,
                tier: $viewModel.builderTier,
                isValid: viewModel.isBuilderValid,
                durationLabel: viewModel.durationLabel,
                tierEmoji: viewModel.tierEmoji,
                mode: .create,
                onConfirm: viewModel.confirmCreateRitual
            )
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $viewModel.showEditor) {
            RitualBuilderSheet(
                title: $viewModel.builderTitle,
                duration: $viewModel.builderDuration,
                frequency: $viewModel.builderFrequency,
                reward: $viewModel.builderReward,
                tier: $viewModel.builderTier,
                isValid: viewModel.isBuilderValid,
                durationLabel: viewModel.durationLabel,
                tierEmoji: viewModel.tierEmoji,
                mode: .edit,
                onConfirm: viewModel.confirmEditRitual
            )
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
        }
        .alert("Delete Ritual?", isPresented: $viewModel.showDeleteConfirm) {
            Button("Delete", role: .destructive) {
                viewModel.confirmDeleteRitual()
            }
            Button("Cancel", role: .cancel) {
                viewModel.cancelDelete()
            }
        } message: {
            Text("This action cannot be undone. All progress for this ritual will be lost.")
        }
    }
}

// MARK: - Header

struct RitualChamberHeader: View {
    
    let summary: String
    let onCreate: () -> Void
    
    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Rituals")
                    .font(AurumFont.displayLarge())
                    .foregroundColor(.softIvory)
                
                Text(summary)
                    .font(AurumFont.bodyEssence())
                    .foregroundColor(.ashVeil)
            }
            
            Spacer()
            
            Button(action: onCreate) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 32))
                    .foregroundColor(.liquidGold)
            }
        }
    }
}

// MARK: - Weekly Timeline

struct RitualWeeklyTimeline: View {
    
    let points: [RitualTimelinePoint]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            AurumSectionHeader(title: "This Week")
            
            HStack(spacing: 8) {
                ForEach(points) { point in
                    VStack(spacing: 6) {
                        // Bar
                        ZStack(alignment: .bottom) {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.mutedAura)
                                .frame(width: 28, height: 60)
                            
                            RoundedRectangle(cornerRadius: 4)
                                .fill(AurumGradients.goldShimmer)
                                .frame(
                                    width: 28,
                                    height: max(4, 60 * point.fillRatio)
                                )
                        }
                        .frame(height: 60)
                        
                        // Count
                        Text("\(point.count)")
                            .font(AurumFont.captionGlyph())
                            .foregroundColor(
                                point.count > 0 ? .liquidGold : .ashVeil
                            )
                        
                        // Day label
                        Text(point.dayLabel)
                            .font(AurumFont.captionGlyph())
                            .foregroundColor(.ashVeil)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(16)
        .aurumCard()
    }
}

// MARK: - Ritual Card Grid

struct RitualCardGrid: View {
    
    let rituals: [RitualGlyph]
    let completionState: (RitualGlyph) -> RitualCompletionState
    let onComplete: (UUID) -> Void
    let onEdit: (RitualGlyph) -> Void
    let onDelete: (UUID) -> Void
    let auraProgressText: (RitualGlyph) -> String
    let durationLabel: (Int) -> String
    
    let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]
    
    var body: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            ForEach(rituals) { ritual in
                RitualCard(
                    ritual: ritual,
                    state: completionState(ritual),
                    auraText: auraProgressText(ritual),
                    durationText: durationLabel(ritual.durationMinutes),
                    onComplete: { onComplete(ritual.id) },
                    onEdit: { onEdit(ritual) },
                    onDelete: { onDelete(ritual.id) }
                )
            }
        }
    }
}

// MARK: - Single Ritual Card

struct RitualCard: View {
    
    let ritual: RitualGlyph
    let state: RitualCompletionState
    let auraText: String
    let durationText: String
    let onComplete: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void
    
    @State private var showActions = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Top row: tier + menu
            HStack {
                Text(state.tierColor.primary)
                    .font(.system(size: 18))
                
                Text(state.tierLabel)
                    .font(AurumFont.captionGlyph())
                    .foregroundColor(.ashVeil)
                
                Spacer()
                
                Menu {
                    Button { onEdit() } label: {
                        Label("Edit", systemImage: "pencil")
                    }
                    Button(role: .destructive) { onDelete() } label: {
                        Label("Delete", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 18))
                        .foregroundColor(.ashVeil)
                        .frame(width: 32, height: 32)
                }
            }
            
            // Title
            Text(ritual.title)
                .font(AurumFont.headlinePulse())
                .foregroundColor(.softIvory)
                .lineLimit(2)
            
            // Info row
            HStack(spacing: 12) {
                Label(durationText, systemImage: "clock")
                    .font(AurumFont.captionGlyph())
                    .foregroundColor(.ashVeil)
                
                Text(state.effectiveXPDisplay)
                    .font(AurumFont.captionGlyph())
                    .foregroundColor(.liquidGold)
            }
            
            // Aura progress
            VStack(alignment: .leading, spacing: 4) {
                EssenceProgressBar(
                    progress: state.progressToAura,
                    height: 5
                )
                
                Text(auraText)
                    .font(AurumFont.captionGlyph())
                    .foregroundColor(
                        ritual.hasUnlockedAura ? .liquidGold : .ashVeil
                    )
            }
            
            // Frequency
            Text(ritual.frequency.rawValue)
                .font(AurumFont.captionGlyph())
                .foregroundColor(.obsidianDepth)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Color.ashVeil.opacity(0.3))
                .cornerRadius(6)
            
            Spacer(minLength: 4)
            
            // Complete button
            Button(action: onComplete) {
                HStack {
                    Spacer()
                    
                    if state.isCompletedToday {
                        Label("Done Today", systemImage: "checkmark.circle.fill")
                            .font(AurumFont.bodyEssenceBold())
                            .foregroundColor(.vitalGreen)
                    } else {
                        Label("Complete", systemImage: "bolt.fill")
                            .font(AurumFont.bodyEssenceBold())
                            .foregroundColor(.obsidianDepth)
                    }
                    
                    Spacer()
                }
                .padding(.vertical, 8)
                .background(
                    state.isCompletedToday
                        ? LinearGradient(colors: [Color.vitalGreen.opacity(0.15)], startPoint: .leading, endPoint: .trailing)
                        : AurumGradients.goldShimmer
                )
                .cornerRadius(8)
            }
            .disabled(state.isCompletedToday)
        }
        .padding(14)
        .aurumCard()
    }
}

// MARK: - Builder / Editor Sheet

enum RitualBuilderMode {
    case create
    case edit
}

struct RitualBuilderSheet: View {
    
    @Binding var title: String
    @Binding var duration: Int
    @Binding var frequency: RitualCadence
    @Binding var reward: Int
    @Binding var tier: RitualAuraTier
    
    let isValid: Bool
    let durationLabel: (Int) -> String
    let tierEmoji: (RitualAuraTier) -> String
    let mode: RitualBuilderMode
    let onConfirm: () -> Void
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            Color.midnightCarbon.ignoresSafeArea()
            
            KeyboardAdaptiveScrollView {
                VStack(spacing: 24) {
                    // Header
                    Text(mode == .create ? "New Ritual" : "Edit Ritual")
                        .font(AurumFont.displayLarge())
                        .foregroundColor(.softIvory)
                        .padding(.top, 20)
                    
                    // Title input
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Ritual Name")
                            .font(AurumFont.headlinePulse())
                            .foregroundColor(.ashVeil)
                        
                        AurumTextField(
                            placeholder: "e.g. Morning Meditation",
                            text: $title,
                            icon: "sparkles",
                            font: AurumFont.headlinePulse()
                        )
                    }
                    
                    // Duration
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Duration")
                            .font(AurumFont.headlinePulse())
                            .foregroundColor(.ashVeil)
                        
                        HStack(spacing: 8) {
                            ForEach([5, 10, 15, 30, 45, 60], id: \.self) { mins in
                                Button {
                                    duration = mins
                                } label: {
                                    Text(durationLabel(mins))
                                        .font(AurumFont.bodyEssence())
                                        .foregroundColor(
                                            duration == mins ? .obsidianDepth : .softIvory
                                        )
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 12)
                                        .background(
                                            duration == mins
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
                    
                    // Frequency
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Frequency")
                            .font(AurumFont.headlinePulse())
                            .foregroundColor(.ashVeil)
                        
                        HStack(spacing: 8) {
                            ForEach(RitualCadence.allCases) { cadence in
                                Button {
                                    frequency = cadence
                                } label: {
                                    Text(cadence.rawValue)
                                        .font(AurumFont.bodyEssence())
                                        .foregroundColor(
                                            frequency == cadence ? .obsidianDepth : .softIvory
                                        )
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 10)
                                        .background(
                                            frequency == cadence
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
                    
                    // Aura Tier
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Aura Tier")
                            .font(AurumFont.headlinePulse())
                            .foregroundColor(.ashVeil)
                        
                        HStack(spacing: 12) {
                            ForEach(RitualAuraTier.allCases) { t in
                                Button {
                                    tier = t
                                } label: {
                                    VStack(spacing: 8) {
                                        Text(tierEmoji(t))
                                            .font(.system(size: 32))
                                        
                                        Text(t.rawValue)
                                            .font(AurumFont.bodyEssence())
                                            .foregroundColor(
                                                tier == t ? .liquidGold : .ashVeil
                                            )
                                        
                                        Text("×\(String(format: "%.1f", t.multiplier))")
                                            .font(AurumFont.bodyEssence())
                                            .foregroundColor(.ashVeil)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                    .background(
                                        tier == t
                                            ? Color.liquidGold.opacity(0.12)
                                            : Color.mutedAura.opacity(0.5)
                                    )
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(
                                                tier == t ? Color.liquidGold.opacity(0.5) : Color.clear,
                                                lineWidth: 1
                                            )
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    
                    // Energy Reward
                    AurumValueStepper(
                        title: "Energy Reward",
                        value: $reward,
                        range: 5...100,
                        step: 5,
                        unit: "XP",
                        titleFont: AurumFont.headlinePulse(),
                        valueFont: .system(size: 24, weight: .bold, design: .monospaced)
                    )
                    
                    Spacer(minLength: 20)
                    
                    // Confirm
                    Button(
                        mode == .create ? "Create Ritual" : "Save Changes"
                    ) {
                        onConfirm()
                        dismiss()
                    }
                    .font(AurumFont.headlinePulse())
                    .buttonStyle(AurumGoldButtonStyle())
                    .disabled(!isValid)
                    .opacity(isValid ? 1.0 : 0.4)
                    
                    // Cancel
                    Button("Cancel") {
                        dismiss()
                    }
                    .font(AurumFont.headlinePulse())
                    .foregroundColor(.ashVeil)
                    .padding(.bottom, 24)
                }
                .padding(.horizontal, 24)
            }
        }
    }
}

// MARK: - Completion Toast

struct RitualCompletionToast: View {
    
    let name: String
    
    var body: some View {
        VStack {
            HStack(spacing: 12) {
                Text("⚡")
                    .font(.system(size: 32))
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Ritual Complete!")
                        .font(AurumFont.headlinePulse())
                        .foregroundColor(.softIvory)
                    
                    Text(name)
                        .font(AurumFont.bodyEssence())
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

struct AurumRitualChamberView_Previews: PreviewProvider {
    static var previews: some View {
        AurumRitualChamberView()
    }
}
