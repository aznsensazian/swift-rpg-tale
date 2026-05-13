import SwiftUI

/// Procedural battle / world backgrounds drawn as layered gradients and
/// shapes. Each region gets a distinct color palette and silhouette.
struct BackgroundView: View {
    let region: WorldRegion
    var bossActive: Bool = false

    var body: some View {
        ZStack {
            sky
            distant
            mid
            foreground
            if bossActive { dimmer }
        }
        .ignoresSafeArea()
    }

    @ViewBuilder
    private var sky: some View {
        switch region {
        case .verdwood:
            LinearGradient(colors: [Color(red: 0.40, green: 0.55, blue: 0.85),
                                    Color(red: 0.85, green: 0.75, blue: 0.55)],
                           startPoint: .top, endPoint: .bottom)
        case .ironWastes:
            LinearGradient(colors: [Color(red: 0.50, green: 0.30, blue: 0.20),
                                    Color(red: 0.85, green: 0.55, blue: 0.35)],
                           startPoint: .top, endPoint: .bottom)
        case .hollowFrost:
            LinearGradient(colors: [Color(red: 0.20, green: 0.30, blue: 0.55),
                                    Color(red: 0.65, green: 0.85, blue: 1.0)],
                           startPoint: .top, endPoint: .bottom)
        case .crystalTower:
            LinearGradient(colors: [Color(red: 0.05, green: 0.02, blue: 0.10),
                                    Color(red: 0.20, green: 0.10, blue: 0.40)],
                           startPoint: .top, endPoint: .bottom)
        }
    }

    @ViewBuilder
    private var distant: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height
            switch region {
            case .verdwood:
                // Distant trees & cliffs — deterministic ridge from sin waves.
                Path { p in
                    p.move(to: CGPoint(x: 0, y: h * 0.65))
                    var x: CGFloat = 0
                    while x <= w {
                        let n = sin(x * 0.06) * 0.6 + sin(x * 0.013) * 0.4
                        p.addLine(to: CGPoint(x: x, y: h * (0.55 + 0.05 * n)))
                        x += 32
                    }
                    p.addLine(to: CGPoint(x: w, y: h))
                    p.addLine(to: CGPoint(x: 0, y: h))
                    p.closeSubpath()
                }.fill(Color(red: 0.10, green: 0.30, blue: 0.20).opacity(0.7))
                .blur(radius: 1.5)
            case .ironWastes:
                Path { p in
                    p.move(to: CGPoint(x: 0, y: h * 0.65))
                    p.addLine(to: CGPoint(x: w * 0.20, y: h * 0.45))
                    p.addLine(to: CGPoint(x: w * 0.40, y: h * 0.55))
                    p.addLine(to: CGPoint(x: w * 0.55, y: h * 0.35))
                    p.addLine(to: CGPoint(x: w * 0.70, y: h * 0.50))
                    p.addLine(to: CGPoint(x: w * 0.85, y: h * 0.42))
                    p.addLine(to: CGPoint(x: w, y: h * 0.60))
                    p.addLine(to: CGPoint(x: w, y: h))
                    p.addLine(to: CGPoint(x: 0, y: h))
                    p.closeSubpath()
                }.fill(Color(red: 0.25, green: 0.15, blue: 0.10).opacity(0.85))
            case .hollowFrost:
                // Distant ice mountains
                Path { p in
                    p.move(to: CGPoint(x: 0, y: h * 0.55))
                    p.addLine(to: CGPoint(x: w * 0.20, y: h * 0.25))
                    p.addLine(to: CGPoint(x: w * 0.40, y: h * 0.45))
                    p.addLine(to: CGPoint(x: w * 0.60, y: h * 0.18))
                    p.addLine(to: CGPoint(x: w * 0.80, y: h * 0.40))
                    p.addLine(to: CGPoint(x: w, y: h * 0.30))
                    p.addLine(to: CGPoint(x: w, y: h))
                    p.addLine(to: CGPoint(x: 0, y: h))
                    p.closeSubpath()
                }.fill(LinearGradient(colors: [Color(red: 0.65, green: 0.85, blue: 1.0).opacity(0.9),
                                               Color(red: 0.30, green: 0.45, blue: 0.65)],
                                      startPoint: .top, endPoint: .bottom))
            case .crystalTower:
                // Crystal spires & broken crystal
                ForEach(0..<8) { i in
                    Path { p in
                        let x = w * (0.05 + CGFloat(i) * 0.12)
                        p.move(to: CGPoint(x: x, y: h * 0.80))
                        p.addLine(to: CGPoint(x: x + 30, y: h * 0.30))
                        p.addLine(to: CGPoint(x: x + 60, y: h * 0.80))
                        p.closeSubpath()
                    }.fill(LinearGradient(colors: [Color(red: 0.85, green: 0.75, blue: 1.0).opacity(0.7),
                                                   Color(red: 0.20, green: 0.10, blue: 0.45)],
                                          startPoint: .top, endPoint: .bottom))
                    .shadow(color: .purple, radius: 4)
                }
            }
        }
    }

    @ViewBuilder
    private var mid: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height
            switch region {
            case .verdwood:
                // Trees and bushes
                ForEach(0..<5) { i in
                    let x = w * (0.05 + CGFloat(i) * 0.22)
                    treeShape(at: CGPoint(x: x, y: h * 0.78))
                }
            case .ironWastes:
                // Cracked ground & broken pillars
                ForEach(0..<3) { i in
                    let x = w * (0.15 + CGFloat(i) * 0.30)
                    Rectangle().fill(Color(red: 0.40, green: 0.30, blue: 0.20))
                        .frame(width: 12, height: 60)
                        .offset(x: x - w/2, y: h * 0.20)
                        .rotationEffect(.degrees(Double(i % 2 == 0 ? -8 : 6)))
                }
            case .hollowFrost:
                // Foreground ice shards
                ForEach(0..<6) { i in
                    Path { p in
                        let baseX = w * (CGFloat(i) * 0.18)
                        p.move(to: CGPoint(x: baseX, y: h * 0.85))
                        p.addLine(to: CGPoint(x: baseX + 18, y: h * 0.60))
                        p.addLine(to: CGPoint(x: baseX + 30, y: h * 0.85))
                        p.closeSubpath()
                    }.fill(LinearGradient(colors: [Color.white.opacity(0.85),
                                                   Color(red: 0.55, green: 0.75, blue: 0.95)],
                                          startPoint: .top, endPoint: .bottom))
                }
            case .crystalTower:
                // Floor of broken crystals
                Rectangle().fill(LinearGradient(colors: [Color(red: 0.10, green: 0.05, blue: 0.20),
                                                          Color.black],
                                                 startPoint: .top, endPoint: .bottom))
                    .frame(height: h * 0.30)
                    .offset(y: h * 0.35)
            }
        }
    }

    @ViewBuilder
    private var foreground: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height
            Path { p in
                p.move(to: CGPoint(x: 0, y: h * 0.78))
                p.addCurve(to: CGPoint(x: w, y: h * 0.80),
                           control1: CGPoint(x: w * 0.3, y: h * 0.85),
                           control2: CGPoint(x: w * 0.7, y: h * 0.74))
                p.addLine(to: CGPoint(x: w, y: h))
                p.addLine(to: CGPoint(x: 0, y: h))
                p.closeSubpath()
            }.fill(foregroundColor)
        }
    }

    private var foregroundColor: LinearGradient {
        switch region {
        case .verdwood:
            return LinearGradient(colors: [Color(red: 0.20, green: 0.45, blue: 0.15),
                                            Color(red: 0.08, green: 0.20, blue: 0.06)],
                                  startPoint: .top, endPoint: .bottom)
        case .ironWastes:
            return LinearGradient(colors: [Color(red: 0.55, green: 0.35, blue: 0.18),
                                            Color(red: 0.18, green: 0.10, blue: 0.05)],
                                  startPoint: .top, endPoint: .bottom)
        case .hollowFrost:
            return LinearGradient(colors: [Color(red: 0.85, green: 0.95, blue: 1.0),
                                            Color(red: 0.35, green: 0.55, blue: 0.80)],
                                  startPoint: .top, endPoint: .bottom)
        case .crystalTower:
            return LinearGradient(colors: [Color(red: 0.15, green: 0.05, blue: 0.30),
                                            Color.black],
                                  startPoint: .top, endPoint: .bottom)
        }
    }

    @ViewBuilder
    private var dimmer: some View {
        Color.black.opacity(0.20).ignoresSafeArea()
    }

    @ViewBuilder
    private func treeShape(at center: CGPoint) -> some View {
        ZStack {
            Rectangle().fill(Color(red: 0.25, green: 0.15, blue: 0.10))
                .frame(width: 10, height: 50)
                .position(x: center.x, y: center.y)
            Circle().fill(Color(red: 0.20, green: 0.45, blue: 0.20))
                .frame(width: 60, height: 60)
                .position(x: center.x, y: center.y - 50)
            Circle().fill(Color(red: 0.25, green: 0.50, blue: 0.25))
                .frame(width: 40, height: 40)
                .position(x: center.x - 12, y: center.y - 38)
        }
    }
}

/// Star-field background used by the title screen.
struct StarFieldView: View {
    @State private var twinkle: CGFloat = 0
    let stars: [(CGFloat, CGFloat, CGFloat)] = (0..<60).map { _ in
        (.random(in: 0...1), .random(in: 0...1), .random(in: 1...3))
    }
    var body: some View {
        GeometryReader { proxy in
            ZStack {
                LinearGradient(colors: [Color(red: 0.05, green: 0.02, blue: 0.15),
                                        Color(red: 0.15, green: 0.05, blue: 0.30),
                                        Color(red: 0.05, green: 0.02, blue: 0.10)],
                               startPoint: .top, endPoint: .bottom)
                ForEach(0..<stars.count, id: \.self) { i in
                    let s = stars[i]
                    Circle().fill(Color.white)
                        .frame(width: s.2, height: s.2)
                        .position(x: s.0 * proxy.size.width, y: s.1 * proxy.size.height)
                        .opacity(0.5 + (twinkle + s.0).truncatingRemainder(dividingBy: 1) * 0.5)
                }
            }
            .onAppear {
                withAnimation(.linear(duration: 4).repeatForever(autoreverses: true)) {
                    twinkle = 1
                }
            }
        }
        .ignoresSafeArea()
    }
}
