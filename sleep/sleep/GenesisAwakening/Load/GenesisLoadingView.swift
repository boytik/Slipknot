import SwiftUI

// MARK: - Loading Screen

struct GenesisLoadingView: View {
    
    @State private var orbScale: CGFloat = 0.6
    @State private var orbOpacity: Double = 0.3
    @State private var ringRotation: Double = 0
    @State private var ringScale: CGFloat = 0.8
    @State private var particlesVisible: Bool = false
    @State private var textOpacity: Double = 0
    @State private var breathGlow: CGFloat = 0.2
    
    private let reduceMotion = MotionSensitivity.prefersReducedMotion
    
    var body: some View {
        ZStack {
            // Deep background
            Color.obsidianDepth
                .ignoresSafeArea()
            
            // Breathing radial glow
            RadialGradient(
                colors: [
                    Color.liquidGold.opacity(Double(breathGlow)),
                    Color.liquidGold.opacity(Double(breathGlow) * 0.3),
                    Color.clear
                ],
                center: .center,
                startRadius: 10,
                endRadius: 200
            )
            .ignoresSafeArea()
            
            // Converging particles
            if particlesVisible {
                ConvergingParticlesCanvas()
            }
            
            // Central composition
            ZStack {
                // Outer pulsing rings
                ForEach(0..<3, id: \.self) { i in
                    Circle()
                        .stroke(
                            Color.liquidGold.opacity(0.12 - Double(i) * 0.03),
                            lineWidth: 1.5
                        )
                        .frame(
                            width: 140 + CGFloat(i) * 50,
                            height: 140 + CGFloat(i) * 50
                        )
                        .scaleEffect(ringScale)
                        .rotationEffect(.degrees(ringRotation + Double(i) * 30))
                }
                
                // Rotating energy ring
                EnergyArcRing(rotation: ringRotation)
                    .frame(width: 120, height: 120)
                
                // Gold orb core
                ZStack {
                    // Glow halo
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    Color.liquidGold.opacity(0.6),
                                    Color.liquidGold.opacity(0.1),
                                    Color.clear
                                ],
                                center: .center,
                                startRadius: 5,
                                endRadius: 50
                            )
                        )
                        .frame(width: 100, height: 100)
                    
                    // Solid orb
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    Color.dawnAmber,
                                    Color.liquidGold,
                                    Color.liquidGold.opacity(0.6)
                                ],
                                center: .center,
                                startRadius: 2,
                                endRadius: 28
                            )
                        )
                        .frame(width: 44, height: 44)
                    
                    // Inner bright spot
                    Circle()
                        .fill(Color.white.opacity(0.7))
                        .frame(width: 10, height: 10)
                        .blur(radius: 4)
                }
                .scaleEffect(orbScale)
                .opacity(orbOpacity)
            }
            
            // Bottom text
            VStack {
                Spacer()
                
                Text("awakening…")
                    .font(AurumFont.captionGlyph())
                    .foregroundColor(.ashVeil.opacity(0.6))
                    .opacity(textOpacity)
                    .padding(.bottom, 80)
            }
        }
        .onAppear(perform: startAnimations)
    }
    
    // MARK: - Animation Sequence
    
    private func startAnimations() {
        guard !reduceMotion else {
            orbScale = 1.0
            orbOpacity = 1.0
            ringScale = 1.0
            textOpacity = 1.0
            particlesVisible = true
            return
        }
        
        // Phase 1: Orb appears
        withAnimation(.easeOut(duration: 1.2)) {
            orbScale = 1.0
            orbOpacity = 1.0
        }
        
        // Phase 2: Ring expands and starts rotating
        withAnimation(.easeOut(duration: 1.0).delay(0.3)) {
            ringScale = 1.0
        }
        
        withAnimation(.linear(duration: 8).repeatForever(autoreverses: false)) {
            ringRotation = 360
        }
        
        // Phase 3: Breathing glow
        withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) {
            breathGlow = 0.12
        }
        
        // Phase 4: Orb pulse
        withAnimation(
            .easeInOut(duration: 2.0)
            .repeatForever(autoreverses: true)
            .delay(0.5)
        ) {
            orbScale = 1.08
            orbOpacity = 0.85
        }
        
        // Phase 5: Particles appear
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            withAnimation(.easeIn(duration: 0.8)) {
                particlesVisible = true
            }
        }
        
        // Phase 6: Text fades in
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation(.easeIn(duration: 1.0)) {
                textOpacity = 1.0
            }
        }
    }
}

// MARK: - Rotating Energy Arc Ring

struct EnergyArcRing: View {
    
    let rotation: Double
    
    var body: some View {
        ZStack {
            // Primary arc
            Circle()
                .trim(from: 0, to: 0.3)
                .stroke(
                    AurumGradients.goldShimmer,
                    style: StrokeStyle(lineWidth: 3, lineCap: .round)
                )
                .rotationEffect(.degrees(rotation))
            
            // Secondary arc (opposite)
            Circle()
                .trim(from: 0, to: 0.15)
                .stroke(
                    Color.liquidGold.opacity(0.4),
                    style: StrokeStyle(lineWidth: 2, lineCap: .round)
                )
                .rotationEffect(.degrees(-rotation * 0.7 + 180))
            
            // Tertiary subtle arc
            Circle()
                .trim(from: 0, to: 0.08)
                .stroke(
                    Color.dawnAmber.opacity(0.3),
                    style: StrokeStyle(lineWidth: 1.5, lineCap: .round)
                )
                .rotationEffect(.degrees(rotation * 0.5 + 90))
        }
    }
}

// MARK: - Converging Particles Canvas

struct ConvergingParticlesCanvas: View {
    
    @State private var phase: CGFloat = 0
    
    private let particleCount = 24
    
    var body: some View {
        GeometryReader { geo in
            let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
            
            Canvas { context, size in
                for i in 0..<particleCount {
                    let seed = Double(i)
                    let angle = (seed / Double(particleCount)) * .pi * 2
                    
                    let maxRadius = min(size.width, size.height) * 0.45
                    let convergeFactor = 1.0 - Double(phase)
                    let radius = maxRadius * (0.3 + convergeFactor * 0.7)
                    
                    let wobble = sin(seed * 2.3 + Double(phase) * .pi * 4) * 15
                    
                    let x = center.x + CGFloat(cos(angle) * radius + wobble)
                    let y = center.y + CGFloat(sin(angle) * radius + wobble * 0.5)
                    
                    let particleSize: CGFloat = 2.0 + CGFloat(sin(seed * 1.7)) * 1.5
                    let opacity = 0.2 + Double(phase) * 0.4
                    
                    let rect = CGRect(
                        x: x - particleSize,
                        y: y - particleSize,
                        width: particleSize * 2,
                        height: particleSize * 2
                    )
                    
                    // Glow
                    let glowRect = CGRect(
                        x: x - particleSize * 3,
                        y: y - particleSize * 3,
                        width: particleSize * 6,
                        height: particleSize * 6
                    )
                    
                    context.fill(
                        Path(ellipseIn: glowRect),
                        with: .color(Color.liquidGold.opacity(opacity * 0.2))
                    )
                    
                    context.fill(
                        Path(ellipseIn: rect),
                        with: .color(Color.liquidGold.opacity(opacity))
                    )
                }
            }
        }
        .allowsHitTesting(false)
        .onAppear {
            guard !MotionSensitivity.prefersReducedMotion else {
                phase = 0.5
                return
            }
            withAnimation(
                .easeInOut(duration: 4.0)
                .repeatForever(autoreverses: true)
            ) {
                phase = 1.0
            }
        }
    }
}

// MARK: - Preview

struct GenesisLoadingView_Previews: PreviewProvider {
    static var previews: some View {
        GenesisLoadingView()
    }
}
