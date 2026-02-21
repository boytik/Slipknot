import SwiftUI

// MARK: - App Entry Point

@main
struct AurumPulseApp: App {
    
    @StateObject private var engine = VaultStateEngine.shared
    
    var body: some Scene {
        WindowGroup {
            AurumRootView()
                .environmentObject(engine)
        }
    }
}

// MARK: - Root Flow Controller

struct AurumRootView: View {
    
    @EnvironmentObject var engine: VaultStateEngine
    
    @State private var appPhase: AurumAppPhase = .awakening
    @State private var minimumLoadingMet = false
    
    var body: some View {
        ZStack {
            switch appPhase {
            case .awakening:
                GenesisLoadingView()
                    .transition(.opacity)
                
            case .onboarding:
                GenesisOnboardingView(engine: engine)
                    .transition(.opacity)
                
            case .alive:
                AurumMainTabShell()
                    .transition(.opacity)
            }
        }
        .preferredColorScheme(.dark)
        .animation(.easeInOut(duration: 0.6), value: appPhase)
        .onAppear {
            beginAwakening()
        }
        .onChange(of: engine.vault.onboardingComplete) { complete in
            if complete && appPhase == .onboarding {
                engine.refreshStreak()
                engine.ensureTodayLog()
                withAnimation(.easeInOut(duration: 0.6)) {
                    appPhase = .alive
                }
            }
        }
    }
    
    // MARK: - Awakening Sequence
    
    private func beginAwakening() {
        // Minimum loading duration for smooth UX
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            minimumLoadingMet = true
            resolvePhase()
        }
    }
    
    private func resolvePhase() {
        guard minimumLoadingMet else { return }
        
        if !engine.isOnboardingComplete {
            appPhase = .onboarding
        } else {
            engine.refreshStreak()
            engine.ensureTodayLog()
            appPhase = .alive
        }
    }
}

// MARK: - App Phase

enum AurumAppPhase: Int, Comparable {
    case awakening = 0
    case onboarding = 1
    case alive = 2
    
    static func < (lhs: AurumAppPhase, rhs: AurumAppPhase) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

// MARK: - Main Tab Shell

struct AurumMainTabShell: View {
    
    @State private var selectedTab: AurumTab = .pulse
    @State private var appeared = false
    
    var body: some View {
        ZStack(alignment: .bottom) {
            // Tab Content
            TabView(selection: $selectedTab) {
                VitalForgeView()
                    .tag(AurumTab.pulse)
                
                AurumRitualChamberView()
                    .tag(AurumTab.rituals)
                
                ObsidianSanctumView()
                    .tag(AurumTab.sanctum)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            
            // Custom Tab Bar
            AurumTabBar(selected: $selectedTab)
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 30)
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .onAppear {
            // Disable default TabView swipe
            UIScrollView.appearance().isScrollEnabled = false
            
            withAnimation(.easeOut(duration: 0.5).delay(0.2)) {
                appeared = true
            }
        }
        .onDisappear {
            UIScrollView.appearance().isScrollEnabled = true
        }
    }
}

// MARK: - Tab Enum

enum AurumTab: Int, CaseIterable, Identifiable {
    case pulse = 0
    case rituals = 1
    case sanctum = 2
    
    var id: Int { rawValue }
    
    var label: String {
        switch self {
        case .pulse:   return "Pulse"
        case .rituals: return "Rituals"
        case .sanctum: return "Sanctum"
        }
    }
    
    var icon: String {
        switch self {
        case .pulse:   return "bolt.heart.fill"
        case .rituals: return "flame.fill"
        case .sanctum: return "shield.lefthalf.filled"
        }
    }
    
    var activeIcon: String {
        icon
    }
}

// MARK: - Custom Tab Bar

struct AurumTabBar: View {
    
    @Binding var selected: AurumTab
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(AurumTab.allCases) { tab in
                AurumTabBarItem(
                    tab: tab,
                    isSelected: selected == tab
                ) {
                    withAnimation(MotionSensitivity.quickSpring) {
                        selected = tab
                    }
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.top, 12)
        .padding(.bottom, bottomSafeArea > 0 ? 24 : 12)
        .background(
            ZStack {
                // Glass background
                RoundedRectangle(cornerRadius: 24)
                    .fill(.ultraThinMaterial)
                    .environment(\.colorScheme, .dark)
                
                // Gradient overlay
                RoundedRectangle(cornerRadius: 24)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.08),
                                Color.white.opacity(0.02)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                
                // Border
                RoundedRectangle(cornerRadius: 24)
                    .stroke(Color.white.opacity(0.12), lineWidth: 1)
            }
        )
        .shadow(color: Color.black.opacity(0.4), radius: 20, x: 0, y: -4)
        .padding(.horizontal, 20)
    }
    
    private var bottomSafeArea: CGFloat {
        (UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first?
            .windows.first?
            .safeAreaInsets.bottom) ?? 0
    }
}

// MARK: - Tab Bar Item

struct AurumTabBarItem: View {
    
    let tab: AurumTab
    let isSelected: Bool
    let action: () -> Void
    
    @State private var pressScale: CGFloat = 1.0
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                ZStack {
                    // Active indicator glow
                    if isSelected {
                        Circle()
                            .fill(Color.liquidGold.opacity(0.15))
                            .frame(width: 40, height: 40)
                            .blur(radius: 4)
                    }
                    
                    Image(systemName: tab.icon)
                        .font(.system(
                            size: 20,
                            weight: isSelected ? .bold : .regular
                        ))
                        .foregroundColor(
                            isSelected ? .liquidGold : .ashVeil
                        )
                }
                .frame(height: 32)
                
                Text(tab.label)
                    .font(AurumFont.microGlyph())
                    .foregroundColor(
                        isSelected ? .liquidGold : .ashVeil
                    )
                
                // Active dot
                Circle()
                    .fill(isSelected ? Color.liquidGold : Color.clear)
                    .frame(width: 4, height: 4)
            }
            .frame(maxWidth: .infinity)
            .scaleEffect(pressScale)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Onboarding Completion Listener

extension AurumRootView {
    /// Called when GenesisOnboardingView sets isOnboardingComplete = true
    /// The engine publishes vault changes, but we also observe directly
}

// MARK: - Phase Transition on Onboarding Complete

struct OnboardingCompletionModifier: ViewModifier {
    
    @EnvironmentObject var engine: VaultStateEngine
    @Binding var phase: AurumAppPhase
    
    func body(content: Content) -> some View {
        content
            .onChange(of: engine.vault.onboardingComplete) { complete in
                if complete && phase == .onboarding {
                    engine.refreshStreak()
                    engine.ensureTodayLog()
                    withAnimation(.easeInOut(duration: 0.6)) {
                        phase = .alive
                    }
                }
            }
    }
}
