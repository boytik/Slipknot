import SwiftUI

// MARK: - Global Animated Background

struct AurumAtmosphereView: View {
    
    @State private var phase: CGFloat = 0
    @State private var glowPulse: Bool = false
    
    private let reduceMotion = MotionSensitivity.prefersReducedMotion
    
    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Base gradient
                AurumGradients.obsidianFade
                    .ignoresSafeArea()
                
                // Radial center glow
                RadialGradient(
                    colors: [
                        Color.liquidGold.opacity(glowPulse ? 0.08 : 0.04),
                        Color.clear
                    ],
                    center: .center,
                    startRadius: 20,
                    endRadius: geo.size.width * 0.8
                )
                .ignoresSafeArea()
                
                // Floating gold particles
                if !reduceMotion {
                    AurumParticleField(
                        size: geo.size,
                        phase: phase
                    )
                }
                
                // Noise overlay
                NoiseTextureLayer()
                    .ignoresSafeArea()
            }
        }
        .onAppear {
            guard !reduceMotion else { return }
            
            withAnimation(.easeInOut(duration: 3.0).repeatForever(autoreverses: true)) {
                glowPulse = true
            }
            
            withAnimation(.linear(duration: 60).repeatForever(autoreverses: false)) {
                phase = 1.0
            }
        }
    }
}

// MARK: - Particle Field

struct AurumParticleField: View {
    
    let size: CGSize
    let phase: CGFloat
    
    private let particleCount = 18
    
    var body: some View {
        Canvas { context, canvasSize in
            for i in 0..<particleCount {
                let seed = Double(i)
                let speed = 0.3 + (seed * 0.07).truncatingRemainder(dividingBy: 0.7)
                let radius = 1.5 + (seed * 0.4).truncatingRemainder(dividingBy: 3.0)
                let opacity = 0.15 + (seed * 0.03).truncatingRemainder(dividingBy: 0.35)
                
                let xBase = (seed * 73.7).truncatingRemainder(dividingBy: canvasSize.width)
                let yTravel = canvasSize.height + 40
                let rawY = (seed * 41.3 + Double(phase) * yTravel * speed)
                    .truncatingRemainder(dividingBy: yTravel)
                let y = canvasSize.height - rawY
                
                let drift = sin(Double(phase) * .pi * 2 * speed + seed) * 20
                let x = xBase + drift
                
                let rect = CGRect(
                    x: x - radius,
                    y: y - radius,
                    width: radius * 2,
                    height: radius * 2
                )
                
                let glow = CGRect(
                    x: x - radius * 3,
                    y: y - radius * 3,
                    width: radius * 6,
                    height: radius * 6
                )
                
                // Soft glow halo
                context.fill(
                    Path(ellipseIn: glow),
                    with: .color(Color.liquidGold.opacity(opacity * 0.3))
                )
                
                // Core particle
                context.fill(
                    Path(ellipseIn: rect),
                    with: .color(Color.liquidGold.opacity(opacity))
                )
            }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Noise Texture Overlay

struct NoiseTextureLayer: View {
    
    var body: some View {
        Canvas { context, size in
            let step: CGFloat = 4
            var x: CGFloat = 0
            while x < size.width {
                var y: CGFloat = 0
                while y < size.height {
                    let hash = pseudoNoise(x: x, y: y)
                    let opacity = hash * 0.03
                    
                    let rect = CGRect(x: x, y: y, width: step, height: step)
                    context.fill(
                        Path(rect),
                        with: .color(Color.white.opacity(opacity))
                    )
                    y += step
                }
                x += step
            }
        }
        .allowsHitTesting(false)
        .opacity(0.6)
    }
    
    private func pseudoNoise(x: CGFloat, y: CGFloat) -> Double {
        let val = sin(x * 12.9898 + y * 78.233) * 43758.5453
        return val - floor(val)
    }
}

// MARK: - Atmosphere Wrapper Modifier

struct AurumAtmosphereModifier: ViewModifier {
    func body(content: Content) -> some View {
        ZStack {
            AurumAtmosphereView()
            content
        }
        .preferredColorScheme(.dark)
    }
}

extension View {
    func aurumAtmosphere() -> some View {
        modifier(AurumAtmosphereModifier())
    }
}

// MARK: - Gold Shimmer Effect (reusable)

struct GoldShimmerView: View {
    
    @State private var shimmerOffset: CGFloat = -1
    
    private let reduceMotion = MotionSensitivity.prefersReducedMotion
    
    var body: some View {
        GeometryReader { geo in
            LinearGradient(
                colors: [
                    Color.clear,
                    Color.liquidGold.opacity(0.3),
                    Color.clear
                ],
                startPoint: .leading,
                endPoint: .trailing
            )
            .frame(width: geo.size.width * 0.6)
            .offset(x: geo.size.width * shimmerOffset)
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(
                    .easeInOut(duration: 2.5)
                    .repeatForever(autoreverses: false)
                    .delay(1.0)
                ) {
                    shimmerOffset = 1.5
                }
            }
        }
        .clipped()
        .allowsHitTesting(false)
    }
}

// MARK: - Confetti Burst (Milestone celebration)

struct GoldenConfettiBurst: View {
    
    @Binding var isActive: Bool
    @State private var particles: [ConfettiParticle] = []
    
    var body: some View {
        ZStack {
            ForEach(particles) { particle in
                Circle()
                    .fill(particle.color)
                    .frame(width: particle.size, height: particle.size)
                    .offset(x: particle.x, y: particle.y)
                    .opacity(particle.opacity)
            }
        }
        .allowsHitTesting(false)
        .onChange(of: isActive) { newValue in
            if newValue {
                spawnConfetti()
            }
        }
    }
    
    private func spawnConfetti() {
        guard !MotionSensitivity.prefersReducedMotion else {
            isActive = false
            return
        }
        
        particles = (0..<30).map { i in
            ConfettiParticle(
                id: i,
                x: 0, y: 0,
                size: CGFloat.random(in: 3...8),
                color: [Color.liquidGold, .emberGold, .dawnAmber, .softIvory].randomElement()!,
                opacity: 1.0
            )
        }
        
        withAnimation(.easeOut(duration: 1.2)) {
            particles = particles.map { p in
                var copy = p
                copy.x = CGFloat.random(in: -150...150)
                copy.y = CGFloat.random(in: -200...50)
                copy.opacity = 0
                return copy
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.3) {
            particles = []
            isActive = false
        }
    }
}

struct ConfettiParticle: Identifiable {
    let id: Int
    var x: CGFloat
    var y: CGFloat
    var size: CGFloat
    var color: Color
    var opacity: Double
}

// MARK: - Pulsing Gold Ring (reusable)

struct PulsingGoldRing: View {
    
    let diameter: CGFloat
    @State private var scale: CGFloat = 0.85
    @State private var opacity: Double = 0.6
    
    var body: some View {
        Circle()
            .stroke(Color.liquidGold.opacity(opacity), lineWidth: 2)
            .frame(width: diameter, height: diameter)
            .scaleEffect(scale)
            .onAppear {
                guard !MotionSensitivity.prefersReducedMotion else { return }
                withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                    scale = 1.1
                    opacity = 0.2
                }
            }
    }
}
