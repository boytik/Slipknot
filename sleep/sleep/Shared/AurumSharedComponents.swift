import SwiftUI
import Combine

// MARK: - Golden Energy Ring (Animated Donut)

struct EnergyPulseRing: View {
    
    let progress: Double // 0.0 ... 1.0
    let lineWidth: CGFloat
    let diameter: CGFloat
    
    @State private var animatedProgress: Double = 0
    
    var body: some View {
        ZStack {
            // Track
            Circle()
                .stroke(Color.mutedAura, lineWidth: lineWidth)
                .frame(width: diameter, height: diameter)
            
            // Fill
            Circle()
                .trim(from: 0, to: animatedProgress)
                .stroke(
                    AurumGradients.goldShimmer,
                    style: StrokeStyle(
                        lineWidth: lineWidth,
                        lineCap: .round
                    )
                )
                .frame(width: diameter, height: diameter)
                .rotationEffect(.degrees(-90))
            
            // Glow at tip
            if animatedProgress > 0.02 {
                Circle()
                    .fill(Color.liquidGold.opacity(0.5))
                    .frame(width: lineWidth * 2, height: lineWidth * 2)
                    .blur(radius: 6)
                    .offset(y: -diameter / 2)
                    .rotationEffect(.degrees(360 * animatedProgress - 90))
            }
        }
        .onAppear {
            withAnimation(MotionSensitivity.standardSpring) {
                animatedProgress = min(max(progress, 0), 1)
            }
        }
        .onChange(of: progress) { newValue in
            withAnimation(MotionSensitivity.standardSpring) {
                animatedProgress = min(max(newValue, 0), 1)
            }
        }
    }
}

// MARK: - XP Progress Bar

struct EssenceProgressBar: View {
    
    let progress: Double
    let height: CGFloat
    var showLabel: Bool = false
    
    @State private var animatedWidth: Double = 0
    
    var body: some View {
        VStack(spacing: 4) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    // Track
                    RoundedRectangle(cornerRadius: height / 2)
                        .fill(Color.mutedAura)
                        .frame(height: height)
                    
                    // Fill
                    RoundedRectangle(cornerRadius: height / 2)
                        .fill(AurumGradients.goldShimmer)
                        .frame(
                            width: geo.size.width * animatedWidth,
                            height: height
                        )
                    
                    // Shimmer overlay
                    if animatedWidth > 0.05 {
                        GoldShimmerView()
                            .frame(
                                width: geo.size.width * animatedWidth,
                                height: height
                            )
                            .cornerRadius(height / 2)
                    }
                }
            }
            .frame(height: height)
            
            if showLabel {
                Text("\(Int(progress * 100))%")
                    .font(AurumFont.microGlyph())
                    .foregroundColor(.ashVeil)
            }
        }
        .onAppear {
            withAnimation(MotionSensitivity.standardSpring) {
                animatedWidth = min(max(progress, 0), 1)
            }
        }
        .onChange(of: progress) { newValue in
            withAnimation(MotionSensitivity.standardSpring) {
                animatedWidth = min(max(newValue, 0), 1)
            }
        }
    }
}

// MARK: - Streak Flame Counter

struct StreakFlameCounter: View {
    
    let currentStreak: Int
    let longestStreak: Int
    
    @State private var flameScale: CGFloat = 1.0
    @State private var glowing = false
    
    private var isMilestone: Bool {
        currentStreak > 0 && currentStreak % 7 == 0
    }
    
    var body: some View {
        HStack(spacing: 12) {
            // Flame icon
            ZStack {
                if isMilestone {
                    Circle()
                        .fill(Color.liquidGold.opacity(glowing ? 0.3 : 0.1))
                        .frame(width: 52, height: 52)
                        .blur(radius: 8)
                }
                
                Text("🔥")
                    .font(.system(size: 32))
                    .scaleEffect(flameScale)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text("\(currentStreak) day streak")
                    .font(AurumFont.bodyEssenceBold())
                    .foregroundColor(.softIvory)
                
                Text("Best: \(longestStreak) days")
                    .font(AurumFont.captionGlyph())
                    .foregroundColor(.ashVeil)
            }
            
            Spacer()
        }
        .padding(16)
        .aurumCard()
        .onAppear {
            guard isMilestone, !MotionSensitivity.prefersReducedMotion else { return }
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                flameScale = 1.15
                glowing = true
            }
        }
    }
}

// MARK: - Quick Action Button

struct QuickActionPulseButton: View {
    
    let icon: String
    let title: String
    let subtitle: String
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(Color.liquidGold.opacity(0.15))
                        .frame(width: 44, height: 44)
                    
                    Text(icon)
                        .font(.system(size: 20))
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(AurumFont.bodyEssenceBold())
                        .foregroundColor(.softIvory)
                    
                    Text(subtitle)
                        .font(AurumFont.microGlyph())
                        .foregroundColor(.ashVeil)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.liquidGold.opacity(0.6))
            }
            .padding(14)
            .aurumCard()
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Stat Tile

struct EssenceStatTile: View {
    
    let icon: String
    let label: String
    let value: String
    let accentColor: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Text(icon)
                .font(.system(size: 24))
            
            Text(value)
                .font(AurumFont.xpCounter())
                .foregroundColor(accentColor)
            
            Text(label)
                .font(AurumFont.microGlyph())
                .foregroundColor(.ashVeil)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .aurumCard()
    }
}

// MARK: - Section Header

struct AurumSectionHeader: View {
    
    let title: String
    var trailing: String? = nil
    var trailingAction: (() -> Void)? = nil
    
    var body: some View {
        HStack {
            Text(title)
                .font(AurumFont.headlinePulse())
                .foregroundColor(.softIvory)
            
            Spacer()
            
            if let trailing = trailing {
                Button(action: { trailingAction?() }) {
                    Text(trailing)
                        .font(AurumFont.captionGlyph())
                        .foregroundColor(.liquidGold)
                }
            }
        }
    }
}

// MARK: - Aurum Text Field

struct AurumTextField: View {
    
    let placeholder: String
    @Binding var text: String
    var icon: String? = nil
    var font: Font = AurumFont.bodyEssence()
    
    var body: some View {
        HStack(spacing: 10) {
            if let icon = icon {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(.ashVeil)
                    .frame(width: 24)
            }
            
            TextField(placeholder, text: $text)
                .font(font)
                .foregroundColor(.softIvory)
        }
        .padding(14)
        .background(Color.inputWell)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.inputFrame, lineWidth: 1)
        )
    }
}

// MARK: - Aurum Stepper

struct AurumValueStepper: View {
    
    let title: String
    @Binding var value: Int
    var range: ClosedRange<Int> = 1...120
    var step: Int = 5
    var unit: String = "min"
    var titleFont: Font = AurumFont.bodyEssence()
    var valueFont: Font = AurumFont.xpCounter()
    
    var body: some View {
        HStack {
            Text(title)
                .font(titleFont)
                .foregroundColor(.softIvory)
            
            Spacer()
            
            HStack(spacing: 16) {
                Button {
                    if value - step >= range.lowerBound {
                        value -= step
                    }
                } label: {
                    Image(systemName: "minus.circle.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.liquidGold.opacity(value > range.lowerBound ? 1 : 0.3))
                }
                .disabled(value <= range.lowerBound)
                
                Text("\(value) \(unit)")
                    .font(valueFont)
                    .foregroundColor(.softIvory)
                    .frame(minWidth: 70, alignment: .center)
                
                Button {
                    if value + step <= range.upperBound {
                        value += step
                    }
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.liquidGold.opacity(value < range.upperBound ? 1 : 0.3))
                }
                .disabled(value >= range.upperBound)
            }
        }
        .padding(14)
        .aurumCard()
    }
}

// MARK: - Keyboard Adaptive Scroll

struct KeyboardAdaptiveScrollView<Content: View>: View {
    
    @StateObject private var keyboardObserver = KeyboardHeightObserver()
    let content: () -> Content
    
    init(@ViewBuilder content: @escaping () -> Content) {
        self.content = content
    }
    
    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            content()
                .padding(.bottom, keyboardObserver.keyboardHeight)
        }
        .scrollDismissesKeyboard(.interactively)
        .animation(.easeOut(duration: 0.25), value: keyboardObserver.keyboardHeight)
    }
}

// MARK: - Keyboard Observer

final class KeyboardHeightObserver: ObservableObject {
    
    @Published var keyboardHeight: CGFloat = 0
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)
            .compactMap { notification -> CGFloat? in
                (notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect)?.height
            }
            .sink { [weak self] height in
                self?.keyboardHeight = height
            }
            .store(in: &cancellables)
        
        NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)
            .sink { [weak self] _ in
                self?.keyboardHeight = 0
            }
            .store(in: &cancellables)
    }
}

// MARK: - Empty State Placeholder

struct AurumEmptyState: View {
    
    let icon: String
    let title: String
    let message: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil
    
    var body: some View {
        VStack(spacing: 16) {
            Text(icon)
                .font(.system(size: 48))
                .padding(.bottom, 4)
            
            Text(title)
                .font(AurumFont.headlinePulse())
                .foregroundColor(.softIvory)
            
            Text(message)
                .font(AurumFont.bodyEssence())
                .foregroundColor(.ashVeil)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            
            if let actionTitle = actionTitle, let action = action {
                Button(actionTitle, action: action)
                    .buttonStyle(AurumGoldButtonStyle())
                    .padding(.top, 8)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Level Badge

struct EssenceLevelBadge: View {
    
    let level: Int
    let tier: EssenceTier
    
    var body: some View {
        HStack(spacing: 6) {
            Text(tier.icon)
                .font(.system(size: 14))
            
            Text("Lv.\(level)")
                .font(AurumFont.captionGlyph())
                .foregroundColor(.liquidGold)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(Color.liquidGold.opacity(0.12))
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.liquidGold.opacity(0.3), lineWidth: 1)
        )
    }
}
