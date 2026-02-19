import SwiftUI

// MARK: - Aurum Color Palette

extension Color {
    
    // Backgrounds
    static let obsidianDepth    = Color(red: 0.043, green: 0.043, blue: 0.059)   // #0B0B0F
    static let midnightCarbon   = Color(red: 0.071, green: 0.071, blue: 0.086)   // #121216
    static let mutedAura        = Color(red: 0.165, green: 0.165, blue: 0.188)   // #2A2A30
    
    // Accents
    static let liquidGold       = Color(red: 0.831, green: 0.686, blue: 0.216)   // #D4AF37
    static let emberGold        = Color(red: 0.898, green: 0.749, blue: 0.286)   // #E5BF49
    static let dawnAmber        = Color(red: 0.957, green: 0.812, blue: 0.369)   // #F4CF5E
    
    // Text & Surface
    static let softIvory        = Color(red: 0.961, green: 0.961, blue: 0.969)   // #F5F5F7
    static let ghostWhite       = Color.white                                     // #FFFFFF
    static let ashVeil          = Color(red: 0.600, green: 0.600, blue: 0.640)   // #9999A3
    
    // Semantic
    static let vitalGreen       = Color(red: 0.298, green: 0.851, blue: 0.525)   // #4CD986
    static let cautiousAmber    = Color(red: 1.000, green: 0.784, blue: 0.243)   // #FFC83E
    static let pulseRed         = Color(red: 0.957, green: 0.318, blue: 0.369)   // #F4515E
    
    // Card & Input
    static let cardSurface      = Color.white.opacity(0.05)
    static let cardBorder       = Color.white.opacity(0.08)
    static let inputWell        = Color.white.opacity(0.07)
    static let inputFrame       = Color.white.opacity(0.12)
}

// MARK: - Aurum Gradients

struct AurumGradients {
    
    static var obsidianFade: LinearGradient {
        LinearGradient(
            colors: [.obsidianDepth, .midnightCarbon, .obsidianDepth],
            startPoint: .top,
            endPoint: .bottom
        )
    }
    
    static var goldShimmer: LinearGradient {
        LinearGradient(
            colors: [.liquidGold, .emberGold, .dawnAmber],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    static var goldFade: LinearGradient {
        LinearGradient(
            colors: [.liquidGold.opacity(0.8), .liquidGold.opacity(0.2)],
            startPoint: .top,
            endPoint: .bottom
        )
    }
    
    static var cardGlow: LinearGradient {
        LinearGradient(
            colors: [
                Color.white.opacity(0.08),
                Color.white.opacity(0.02)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }
}

// MARK: - Aurum Typography

struct AurumFont {
    
    static func displayLarge() -> Font {
        .system(size: 34, weight: .bold, design: .rounded)
    }
    
    static func displayMedium() -> Font {
        .system(size: 28, weight: .bold, design: .rounded)
    }
    
    static func headlinePulse() -> Font {
        .system(size: 22, weight: .semibold, design: .rounded)
    }
    
    static func bodyEssence() -> Font {
        .system(size: 16, weight: .regular, design: .default)
    }
    
    static func bodyEssenceBold() -> Font {
        .system(size: 16, weight: .semibold, design: .default)
    }
    
    static func captionGlyph() -> Font {
        .system(size: 13, weight: .medium, design: .default)
    }
    
    static func microGlyph() -> Font {
        .system(size: 11, weight: .medium, design: .default)
    }
    
    static func statValue() -> Font {
        .system(size: 48, weight: .bold, design: .rounded)
    }
    
    static func xpCounter() -> Font {
        .system(size: 20, weight: .bold, design: .monospaced)
    }
}

// MARK: - Aurum Shadows

struct AurumShadow {
    
    static func goldGlow(radius: CGFloat = 12) -> some View {
        Color.liquidGold.opacity(0.3).blur(radius: radius)
    }
    
    static let cardShadowColor = Color.black.opacity(0.4)
    static let cardShadowRadius: CGFloat = 16
    static let cardShadowY: CGFloat = 8
}

// MARK: - Aurum Card Style

struct AurumCardModifier: ViewModifier {
    var hasBorder: Bool = true
    
    func body(content: Content) -> some View {
        content
            .background(Color.mutedAura.opacity(0.5))
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(hasBorder ? Color.cardBorder : Color.clear, lineWidth: 1)
            )
            .shadow(
                color: AurumShadow.cardShadowColor,
                radius: AurumShadow.cardShadowRadius,
                x: 0,
                y: AurumShadow.cardShadowY
            )
    }
}

extension View {
    func aurumCard(bordered: Bool = true) -> some View {
        modifier(AurumCardModifier(hasBorder: bordered))
    }
}

// MARK: - Aurum Button Style

struct AurumGoldButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AurumFont.bodyEssenceBold())
            .foregroundColor(.obsidianDepth)
            .padding(.horizontal, 32)
            .padding(.vertical, 14)
            .background(
                AurumGradients.goldShimmer
                    .opacity(configuration.isPressed ? 0.7 : 1.0)
            )
            .cornerRadius(14)
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

struct AurumGhostButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AurumFont.bodyEssenceBold())
            .foregroundColor(.liquidGold)
            .padding(.horizontal, 32)
            .padding(.vertical, 14)
            .background(Color.liquidGold.opacity(configuration.isPressed ? 0.15 : 0.08))
            .cornerRadius(14)
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(Color.liquidGold.opacity(0.4), lineWidth: 1)
            )
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

// MARK: - Reduce Motion Helper

struct MotionSensitivity {
    static var prefersReducedMotion: Bool {
        UIAccessibility.isReduceMotionEnabled
    }
    
    static var standardSpring: Animation {
        prefersReducedMotion
            ? .easeInOut(duration: 0.2)
            : .spring(response: 0.6, dampingFraction: 0.7)
    }
    
    static var quickSpring: Animation {
        prefersReducedMotion
            ? .easeInOut(duration: 0.15)
            : .spring(response: 0.4, dampingFraction: 0.8)
    }
    
    static var slowPulse: Animation {
        prefersReducedMotion
            ? .easeInOut(duration: 0.3)
            : .easeInOut(duration: 2.0).repeatForever(autoreverses: true)
    }
}
