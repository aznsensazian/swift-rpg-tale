import SwiftUI

/// Each enemy archetype gets its own vector sprite. Regular enemies are
/// roughly 100×100 points; bosses are 220×220 with extra detail.
struct EnemySprite: View {
    @ObservedObject var enemy: Enemy
    var size: CGFloat = 100

    @State private var bob: CGFloat = 0

    var body: some View {
        ZStack {
            Ellipse()
                .fill(Color.black.opacity(0.35))
                .frame(width: size * 0.6, height: size * 0.08)
                .offset(y: size * 0.50)

            content
                .frame(width: size, height: size)
                .offset(y: bob)
                .opacity(enemy.isDead ? 0 : 1)
                .scaleEffect(enemy.isDead ? 0.3 : 1)
                .grayscale(enemy.flashing ? 1 : 0)
                .colorMultiply(enemy.flashing ? .red : .white)
                .animation(.easeOut(duration: 0.6), value: enemy.isDead)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: Double.random(in: 1.4...2.2)).repeatForever(autoreverses: true)) {
                bob = -CGFloat.random(in: 3...6)
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch enemy.archetype {
        case .shadeWolf:    ShadeWolfSprite()
        case .forestGoblin: ForestGoblinSprite()
        case .sporeCrawler: SporeCrawlerSprite()
        case .banditScout:  BanditScoutSprite()
        case .ironHusk:     IronHuskSprite()
        case .wraith:       WraithSprite()
        case .ashHound:     AshHoundSprite()
        case .glacialDrake: GlacialDrakeSprite()
        case .frostBound:   FrostBoundSprite()
        case .voidImp:      VoidImpSprite()
        case .crystalLich:  CrystalLichSprite()
        case .voidSentinel: VoidSentinelSprite()
        case .bossGarmoth:  GarmothSprite()
        case .bossMagnus:   MagnusSprite()
        case .bossLyrith:   LyrithSprite()
        case .bossMortis:   MortisSprite()
        }
    }
}

// MARK: - Regular monsters

private struct ShadeWolfSprite: View {
    @State private var eyeGlow: Double = 0.7
    var body: some View {
        GeometryReader { g in
            let w = g.size.width, h = g.size.height
            ZStack {
                // Body
                Ellipse()
                    .fill(LinearGradient(colors: [Color(red: 0.20, green: 0.18, blue: 0.30),
                                                  Color(red: 0.05, green: 0.04, blue: 0.10)],
                                         startPoint: .top, endPoint: .bottom))
                    .frame(width: w * 0.85, height: h * 0.45)
                    .offset(y: h * 0.08)
                // Head
                Circle().fill(Color(red: 0.12, green: 0.10, blue: 0.18))
                    .frame(width: w * 0.42, height: h * 0.42)
                    .offset(x: -w * 0.30, y: -h * 0.05)
                // Snout
                Path { p in
                    p.move(to: CGPoint(x: w * 0.05, y: h * 0.45))
                    p.addLine(to: CGPoint(x: -w * 0.05, y: h * 0.40))
                    p.addLine(to: CGPoint(x: w * 0.08, y: h * 0.55))
                    p.closeSubpath()
                }.fill(Color.black)
                // Ears
                Path { p in
                    p.move(to: CGPoint(x: w * 0.22, y: h * 0.20))
                    p.addLine(to: CGPoint(x: w * 0.30, y: h * 0.05))
                    p.addLine(to: CGPoint(x: w * 0.35, y: h * 0.22))
                    p.closeSubpath()
                }.fill(Color.black)
                // Eyes
                Circle().fill(Color.yellow)
                    .frame(width: 6, height: 6)
                    .offset(x: -w * 0.22, y: -h * 0.10)
                    .shadow(color: .yellow, radius: 5 * eyeGlow)
                // Tail
                Capsule().fill(Color(red: 0.10, green: 0.08, blue: 0.15))
                    .frame(width: w * 0.25, height: 6)
                    .offset(x: w * 0.42, y: h * 0.0)
                    .rotationEffect(.degrees(-15))
                // Legs
                ForEach(0..<4) { i in
                    Rectangle().fill(Color(red: 0.05, green: 0.04, blue: 0.10))
                        .frame(width: 6, height: h * 0.20)
                        .offset(x: -w * 0.28 + CGFloat(i) * w * 0.15, y: h * 0.30)
                }
            }
            .onAppear {
                withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) {
                    eyeGlow = 1.0
                }
            }
        }
    }
}

private struct ForestGoblinSprite: View {
    var body: some View {
        GeometryReader { g in
            let w = g.size.width, h = g.size.height
            ZStack {
                // Body
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color(red: 0.40, green: 0.55, blue: 0.20))
                    .frame(width: w * 0.40, height: h * 0.40)
                    .offset(y: h * 0.10)
                // Head
                Circle()
                    .fill(Color(red: 0.45, green: 0.60, blue: 0.25))
                    .frame(width: w * 0.40, height: w * 0.40)
                    .offset(y: -h * 0.20)
                // Pointed ears
                Path { p in
                    p.move(to: CGPoint(x: w * 0.30, y: h * 0.30))
                    p.addLine(to: CGPoint(x: w * 0.15, y: h * 0.25))
                    p.addLine(to: CGPoint(x: w * 0.35, y: h * 0.42))
                    p.closeSubpath()
                    p.move(to: CGPoint(x: w * 0.70, y: h * 0.30))
                    p.addLine(to: CGPoint(x: w * 0.85, y: h * 0.25))
                    p.addLine(to: CGPoint(x: w * 0.65, y: h * 0.42))
                    p.closeSubpath()
                }
                .fill(Color(red: 0.45, green: 0.60, blue: 0.25))
                // Eyes (red)
                HStack(spacing: 6) {
                    Circle().fill(Color.red).frame(width: 4, height: 4)
                    Circle().fill(Color.red).frame(width: 4, height: 4)
                }
                .offset(y: -h * 0.22)
                // Cleaver
                Path { p in
                    p.addRect(CGRect(x: w * 0.7, y: h * 0.1, width: 4, height: h * 0.35))
                    p.addRect(CGRect(x: w * 0.65, y: h * 0.05, width: 18, height: 16))
                }.fill(Color(red: 0.55, green: 0.55, blue: 0.55))
                // Legs
                HStack(spacing: 6) {
                    RoundedRectangle(cornerRadius: 2).fill(Color(red: 0.30, green: 0.40, blue: 0.15)).frame(width: 8, height: h * 0.20)
                    RoundedRectangle(cornerRadius: 2).fill(Color(red: 0.30, green: 0.40, blue: 0.15)).frame(width: 8, height: h * 0.20)
                }
                .offset(y: h * 0.38)
            }
        }
    }
}

private struct SporeCrawlerSprite: View {
    @State private var pulse: CGFloat = 1
    var body: some View {
        GeometryReader { g in
            let w = g.size.width, h = g.size.height
            ZStack {
                // Body (mushroom-like)
                Ellipse()
                    .fill(RadialGradient(colors: [Color(red: 0.95, green: 0.55, blue: 0.75),
                                                  Color(red: 0.45, green: 0.20, blue: 0.35)],
                                         center: .center, startRadius: 0, endRadius: w * 0.5))
                    .frame(width: w * 0.7, height: h * 0.35)
                    .offset(y: -h * 0.08)
                    .scaleEffect(pulse)
                // Stem
                RoundedRectangle(cornerRadius: 6).fill(Color(red: 0.95, green: 0.90, blue: 0.80))
                    .frame(width: w * 0.20, height: h * 0.30)
                    .offset(y: h * 0.16)
                // Dots
                ForEach(0..<5) { i in
                    Circle().fill(Color.white.opacity(0.9))
                        .frame(width: 5, height: 5)
                        .offset(x: CGFloat.random(in: -w*0.18...w*0.18), y: CGFloat.random(in: -h*0.18...0))
                }
                // Eyes / fangs
                HStack(spacing: 6) {
                    Circle().fill(Color.black).frame(width: 4, height: 4)
                    Circle().fill(Color.black).frame(width: 4, height: 4)
                }
                .offset(y: h * 0.18)
                // Legs
                HStack(spacing: 3) {
                    ForEach(0..<4) { _ in
                        RoundedRectangle(cornerRadius: 2).fill(Color(red: 0.55, green: 0.30, blue: 0.20))
                            .frame(width: 4, height: h * 0.12)
                    }
                }
                .offset(y: h * 0.38)
            }
            .onAppear {
                withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                    pulse = 1.08
                }
            }
        }
    }
}

private struct BanditScoutSprite: View {
    var body: some View {
        GeometryReader { g in
            let w = g.size.width, h = g.size.height
            ZStack {
                // Cloak
                CapeShape()
                    .fill(Color(red: 0.25, green: 0.18, blue: 0.18))
                    .frame(width: w * 0.6, height: h * 0.7)
                    .offset(y: h * 0.10)
                // Body
                RoundedRectangle(cornerRadius: 6).fill(Color(red: 0.45, green: 0.30, blue: 0.18))
                    .frame(width: w * 0.32, height: h * 0.30)
                    .offset(y: h * 0.05)
                // Head
                Circle().fill(Color(red: 1.0, green: 0.80, blue: 0.65))
                    .frame(width: w * 0.22, height: w * 0.22)
                    .offset(y: -h * 0.20)
                // Bandana
                Rectangle().fill(Color.black)
                    .frame(width: w * 0.30, height: h * 0.06)
                    .offset(y: -h * 0.21)
                // Dagger
                Path { p in
                    p.move(to: CGPoint(x: w * 0.78, y: h * 0.18))
                    p.addLine(to: CGPoint(x: w * 0.78, y: h * 0.45))
                    p.move(to: CGPoint(x: w * 0.72, y: h * 0.45))
                    p.addLine(to: CGPoint(x: w * 0.84, y: h * 0.45))
                }.stroke(Color(red: 0.85, green: 0.85, blue: 0.90), lineWidth: 3)
            }
        }
    }
}

private struct IronHuskSprite: View {
    var body: some View {
        GeometryReader { g in
            let w = g.size.width, h = g.size.height
            ZStack {
                // Body — iron plates
                RoundedRectangle(cornerRadius: 4)
                    .fill(LinearGradient(colors: [Color(red: 0.55, green: 0.55, blue: 0.60),
                                                  Color(red: 0.25, green: 0.25, blue: 0.30)],
                                         startPoint: .top, endPoint: .bottom))
                    .frame(width: w * 0.55, height: h * 0.55)
                    .offset(y: h * 0.05)
                // Rivets
                ForEach(0..<6) { i in
                    Circle().fill(Color.black.opacity(0.5)).frame(width: 4, height: 4)
                        .offset(x: w * (CGFloat(i % 3) - 1) * 0.16, y: h * (i < 3 ? -0.05 : 0.18))
                }
                // Helmet
                RoundedRectangle(cornerRadius: 4).fill(Color(red: 0.35, green: 0.35, blue: 0.40))
                    .frame(width: w * 0.45, height: h * 0.20)
                    .offset(y: -h * 0.22)
                // Slit (red eye)
                Rectangle().fill(Color.red)
                    .frame(width: w * 0.30, height: 4)
                    .offset(y: -h * 0.22)
                    .shadow(color: .red, radius: 4)
                // Hammer
                Rectangle().fill(Color(red: 0.20, green: 0.16, blue: 0.10))
                    .frame(width: 4, height: h * 0.35)
                    .offset(x: w * 0.30, y: h * 0.15)
                Rectangle().fill(Color(red: 0.50, green: 0.45, blue: 0.40))
                    .frame(width: w * 0.20, height: h * 0.12)
                    .offset(x: w * 0.30, y: -h * 0.02)
            }
        }
    }
}

private struct WraithSprite: View {
    @State private var phase: CGFloat = 0
    var body: some View {
        GeometryReader { g in
            let w = g.size.width, h = g.size.height
            ZStack {
                // Tattered shroud
                Path { p in
                    p.move(to: CGPoint(x: w * 0.5, y: h * 0.05))
                    p.addQuadCurve(to: CGPoint(x: w * 0.20, y: h * 0.65),
                                   control: CGPoint(x: w * 0.10, y: h * 0.30))
                    p.addQuadCurve(to: CGPoint(x: w * 0.40, y: h * 0.85),
                                   control: CGPoint(x: w * 0.25, y: h * 0.78))
                    p.addQuadCurve(to: CGPoint(x: w * 0.60, y: h * 0.85),
                                   control: CGPoint(x: w * 0.50, y: h * 0.78))
                    p.addQuadCurve(to: CGPoint(x: w * 0.80, y: h * 0.65),
                                   control: CGPoint(x: w * 0.75, y: h * 0.78))
                    p.addQuadCurve(to: CGPoint(x: w * 0.5, y: h * 0.05),
                                   control: CGPoint(x: w * 0.90, y: h * 0.30))
                }.fill(LinearGradient(colors: [Color(red: 0.55, green: 0.55, blue: 0.85).opacity(0.85),
                                               Color(red: 0.15, green: 0.15, blue: 0.30).opacity(0.4)],
                                      startPoint: .top, endPoint: .bottom))
                    .scaleEffect(x: 1 + phase * 0.04, y: 1)
                // Eyes
                HStack(spacing: 10) {
                    Circle().fill(Color.cyan).frame(width: 8, height: 8).shadow(color: .cyan, radius: 6)
                    Circle().fill(Color.cyan).frame(width: 8, height: 8).shadow(color: .cyan, radius: 6)
                }
                .offset(y: -h * 0.15)
            }
            .onAppear {
                withAnimation(.easeInOut(duration: 1.3).repeatForever(autoreverses: true)) {
                    phase = 1
                }
            }
        }
    }
}

private struct AshHoundSprite: View {
    var body: some View {
        GeometryReader { g in
            let w = g.size.width, h = g.size.height
            ZStack {
                Ellipse().fill(Color(red: 0.35, green: 0.18, blue: 0.10))
                    .frame(width: w * 0.85, height: h * 0.45)
                    .offset(y: h * 0.10)
                Circle().fill(Color(red: 0.40, green: 0.20, blue: 0.12))
                    .frame(width: w * 0.42, height: h * 0.42)
                    .offset(x: -w * 0.30, y: -h * 0.05)
                // Glowing eyes
                Circle().fill(Color.orange).frame(width: 5, height: 5)
                    .offset(x: -w * 0.22, y: -h * 0.10)
                    .shadow(color: .orange, radius: 4)
                // Embers — animated dots
                ForEach(0..<6) { i in
                    Circle().fill(Color(red: 1.0, green: 0.6, blue: 0.2))
                        .frame(width: 3, height: 3)
                        .offset(x: CGFloat.random(in: -w*0.3...w*0.3),
                                y: CGFloat.random(in: -h*0.3...h*0.1))
                        .shadow(color: .orange, radius: 3)
                }
                // Legs
                ForEach(0..<4) { i in
                    Rectangle().fill(Color(red: 0.25, green: 0.12, blue: 0.08))
                        .frame(width: 6, height: h * 0.20)
                        .offset(x: -w * 0.28 + CGFloat(i) * w * 0.15, y: h * 0.30)
                }
            }
        }
    }
}

private struct GlacialDrakeSprite: View {
    var body: some View {
        GeometryReader { g in
            let w = g.size.width, h = g.size.height
            ZStack {
                // Wing back
                Path { p in
                    p.move(to: CGPoint(x: w * 0.50, y: h * 0.30))
                    p.addLine(to: CGPoint(x: w * 0.05, y: h * 0.10))
                    p.addLine(to: CGPoint(x: w * 0.40, y: h * 0.55))
                    p.closeSubpath()
                    p.move(to: CGPoint(x: w * 0.50, y: h * 0.30))
                    p.addLine(to: CGPoint(x: w * 0.95, y: h * 0.10))
                    p.addLine(to: CGPoint(x: w * 0.60, y: h * 0.55))
                    p.closeSubpath()
                }.fill(LinearGradient(colors: [Color(red: 0.85, green: 0.95, blue: 1.00),
                                               Color(red: 0.35, green: 0.55, blue: 0.85)],
                                      startPoint: .top, endPoint: .bottom))
                // Body
                Ellipse().fill(Color(red: 0.55, green: 0.75, blue: 0.95))
                    .frame(width: w * 0.55, height: h * 0.45)
                    .offset(y: h * 0.10)
                // Head
                Circle().fill(Color(red: 0.65, green: 0.85, blue: 0.98))
                    .frame(width: w * 0.32, height: h * 0.32)
                    .offset(y: -h * 0.25)
                // Snout
                Path { p in
                    p.move(to: CGPoint(x: w * 0.50, y: h * 0.05))
                    p.addLine(to: CGPoint(x: w * 0.30, y: -h * 0.05))
                    p.addLine(to: CGPoint(x: w * 0.50, y: -h * 0.10))
                    p.closeSubpath()
                }.fill(Color(red: 0.55, green: 0.75, blue: 0.95))
                // Eye
                Circle().fill(Color.yellow).frame(width: 5, height: 5)
                    .offset(x: w * 0.05, y: -h * 0.25)
                    .shadow(color: .yellow, radius: 3)
                // Horns
                Path { p in
                    p.move(to: CGPoint(x: w * 0.40, y: -h * 0.30))
                    p.addLine(to: CGPoint(x: w * 0.30, y: -h * 0.45))
                    p.move(to: CGPoint(x: w * 0.55, y: -h * 0.30))
                    p.addLine(to: CGPoint(x: w * 0.65, y: -h * 0.45))
                }.stroke(Color.white, lineWidth: 3)
                    .frame(width: w, height: h)
            }
        }
    }
}

private struct FrostBoundSprite: View {
    var body: some View {
        GeometryReader { g in
            let w = g.size.width, h = g.size.height
            ZStack {
                // Crystal body
                Path { p in
                    p.move(to: CGPoint(x: w * 0.5, y: h * 0.05))
                    p.addLine(to: CGPoint(x: w * 0.85, y: h * 0.40))
                    p.addLine(to: CGPoint(x: w * 0.70, y: h * 0.85))
                    p.addLine(to: CGPoint(x: w * 0.30, y: h * 0.85))
                    p.addLine(to: CGPoint(x: w * 0.15, y: h * 0.40))
                    p.closeSubpath()
                }.fill(LinearGradient(colors: [Color(red: 0.80, green: 0.95, blue: 1.00),
                                               Color(red: 0.30, green: 0.50, blue: 0.85)],
                                      startPoint: .top, endPoint: .bottom))
                .shadow(color: .cyan.opacity(0.6), radius: 8)
                // Inner reflection
                Path { p in
                    p.move(to: CGPoint(x: w * 0.50, y: h * 0.20))
                    p.addLine(to: CGPoint(x: w * 0.40, y: h * 0.50))
                    p.addLine(to: CGPoint(x: w * 0.55, y: h * 0.70))
                }.stroke(Color.white.opacity(0.7), lineWidth: 3)
                // Eyes (single glowing slit)
                Rectangle().fill(Color.cyan)
                    .frame(width: w * 0.30, height: 4)
                    .offset(y: h * 0.0)
                    .shadow(color: .cyan, radius: 6)
            }
        }
    }
}

private struct VoidImpSprite: View {
    var body: some View {
        GeometryReader { g in
            let w = g.size.width, h = g.size.height
            ZStack {
                // Body — small dark winged
                Circle().fill(Color(red: 0.12, green: 0.05, blue: 0.20))
                    .frame(width: w * 0.45, height: h * 0.45)
                    .offset(y: h * 0.05)
                // Wings
                Path { p in
                    p.move(to: CGPoint(x: w * 0.30, y: h * 0.15))
                    p.addQuadCurve(to: CGPoint(x: w * 0.05, y: h * 0.05),
                                   control: CGPoint(x: w * 0.10, y: -h * 0.10))
                    p.addQuadCurve(to: CGPoint(x: w * 0.30, y: h * 0.35),
                                   control: CGPoint(x: w * 0.05, y: h * 0.30))
                    p.closeSubpath()
                    p.move(to: CGPoint(x: w * 0.70, y: h * 0.15))
                    p.addQuadCurve(to: CGPoint(x: w * 0.95, y: h * 0.05),
                                   control: CGPoint(x: w * 0.90, y: -h * 0.10))
                    p.addQuadCurve(to: CGPoint(x: w * 0.70, y: h * 0.35),
                                   control: CGPoint(x: w * 0.95, y: h * 0.30))
                    p.closeSubpath()
                }.fill(Color(red: 0.30, green: 0.10, blue: 0.45))
                // Eyes
                HStack(spacing: 8) {
                    Circle().fill(Color(red: 0.95, green: 0.20, blue: 0.85)).frame(width: 5, height: 5)
                        .shadow(color: Color(red: 0.95, green: 0.20, blue: 0.85), radius: 4)
                    Circle().fill(Color(red: 0.95, green: 0.20, blue: 0.85)).frame(width: 5, height: 5)
                        .shadow(color: Color(red: 0.95, green: 0.20, blue: 0.85), radius: 4)
                }
                .offset(y: h * 0.0)
                // Tail
                Path { p in
                    p.move(to: CGPoint(x: w * 0.5, y: h * 0.35))
                    p.addQuadCurve(to: CGPoint(x: w * 0.7, y: h * 0.65),
                                   control: CGPoint(x: w * 0.65, y: h * 0.55))
                }.stroke(Color(red: 0.30, green: 0.10, blue: 0.45), lineWidth: 3)
            }
        }
    }
}

private struct CrystalLichSprite: View {
    var body: some View {
        GeometryReader { g in
            let w = g.size.width, h = g.size.height
            ZStack {
                // Robe
                Path { p in
                    p.move(to: CGPoint(x: w * 0.5, y: h * 0.10))
                    p.addLine(to: CGPoint(x: w * 0.95, y: h * 0.90))
                    p.addLine(to: CGPoint(x: w * 0.05, y: h * 0.90))
                    p.closeSubpath()
                }.fill(LinearGradient(colors: [Color(red: 0.20, green: 0.10, blue: 0.45),
                                               Color(red: 0.06, green: 0.03, blue: 0.18)],
                                      startPoint: .top, endPoint: .bottom))
                // Crystal head
                Diamond().fill(LinearGradient(colors: [Color.white,
                                                       Color(red: 0.55, green: 0.35, blue: 0.95)],
                                              startPoint: .top, endPoint: .bottom))
                    .frame(width: w * 0.32, height: h * 0.30)
                    .offset(y: -h * 0.05)
                    .shadow(color: .purple, radius: 8)
                // Floating crystals
                ForEach(0..<3) { i in
                    Diamond().fill(Color.purple.opacity(0.8))
                        .frame(width: 12, height: 18)
                        .offset(x: w * (CGFloat(i) - 1) * 0.25, y: h * 0.15)
                }
            }
        }
    }
}

private struct VoidSentinelSprite: View {
    var body: some View {
        GeometryReader { g in
            let w = g.size.width, h = g.size.height
            ZStack {
                // Body — tall armored
                RoundedRectangle(cornerRadius: 6)
                    .fill(LinearGradient(colors: [Color(red: 0.20, green: 0.15, blue: 0.30),
                                                  Color(red: 0.05, green: 0.02, blue: 0.10)],
                                         startPoint: .top, endPoint: .bottom))
                    .frame(width: w * 0.55, height: h * 0.65)
                    .offset(y: h * 0.05)
                // Pauldrons
                Path { p in
                    p.move(to: CGPoint(x: w * 0.15, y: h * 0.15))
                    p.addLine(to: CGPoint(x: w * 0.30, y: h * 0.05))
                    p.addLine(to: CGPoint(x: w * 0.32, y: h * 0.20))
                    p.closeSubpath()
                    p.move(to: CGPoint(x: w * 0.85, y: h * 0.15))
                    p.addLine(to: CGPoint(x: w * 0.70, y: h * 0.05))
                    p.addLine(to: CGPoint(x: w * 0.68, y: h * 0.20))
                    p.closeSubpath()
                }.fill(Color(red: 0.12, green: 0.07, blue: 0.18))
                // Helm slit
                Rectangle().fill(Color(red: 0.95, green: 0.20, blue: 0.30))
                    .frame(width: w * 0.30, height: 5)
                    .offset(y: -h * 0.10)
                    .shadow(color: .red, radius: 6)
                // Halberd
                Rectangle().fill(Color(red: 0.20, green: 0.15, blue: 0.15))
                    .frame(width: 4, height: h * 0.95)
                    .offset(x: w * 0.30)
                Path { p in
                    p.move(to: CGPoint(x: w * 0.30, y: h * 0.05))
                    p.addLine(to: CGPoint(x: w * 0.40, y: h * 0.0))
                    p.addLine(to: CGPoint(x: w * 0.42, y: h * 0.18))
                    p.closeSubpath()
                }.fill(Color(red: 0.85, green: 0.85, blue: 0.90))
            }
        }
    }
}

// MARK: - Bosses

private struct GarmothSprite: View {
    @State private var pulse: CGFloat = 1
    var body: some View {
        GeometryReader { g in
            let w = g.size.width, h = g.size.height
            ZStack {
                // Aura
                Circle().fill(RadialGradient(colors: [Color.green.opacity(0.4), .clear],
                                             center: .center, startRadius: 0, endRadius: w * 0.6))
                    .frame(width: w * 1.3, height: h * 1.3)
                // Body — hulking goblin chief
                Ellipse().fill(LinearGradient(colors: [Color(red: 0.35, green: 0.55, blue: 0.18),
                                                       Color(red: 0.15, green: 0.30, blue: 0.10)],
                                              startPoint: .top, endPoint: .bottom))
                    .frame(width: w * 0.75, height: h * 0.60)
                    .offset(y: h * 0.10)
                // Head — large
                Circle().fill(Color(red: 0.40, green: 0.60, blue: 0.22))
                    .frame(width: w * 0.55, height: h * 0.55)
                    .offset(y: -h * 0.20)
                // Tusks
                Path { p in
                    p.move(to: CGPoint(x: w * 0.42, y: h * 0.10))
                    p.addLine(to: CGPoint(x: w * 0.38, y: h * 0.20))
                    p.addLine(to: CGPoint(x: w * 0.46, y: h * 0.12))
                    p.closeSubpath()
                    p.move(to: CGPoint(x: w * 0.58, y: h * 0.10))
                    p.addLine(to: CGPoint(x: w * 0.62, y: h * 0.20))
                    p.addLine(to: CGPoint(x: w * 0.54, y: h * 0.12))
                    p.closeSubpath()
                }.fill(Color(red: 0.98, green: 0.95, blue: 0.85))
                // Glowing red eyes
                HStack(spacing: 12) {
                    Circle().fill(Color.red).frame(width: 8, height: 8).shadow(color: .red, radius: 8)
                    Circle().fill(Color.red).frame(width: 8, height: 8).shadow(color: .red, radius: 8)
                }
                .offset(y: -h * 0.25)
                // Cleaver / club
                Capsule().fill(Color(red: 0.20, green: 0.12, blue: 0.05))
                    .frame(width: w * 0.10, height: h * 0.55)
                    .offset(x: w * 0.42, y: h * 0.05)
                // Spore plumes
                ForEach(0..<6) { i in
                    Circle().fill(Color.green.opacity(0.5))
                        .frame(width: 8, height: 8)
                        .offset(x: CGFloat.random(in: -w*0.4...w*0.4),
                                y: CGFloat.random(in: -h*0.4...h*0.0))
                        .shadow(color: .green, radius: 4)
                }
            }
            .scaleEffect(pulse)
            .onAppear {
                withAnimation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true)) {
                    pulse = 1.04
                }
            }
        }
    }
}

private struct MagnusSprite: View {
    @State private var glow: Double = 0.6
    var body: some View {
        GeometryReader { g in
            let w = g.size.width, h = g.size.height
            ZStack {
                // Body — huge iron golem
                RoundedRectangle(cornerRadius: 8)
                    .fill(LinearGradient(colors: [Color(red: 0.55, green: 0.50, blue: 0.50),
                                                  Color(red: 0.20, green: 0.18, blue: 0.20)],
                                         startPoint: .top, endPoint: .bottom))
                    .frame(width: w * 0.70, height: h * 0.65)
                    .offset(y: h * 0.05)

                // Cracks of magma
                Path { p in
                    p.move(to: CGPoint(x: w * 0.20, y: h * 0.10))
                    p.addLine(to: CGPoint(x: w * 0.45, y: h * 0.35))
                    p.addLine(to: CGPoint(x: w * 0.30, y: h * 0.60))
                    p.move(to: CGPoint(x: w * 0.65, y: h * 0.15))
                    p.addLine(to: CGPoint(x: w * 0.80, y: h * 0.50))
                }.stroke(Color(red: 1.0, green: 0.50, blue: 0.20).opacity(glow), lineWidth: 3)
                    .shadow(color: .orange, radius: 4)

                // Pauldrons / shoulders
                Capsule().fill(Color(red: 0.30, green: 0.28, blue: 0.30))
                    .frame(width: w * 0.95, height: h * 0.15)
                    .offset(y: -h * 0.08)

                // Helm
                RoundedRectangle(cornerRadius: 6).fill(Color(red: 0.35, green: 0.30, blue: 0.30))
                    .frame(width: w * 0.55, height: h * 0.30)
                    .offset(y: -h * 0.25)
                Rectangle().fill(Color.orange)
                    .frame(width: w * 0.40, height: 6)
                    .offset(y: -h * 0.22)
                    .shadow(color: .orange, radius: 6)

                // Horns
                Path { p in
                    p.move(to: CGPoint(x: w * 0.30, y: -h * 0.30))
                    p.addLine(to: CGPoint(x: w * 0.10, y: -h * 0.50))
                    p.move(to: CGPoint(x: w * 0.70, y: -h * 0.30))
                    p.addLine(to: CGPoint(x: w * 0.90, y: -h * 0.50))
                }.stroke(Color(red: 0.55, green: 0.55, blue: 0.55), lineWidth: 6)
                    .frame(width: w, height: h)

                // Massive hammer
                Rectangle().fill(Color(red: 0.20, green: 0.15, blue: 0.10))
                    .frame(width: 6, height: h * 0.70)
                    .offset(x: w * 0.40, y: h * 0.15)
                RoundedRectangle(cornerRadius: 6).fill(Color(red: 0.55, green: 0.50, blue: 0.50))
                    .frame(width: w * 0.25, height: h * 0.18)
                    .offset(x: w * 0.40, y: -h * 0.15)
            }
            .onAppear {
                withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) {
                    glow = 1.0
                }
            }
        }
    }
}

private struct LyrithSprite: View {
    @State private var swirl: Double = 0
    var body: some View {
        GeometryReader { g in
            let w = g.size.width, h = g.size.height
            ZStack {
                // Snowstorm
                ForEach(0..<22) { i in
                    Circle().fill(Color.white.opacity(0.7))
                        .frame(width: 3, height: 3)
                        .offset(x: cos(swirl + Double(i) * 0.4) * Double(w * 0.45),
                                y: sin(swirl + Double(i) * 0.4) * Double(h * 0.45))
                }
                // Robe
                Path { p in
                    p.move(to: CGPoint(x: w * 0.5, y: h * 0.05))
                    p.addLine(to: CGPoint(x: w * 0.95, y: h * 0.85))
                    p.addLine(to: CGPoint(x: w * 0.05, y: h * 0.85))
                    p.closeSubpath()
                }.fill(LinearGradient(colors: [Color(red: 0.85, green: 0.95, blue: 1.00),
                                               Color(red: 0.35, green: 0.55, blue: 0.85)],
                                      startPoint: .top, endPoint: .bottom))
                .shadow(color: .cyan, radius: 8)
                // Crown
                Path { p in
                    let baseY: CGFloat = h * 0.10
                    p.move(to: CGPoint(x: w * 0.35, y: baseY))
                    p.addLine(to: CGPoint(x: w * 0.40, y: baseY - h * 0.12))
                    p.addLine(to: CGPoint(x: w * 0.45, y: baseY - h * 0.05))
                    p.addLine(to: CGPoint(x: w * 0.50, y: baseY - h * 0.18))
                    p.addLine(to: CGPoint(x: w * 0.55, y: baseY - h * 0.05))
                    p.addLine(to: CGPoint(x: w * 0.60, y: baseY - h * 0.12))
                    p.addLine(to: CGPoint(x: w * 0.65, y: baseY))
                    p.closeSubpath()
                }.fill(LinearGradient(colors: [Color.white, Color(red: 0.65, green: 0.80, blue: 0.95)],
                                      startPoint: .top, endPoint: .bottom))
                .shadow(color: .white, radius: 6)
                // Face — pale silver
                Ellipse().fill(Color(red: 0.95, green: 0.96, blue: 1.0))
                    .frame(width: w * 0.20, height: h * 0.22)
                    .offset(y: h * 0.10)
                // Cold eyes
                HStack(spacing: 10) {
                    Capsule().fill(Color.cyan).frame(width: 6, height: 3)
                    Capsule().fill(Color.cyan).frame(width: 6, height: 3)
                }
                .offset(y: h * 0.10)
                .shadow(color: .cyan, radius: 4)
            }
            .onAppear {
                withAnimation(.linear(duration: 8).repeatForever(autoreverses: false)) {
                    swirl = .pi * 2
                }
            }
        }
    }
}

private struct MortisSprite: View {
    @State private var phase: Double = 0
    var body: some View {
        GeometryReader { g in
            let w = g.size.width, h = g.size.height
            ZStack {
                // Void aura
                Circle().fill(RadialGradient(colors: [Color(red: 0.55, green: 0.10, blue: 0.85).opacity(0.6),
                                                       Color(red: 0.20, green: 0.0, blue: 0.40).opacity(0.0)],
                                             center: .center, startRadius: w * 0.1, endRadius: w * 0.8))
                    .frame(width: w * 1.5, height: h * 1.5)
                    .scaleEffect(1 + CGFloat(sin(phase) * 0.05))

                // Wings — vast
                Path { p in
                    p.move(to: CGPoint(x: w * 0.50, y: h * 0.20))
                    p.addQuadCurve(to: CGPoint(x: -w * 0.10, y: h * 0.10),
                                   control: CGPoint(x: w * 0.10, y: -h * 0.20))
                    p.addQuadCurve(to: CGPoint(x: w * 0.40, y: h * 0.60),
                                   control: CGPoint(x: -w * 0.05, y: h * 0.60))
                    p.closeSubpath()
                    p.move(to: CGPoint(x: w * 0.50, y: h * 0.20))
                    p.addQuadCurve(to: CGPoint(x: w * 1.10, y: h * 0.10),
                                   control: CGPoint(x: w * 0.90, y: -h * 0.20))
                    p.addQuadCurve(to: CGPoint(x: w * 0.60, y: h * 0.60),
                                   control: CGPoint(x: w * 1.05, y: h * 0.60))
                    p.closeSubpath()
                }.fill(LinearGradient(colors: [Color(red: 0.30, green: 0.08, blue: 0.40),
                                               Color(red: 0.06, green: 0.0, blue: 0.10)],
                                      startPoint: .top, endPoint: .bottom))

                // Body — robed void figure
                Path { p in
                    p.move(to: CGPoint(x: w * 0.5, y: h * 0.10))
                    p.addLine(to: CGPoint(x: w * 0.85, y: h * 0.95))
                    p.addLine(to: CGPoint(x: w * 0.15, y: h * 0.95))
                    p.closeSubpath()
                }.fill(LinearGradient(colors: [Color(red: 0.20, green: 0.05, blue: 0.40),
                                               Color.black],
                                      startPoint: .top, endPoint: .bottom))

                // Crown of broken crystal
                Path { p in
                    let y = h * 0.10
                    for i in 0...8 {
                        let x = w * (0.30 + CGFloat(i) * 0.05)
                        p.move(to: CGPoint(x: x, y: y))
                        p.addLine(to: CGPoint(x: x + w * 0.015, y: y - h * 0.10 * (i % 2 == 0 ? 1 : 0.7)))
                        p.addLine(to: CGPoint(x: x + w * 0.03, y: y))
                    }
                }.fill(LinearGradient(colors: [Color.white, Color.purple],
                                      startPoint: .top, endPoint: .bottom))
                    .shadow(color: .purple, radius: 8)

                // Burning eyes
                HStack(spacing: 22) {
                    Circle().fill(Color(red: 1.0, green: 0.95, blue: 0.40)).frame(width: 12, height: 12)
                        .shadow(color: .yellow, radius: 12)
                    Circle().fill(Color(red: 1.0, green: 0.95, blue: 0.40)).frame(width: 12, height: 12)
                        .shadow(color: .yellow, radius: 12)
                }
                .offset(y: h * 0.05)

                // Held void sphere
                Circle().fill(RadialGradient(colors: [Color.white, Color.purple, Color.black],
                                              center: .center, startRadius: 0, endRadius: w * 0.12))
                    .frame(width: w * 0.18, height: w * 0.18)
                    .offset(y: h * 0.30)
                    .shadow(color: .purple, radius: 12)
                    .scaleEffect(1 + CGFloat(sin(phase * 1.5) * 0.10))

                // Tendrils
                ForEach(0..<5) { i in
                    Path { p in
                        let baseX = w * (0.20 + CGFloat(i) * 0.15)
                        p.move(to: CGPoint(x: baseX, y: h * 0.85))
                        p.addQuadCurve(to: CGPoint(x: baseX + w * 0.05, y: h),
                                       control: CGPoint(x: baseX + w * 0.10, y: h * 0.92))
                    }.stroke(Color.purple.opacity(0.7), lineWidth: 3)
                }
            }
            .onAppear {
                withAnimation(.linear(duration: 6).repeatForever(autoreverses: false)) {
                    phase = .pi * 2
                }
            }
        }
    }
}
